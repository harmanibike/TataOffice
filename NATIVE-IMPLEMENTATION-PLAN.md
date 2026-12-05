# Tata Office — Single-APK Native Android Implementation Plan

Status: architecture planning / repository inspection. Mahay source has not yet been imported, and no APK has been built.

## Confirmed product decision

Tata Office will be **one Android APK** containing all three editors. Users install one app and choose an editor from the Tata Office home screen:

- **Tata Writer** — word processing; based on Mahay Taratasy.
- **Tata Sheets** — spreadsheets; based on Mahay Tabilao.
- **Tata Slides** — presentations; based on Mahay Seho.

Proposed application ID: `com.tata.office`.

All editor code and required native libraries must be packaged inside this APK. No separate editor APKs, module downloads, account, API, or mandatory network connection. The app is offline-first.

## Important integration constraint

Mahay upstream currently provides **three separate native Android apps**, not a ready-made combined Office app. They use Rust with egui/eframe, a Java Android GameActivity shell, and JNI. Simply merging their APK files or Gradle flavours will not produce a working single app.

A custom integration is required. Before importing all source, inspect each app's Rust Android entry point, native library/JNI symbols, Cargo crate boundaries, and Android activity lifecycle. Then determine whether the three editor engines can be refactored into linkable Rust modules behind one shared Android host.

The intended runtime design is one Tata Office Android host and one active editor at a time. The home screen should not initialize all three editor UIs simultaneously. When leaving an editor, release its UI/resources where the upstream architecture permits. Actual memory savings must be measured; do not promise unloadability until verified.

If the existing eframe/GameActivity entry points cannot safely coexist in one process, stop and document the blocker before attempting a risky merge. Evaluate a shared Rust host refactor rather than bundling three independent APKs.

## Upstream repository findings

Source: https://github.com/raantss18/mahay

- Native Rust UI (egui/eframe) with an Android Java GameActivity shell and JNI bridge; no WebView.
- Separate Android product flavours and native libraries exist for Soratra, Tabilao and Seho.
- Android minimum is API 26; upstream currently builds with compile/target SDK 36, NDK 28.2.13676358 and JDK 17+.
- Android build also requires Rust Android targets and cargo-ndk.
- Upstream describes the project as alpha. Android verification is mainly on x86_64 emulators; arm64 APKs were built but were not tested on a real phone according to its status document.
- Historical individual APK sizes in the status document: Soratra 17.1 MB, Tabilao 8.5 MB, Seho 12.2 MB. These are not a prediction of the combined Tata Office APK size.
- Memory usage on Android has not been measured by upstream.
- License is dual MIT OR Apache-2.0; preserve upstream notices and third-party licenses.

## Single-app identity and navigation

- Display name: Tata Office
- Application ID: `com.tata.office`
- One launcher icon and one Android install/update identity.
- Home screen offers Writer, Sheets and Slides.
- Each editor opens within the same installed app; no external editor APK or module download.
- Use a common file-open/save experience where technically feasible, while retaining editor-specific document handling.
- Keep the three modules logically separated in code so they can be maintained and tested independently.

## Import and integration scope

Import only what the three selected apps and the shared host require:

- `apps/taratasy`
- `apps/tabilao`
- `apps/seho`
- required crates under `libs/core`
- required Android Gradle project and Java GameActivity shell
- required scripts, Cargo configuration, Rust toolchain configuration
- licenses, NOTICE and third-party license notices
- relevant build/status documentation

Do not import unrelated Mahay creative apps or Mahay HUB. Do not retain its separate-app installer/updater services unless a concrete Tata Office requirement is approved.

## Offline / no-API policy

Audit and remove optional network features that are not required for local editing:

- cloud sync and account screens
- telemetry / diagnostics and feedback submission
- automatic update checks and downloads
- unnecessary INTERNET permission or network dependencies

Use Android's Storage Access Framework for local file access. Opening, creating, editing and saving supported documents must work without internet. Updates can be delivered as a new Tata Office APK later; no in-app module downloads.

## Build and validation gates

1. Inspect Rust entry points, JNI symbols, Cargo dependencies and Android lifecycle for all three upstream apps.
2. Write a technical integration note proving the shared-host approach before importing the full source.
3. Import the minimum required source into this branch only; keep `main` and `backup-before-omnitext` unchanged.
4. Implement one Android application host, one launcher activity and a home screen that launches the selected editor module.
5. Build one arm64-v8a APK with all three modules packaged inside it.
6. Apply Tata branding, application ID, icons and user-facing strings.
7. Audit manifests, permissions, network behavior and third-party licenses.
8. Install on an arm64 Android phone (target test: Redmi 14C). Test cold start, switching editors, create/open/edit/save, keyboard, rotation, touch, file picker and offline operation.
9. Test representative DOCX, XLSX and PPTX files, including formulas, formatting, images, tables and slide transitions. Document unsupported features; do not claim full Microsoft Office compatibility without evidence.
10. Measure APK size, installed size, cold-start time, idle RAM and RAM while editing realistic documents. Do not claim WPS-level lightness until measured on the target phone.
11. Only after the build and device tests pass, prepare a pull request / reviewed merge into `main`.


## Initial entry-point inspection (2026-12-05)

Inspected the upstream Android entry-point files and build notes on the current Mahay main branch:

- The current Writer source path is `apps/taratasy/apps/taratasy-android/src/android.rs` (the current upstream tree uses **Taratasy**; older planning notes called this Soratra).
- Sheets uses `apps/tabilao/apps/tabilao-android/src/android.rs`.
- Slides uses `apps/seho/apps/seho-android/src/android.rs`.
- Each Android entry point exports an `android_main` symbol and independently calls `eframe::run_native(...)`.
- Each app creates its own app-specific `Shell` implementing `eframe::App`, with its own file-picker, persistence, recovery, and service wiring.
- Upstream's build script builds one Android cdylib per app and packages it into a separate Gradle flavour. The Java GameActivity shell and `mahay-android` crate are shared, but the editor entry points are not currently exposed as embeddable modules.
- The three unchanged Android entry points therefore cannot simply be linked together as-is: they export the same Android entry-point symbol and each assumes ownership of the single eframe application loop.

### Integration consequence

The single-APK direction remains the confirmed product requirement, but the current upstream layout is **not plug-and-play** for it. The next engineering task is to refactor each editor's app construction and `eframe::App` implementation into a reusable Rust module, then add one Tata Android entry point that owns the GameActivity/eframe loop and selects the active editor. This needs a proof-of-concept build before importing the complete upstream source.

The initial PoC should first embed one editor behind the Tata host, then add the second and third editors one at a time. Preserve each editor's services (document picker, save picker, clipboard, recovery, settings) and test switching/lifecycle behavior. If eframe cannot safely switch app implementations within one host, document the technical blocker and test an alternate shared event-loop architecture before proceeding.

## Known risks

- Combining three separate native eframe/GameActivity applications into one host requires custom Rust/JNI/Android integration.
- The upstream project is alpha and has incomplete phone UX.
- ARM64 APKs were built upstream but not verified on a real ARM64 phone according to its status report.
- Upstream has not measured Android memory usage.
- Combined APK size and actual RAM usage are unknown until built and measured.
- PPTX editing and compatibility must be verified with real files.
- Tata Office must retain upstream copyright and license notices.
