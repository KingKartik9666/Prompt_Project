# Fix ledger: UI crate (status check and fixes, 2026-12-03)

## Status after the fixes (2026-12-03, uncommitted working tree)

All findings that were open or partial in the check below are now fixed in the working tree, along with the hero duplicate found in 8556fbd. Adversarial reviewers checked the first version of the fixes. The 5-hour usage limit stopped some of those reviews and the recheck of the Rust repair partway through. The missing CSS reviews ran again afterwards. The last CSS follow-ups were written after the reviews and were checked only by measurement, not re-reviewed. These are `reveal-tail`, the fade-only Tutor/Lab entrance, the linear exit fade with `z-index`, and `text-decoration-line`. The release build was rebuilt, tested (desktop 31 passed + 2 ignored, qcore 18 passed, 0 warnings) and installed to K:\Apps\QuantumExplainer. "Measured" means checked in the running release build over the Chrome DevTools Protocol, at a 1440x900 window (860 px of stage), with WebView2 driven directly so no real mouse was used. The installed copy gave the same results.

| Finding(s) | Status now | Where | Evidence |
|---|---|---|---|
| UI-1 (part 3) | fixed | atlas.rs: each section is wrapped in `<Show>`, visible when the query is empty or one of its topics matches; the "being written" note keeps the unfiltered count | measured: "amplitude" leaves 1 section (Foundations), "qubit" leaves 3; the last visible section reaches opacity 1 at max scroll |
| UI-8 (remaining path) | fixed | tutor.rs `show_connect` Memo: the inline form stays mounted after a first save while a check is running or a key/settings error is shown | code review only: the path needs a real key saved first |
| UI-9 | fixed | main.rs: `prop:selected` on each `<option>` | code review only: needs a provider model list |
| UI-10 | fixed | tutor.rs `show_connect` also covers `settings_error`; desktop llm/mod.rs `keep_valid_model_ids` drops ids that `check_model_id` would refuse (unit test `model_list_offers_only_ids_the_host_accepts`). Item 3: the status event that carries `settings_error` re-runs the model list closure, and `prop:selected` puts the select back on the model in use | unit test passes; item 3 by code reading |
| UI-16 | fixed | app.css `.app[data-bar="on-neg"] .titlebar`: normal blend, `--neg-ink` text, `-webkit-text-fill-color` on links, underline on the current link and on "Add AI key", ink-coloured focus ring | measured over coral: blend normal, bar ink oklch(0.18 0.04 28), link fill = ink |
| UI-17 | fixed | app.css: only a 220 ms linear fade-out runs inside the View Transition; the slow entrance runs on the live element via `:root[data-nav="a"/"b"]`; Tutor and Lab only fade | measured: a click on Tutor right after clicking Atlas lands on Tutor; a wheel right after a screen change scrolls (0 → 360) |
| UI-18 | fixed | app.css `reveal-tail` keyframes and `animation-range: entry 0% entry calc(100% + 14vh)` on the last Atlas section, `.tp-next` and the last block of a topic without `.tp-next` | measured at max scroll: Atlas "Real machines" opacity 1 (was 0.457), topic `.tp-next` 1 (was 0.949). Fades in over ~200 px: 0.043 / 0.272 / 0.643 / 0.92 / 1 at 250 / 200 / 150 / 100 / 50 px before the end |
| UI-19 | fixed | app.css `.close { view-timeline: --close block }`; `.close-row` runs on `--close`, `entry 0% entry 100%` | measured at max scroll: opacity 1 (was 0.048) |
| UI-20 + hero duplicate | fixed | app.css: `.hero-steps { display: none }` in normal motion; in reduced motion the caption overlay hides and the four steps show as a grid | measured: `.hero-steps` display none in normal motion (was block); reduced motion shows 4 of 4 steps |
| UI-21 | fixed | app.css: a 2px accent halo stroke and an underlined label on `:focus-visible` (hover has neither); full opacity even when dimmed by search; `Highlight` outline in forced colours | measured: halo stroke 2px, label underlined |
| DESKTOP-12-UI | fixed | tutor.rs: `maxlength` = 2000 on `textarea#q`, plus a status line at the limit: "That is the 2000-character limit; anything past it was not added." | measured: maxLength 2000 |
| DESKTOP-14 | fixed (wording) | tutor.rs tag "flagged: the question tried to instruct the tutor"; home.rs "a question that tries to instruct the tutor is flagged" | measured: Home text updated. pipeline.rs unchanged (prompt parity) |

