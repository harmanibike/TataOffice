# Tata Office — Upstream Compatibility Audit

Date: 2026-12-05  
Branch: `mahay-native`

## Result: Taratasy is not a Word processor

The Mahay app at `apps/taratasy` is documented by its own upstream README as:

> The PDF workbench; an open-source, clean-room reimplementation of Adobe Acrobat.

Its feature set is centered on reading, editing, organizing, combining, splitting, signing, and securing PDF files. Its Rust workspace contains PDF-specific crates such as `taratasy-engine`, `taratasy-render`, `taratasy-model`, and PDF parsing/rendering dependencies.

Relevant upstream source:
- README: https://github.com/raantss18/mahay/blob/main/apps/taratasy/README.md
- Android entry point: https://github.com/raantss18/mahay/blob/main/apps/taratasy/apps/taratasy-android/src/android.rs
- UI crate manifest: https://github.com/raantss18/mahay/blob/main/apps/taratasy/crates/ui-egui/Cargo.toml

Therefore **Taratasy must not be treated as Tata Writer**. It may be considered later as an optional PDF tool only if Tata Office scope expands, but it does not satisfy the required Word-processing editor.

## Android integration facts confirmed

The Taratasy Android library exports an `android_main` entry point, initializes `mahay_android`, creates native options, and starts its own `eframe::run_native` loop. It wraps `TaratasyApp` in a private `Shell` implementing `eframe::App`.

This is not a reusable Writer module. A single Tata host would require a real app-boundary refactor, and the PDF-specific engine would still not become a DOCX word processor through that refactor.

## Decision

- Do not import Taratasy as Tata Writer.
- Do not label PDF editing as Word processing.
- Keep the current Tata Office starter and `main` branch unchanged.
- Continue checking the actual upstream purpose and licensing of Tabilao and Seho before assigning them as Sheets and Slides.
- Find a separate, lightweight, offline-capable Word-processing engine/project with genuine DOCX editing support for Tata Writer.
- Verify document formats, Android embedding feasibility, dependencies, license, APK impact, and real-device behavior before selecting any upstream project.

## Current project status

No Mahay editor source has been imported into Tata Office. No combined APK has been built. The existing Kotlin/Compose starter remains a prototype shell, not a functional Office suite.
