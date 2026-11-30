# Builds Quantum Explainer: the WebAssembly interface first, then the native exe that embeds it.
#   .\build.ps1            release build -> target\release\QuantumExplainer.exe
#   .\build.ps1 -Dev       debug build -> target\debug\QuantumExplainer.exe (WebView devtools enabled)
#   .\build.ps1 -Run       build and start the app
# Output goes where cargo puts it: target\ unless CARGO_TARGET_DIR (or build.target-dir) says
# otherwise. WebView2Loader.dll is copied next to the exe; the two files ship together.
param([switch]$Dev, [switch]$Run)
# Cargo writes progress to stderr; in Windows PowerShell 5.1 "Stop" would turn that into errors,
# so failures are detected through $LASTEXITCODE instead.
$ErrorActionPreference = "Continue"
$root = $PSScriptRoot
$llvm = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Directory -Filter "MartinStorsjo.LLVM-MinGW.MSVCRT*" -ErrorAction SilentlyContinue |
    ForEach-Object { Get-ChildItem $_.FullName -Directory } | Select-Object -First 1
if ($llvm) { $env:Path = "$($llvm.FullName)\bin;$env:Path" }
# .tools\bin first: the pinned wasm-bindgen CLI must match the wasm-bindgen crate version exactly,
# so no other wasm-bindgen on PATH (e.g. one in .cargo\bin) may win.
$env:Path = "$root\.tools\bin;$env:USERPROFILE\.cargo\bin;$env:Path"
$tc = "+stable-x86_64-pc-windows-gnullvm"
$profile = if ($Dev) { "debug" } else { "release" }
# (an if-expression would unwrap a one-item array into a string, and splatting a string passes its characters)
$flag = [string[]]@()
if (-not $Dev) { $flag = [string[]]@("--release") }

Push-Location $root
# Keep the build account's folder out of the exe and the wasm: dependency sources live under
# %USERPROFILE%\.cargo\registry, and their paths are compiled in as panic locations. Plain RUSTFLAGS
# is split on spaces, which breaks on a profile such as "C:\Users\HP OMEN 16"; the encoded form
# separates flags with 0x1f instead. It replaces any rustflags from cargo config (none are used here).
# Cargo rebuilds everything once when these flags change.
$oldRustFlags = $env:CARGO_ENCODED_RUSTFLAGS
$env:CARGO_ENCODED_RUSTFLAGS = @("--remap-path-prefix=$env:USERPROFILE=~") -join [char]0x1f
try {
    # Where cargo writes (honours CARGO_TARGET_DIR and build.target-dir); --no-deps needs no download.
    $td = ((cargo $tc metadata --format-version 1 --no-deps --offline) -join "`n" | ConvertFrom-Json).target_directory
    if ($LASTEXITCODE -or -not $td) { throw "cargo metadata failed" }
    $out = Join-Path $td $profile

    # 1. Interface -> WebAssembly
    cargo $tc build -p ui --target wasm32-unknown-unknown @flag
    if ($LASTEXITCODE) { throw "ui build failed" }
    $dist = "$root\crates\ui\dist"
    if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }
    New-Item -ItemType Directory -Force "$dist\fonts" | Out-Null
    wasm-bindgen --target web --no-typescript --out-dir $dist --out-name ui "$td\wasm32-unknown-unknown\$profile\ui.wasm"
    if ($LASTEXITCODE) { throw "wasm-bindgen failed" }
    Copy-Item "$root\crates\ui\index.html", "$root\crates\ui\boot.js", "$root\crates\ui\styles\app.css" $dist
    Copy-Item "$root\crates\ui\assets\fonts\*.woff2" "$dist\fonts"

    # 2. Native app (embeds dist/)
    cargo $tc build -p desktop @flag
    if ($LASTEXITCODE) { throw "desktop build failed" }

    # 3. WebView2Loader.dll next to the exe. webview2-com-sys links the static loader only for MSVC
    # targets; this gnullvm exe imports WebView2Loader.dll at load time, and without a copy in its
    # own folder Windows searches PATH (or fails before main() can explain anything). The copy
    # comes from the locked webview2-com-sys package (its x64 folder: this is an x86_64 build).
    $meta = (cargo $tc metadata --format-version 1 --locked --offline --filter-platform x86_64-pc-windows-gnullvm) -join "`n" | ConvertFrom-Json
    if ($LASTEXITCODE -or -not $meta) { throw "cargo metadata failed" }
    $wv = @($meta.packages | Where-Object { $_.name -eq "webview2-com-sys" })
    if ($wv.Count -ne 1) { throw "expected one webview2-com-sys package, found $($wv.Count)" }
    $dll = Join-Path (Split-Path $wv[0].manifest_path) "x64\WebView2Loader.dll"
    if (-not (Test-Path -LiteralPath $dll)) { throw "WebView2Loader.dll not found at $dll" }
    Copy-Item -LiteralPath $dll -Destination $out -Force -ErrorAction Stop

    $exe = Join-Path $out "QuantumExplainer.exe"
    Write-Host "Built $exe ($([math]::Round((Get-Item -LiteralPath $exe).Length / 1MB, 1)) MB) with WebView2Loader.dll beside it"
    if ($Run) { Start-Process $exe }
} finally {
    if ($null -eq $oldRustFlags) { Remove-Item Env:CARGO_ENCODED_RUSTFLAGS -ErrorAction SilentlyContinue }
    else { $env:CARGO_ENCODED_RUSTFLAGS = $oldRustFlags }
    Pop-Location
}