Left as they are (all low):
- The at-limit note can miss one case: with 1999 UTF-16 units typed, a pasted emoji (2 units) is refused by `maxlength` but the count stays at 1999, so the note does not show.
- At 2560x1440 the Atlas "Algorithms" section stops at about 0.957 opacity at max scroll. This predates the fixes; not re-measured after them.
- The `--page` scroll timeline on `.stage` is unused. A comment in app.css records this.
- The 220 ms exit fade is not scaled by `--slow`, because Chromium blocks input while a View Transition runs. The entrance stays slow (640 ms × `--slow`).

## Status at 8556fbd (before the fixes)

The 2026-11-27 UI fix run (wf_63531215-fcd) died before recording results, and commit 8556fbd (2026-12-01) applied only the Rust halves of several fixes: **app.css was never changed**. Some Rust doc comments (bridge.rs, home.rs) describe CSS rules that do not exist yet. This ledger records each finding in findings-ui.txt against the code at 8556fbd. Method: one read-only checker per finding group, then an independent verifier that re-derived the verdict; where they disagree, the stricter verdict is listed. Source code only: no fix was applied in this check.

| Finding(s) | Status | Severity now | Checker / verifier |
|---|---|---|---|
| UI-1 | partial | low | fixed / partial (disagree) |
| UI-2 | fixed | none | fixed / fixed |
| UI-3 + UI-4 | fixed | none | fixed / fixed |
| UI-5 + UI-6 | fixed | none | fixed / fixed |
| UI-7 | fixed | none | fixed / fixed |
| UI-8 | partial | low | fixed / partial (disagree) |
| UI-9 | partial | low | partial / partial |
| UI-10 | partial | low | partial / partial |
| UI-11 + DESKTOP-13 | fixed | none | fixed / fixed |
| UI-12 + UI-13 + UI-15 | fixed | none | fixed / fixed |
| UI-14 | fixed | none | fixed / fixed |
| UI-16 | open | low | open / open |
| UI-17 | open | medium | open / open |
| UI-18 + UI-19 | open | medium | open / open |
| UI-20 | partial | low | partial / partial |
| UI-21 | open | low | open / open |
| DESKTOP-12-UI + DESKTOP-14 | open | low | open / open |
| DESKTOP-1..15-regression | fixed | none | fixed / fixed |

## Bugs found in commit 8556fbd (each confirmed by a refuting verifier)

- **Home hero now shows a duplicate caption block to every user, and reduced-motion users still see only Step 1 (partial fix; the CSS half is missing)** (app/crates/ui/src/home.rs:426; confirmed, medium). Default motion (most users): open Home and start scrolling. The new static copy (the 'Grover search · two qubits · looking for |01⟩' line and 'Step 1 of 4 / Start / |00⟩ / detail') sits in normal flow just below the pinned .hero-stage. Nothing hides it. The stage has no background, and .hero-media starts clipped to a 33% inset window, so this text scrolls up through the transparent parts of the pinned hero. It overlaps the 'EVERY QUBIT / IS PROVEN.' halves and the sub-text until the window has fully opened (about 22% of the 7.5-screen pin). Steps 2–4 of the copy have opacity 0 but still take up vertical space. Reduced motion (Windows 'Animation effects' off): the old rule .hero-cap:not(:first-child){display:none} also matches the new <li class="hero-cap"> items, so only Step 1 shows. The 'four held states laid out flat' that the code comment promises never appear.

