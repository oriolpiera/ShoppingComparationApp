---
name: New Release
description: Run the full GitHub release flow for this repo: bump and tag the version via the Prepare release workflow, publish the GitHub Release, wait for the Android APK workflow, and verify the APK asset. Use when the user asks for a new release, to publish a release, to release the Android APK, or says "fem nova release".
---

# New Release

Publish `ShoppingComparationApp` releases from `origin/main` through GitHub Actions. The `Prepare release` workflow owns the version bump, tag, and release branch; never bump `pubspec.yaml` or push tags manually.

## Preconditions

- Fetch and inspect tags: `git fetch origin --tags --prune && git tag --sort=-v:refname | head -5`.
- Choose version `X.Y.Z` (default: next patch from the latest tag, e.g. `v0.0.21` -> `0.0.22`; use the user's version if specified).
- Confirm the intended changes are already merged into `origin/main`.

## Workflow

1. If `vX.Y.Z` already exists, reuse it only when the user approved replacing the failed release:
   - `gh release delete vX.Y.Z --yes`
   - `git push origin --delete release/vX.Y.Z`
   - `git push origin :refs/tags/vX.Y.Z`
   - `git tag -d vX.Y.Z` if the tag exists locally
   - Fetch tags and verify the release, branch, and tag are gone.
2. Dispatch `Prepare release` on `main`:
   - `gh workflow run prepare-release.yml --ref main -f version=X.Y.Z`
   - Read the run ID: `gh run list --workflow "Prepare release" --limit 1 --json databaseId,status,url`
   - Wait for success: `gh run watch <run-id> --exit-status`
   - Done when the run succeeds and `release/vX.Y.Z`, tag `vX.Y.Z`, and the merge into `main` exist.
3. Publish the GitHub Release:
   - `gh release create vX.Y.Z --title vX.Y.Z --generate-notes`
   - Done when the release exists and it triggers the `Release Android APK` workflow.
4. Wait for the Android APK workflow:
   - `gh run list --workflow "Release Android APK" --limit 1 --json databaseId,status,url`
   - `gh run watch <run-id> --exit-status`
   - Done when the workflow succeeds and `gh release view vX.Y.Z --json assets` lists `app-release.apk`.
5. Report the release URL, version, APK asset name/size, and workflow result.

## Failure Handling

- A published release without `app-release.apk` is not complete.
- If the APK workflow fails, read `gh run view <run-id> --log-failed`, fix the root cause through the issue -> branch -> PR flow, then clean up and repeat from step 1 for the same version.
- `Prepare release` fails if tag `vX.Y.Z` exists or `release/vX.Y.Z` cannot be pushed; delete both before retrying.
- `Release Android APK` verifies `pubspec.yaml` against the tag and requires Android signing secrets; keep that check intact.
- Android R8/ProGuard rules live in `android/app/proguard-rules.pro` (Flutter Gradle auto-includes it). Add keep/dontwarn rules there instead of disabling minification.
