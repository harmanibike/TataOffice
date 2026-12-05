# Tata Office — Single Host Integration Design

Status: design note, not an implementation or build result.

## Goal

Deliver one installable Android application (`com.tata.office`) with three offline editors:

- Tata Writer — based on Mahay Taratasy (word processor)
- Tata Sheets — based on Mahay Tabilao (spreadsheet)
- Tata Slides — based on Mahay Seho (presentation editor)

All editor code is packaged in the same APK. The app must not download editor modules at runtime.

## What exists today

### Tata Office branch `mahay-native`

The branch currently contains a Kotlin + Jetpack Compose Android starter project:

- namespace/application ID: `com.tata.office`
- minSdk 26, targetSdk 34, compileSdk 34
- JDK 17
- one launcher Activity and a Compose UI

This is a starter shell only. It does not yet contain Mahay editor engines or a working document editor.

### Mahay upstream

The upstream repository currently organizes each editor as its own Cargo workspace and Android cdylib:

| Tata Office module | Mahay app | Android entry point |
|---|---|---|
| Writer | Taratasy | `apps/taratasy/apps/taratasy-android/src/android.rs` |
| Sheets | Tabilao | `apps/tabilao/apps/tabilao-android/src/android.rs` |
| Slides | Seho | `apps/seho/apps/seho-android/src/android.rs` |

Each Android Rust entry point exports `android_main`, initializes the shared `mahay-android` bridge, then starts its own `eframe::run_native` loop and app-specific `Shell`. Each one wires its own picker, save, clipboard, recovery, settings and app services.

The upstream Android build script packages one Rust native library into one Gradle product flavour per editor. That is why the existing upstream build yields separate applications.

## Recommended target architecture

Do not combine three finished APKs. Do not include three competing `android_main` exports.

Refactor the upstream app crates so the editor implementations can be embedded behind one Android host:

1. **Tata Android host** owns the only Java GameActivity and the only Rust `android_main` entry point.
2. **Tata home screen** is the launcher view with Writer, Sheets and Slides.
3. **Editor adapter interface** provides a common lifecycle boundary: create editor, render frame, receive document-open result, save/close, and release editor-specific resources.
4. **Editor modules** adapt Taratasy, Tabilao and Seho to that interface. Each editor continues to own its document model and specialized services.
5. **One eframe event loop** is owned by the host. The active editor is rendered through the host's app/router layer; do not start nested `eframe::run_native` loops.
6. **Local document service** owns Android Storage Access Framework integration and passes opened/saved document handles to the active editor.
7. **Persistence namespaces** remain separate for Writer, Sheets and Slides to avoid settings/recovery collisions.

### Important technical caveat

The editor crates currently contain substantial binary/app logic and are not yet proven to be reusable libraries. The integration must inspect and refactor their crate boundaries. A host cannot simply call their current Android entry points. The feasibility test is whether each editor's UI can be instantiated as a child component of one eframe application while preserving its services and lifecycle.

Do not claim that an inactive editor can be fully unloaded until the implementation demonstrates it. A first safe milestone is to ensure only one editor UI/session is active at a time and to measure memory.

## Phased implementation

### Phase 0 — source and license audit
- Pin an exact Mahay upstream commit.
- Record required crates, assets, build scripts, Rust toolchain, NDK and licenses.
- Confirm the current product source for Writer is Taratasy (not the older Soratra name in historic notes).
- Exclude Mahay HUB, cloud sync, update feeds, telemetry and unrelated creative apps unless separately approved.

### Phase 1 — one-editor host proof of concept
- Keep Tata Office's Kotlin/Compose starter on `mahay-native`.
- Add a native Rust host build that produces exactly one `libtata_office.so` for arm64-v8a.
- Refactor Writer/Taratasy into an embeddable editor adapter; do not copy its `android_main` into the Tata host.
- Launch the Writer adapter from the single host and test text input, file picker, open/save, lifecycle and rotation.
- Keep the proof-of-concept isolated from `main`.

### Phase 2 — shared service layer
- Define shared file-open/save, clipboard, settings, recovery and error-reporting interfaces.
- Keep module-specific persistence keys and file format logic.
- Verify offline operation and remove unnecessary network permissions/dependencies.

### Phase 3 — add Sheets and Slides
- Adapt Tabilao and Seho to the same host interface.
- Add navigation from the Tata home screen.
- Ensure switching editors does not leave multiple rendering loops or stale native resources.

### Phase 4 — single APK and device validation
- Package one launcher and one native library containing all three editor modules.
- Build arm64-v8a APK.
- Test on a real Android 8+ device; target device is Redmi 14C.
- Test representative DOCX, XLSX, PPTX files and local create/open/edit/save while offline.
- Measure APK size, installed size, cold start, RAM on home screen, RAM per editor, and memory after switching.
- Only after successful CI and phone testing, open a pull request to `main`.

## Acceptance criteria

- One install entry: Tata Office (`com.tata.office`).
- One APK contains all three editor modules; no module download or separate editor APK.
- All three editors can be opened from one home screen.
- No editor starts a second Android activity/process or a second eframe event loop for normal navigation.
- Local document create/open/edit/save works with airplane mode enabled.
- App remains usable on a 4 GB RAM device; memory and performance are measured rather than guessed.
- Third-party licenses and notices are included.
- Existing `main` branch remains unchanged until review and validation.

## Known blockers / open engineering work

- Refactor each editor from a standalone executable-style crate into a reusable app/UI module.
- Confirm whether the three editors can share one eframe/wgpu context and how graphics resources are initialized and released.
- Unify Android picker callbacks without breaking each editor's asynchronous request handling.
- Check Seho-specific audio/media dependencies; include only what is necessary for presentation editing.
- Determine whether the current Compose starter should remain the home screen or be replaced by an egui home screen. Avoid embedding Compose and GameActivity in one complicated surface until the host proof of concept establishes the cleanest route.
