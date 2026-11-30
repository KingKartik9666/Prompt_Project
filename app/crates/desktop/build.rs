// The UI (crates/ui/dist) is produced by build.ps1, not by cargo. main.rs embeds it with
// `allow_missing`, so the crate and its tests compile without it; this script only makes a release
// build that would ship without the UI say so, instead of silently producing an exe that shows
// "interface not built". Nothing is written outside OUT_DIR.
fn main() {
    let dist = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../ui/dist");
    // Debug builds read dist from disk at run time (rust-embed), so only release builds embed it.
    let release = std::env::var("PROFILE").is_ok_and(|p| p == "release");
    if release && !["index.html", "ui_bg.wasm"].iter().all(|f| dist.join(f).is_file()) {
        println!(
            "cargo:warning=crates/ui/dist is missing the built UI (index.html / ui_bg.wasm); this exe will show only \"interface not built\". Build with .\\build.ps1"
        );
    }
    println!("cargo:rerun-if-changed=../ui/dist");
}