- **[partial] Title-bar contrast fix over the coral block does nothing: data-bar="on-neg" is set but no CSS rule reads it** (app/crates/ui/src/home.rs:243; confirmed, low). Scroll Home until the coral .field.f3 block covers the title bar's middle line. sync_bar correctly sets data-bar="on-neg" on .app. No stylesheet rule matches that attribute, so the bar stays in mix-blend-mode: difference over the mid-luminance coral, and the nav text is just as unreadable as before the commit. The audit defect remains open.

- **[open] View-transition click-blocking 'fix' is inert: data-nav is flipped but app.css still runs the 640 ms rise-in inside the transition** (app/crates/ui/src/bridge.rs:66; confirmed, medium). Click any nav link (e.g. Home → Atlas) and immediately click or scroll the new screen. The 640 ms×--slow `vt-in` animation still runs on ::view-transition-new(stage). While it runs, Chromium sends input to <html>, so the first click or wheel on the arriving screen is still swallowed. The new doc comment says the rise-in moved to a `:root[data-nav]` rule on the live element, but no such rule exists. The attribute flip has no effect and the comment is false.


## Details for everything not fixed

### UI-1

Both parts of UI-1 are fixed. The Atlas result line now stays on the page as a screen-reader status message, so the count ("1 page", "No page yet for that...") is read out while the user types. Searching a section name such as "protocols" now finds the pages in that section: it shows "1 page" and the Quantum teleportation card. One related issue is left, and the auditor called it an optional cleanup. During any search, sections with no matching pages still show their heading over an empty card grid.

**Fix:** (checker saw none; see verifier)

**Verifier (partial, low):** My status is partial, not fixed. Two of the three defects in the CLAIM are fixed. The third, with the cause the CLAIM names, is still in the code. The other auditor saw this leftover too, but marked it out of scope.

FIXED part 1: the result count is now announced. Commit 8556fbd removed the `<Show>` wrapper, so the paragraph is always in the DOM. File: app/crates/ui/src/atlas.rs.
- L366: `<p class="a-count" role="status" class:vh=move || query.with(|q| q.trim().is_empty())>`
- L368-375: returns `String::new()` when the query is empty. Otherwise it returns "No page yet for that. Try a broader word." / "1 page" / "{n} pages".
- `.vh` (styles/app.css:549) hides it with `clip-path: inset(50%)`, not `display:none`, so it stays in the accessibility tree.
- `.a-count` (app.css:571) only sets font and colour. No `:empty` or `display:none` rule touches it.
- Nothing above it hides it. A grep across src, styles, index.html and boot.js finds no `inert`. The only `aria-hidden` in the main.rs shell is on the sibling `<div class="glow" aria-hidden="true">` at main.rs:84. Atlas mounts at main.rs:88 inside `main.stage`.

FIXED part 2: section names are now searched.
- atlas.rs:292: `let hay = format!("{} {} {} {} {}", t.title, section_title(&t.section), t.kicker, t.summary, t.keywords.join(" ")).to_lowercase();`
- `section_title` is at L37-39. sections.json maps `protocols` to "Protocols", and teleportation.json:3 has `"section": "protocols"`.
- The REPRO "protocols" now gives `results().len()==1` and reads "1 page". The Protocols grid shows the Quantum teleportation card.
- The map dimming (L304) uses the same `matches`, so it agrees with the list.
- This is the only search on any screen.

STILL OPEN part 3: a section heading still shows over an empty card grid. The CLAIM says the section "is left showing a header over an empty grid, because the 'being written' note only appears when the unfiltered count is 0". That code was not changed:
- L319: cards are filtered with `.filter(|t| t.section == sid && matches(t, &q))`
- L332: `let count = c.topics.iter().filter(|t| t.section == s.id).count();` counts without the filter.
- L336-337: `<h2>{s.title.clone()}</h2>` and `<p>{s.blurb.clone()}</p>` always render.
- L341: `{(count == 0).then(|| view! { <p class="a-soon">"Pages for this section are being written."</p> })}`

