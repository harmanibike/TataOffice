# Tata Office — Native Android Implementation Plan

Status: planning / repository inspection. No upstream source has been imported yet.

## Decision

Use Mahay as the native Rust foundation and ship three independent Android apps under the Tata Office brand:

- Tata Writer — based on Mahay Soratra; DOCX / ODT.
- Tata Sheets — based on Mahay Tabilao; XLSX / ODS / CSV.
- Tata Slides — based on Mahay Seho; PPTX / ODP.

The three APKs will be independently installable. Do not include Mahay HUB in the first Tata Office release.

## Upstream repository findings

Source: https://github.com/raantss18/mahay

- Native Rust UI (egui/eframe) with an Android Java GameActivity shell and JNI bridge; no WebView.
- Separate Android product flavours and native libraries already exist for Soratra, Tabilao and Seho.
- Android minimum is API 26; upstream currently builds with compile/target SDK 36, NDK 28.2.13676358 and JDK 17+.
- Android build also requires Rust Android targets and cargo-ndk.
- Upstream describes the project as alpha. Android verification is mainly on x86_64 emulators; arm64 APKs were built but not tested on a real phone according to its status document.
- Published APK sizes in the status document are historical measurements: Soratra 17.1 MB, Tabilao 8.5 MB, Seho 12.2 MB. These are not guaranteed sizes for Tata-branded builds.
- Memory usage on Android has not been measured by upstream.
- License is dual MIT OR Apache-2.0; preserve upstream notices and third-party licenses.

## Tata branding and package plan

| App | Display name | Proposed application ID | Upstream flavour |
|---|---|---|---|
| Writer | Tata Writer | com.tata.office.writer | soratra |
| Sheets | Tata Sheets | com.tata.office.sheets | tabilao |
| Slides | Tata Slides | com.tata.office.slides | seho |

These IDs are proposed for the first build. Before publishing, verify that no earlier Tata Office release uses a different ID; changing an application ID later creates a separate Android app.

## Import scope

Import only what the three selected apps need:

- apps/soratra
- apps/tabilao
- apps/seho
- libs/core (shared Rust and Android bridge crates)
- android (Gradle project and Java GameActivity shell)
- scripts/android-build.sh and the required build/configuration scripts
- root Cargo configuration, Rust toolchain configuration, licenses, NOTICE and third-party license notices
- the relevant build/status documentation

Do not import the other Mahay creative apps or the Mahay HUB into the first Tata Office build.

## Offline / no-API policy

Before release, audit and disable/remove optional network features not needed for document editing:

- cloud sync and account screens
- telemetry / diagnostics and feedback submission
- automatic update checks and downloads
- any unnecessary INTERNET permission or network dependency

Keep file access local through Android's Storage Access Framework. The apps must open, edit and save documents without a network connection. Any update mechanism can be considered separately later and must be opt-in.

## Build and validation gates

1. Import the selected source into this branch only; keep main and backup-before-omnitext unchanged.
2. Build each flavour separately for arm64-v8a using the upstream Android build script.
3. Rename application labels, icons, package IDs and user-facing strings to Tata Writer / Tata Sheets / Tata Slides.
4. Audit manifests, permissions, updater/sync/feedback code and third-party licenses.
5. Install each APK on an arm64 Android phone (target test: Redmi 14C) and test cold start, open/create/edit/save, keyboard, rotation, touch, file picker and offline mode.
6. Test sample DOCX, XLSX and PPTX files, including formulas, formatting, images, tables and slide transitions. Record unsupported features instead of claiming full Microsoft Office compatibility.
7. Measure installed size, APK download size, idle RAM and RAM while editing realistic documents. Do not claim "lightweight like WPS" until these measurements are available.
8. Only after all gates pass, prepare a pull request / reviewed merge into main.

## Known risks

- Mahay is alpha; its own status report lists incomplete phone UX and gaps.
- Upstream says ARM64 APKs were built but not tested on real ARM64 phones. A real-device test is mandatory.
- Upstream has not measured memory use.
- PowerPoint editing and compatibility must be verified with real PPTX samples.
- Tata Office must retain upstream copyright and license notices.
