# Tata Office

Tata Office is planned as one lightweight, offline-first Android office suite containing three editors:

- **Tata Writer** — word processing, based on the Mahay Taratasy engine
- **Tata Sheets** — spreadsheets, based on the Mahay Tabilao engine
- **Tata Slides** — presentations, based on the Mahay Seho engine

## Product direction

- One Android APK and one app identity: `com.tata.office`
- All three editor modules included in the APK; no separate editor APKs or runtime module downloads
- Offline-first; no account or API required
- Local file access through Android Storage Access Framework
- Minimum Android 8.0 (API 26)
- Keep dependencies and memory use modest, especially on 4 GB RAM devices

## Current status

The `mahay-native` branch contains the initial Kotlin/Jetpack Compose Android starter and the single-APK integration design documents. The Mahay editors have **not yet been imported or integrated**. No combined APK has been built or device-tested.

Mahay upstream currently ships Taratasy, Tabilao and Seho as separate native Android apps. Tata Office therefore needs a custom shared-host refactor; simply combining the upstream APKs is not sufficient.

See:
- [Single APK architecture](SINGLE-APK-ARCHITECTURE.md)
- [Native implementation plan](NATIVE-IMPLEMENTATION-PLAN.md)

## Build the current starter

Open the project in Android Studio and let Gradle sync. Use JDK 17. This builds only the current starter shell; it does not yet provide the three working editors.
