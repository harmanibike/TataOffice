# Tata Office — Single-APK Native Android Implementation Plan

Status: architecture planning / upstream suitability audit. No editor source has been imported and no APK has been built.

## Confirmed product decision

Tata Office will be **one Android APK** containing three editors:

- **Tata Writer** — Word processing with genuine document editing, including DOCX.
- **Tata Sheets** — spreadsheet editing, including XLSX.
- **Tata Slides** — presentation editing, including PPTX.

Proposed application ID: `com.tata.office`.

All selected editor code and required native libraries must be packaged inside this APK. No separate editor APKs, module downloads, account, API, or mandatory network connection. The app is offline-first.

## Upstream suitability audit (2026-12-05)

- **Taratasy is not Tata Writer.** Upstream describes it as a PDF workbench / Acrobat-like application, not a Word processor. Do not import it as Writer.
- **Tabilao is a plausible Sheets candidate.** Upstream describes it as an Excel-style spreadsheet editor with formulas, formatting, charts, PivotTables, and XLSX support.
- **Seho is a plausible Slides candidate.** Upstream describes it as a PowerPoint-style presentation editor with PPTX open/save, slide layouts, shapes, media, transitions, and animations. Upstream labels it early development / alpha.
- **Tata Writer remains unresolved.** A separate genuine Word-processing engine/project with DOCX editing must be selected.

Detailed evidence and source links: [UPSTREAM-COMPATIBILITY-AUDIT.md](UPSTREAM-COMPATIBILITY-AUDIT.md).

## Single-app integration constraint

Mahay upstream provides separate native Android apps, not a ready-made combined Office app. Their Android entry points each export `android_main` and start their own `eframe::run_native` loop. They cannot simply be linked unchanged into one Android host.

A shared-host refactor may be needed for the selected Mahay modules. Audit their actual app boundaries, JNI symbols, event loops, Android activity lifecycle, file picker/save flow, clipboard, persistence, and recovery before implementation. Shared egui/eframe dependencies alone do not prove that the app modules can be embedded safely.

## Tata identity and platform constraints

- Display name: Tata Office
- Application ID: `com.tata.office`
- One launcher icon and one Android install/update identity.
- One home screen with Writer, Sheets, Slides.
- Android minSdk 26; existing starter currently uses compileSdk 34, targetSdk 34, JDK 17.
- Target test device: Redmi 14C, arm64-v8a, 4 GB RAM.
- Offline-first; no API, account, cloud dependency, telemetry, or mandatory network connection.
- Keep `main` unchanged until integration, CI, and device testing pass.

## Required selection and validation gates

1. Select a genuine offline Word-processing engine/project with DOCX editing support.
2. Verify Tabilao XLSX and Seho PPTX feature coverage and limitations.
3. Verify licenses, Android embedding, native dependencies, file picker/save flow, and offline behavior for each selected module.
4. Prove a single Android host can run selected editor modules without conflicting JNI entry points or event loops.
5. Import only the required source and licenses into `mahay-native`.
6. Build one arm64-v8a APK with all three editors inside it.
7. Test create/open/edit/save for representative DOCX, XLSX, and PPTX files, including formatting, formulas, images, tables, and slides.
8. Install and test on a real arm64 Android phone, including touch, keyboard, rotation, file picker, offline use, app switching, and lifecycle.
9. Measure APK size, installed size, cold start, and RAM on the target device. Do not claim WPS-level lightness without measurements.
10. Only merge to `main` after successful build and device tests.

## Current Tata starter

The current branch contains an initial Kotlin + Jetpack Compose shell. It is not yet a functional Word/Excel/PowerPoint suite. The prototype Writer screen edits plain text only and saves `.txt`; it is not DOCX-compatible.