Traces with the current content (3 topics: superposition in foundations, entanglement in many-qubits, teleportation in protocols):
1. Query "amplitude" matches only superposition. "amplitude" is absent from the title, kicker, summary and keywords of teleportation.json and entanglement.json, and from their section titles. The count reads "1 page". The Protocols and Many qubits sections, each with count 1, render heading and blurb over an empty `.a-cards` with no `a-soon` note.
2. Query "zzz" reads "No page yet…". Foundations, Many qubits and Protocols each render a heading over an empty grid.
3. The original REPRO "protocols" still leaves the Foundations and Many qubits headings over empty grids.

So the section the CLAIM names (Protocols) can still end up as a heading over an empty grid, just through other queries. Verifier 1 called the general case an optional, separate cleanup. Even so, the attacker's CLAIM describes this effect and its cause, so "can no longer happen" does not hold.

MISSING FIX: base the empty-section handling on the filtered list. While the query is not empty, hide any section whose filtered cards are empty, or show a "No matches in this section" note. Keep the unfiltered `count == 0` note only for when there is no query.

Severity is low. The problem is visual and heading clutter for screen-reader users. Every page is still reachable, the count is announced, and section names are searched.

Read-only check. I did not build or run anything.

### UI-8

This is fixed. Say you paste an "sk-" key with the picker on "Detect from the key" and the app answers "Choose the provider for this key, then save it again". The key now stays in the field and Save stays enabled, so you just pick the provider and press Save; you don't have to paste it again. The field is still cleared after the provider has really checked the key, whether it was accepted or refused. One separate, older edge case remains. Right after a first successful save, if you paste a second "sk-" key into the Tutor's inline key form, pressing Save hides that whole form, so the key is lost.

**Fix:** (checker saw none; see verifier)

**Verifier (partial, low):** My verdict is partial, not fixed. The main path is fixed. One reachable path on the Tutor screen still loses the key after the "choose the provider, then save it again" reply. In that path the error doesn't even show on the Tutor screen.

The finding (findings-ui.txt:314-355) describes this defect: after a needs_provider key error the pasted key is already gone, so the user cannot "save it again" and has to paste it again. The task defines "fixed" as "the defect described can no longer happen". That test is about what the user experiences, not about which line of code caused it.

WHAT IS FIXED (I checked the current files; git status is clean):
- Snapshot save() ended with `bridge::send(msg); key.set(String::new());`. Current K:\Prompt_Project\app\crates\ui\src\main.rs:198 adds `let pending = RwSignal::new(false);`. Lines 212-213 are `bridge::send(msg);` followed by `pending.set(true);`, and save() no longer clears the key.
- main.rs:219-227 is the Effect:
  `let (checking, needs) = app.status.with(|s| (s.checking, s.needs_provider)); if pending.get_untracked() && !checking { pending.set(false); if !needs { key.set(String::new()); } }`
- Host side, K:\Prompt_Project\app\crates\desktop\src\main.rs:
  - 155-158: Ambiguous `sk-` gives `Err(("Keys that start with \"sk-\" ... Choose the provider for this key, then save it again.".into(), true))`.
  - 160: Unknown prefix also sets true.
  - 140-147: a provider mismatch also sets true.
  - 212-213 sends `{"type": "key_error", "message": message, "needs_provider": needs_provider}`.
- K:\Prompt_Project\app\crates\ui\src\state.rs:157-160 stores `st.needs_provider = ev.get("needs_provider")...unwrap_or(false); st.key_error = Some(..); st.checking = false;`. So the Effect keeps the key.
- The key is still cleared after a real check. On success (desktop 223-225) the status event rebuilds the state with `needs_provider: false` and `checking: false` (state.rs:135, 141). On a refused key (desktop 227) the event has no needs_provider, so it becomes false.
- Save is enabled again. main.rs:387 is `disabled=move || { key.with(|k| k.trim().is_empty()) || !app.host || app.status.with(|s| s.checking) }`. The user can then pick a provider (main.rs:345 `choice.set(...)`) and resend with `"provider": p` (main.rs:211).
- Timing doesn't break this. bridge::send is an async ipc postMessage. The reply comes back later through evaluate_script → window.__qe (desktop main.rs:446-449; bridge.rs). The Effect only acts on whatever state it sees while pending is set, so the order of updates doesn't matter.
- The host only sends status in reply to a command (status() is called only at desktop main.rs:189, 223, 242, 248, 260, 266). No unsolicited status event can clear the key.
- This covers the Settings form, which is always mounted (main.rs:174). It also covers the Tutor inline form while it is shown because `known && !has_key`. A needs_provider error doesn't change known, has_key or just_saved. Leptos 0.8.23 show.rs memoizes the condition (`let memoized_when = ArcMemo::new(move |_| when());`), so the form isn't rebuilt.

