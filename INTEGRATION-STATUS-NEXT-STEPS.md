# Tata Office — Integration Status and Next Work

Updated: 2026-12-05

## Confirmed build

GitHub Actions run [47464914216](https://github.com/harmanibike/TataOffice/actions/runs/47464914216) completed successfully.

- Job: Build Tata Office from pinned Kern source
- Build command: `gradle assembleDebug --no-daemon --stacktrace`
- Result: `BUILD SUCCESSFUL`
- APK upload: one APK found and uploaded as artifact `tata-office-debug`
- Artifact archive size: 32,500,451 bytes (this is ZIP artifact size, not the APK's installed size)
- Artifact expires: 2026-12-19
- Installed application ID applied in CI: `com.tata.office`

## What this proves — and does not prove

It proves that the pinned source can be built in GitHub Actions after applying the package ID and visible app labels.

It does not prove:
- the APK has been installed or tested on a physical Android phone;
- document formats have passed round-trip compatibility tests;
- the app is lightweight on a 4 GB device;
- all PPTX object types can be edited;
- PDF/EPUB native components are fully packaged;
- Tata branding has been applied throughout the in-app UI;
- a release-signed APK is ready.

## Source integration constraint

The current workflow checks out `kern-upstream` as a Git submodule and runs `scripts/prepare-tata-build.sh` in the CI workspace. The branding edits are ephemeral. The repository does not yet own a forked or vendored editor source tree.

Do not add UI modifications by editing the CI checkout manually: they would disappear on the next workflow run. The next implementation step must first establish a maintainable source integration path and preserve upstream attribution and AGPL-3.0 obligations.

## Source-level editor observations

### Writer
`src/editors/word/WordEditorScreen.kt` contains a formatting toolbar with undo/redo, bold, italic, underline, strike-through, font size, text colour, paragraph styles, alignment, bullet/numbered lists and indentation. It uses the shared `EditorChrome`.

### Sheets
`src/editors/excel/ExcelEditorScreen.kt` delegates to `GridEditorScreen` and exposes selected-cell editing, sheet selection, row/column insertion, sizing and find. Formula behavior and file preservation need runtime tests.

### Slides
`src/editors/pptx/PptEditorScreen.kt` contains a slide editor, slide list/actions, text formatting and layout selection. The upstream audit records incomplete editing/preservation for some slide objects.

### Shared UI
`src/shared/ui/EditorChrome.kt` supplies a common top bar, save/export actions, find bar, loading/error states and optional bottom toolbar. It still contains visible Kern-specific strings such as “Saved · on-device”, “Exported” and error messages; branding work must cover these resources and UI strings rather than only the launcher title.

## Recommended sequence

1. Establish a source integration approach that keeps upstream history/licensing clear.
2. Add automated checks for branding strings and package ID.
3. Apply Tata visual identity consistently across browser, editor chrome, toolbars, settings and app icon.
4. Add sample-file regression tests for DOCX, XLSX and PPTX.
5. Measure actual APK/installed size and memory on the target phone.
6. Add PDF/EPUB only after verifying native bridge/assets and build packaging.
7. Prepare a release build only after device and compatibility checks.
