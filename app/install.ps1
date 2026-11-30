# Installs the release build of Quantum Explainer for the current user.
#   .\install.ps1              copy QuantumExplainer.exe + WebView2Loader.dll to K:\Apps\QuantumExplainer
#                              and add a Start Menu shortcut
#   .\install.ps1 -Uninstall   remove the folder and the shortcut (settings in %LOCALAPPDATA%\QuantumExplainer
#                              and keys in Windows Credential Manager are left alone; remove keys in the app first)
# Run .\build.ps1 first. Close the app before installing over it: a running exe locks its file.
# Never copies .env: an installed app gets its key from the "Add AI key" sheet (Credential Manager).
param(
    [string]$Dest = "K:\Apps\QuantumExplainer",
    [switch]$Uninstall
)
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$lnk = Join-Path ([Environment]::GetFolderPath("Programs")) "Quantum Explainer.lnk"

if ($Uninstall) {
    if (Get-Process QuantumExplainer -ErrorAction SilentlyContinue) { throw "Quantum Explainer is running. Close it first." }
    if (Test-Path $lnk) { Remove-Item $lnk -Force }
    if (Test-Path $Dest) { Remove-Item $Dest -Recurse -Force }
    Write-Host "Removed $Dest and the Start Menu shortcut."
    return
}

# Same target-dir resolution as build.ps1: cargo metadata honours CARGO_TARGET_DIR and build.target-dir.
$llvm = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Directory -Filter "MartinStorsjo.LLVM-MinGW.MSVCRT*" -ErrorAction SilentlyContinue |
    ForEach-Object { Get-ChildItem $_.FullName -Directory } | Select-Object -First 1
if ($llvm) { $env:Path = "$($llvm.FullName)\bin;$env:Path" }
$env:Path = "$env:USERPROFILE\.cargo\bin;$env:Path"
Push-Location $root
try {
    $td = ((cargo +stable-x86_64-pc-windows-gnullvm metadata --format-version 1 --no-deps --offline) -join "`n" | ConvertFrom-Json).target_directory
} finally { Pop-Location }
if (-not $td) { throw "cargo metadata failed" }

$exe = Join-Path $td "release\QuantumExplainer.exe"
$dll = Join-Path $td "release\WebView2Loader.dll"
foreach ($f in @($exe, $dll)) {
    if (-not (Test-Path $f)) { throw "$f is missing. Run .\build.ps1 (release) first." }
}
if (Get-Process QuantumExplainer -ErrorAction SilentlyContinue) { throw "Quantum Explainer is running. Close it first." }

New-Item -ItemType Directory -Force $Dest | Out-Null
Copy-Item $exe, $dll $Dest -Force

$shell = New-Object -ComObject WScript.Shell
$s = $shell.CreateShortcut($lnk)
$s.TargetPath = Join-Path $Dest "QuantumExplainer.exe"
$s.WorkingDirectory = $Dest
$s.IconLocation = (Join-Path $Dest "QuantumExplainer.exe") + ",0"
$s.Description = "Quantum Explainer"
$s.Save()

$size = (Get-Item (Join-Path $Dest "QuantumExplainer.exe")).Length
Write-Host ("Installed to {0} ({1:N1} MB exe) with Start Menu shortcut '{2}'." -f $Dest, ($size / 1MB), $lnk)