WHAT REMAINS (same symptom, still reachable):
- K:\Prompt_Project\app\crates\ui\src\tutor.rs:96-99:
  `<Show when=move || app.status.with(|s| (s.known && !s.has_key) || s.just_saved)> ... <KeyForm id="key-inline" />`
- Sequence:
  1. A first key saves from the inline form. The status event has key_saved, so has_key=true and just_saved=true (state.rs:136, 142). The inline form stays visible with an empty field, and its text invites another key.
  2. The user pastes an `sk-proj-...` key there and presses Save.
  3. save() runs main.rs:204-208 `app.status.update(|s| { s.checking = true; ... s.just_saved = false; })`. The Show memo flips to false, so the inline KeyForm unmounts. Its `key` and `pending` signals and its Effect go with it.
  4. The needs_provider key_error is then shown only in the Settings popover's error line (main.rs:359-371), and that popover is closed.
  5. The Settings field is empty, and Save there is disabled (main.rs:387).
- Result: nothing on the Tutor screen shows the error, and the key has to be pasted again. That is the described defect.
- The snapshot has the same tutor.rs:96 condition, and `s.just_saved = false;` in save() is unchanged in the diff. Before the fix this path lost the key two ways; now it still loses it one way.
- The other auditor found this path but filed it as a separate finding because the cause is different. By the task's definitions it is a remaining part of UI-8.

Missing fix: keep the inline section mounted while a save is in flight or needs a provider. For example, change the condition to `(s.known && !s.has_key) || s.just_saved || s.checking || s.needs_provider`. Or stop clearing just_saved in save().

Severity is low. It only happens right after a first successful save, before any other status event. The key is usually still on the clipboard. There is no security or data impact.

Not counted: a race where the user clicks the Use or Model control or Remove during "Checking…". For Ambiguous or Unknown keys the host answers immediately with no network call, so that window is effectively zero.

### UI-9

The audit's REPRO is fixed. When the model in use is missing from the provider's list, Settings now adds it as the first option, selects it and labels it "(current)", so picking the provider's first entry sends the switch, and an empty select can no longer appear. One related case remains. Starting from that same setup, if the user switches to the provider list's first entry, the picker then shows the second entry as selected while the first is in use, and choosing the entry it shows sends nothing. This affects Settings and the Tutor's first screen. A rarer version: when the host refuses a switch, the user's pick stays on screen, though the error line now explains why.

**Fix:** In K:\Prompt_Project\app\crates\ui\src\main.rs:317, change `<option value=m.clone() selected=sel>` to `<option value=m.clone() prop:selected=sel>`. Keep the insert at lines 301-303. A tachys bool property is written on every rebuild (property.rs:221-225), and options are rebuilt in order, so only the option holding the in-use model ends up selected. This covers both the off-by-one case and the refused-switch case.

Do not use `prop:value` on the <select> as the fix. The select's own attributes are rebuilt before its option children (element/mod.rs:343-345), so the value would be applied while the options still hold their old ids.

Optional nit: when the provider returns an empty list but cur is non-empty, also show "The provider returned no models."

### UI-10

