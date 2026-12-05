# Tata Office Editor and UI Rework Audit

Date: 2026-12-05
Branch: kern-native-evaluation
Pinned upstream: verycareful/kern-android @ f3530e84337695b8fcd18280b4c621edc3febf0b

## Verified build baseline

GitHub Actions run 47460196745 completed successfully. The workflow checked out the pinned submodule, verified its commit and AGPL-3.0 license, ran `gradle assembleDebug --no-daemon`, and uploaded the debug APK artifact `kern-upstream-baseline-debug`.

This is an upstream Kern baseline APK, not yet a Tata Office-branded or integrated release APK. The artifact archive size is 32,500,426 bytes; this is not the APK's installed size.

## Source review findings

- Upstream is a single-module Kotlin/Jetpack Compose Android application.
- Upstream Gradle currently declares namespace and applicationId `dev.kern`, app version `0.2.0.0`, minSdk 26, compileSdk/targetSdk 35, and Java/Kotlin target 17. Rebranding to Tata Office and package `com.tata.office` is still required in a Tata release build.
- The app's root UI strings still identify the product as Kern.
- Writer screen has a formatting toolbar with Undo/Redo, bold, italic, underline, strikethrough, font size, text colour, paragraph styles and alignment. It uses a Compose page/canvas and a WordEditorViewModel.
- Sheets has a dedicated ExcelEditorScreen and ExcelEditorViewModel. Its edit/save workflow and file round-trip must be tested with real XLSX/CSV samples; source presence alone does not prove full Excel compatibility.
- Slides has a PptEditorScreen and PptEditorViewModel. The ViewModel explicitly describes pictures, drawn shapes, tables and placeholders as read-only content whose position can be changed. This is a known editing limitation.
- Shared editor chrome/toolbars and a common Kern theme exist, but they are Kern's design system, not yet a unified Tata Office design.
- PDF and EPUB are part of the upstream format set. PDF native bridge packaging was intentionally excluded from the baseline workflow and must be validated separately before claiming full PDF support.

## Rework requirements

### Product shell
1. Rebrand visible strings, launcher resources, namespace/applicationId, and document-provider labels to Tata Office / com.tata.office.
2. Create a clear home screen with five entry points: Writer, Sheets, Slides, PDF, and Reader (EPUB).
3. Keep one APK and offline-first local file handling. Do not add network/API/account dependencies.

### Shared editor experience
1. Use consistent Tata typography, spacing, icon sizes, toolbar height, colours, and navigation across all editors.
2. Make toolbars scrollable and compact on narrow phones; keep primary actions visible and move secondary actions into overflow/sheets.
3. Respect portrait and landscape layouts, system bars, keyboard insets, and small screens.
4. Provide clear document title, dirty/unsaved state, save feedback, and error messages in Indonesian.

### Writer
1. Verify caret/selection formatting, paragraph styles, lists, alignment, undo/redo, and DOCX save/reopen.
2. Improve page margins, page background, line spacing, and zoom behaviour on phone.
3. Preserve unsupported DOCX structures when unchanged; clearly disclose unsupported formatting rather than silently damaging files.

### Sheets
1. Verify cell editing, formula input, selection, row/column sizing, scrolling, undo/redo, and XLSX save/reopen.
2. Improve grid contrast, row/column headers, active-cell outline, formula bar, and compact number/format controls.
3. Test CSV delimiter/encoding and common XLSX formulas separately; do not claim full Excel formula compatibility without tests.

### Slides
1. Improve slide canvas scaling, slide thumbnails, selection handles, and bottom/side toolbar responsiveness.
2. Add genuine editing for common text, image, shape, and table objects where the document model supports safe round-trip.
3. Until then, mark unsupported object types as limited/read-only and avoid implying full PowerPoint editing.

## Required acceptance tests before a Tata Office release

- Open, edit, save, close, and reopen DOCX, XLSX, CSV, and PPTX samples offline.
- Confirm edits persist and unsupported structures are not unexpectedly lost.
- Test on arm64-v8a, Android API 26+, and a 4 GB RAM device.
- Measure APK download size, installed size, cold start, idle RAM, and RAM while switching editors.
- Test portrait/landscape, keyboard visibility, long filenames, large documents, and storage permission/SAF handling.
- Build a Tata-branded APK only after package identity, notices, and license obligations are checked.

## Status

Build baseline: PASS.
Tata branding/package migration: NOT DONE.
Unified UI redesign: NOT DONE.
Full document-editing acceptance tests: NOT DONE.
PDF native bridge validation in baseline workflow: NOT DONE.
Device performance validation: NOT DONE.

This document is an implementation checklist, not a claim that the listed rework has already been completed.
