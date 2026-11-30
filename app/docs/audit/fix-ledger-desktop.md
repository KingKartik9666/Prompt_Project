# Fix ledger: desktop crate and build files

Run 2 (2026-11-27). Run 1 was killed by a usage limit after partial, unreviewed edits
(diff: docs/audit/partial-fixes-2026-11-27.diff). This run re-checked every run-1 edit against
the findings, the current code and the pinned library sources in %USERPROFILE%\.cargo\registry.
CARGO_TARGET_DIR for this agent: k:\Prompt\app\target-fix-desktop.

Format: ID | status | file:line(s) | how verified

DESKTOP-1 | fixed (run 1, kept) | .gitignore:1-2 (`/target/`, `/target-*/`) | read file; verifier's exact two-line fix; no git command run. The user still has to unstage already-staged target-* files themselves (`git restore --staged -- 'app/target-*'` from k:\Prompt), editing .gitignore cannot do that
X-5 | fixed (run 1, kept) | .gitignore:1-2 | same edit as DESKTOP-1; file edited only, git never run
DESKTOP-2 | fixed (run 1, kept) | build.ps1:24-32,67-70 (CARGO_ENCODED_RUSTFLAGS remap, restored in finally); crates/desktop/src/main.rs:366-371 (dialog shows payload only) | read code; both halves of verifier fix present. CARGO_ENCODED_RUSTFLAGS replaces every other rustflags source: checked that none exists (no .cargo\config(.toml) in k:\Prompt\app, k:\Prompt, k:\ or %USERPROFILE%\.cargo; RUSTFLAGS / CARGO_ENCODED_RUSTFLAGS unset at user and machine level), so the wasm build gets no flag it had before. The previous value is restored (or the variable removed) in `finally`
X-7 | fixed (run 1, kept) | crates/desktop/src/main.rs:366-371 | `info.payload_as_str()` compiles on the pinned 1.100 toolchain (crate builds, tests pass); no location / source path is formatted into the MessageBox
DESKTOP-3 | fixed (run 1, kept) | build.ps1:15-17 (.tools\bin first), 34-37 ($td from cargo metadata), 44 (wasm path), 63 (exe path) | read code; ran the $td line verbatim in PowerShell 5.1: CARGO_TARGET_DIR unset gives `K:\Prompt\app\target`, set gives `k:\Prompt\app\target-fix-desktop` (exit 0 both)
DESKTOP-4 | fixed (run 1, kept) | build.ps1:52-63 (copy WebView2Loader.dll from locked webview2-com-sys x64 dir, throw if missing); README.md:33,39-42 | webview2-com-sys-0.39.1/src/lib.rs:15-22 links `WebView2Loader.dll` (dynamic) for every non-msvc target, x64\WebView2Loader.dll exists in the package dir. Ran the $meta/$wv/$dll block verbatim in PowerShell 5.1 (with the encoded rustflags set): exit 0, 251 packages, wv.Count=1 (0.39.1), dll exists, FileVersion 1.0.3800.47, Cargo.lock hash unchanged. README.md change (read-only `git diff`) touches only the ship-two-files lines. docs/native-app/build/content/TRD.md:146 (NFR-SIZE-1) still claims one file: outside this agent's files
X-6 | fixed (run 1, kept) | build.ps1 (whole) | covers DESKTOP-2 build half, DESKTOP-3, DESKTOP-4. PS 5.1 Parser::ParseFile: 0 errors, no &&/||/??/ternary tokens, the `else` in `finally` attaches to its `if` (AST check). Snippets tested as above. Release default, -Dev ($flag empty, $out=$td\debug), exe-size line and -Run kept. build.ps1 itself not run (main session runs it)
DESKTOP-5 | fixed-differently (run 1, kept) | crates/desktop/build.rs:1-15 (no dir creation, release warning); crates/desktop/src/main.rs:26-31 (`#[allow_missing = true]`), 37-38,73-78 (NO_UI page) | rust-embed-impl-8.14.0/src/lib.rs:439,482 confirms allow_missing; differs from the verifier (who warns in every profile): the warning fires only for PROFILE=release, because debug builds embed nothing (debug-embed is off in desktop/Cargo.toml; rust-embed reads dist from disk at run time), and it keeps debug `cargo test` warning-free
DESKTOP-6 | fixed (run 1, kept) | crates/desktop/src/config.rs:4-8 (doc), 69-83 (exe-folder walk only, drive root skipped, cwd removed), 141-161 (model ids checked) | read code; tests dotenv_searches_parents_but_not_the_drive_root and model_ids_from_env_and_settings_are_checked pass
DESKTOP-7 | duplicate-of DESKTOP-6 | same lines | same fix: cwd walk removed, GEMINI_MODEL / GEMINI_FALLBACKS (and stored model) pass check_model_id
X-8 | fixed (run 1, kept) | crates/desktop/src/config.rs:69-83, 138-161 | exe-folder-and-parents walk kept (k:\Prompt\.env still found from target\release), drive roots skipped, cwd walk removed, env values validated, doc comment updated
DESKTOP-8 | fixed (run 1, kept) | crates/desktop/src/llm/mod.rs:262-273 | ureq-3.5.2/src/config.rs:528 (`https_only`), :583 (`max_redirects`), :284/:333 getters, agent.rs:296 `config()`; max_redirects 0 returns the 3xx as-is (config.rs:330); test agent_follows_no_redirects_and_only_https passes
X-1 | fixed (run 1, kept) | crates/desktop/src/llm/mod.rs:269-270 | as DESKTOP-8; Anthropic still uses `x-api-key` (llm/anthropic.rs:66, test at :246)
DESKTOP-9 | fixed (run 1, kept) | crates/desktop/src/llm/mod.rs:294-302 (scrub before the 140-char cut), 322-349, 473-493; gemini.rs:59,105-108,125; llm/anthropic.rs:142,170,186; llm/openai.rs:97,127,141 | every api_message caller passes the key; test keys_are_scrubbed_before_the_message_is_shortened uses a 218-char key, both late-echo and long-key bodies
DESKTOP-10 | fixed (run 1, kept) | crates/desktop/src/main.rs:130-152 (mismatch refused before check_format/check_key), llm/mod.rs:227-229 (doc) | test save_key_provider_resolution: openai+AIza and openai+sk-ant- refused, deepseek+sk- and anthropic+sk-ant- accepted; UI appends "Choose the provider above." (ui/src/main.rs:362-363)
DESKTOP-11 | duplicate-of DESKTOP-10 | same lines | same bug from the host-ipc lens
DESKTOP-12 | fixed (run 1, kept; host half) | crates/desktop/src/main.rs:165-172, 307-311 | test question_length_is_counted_in_characters (2000 chars ok, 2001 refused, counts chars not bytes). UI half (maxlength="2000" in ui/src/tutor.rs) is NOT present and is a UI-agent file
DESKTOP-13 | fixed (run 1, kept) | crates/desktop/src/main.rs:427-429 (`with_browser_accelerator_keys(cfg!(debug_assertions))`); run-id half done by UI run 1 in ui/src/state.rs:233 (Date.now()-based id) | wry-0.57.3/src/lib.rs:1804/1885 method on WebViewBuilderExtWindows, webview2/mod.rs:687 disables them when false; release => false
X-4 | fixed (run 1, kept) | crates/desktop/src/main.rs:427-429 | as DESKTOP-13
DESKTOP-14 | not-fixed (out of scope, deliberately no desktop change) | ui/src/tutor.rs:252-253, ui/src/home.rs:476 | the verifier's matching fix is a wording change in two UI-agent files. Enforcing the flag in pipeline.rs (extra P2 text or refusal) would change what the evaluated prompts receive and break parity with code/workflow.py; the documented design is "flagged and logged"
DESKTOP-15 | fixed (run 1, kept) | crates/desktop/src/pipeline.rs:36-45 | router parse failure now returns Err (shown as "Something went wrong"), explain/verify/practice marked skipped; ui/src/state.rs:214-223 only turns Active stages to Failed, so skipped stays skipped
X-2 | fixed (run 1, kept) | crates/desktop/src/main.rs:33-35,70,76 | crates/ui/index.html, crates/ui/boot.js and crates/ui/dist/index.html: one external `<script type="module" src="boot.js">`, no inline script body, no on* handlers; boot.js imports ./ui.js; ui.js has no eval/new Function/script creation; ui/src has no onclick/javascript:/inner_html. 'wasm-unsafe-eval' kept, style-src unchanged. wry injects its scripts via AddScriptToExecuteOnDocumentCreated / ExecuteScript (webview2/mod.rs:1444,1498). GUI not launched: main session must confirm in the final build
X-3 | fixed (run 1, kept) | crates/desktop/src/pipeline.rs:89-94, 157-165 | P3 still gets `expl_text = expl.map_or(raw, py_dumps)` (line 103) and P4 `py_dumps(&explanation)` (line 136), unchanged; test explanation_without_steps_is_shown_as_text passes