The main part is fixed. When the host can't save a model choice or remove a key, the error now shows in red in the Settings sheet. Two gaps remain. First, if you have just saved a key in the Tutor's "Connect an AI provider" box and then pick a model, click a "Use" button or press Remove there, a failure makes the whole box disappear. You see no error unless you open Settings. Second, after a model is rejected, the Model dropdown still shows the model you picked while the app keeps using the old one. Rejected ids (for example one containing a space) are still offered in the list.

**Fix:** 1. In K:\Prompt_Project\app\crates\ui\src\tutor.rs:96, keep the connect section mounted while a settings error is pending. Change the condition to `(s.known && !s.has_key) || s.just_saved || s.settings_error.is_some()`. Alternatively, show `status.settings_error` in an element that is always visible, outside KeyForm.
2. In K:\Prompt_Project\app\crates\desktop\src\llm\mod.rs `list_models`, filter the returned ids before returning them: `r.map(|ids| ids.into_iter().filter(|m| crate::config::check_model_id(m).is_ok()).collect())`. Ids the host would reject are then never offered.
3. Optional, for disk-write failures: in the Model select at ui main.rs:320-324, put the select back on the current model when an error comes in. One way is an Effect that runs when settings_error becomes Some and sets the select element's value to current_model(). Another is a NodeRef on the select. This stops the dropdown showing a model that was never saved.

### UI-16

The defect is still visible on screen. On Home, while the coral "Honest about limits." block scrolls under the title bar, the bar text stays hard to read: about 1.8:1 contrast for the wordmark, 1.7:1 for the lime items and 3.8:1 for grey links. Half of the fix was added: the Rust code now marks the app with data-bar="on-neg" while the coral block is under the bar. The CSS rule that should use that mark was never written, so nothing changes visually.

**Fix:** The fix is CSS only, because the Rust hook already sets the flag.

1. In K:\Prompt_Project\app\crates\ui\styles\app.css, after the `.win` rule (about line 97), add:
```css
.app[data-bar="on-neg"] .titlebar {
  mix-blend-mode: normal;
  color: var(--neg-ink);
  & .nav-link, & .key-btn, & .win { color: var(--neg-ink); }
  & .mark { stroke: var(--neg-ink); }
  & .mark circle { fill: var(--neg-ink); }
}
```
   - `--neg-ink` on coral is about 7.1:1.
   - The selector's specificity beats `.nav-link:hover`, `.nav-link[aria-current="page"]` and `.key-btn[data-has-key="false"]`.

2. In that state, give the current nav link and the "Add AI key" button a non-colour cue, such as an underline or the existing 10% pill background.

3. Correct the stale comment at app.css:73-75, which claims the bar is legible over coral.

dist/app.css is refreshed by build.ps1's copy step on the next build.

### UI-17

The bug is still there. After every screen change (nav link, Atlas card, wordmark, breadcrumb, opening a topic), clicks and mouse-wheel scrolling still do nothing for about 1.6 seconds for anyone without reduced motion turned on. Only the Rust half of the fix was applied. It flips a data-nav attribute on the html element, but no CSS rule reads that attribute. The CSS that sets the 1.6 s transition length was never changed, and a code comment in bridge.rs describes CSS that does not exist.

**Fix:** The fix is CSS only, in K:\Prompt_Project\app\crates\ui\styles\app.css. It uses the data-nav attribute that bridge.rs already flips, so no Rust change is needed.

Replace lines 124-126 as follows.

(1) Keep only a short, unscaled fade-out inside the transition:
`::view-transition-old(stage) { animation: 220ms var(--ease-out) both vt-out; }`

(2) Turn off the snapshot rise-in:
`::view-transition-new(stage) { animation: none; }`
Also delete the `:root:has(.stage[data-screen="home"])::view-transition-new(stage)` rule.

