# LUNARA Releases

## Versioning

LUNARA uses semantic versioning in `pubspec.yaml` (`version: 1.0.0+1`). The build number is the Android `versionCode`.

## Build the release APK

```bash
flutter clean
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`.

The Flutter template signs release builds with the debug keystore for local use. For a store release, configure a proper upload/release keystore in `android/app/build.gradle.kts` and keep it out of the repository.

## Publish to GitHub Releases

Repository: https://github.com/CodeWithAN5H/LUNARA

## Published release

| Field | Value |
|---|---|
| Tag | `v1.0.0` |
| Release page | https://github.com/CodeWithAN5H/LUNARA/releases/tag/v1.0.0 |
| Asset | `lunara-v1.0.0.apk` (71,310,189 bytes) |
| SHA-256 | `b0fc77f62388e174afb81891b3afed563f43643aefd26ac221af1dcbadbb752c` |
| Release notes | `docs/release_notes_v1.0.0.md` |

The asset was uploaded through the GitHub Releases API and the downloaded file hash was checked against the local build.

1. Ensure `main` contains the release code.
2. Tag the release:
   ```bash
   git tag -a v1.0.0 -m "LUNARA v1.0.0"
   git push origin v1.0.0
   ```
3. Create a GitHub Release for tag `v1.0.0` and attach `app-release.apk` (rename to `lunara-v1.0.0.apk` if desired).
4. Write release notes covering features, voice engine support, known limitations and install steps.

With GitHub CLI (`gh`) installed and authenticated:

```bash
gh release create v1.0.0 build/app/outputs/flutter-apk/app-release.apk \
  --title "LUNARA v1.0.0" \
  --notes-file release_notes.md
```

Alternative: create the release through the GitHub web UI or API and upload the APK asset.

## Installation instructions (for users)

1. Download `lunara-v1.0.0.apk` from the Releases page.
2. On Android, allow installation from this source when prompted (Settings → Apps → Special access → Install unknown apps).
3. Open LUNARA, choose English or Hindi, and optionally finish onboarding.
4. For narration, make sure a text-to-speech engine is enabled in Android Settings → Text-to-speech output. Install English or Hindi voice data there for offline narration.

## V1 scope note

There is no in-app updater or automatic update installer in V1. Distribution is: build APK → GitHub Release → user downloads and installs.