## Verification (run 2, final)

Code changes in run 2: none. Every run-1 desktop/build edit was checked and kept as it was; DESKTOP-14 is deliberately left to the UI files.

- `cargo +stable-x86_64-pc-windows-gnullvm clean -p desktop -p qcore` then `cargo +stable-x86_64-pc-windows-gnullvm test -p qcore -p desktop` (CARGO_TARGET_DIR=k:\Prompt\app\target-fix-desktop): fresh compile of qcore and desktop, 0 lines starting `warning`.
  - desktop: `test result: ok. 30 passed; 0 failed; 2 ignored; 0 measured; 0 filtered out; finished in 0.01s`
  - qcore: `test result: ok. 18 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.00s`
  - doc-tests: `test result: ok. 0 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.00s`
- `cargo clean --release -p desktop` then `cargo check --release -p desktop`: ``Finished `release` profile [optimized] target(s) in 1.08s``, no warnings (dist present, so the build.rs warning stays silent).
- build.ps1: PS 5.1 parse 0 errors; $td and WebView2Loader.dll snippets tested on their own (see X-6). build.ps1 itself not run; GUI not launched.

## For the main session to check

- X-2 CSP: confirm in the final build that the app loads and Settings shows provider status (hello/status round trip through wry's injected `window.ipc`), and in a -Dev build that the devtools console shows no CSP violation.
- DESKTOP-14: UI wording at ui/src/tutor.rs:253 ("instructions in the question were ignored") and ui/src/home.rs:476 ("...instructions hidden in a question are turned away") is still the old, inaccurate wording.
- DESKTOP-12 UI half: ui/src/tutor.rs textarea has no maxlength="2000".
- DESKTOP-4 docs: docs/native-app/build/content/TRD.md:146 (NFR-SIZE-1, single executable) is no longer true.
- DESKTOP-1: the user must unstage already-staged build dirs: `git restore --staged -- 'app/target-*'` from k:\Prompt.
- build.ps1's encoded rustflags change cargo's fingerprints: the first build.ps1 run rebuilds everything, and a later plain `cargo build --release` in the same target dir rebuilds again.