(3) Run the slow entrance on the live screen element. Add two copies of the keyframes, `@keyframes vt-in-a` and `@keyframes vt-in-b`, each `{ from { opacity: 0; translate: 0 28px; } }`, plus `vt-fade-a` and `vt-fade-b`, each `{ from { opacity: 0; } }`. Then add:
```
@media (prefers-reduced-motion: no-preference) {
  :root[data-nav="a"] .stage > :not(.glow) { animation: calc(640ms * var(--slow)) var(--ease-out) both vt-in-a; }
  :root[data-nav="b"] .stage > :not(.glow) { animation: calc(640ms * var(--slow)) var(--ease-out) both vt-in-b; }
  :root[data-nav="a"] .stage[data-screen="home"] > .home { animation-name: vt-fade-a; }
  :root[data-nav="b"] .stage[data-screen="home"] > .home { animation-name: vt-fade-b; }
}
```

Why each part is needed:
- Use `:not(.glow)`, not `.screen`. Only Tutor and Lab roots have the .screen class. Atlas is div.atlas, Topic is article.tp (or div.tp when the topic is missing) and Home is div.home. Also, .glow is the first child of .stage and must not be animated.
- The two keyframe names are a safeguard. When the name changes, the animation restarts even if Leptos reuses the screen element. (Correction, 2026-12-03: today every navigation, topic to topic included, builds a new screen root, so Leptos does not keep the same <article>.)
- The media query keeps reduced-motion users unaffected.

Do not rely on `::view-transition { pointer-events: none }`. The verifiers found it does not restore clicks in WebView2 158.

After the change, test that a click on Tutor 0.6 s after clicking Atlas now lands.

### UI-18 + UI-19

Both defects are still present: no fix for either was ever applied, and none appears in the partial-fix diff. UI-18: on the Atlas, the last section ("Real machines") still looks faded and shifted down even when you scroll all the way to the bottom, and on Superposition and Entanglement the "Keep going" block still stops just short of full opacity. The only related change is that Teleportation no longer shows its empty "Keep going" block, so that worst case is gone, but that is a content guard, not a fix. UI-19: on Home, the "Or open the Lab..." line with its "Open the Lab" and "Open the tutor" buttons is still almost invisible (about 4% opacity) at the very end of the page. The buttons can still be focused and clicked, but you cannot really see them.

**Fix:** UI-19 (medium), in app/crates/ui/styles/app.css:
- Add `view-timeline: --close block;` to `.close` (lines 334-337).
- In `.close-row` (lines 340-343), keep the `animation: reveal-late linear both;` shorthand. After it, put `animation-timeline: --close; animation-range: entry 0% entry 100%;`. The longhands must come after the shorthand, or the shorthand resets them.
- Because .close is the last block, its "entry 100%" point is exactly maximum scroll. The verifier measured that this version reaches opacity 1 about 300-500px before the end.
- Leave the reduced-motion rule at line 541 unchanged.

