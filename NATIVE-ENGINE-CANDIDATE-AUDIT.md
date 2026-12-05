# Tata Office — Native Engine Candidate Audit

Date: 2026-12-05
Status: source review only; no source has been imported and no APK has been built.

## Decision summary

The strongest single-project native candidate found so far is
[ KERN Android ](https://github.com/verycareful/kern-android), pinned for this
review to upstream commit `f3530e84337695b8fcd18280b4c621edc3febf0b`.

It is a Kotlin + Jetpack Compose Android application with local Word, spreadsheet,
and PowerPoint editor screens. It targets Android API 26 and declares no
INTERNET permission. It is a much closer starting point than assembling three
standalone applications or building all editor engines from scratch.

**It is not approved as the final Tata Office base yet.** Its license and
lightweight-performance requirements need an explicit decision and device tests.

## What the source review confirms

| Requirement | Finding |
|---|---|
| Native Android UI | Kotlin + Jetpack Compose |
| One application | One Android application module and one launcher Activity |
| Offline | README and manifest state offline operation; no INTERNET permission in manifest |
| Minimum Android | minSdk 26 |
| Word | DOCX editor screen and ViewModel exist |
| Sheets | XLSX editor screen and ViewModel exist |
| Slides | PPTX editor screen and ViewModel exist |
| PPTX editing depth | Partial: slide/text editing and shape movement exist; several decorations are documented as read-only |
| Build toolchain | JDK 17, AGP 8.7.2, Kotlin 2.0.21; compileSdk/targetSdk 35 |
| License | AGPL-3.0 |
| Size/RAM on Redmi 14C | Not verified |

Upstream files reviewed include `README.md`, `build.gradle.kts`,
`gradle/libs.versions.toml`, `AndroidManifest.xml`, `src/MainActivity.kt`,
and the Word, Excel, and PPTX editor screens/ViewModels.

## Lightweight assessment

Kern is not automatically lightweight just because it is native and offline.
The current upstream project includes:
- Apache POI and POI-OOXML for Office formats;
- OpenCSV and jsoup;
- multiple CommonMark extensions;
- bundled KaTeX, Mermaid, highlight.js, and font assets;
- a Rust/JNI PDF engine and PDF editor;
- EPUB, Markdown, text, PDF, and other non-Office features.

A Tata Office build should investigate removing unrelated PDF, EPUB, Markdown,
and preview components, while retaining the required Word, Sheets, and Slides
code and all license notices. Removing these features may reduce the APK, but
the actual result must be measured. Apache POI remains a substantial dependency.

## License implications

Kern Android is licensed under GNU AGPL-3.0. If Tata Office incorporates and
distributes a derivative/combined work based on Kern, the corresponding source
and applicable AGPL notices/source-offer obligations must be satisfied. The
whole combined work may need to be offered under AGPL-3.0. This is a material
product decision, not a detail to ignore.

Third-party components retain their own licenses. Upstream contains a license
index and notices generator; these must be preserved and re-audited after
pruning or changing dependencies.

## Alternatives checked

- **TDoc**: native Kotlin/Compose DOCX/ODT/TXT editor, but GPL-3.0 and Writer-only.
- **Sheets for Android**: small MIT offline spreadsheet app, but explicitly limited
  compatibility and does not provide Writer or Slides.
- **PPTSnap**: MIT Android app, but PowerPoint viewer/exporter, not a full editor.
- **Mahay Seho**: plausible presentation editor, but alpha and its Android app
  entry point needs a shared-host refactor.
- **DroidSlide**: Kotlin PPTX library, but Business Source License 1.1; commercial
  use needs a separate license.

No reviewed candidate currently proves all three full editors, WPS-level
compatibility, and a small APK/RAM footprint at once.

## Recommended next engineering step

1. Keep `main` and `mahay-native` unchanged.
2. Treat Kern as the leading native proof-of-concept base, subject to the AGPL
   decision.
3. If proceeding under AGPL, import/pin the upstream project as a separately
   reviewable baseline rather than mixing its code into the current starter by
   hand. Preserve upstream attribution and license files.
4. Rebrand the Android package/application ID to `com.tata.office`, change
   visible Kern branding to Tata Office, and remove only clearly unrelated
   modules after confirming build dependencies.
5. Build a baseline arm64-v8a APK and run tests before and after pruning.
6. Measure APK size, installed size, cold start, idle RAM, editor RAM, and
   memory after switching editors on the Redmi 14C (4 GB RAM).
7. Test representative DOCX, XLSX, and PPTX files offline, including open,
   edit, save, reopen, and preservation of unsupported content.

## Current Tata Office repository status

This branch contains only this audit document in addition to the existing
Kotlin/Compose starter and Mahay architecture notes. No Kern source code,
assets, or binaries have been copied. No Tata Office editor is implemented yet,
and no APK build is claimed.
