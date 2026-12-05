# Tata Office — Upstream Compatibility Audit

Date: 2026-12-05  
Branch: `mahay-native`

## Compatibility findings

### Taratasy — NOT suitable for Tata Writer

Upstream's own README identifies Taratasy as a PDF workbench / Acrobat-like application, not a Word processor. Its feature set and crates are PDF-specific. Do not import it as Tata Writer.

Sources:
- https://github.com/raantss18/mahay/blob/main/apps/taratasy/README.md
- https://github.com/raantss18/mahay/blob/main/apps/taratasy/apps/taratasy-android/src/android.rs
- https://github.com/raantss18/mahay/blob/main/apps/taratasy/crates/ui-egui/Cargo.toml

It may only be considered later as a separate PDF utility if Tata Office scope expands.

### Tabilao — spreadsheet candidate

Upstream's README describes Tabilao as a native spreadsheet / Excel-style application. It documents formulas, formatting, charts, PivotTables, and XLSX import/export. Its workspace includes spreadsheet-specific crates such as `tabilao-formula`, `tabilao-calc`, `tabilao-xlsx`, and `tabilao-engine`.

Source: https://github.com/raantss18/mahay/blob/main/apps/tabilao/README.md

This is a plausible Tata Sheets candidate, subject to checking Android entry point, actual XLSX feature coverage, build, and device testing.

### Seho — presentation candidate

Upstream's README describes Seho as a PowerPoint-style presentation editor. It documents slide editing, themes, layouts, shapes, pictures, tables, charts, transitions, animations, and PPTX open/save. Its README labels the project early development / alpha.

Source: https://github.com/raantss18/mahay/blob/main/apps/seho/README.md

This is a plausible Tata Slides candidate, subject to checking Android entry point, actual PPTX feature coverage, build, and device testing.

## Android integration facts

Taratasy's Android library exports an `android_main` entry point, initializes `mahay_android`, creates native options, and starts its own `eframe::run_native` loop. It wraps `TaratasyApp` in a private `Shell` implementing `eframe::App`.

Tabilao and Seho are also separate Rust workspaces with their own app/UI crates and Android packaging. The three modules must not be assumed to be embeddable just because they share egui/eframe. Each Android entry point, JNI symbol, event loop, native activity shell, file picker, clipboard, persistence, and recovery lifecycle must be audited before any combined-host implementation.

## Decision

- Do not use Taratasy as Tata Writer.
- Tabilao remains a candidate for Tata Sheets.
- Seho remains a candidate for Tata Slides.
- Writer remains unresolved; select a genuine offline Word-processing project/engine with DOCX editing.
- Do not import source or claim a combined APK until the shared-host architecture is proven.

## Current project status

No Mahay editor source has been imported into Tata Office. No combined APK has been built. The existing Kotlin/Compose starter remains a prototype shell; its Writer screen edits plain text and saves `.txt`, not DOCX.

## Additional Android entry-point audit

The Tabilao Android entry point at `apps/tabilao/apps/tabilao-android/src/android.rs` creates a `SheetApp`, configures Android file-picker and clipboard services, wraps it in a private `Shell`, and starts its own `eframe::run_native` loop.

The Seho Android entry point at `apps/seho/apps/seho-android/src/android.rs` creates a `SlideApp`, configures presentation/media/file services and recovery/settings, wraps it in a private `Shell`, and starts its own `eframe::run_native` loop. Its Android manifest dependencies also include `cpal` and `seho-media`, which need review for audio output, ABI support, and APK size.

Consequently, all three selected-or-considered Mahay Android apps independently own an `android_main` entry point and eframe loop. A combined APK cannot be produced by merely adding their three Rust cdylibs to one Gradle app. The integration needs a shared Rust Android host and an explicit way to switch the app implementation while preserving each module's services and lifecycle. This is a substantial upstream refactor, not a simple Gradle configuration change.

Exact Android source:
- https://github.com/raantss18/mahay/blob/main/apps/tabilao/apps/tabilao-android/src/android.rs
- https://github.com/raantss18/mahay/blob/main/apps/seho/apps/seho-android/src/android.rs
