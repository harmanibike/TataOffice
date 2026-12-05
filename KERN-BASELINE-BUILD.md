# Kern upstream baseline build

This branch now has a CI workflow at
`.github/workflows/kern-upstream-baseline.yml`.

The workflow checks out the exact Git submodule commit, verifies the AGPL
license file, and runs the upstream Gradle `assembleDebug` task under JDK 17
and Gradle 8.10.2. If successful, it uploads the upstream baseline APK as a
GitHub Actions artifact.

## Deliberate limits

- This is an upstream build validation, not yet a Tata Office-branded build.
- The submodule remains a separate upstream Android application.
- The first baseline omits the Rust PDF native bridge build; PDF-native runtime
  functionality is therefore not validated by this workflow.
- No editor modules have been removed and no APK-size or RAM claim is made.
- The APK artifact is a CI test artifact, not a release build.

## Next after CI

1. Fix any upstream/build-environment failures without altering upstream
   source blindly.
2. Record the successful baseline build and artifact size.
3. Make a separate Tata Office integration branch, then change branding and
   application ID in a reviewable patch.
4. Build arm64-v8a and measure installed size, launch time and memory.
5. Only then prune non-office features and re-run format round-trip tests.
