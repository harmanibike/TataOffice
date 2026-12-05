# Kern upstream source pin

Tata Office has accepted the AGPL-3.0 licensing path for evaluating and adapting
Kern Android as its native office foundation.

- Upstream: https://github.com/verycareful/kern-android
- Pinned commit: `f3530e84337695b8fcd18280b4c621edc3febf0b`
- Upstream license: AGPL-3.0
- Local path: `kern-upstream/` (Git submodule)

This is a source pin, not yet a working Tata Office integration. The upstream
application remains a standalone Android app at this point. No editor source
has been adapted or rebranded, no Gradle build has been validated from this
submodule, and no APK has been produced.

Next work:
1. Clone with submodules enabled and verify the pinned source and all license
   notices.
2. Use the upstream app as the base for a Tata Office native application,
   retaining attribution and AGPL source-distribution requirements.
3. Set applicationId/namespace to `com.tata.office` and visible branding to
   Tata Office only after the baseline build works.
4. Remove unrelated PDF, EPUB, Markdown, and other features only after checking
   transitive dependencies and license notices.
5. Build and measure an arm64 APK, installed size, startup, and memory on a
   Redmi 14C (4 GB RAM).
