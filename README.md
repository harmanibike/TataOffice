# Tata Office

Tata Office is planned as one native Android office suite containing three editors:

- **Tata Writer** — Word documents
- **Tata Sheets** — spreadsheets
- **Tata Slides** — presentations

## Product direction

- One Android APK and one app identity: `com.tata.office`
- All three editors included; no separate editor APKs or runtime module downloads
- Offline-first; no account or API required
- Local document access
- Minimum Android 8.0 (API 26)
- Keep dependencies and memory use modest, especially on 4 GB RAM devices

## Current engineering status

The `mahay-native` branch contains the original Kotlin/Jetpack Compose starter and the earlier Mahay integration design.

The `kern-native-evaluation` branch records a source audit and pins **Kern Android** as a Git submodule at a reviewed upstream commit. Kern is the leading single-project native candidate because it already has Word, spreadsheet, and PowerPoint editor screens in one offline Android app.

**Important:** Kern is licensed AGPL-3.0 and is in early alpha. The submodule pin is a reproducible source reference, not yet an integrated Tata Office build. Its APK/RAM footprint on the Redmi 14C is not verified. PowerPoint editing is also partial: some slide decorations are read-only. No combined Tata Office APK has been built.

See:
- [Native engine candidate audit](NATIVE-ENGINE-CANDIDATE-AUDIT.md)
- [Previous single-APK architecture](SINGLE-APK-ARCHITECTURE.md)
- [Previous native implementation plan](NATIVE-IMPLEMENTATION-PLAN.md)

## Branch safety

- `main` is unchanged.
- `mahay-native` is retained as the previous implementation path.
- `kern-native-evaluation` is an isolated review branch.

## Build status

The existing Tata Office starter can be built with JDK 17, but it does not yet contain working Word, Sheets, or Slides editors. The Kern source review is not a build result. No APK or device test is claimed.
