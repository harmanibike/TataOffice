# Tata Office

Tata Office is a single-APK Android office suite project.

## Product direction

- **Tata Writer** — Word documents (DOCX)
- **Tata Sheets** — spreadsheets (XLSX)
- **Tata Slides** — presentations (PPTX)
- Additional built-in tools planned: **Tata PDF** and **Tata Reader** (EPUB)
- One Android app and package ID: `com.tata.office`
- Offline-first, local files, no account and no API
- Minimum Android API 26; prioritize modest memory use on 4 GB devices

## Current build status

The `kern-native-evaluation` branch now produces a **debug APK** from a pinned Kern Android source checkout. GitHub Actions completed `gradle assembleDebug` successfully on 2026-12-05 and uploaded the `tata-office-debug` artifact.

This is a successful build proof, not a finished product release. The APK is generated in CI from the pinned upstream submodule after a temporary branding step. The upstream source has **not** yet been vendored or forked into this repository, so editor changes are not yet maintained as Tata Office source changes.

Build: [GitHub Actions run](https://github.com/harmanibike/TataOffice/actions/runs/47464914216)

## Editor capability status

- **Writer:** a native DOCX editing screen and formatting toolbar exist in the pinned source. Real-world DOCX round-trip compatibility still needs testing.
- **Sheets:** a native XLSX grid editor, cell selection/editing, sheet selection and row/column operations exist. Formula coverage and XLSX round-trip still need testing.
- **Slides:** a native PPTX editor exists, but editing is partial. Some object types and slide decorations are read-only or have limited preservation/editing support.

Do not treat this alpha engine as WPS-equivalent. PDF/EPUB packaging and compatibility are not validated in the current debug build.

## Source and licensing

The current branch pins [Kern Android](https://github.com/verycareful/kern-android) as a Git submodule at commit `f3530e84337695b8fcd18280b4c621edc3febf0b`. Kern is licensed under AGPL-3.0. Preserve the license and notices and satisfy applicable corresponding-source obligations when distributing a derivative/combined build.

The build script currently changes the installed application ID and visible app labels inside the CI workspace only. It does not change the Kotlin namespace or commit modifications to the upstream submodule.

## Next engineering gates

1. Decide and implement a maintainable source-integration strategy (fork or vendor/patched upstream source).
2. Rebrand the actual app UI and assets, not only the launcher label.
3. Validate DOCX, XLSX and PPTX open/edit/save/reopen behavior with representative files.
4. Measure APK size, installed size, startup and RAM on the Redmi 14C (4 GB).
5. Validate PDF and EPUB before claiming those features are included.
6. Only then prepare a release-signed APK.