UI-18 (low), in the same file. Preferred fix: raise the bottom padding in `.atlas, .tp` at line 561 from `14vh` to at least `52vh`.
- Why this is the more robust option: the last revealed block now differs by page (an Atlas section, .tp-next, or Teleportation's .tb-practice). Extra padding covers all of them with no selector bookkeeping, and it also fixes "Algorithms" at 2560x1440.
- Alternative: after line 271, add
  `.a-section:last-child, .tp-next, .tp:not(:has(.tp-next)) .tp-blocks > :last-child { animation-range: entry 0% entry 100%; }`
  The third selector is needed now that Teleportation has no .tp-next.
- Do not use `entry 10% cover 40%`: the verifier measured it, and it still stops at 0.63-0.86 opacity.

Re-measure at maximum scroll for both findings after the change.

### UI-20

With Windows animations turned off, Home now shows the "Grover search · two qubits · looking for |01⟩" label and Step 1 in a list below the hero. Steps 2 to 4 are still hidden, because an old CSS rule hides every caption except the first, and that rule also catches the new list items. Only the markup half of the fix was applied: app.css has no rules for the new list at all. That probably also makes the extra label and Step 1 show behind the hero for people with normal motion as they start scrolling.

**Fix:** The fix is CSS-only. In K:\Prompt_Project\app\crates\ui\styles\app.css:

1. Outside any media query (for example, next to line 242), add:
   `.hero-steps { display: none; }`

2. In the reduced-motion block (lines 539-546), replace line 545 `.hero-cap:not(:first-child) { display: none; }` with these rules:
   - `.hero-caps { display: none; }`
   - `.hero-steps { display: block; padding: 6vh var(--gutter) 10vh; }`
   - `.hero-steps ol { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 32px; }`
   - `.hero-steps .hero-cap { grid-area: auto; align-content: start; }`

   The `grid-area: auto` reset is needed. Without it, line 236 stacks all four items in one cell once the `ol` is a grid. The minimal alternative for line 545 is to scope it to `.hero-caps > .hero-cap:not(:first-child)`.

3. Rebuild so that crates/ui/dist/app.css picks up the change. Then check Home at 1440x900 with reduced motion emulated: all four steps should appear below the hero, and none of them should show in normal-motion mode.

### UI-21

The defect is still there. Tabbing onto a topic dot on the Atlas map (or the map on a topic page) only turns the dot from white to chartreuse, with no ring and no change to the label. Hovering the mouse over a node produces exactly the same look, so if the pointer rests on another node, a keyboard user sees two identical lit dots and cannot tell which one has focus.

**Fix:** Edit K:\Prompt_Project\app\crates\ui\styles\app.css, not dist/app.css (dist/app.css is build output; let the normal build regenerate it). Keep line 609 as it is. After line 610 (`.mg-node[role="link"]:focus-visible { outline: none; }`), add a focus cue that hover does not share:

.mg-node[role="link"]:focus-visible .mg-halo { stroke: var(--accent); stroke-width: 2; }
.mg-node[role="link"]:focus-visible .mg-label { text-decoration: underline; text-underline-offset: 3px; }
@media (forced-colors: active) { .mg-node[role="link"]:focus-visible { outline: 2px solid Highlight; } }

Use a stroke on the halo rather than changing its opacity. The mg-halo animation ends at opacity 0.55 with fill-mode both, which would override a plain opacity declaration.

Simpler alternative: delete line 610 so the global 2px accent outline from line 56 comes back on the `<g>`. Check in WebView2 that the outline box draws around the dot and label.

### DESKTOP-12-UI + DESKTOP-14

DESKTOP-12-UI is open. The cost problem itself is closed, because the host refuses any question over 2000 characters before it makes a paid call. But the Tutor text box still has no length limit, so you can paste any amount of text and only find out about the limit after pressing Ask, under a "Something went wrong" heading. DESKTOP-14 is open. The Tutor still shows the tag "instructions in the question were ignored" and the Home page still says hidden instructions "are turned away". In fact the flag is only shown as that tag: the app never logs it or acts on it, and an in-scope question goes word for word into the explainer prompt, which has no rule against obeying instructions inside it.

**Fix:** (1) DESKTOP-12-UI: in app/crates/ui/src/tutor.rs, add `maxlength="2000"` to the `<textarea id="q" ...>` (currently lines 59-71). maxlength counts UTF-16 code units, so it is never looser than the host's `chars().count()` check, and the two limits cannot disagree. Optionally show a live counter under the box, using the same UTF-16 count. Leave the host check in main.rs:307-311 in place.

(2) DESKTOP-14: change the wording to match what the code actually does. The flag is only displayed; it is not logged and nothing acts on it.
- In app/crates/ui/src/tutor.rs:253, change the tag to something like "the question contained instructions to the tutor (flagged)".
- In app/crates/ui/src/home.rs:476, rewrite only the injection half, for example: "Off-topic questions are turned away; a question that tries to instruct the tutor is flagged."
- Do not use the phrase "flagged and logged": this app has no logging of the flag.

Alternative to (2), not recommended: enforce the flag in app/crates/desktop/src/pipeline.rs after the route is parsed. When `route.get("injection_attempt").and_then(Value::as_bool) == Some(true)`, either refuse the question the way the out-of-scope path does, or add a guard sentence to the P2 user text. This changes what the evaluated prompts receive and breaks parity with code/workflow.py, so the prompt evaluation would have to be re-run.
