# Releasing QuickshaRe

Ask an AI assistant in this repository to run the command and follow the
instructions it prints. Replace `X.Y.Z` with the version without a leading
`v`. Keep the session running so the assistant can watch the PR and continue
after the maintainer merges it.

```sh
./scripts/release.sh -v X.Y.Z
```

Running the command alone prints instructions. Without arguments it shows help.

The assistant may use the App Store Connect UI, API or automation to upload
the app binary, select a build, save metadata and review details, upload
screenshots and add the version to a review draft. **Add for Review** is
part of this preparation.

**Submit for Review** sends the draft to Apple for review. Only a human
may take that final action, including on retries. The assistant must never
trigger it through the UI, API (`submitted = true` on a review submission)
or automation.

Use the available GitHub and Apple tools or signed-in browser. Keep credentials
out of chat and Git. Work only on `el-hoshino/QuickshaRe` and the iOS app
`net.crazism.QuickshaRe` (Apple ID `1494461342`). On resume, check existing
PRs, tags, releases, builds and submissions before repeating any action.
Stop before acting on an ambiguous target or a failed check. Report missing
access and finish any independent preparation.

The [Python 3 checks](scripts/check-release.py) for `pr` and `tag` use local
Git history. Always fetch first. [GitHub Flow](.github/workflows/github_flow_enforcer.yml)
also runs the PR check on `feature/bump-version-*` within `github-flow-check`.

## 1. Prepare the PR

1. Set `version` to the requested `X.Y.Z`. Ask if it is missing. Start with
   a clean checkout. Find the latest release tag on the first-parent history
   of `main`.

   ```sh
   git fetch origin main --tags
   git describe --tags --first-parent --abbrev=0 --match 'v[0-9]*' --exclude '*-*' origin/main
   ```

   Verify the returned `vX.Y.Z` tag against [GitHub Releases](https://github.com/el-hoshino/QuickshaRe/releases)
   and set `previous_tag` to it. [CHANGELOG.md](CHANGELOG.md) can skip releases.
   Check that the version is newer and `v$version` is unused. Review the changes.
   Reuse a matching PR or branch. Only create a branch if needed.

   ```sh
   git log --first-parent --oneline "${previous_tag}..origin/main"
   git switch --no-track -c "feature/bump-version-$version" origin/main
   ```

2. Set both Debug and Release `MARKETING_VERSION` values in
   [project.pbxproj](QuickshaRe.xcodeproj/project.pbxproj) to the requested version.
   [QuickshaRe](QuickshaRe/Info.plist) and [ShareMenu](ShareMenu/Info.plist)
   inherit that setting. Leave the build number alone. Move shipped notes
   under `## [X.Y.Z] - YYYY-MM-DD` using the version and release date.
   Keep `## [Unreleased]` above it. Call out any new system requirements.
3. Run `./scripts/verify.sh` for both schemes in QuickshaRe.xcworkspace
   and the unsigned Release archive.
   Verify QR creation, Saved and sharing from Safari. The [shared scheme](QuickshaRe.xcodeproj/xcshareddata/xcschemes/QuickshaRe.xcscheme)
   skips `testQRCodeGenerationFromSafari()`. Report anything untested.

   ```sh
   plutil -lint QuickshaRe.xcodeproj/project.pbxproj QuickshaRe/Info.plist ShareMenu/Info.plist
   git add -u -- QuickshaRe.xcodeproj/project.pbxproj CHANGELOG.md
   git diff --cached --check
   git diff --cached
   git commit -m "Bump marketing version to $version"
   python3 scripts/check-release.py pr "$version" "$(git rev-parse HEAD)"
   ```

4. Push the checked branch and open a draft PR to `main` with the test results.
   Share the link immediately. Unless the user requested only a PR, start
   watching it in the same session. Leave review and merge to the maintainer.

## 2. Watch the PR and tag the merge

1. Set `pr_number` to the PR number and `pr_sha` to the full commit SHA
   checked before pushing. Start the watcher and keep it running.

   ```sh
   python3 scripts/check-release.py watch "$version" "$pr_sha" "$pr_number"
   ```

2. The watcher checks [the exact PR](https://docs.github.com/en/rest/pulls/pulls#get-a-pull-request)
   every 90 seconds. A changed head or target, closure without a merge or
   failed lookup stops it. Review any new commit before restarting. Never
   substitute a different PR or assume a closed PR was merged.
3. After GitHub confirms the merge, the watcher fetches `main` and tags,
   runs the tag check and prints the verified `merge_sha`. Confirm the
   **github-flow-check** and **verify-ios** GitHub Actions jobs passed for
   the reviewed PR. Check Xcode Cloud's [start conditions](https://developer.apple.com/documentation/xcode/configuring-start-conditions)
   and distribution settings for **Release**. Use the verified SHA even if
   `main` advances.
4. Create `v$version` at that SHA and push only that tag. Verify the remote
   target. Reuse an existing tag only at the same commit. Never move it.
   Find the previous release as in section 1, starting at `${merge_sha}^1`.
   Review the generated notes and publish the GitHub Release titled `$version`.

### Resume an interrupted release

Ask the assistant to resume. Use the original PR link or find the matching
release PR. If it is open, check the reviewed head again and restart the
watch. Stop if it closed without merging. If there is no open PR or known
version, fetch `origin/main`, read both `MARKETING_VERSION` values and locate
the corresponding merged PR on the first-parent history. Recover `version`
and `merge_sha` from the verified PR.

Check the exact iOS version in [App Store Connect](https://appstoreconnect.apple.com/apps/1494461342/distribution).

- **Released, superseded or unclear** — Stop with an error.
- **Submitted or approved** — Report the status and stop. Leave the existing
  release settings untouched, including for **Pending Developer Release**.
- **Ready for Review** — Verify the existing draft and release setting,
  then hand it to the release owner as described in section 4.
- **Draft or not yet created** — Rerun the tag check below, reuse existing
  artifacts and continue from the first incomplete step.

```sh
git fetch origin main --tags
python3 scripts/check-release.py tag "$version" "$merge_sha"
```

## 3. Prepare the store listing and App Review draft

Check the [current status](https://developer.apple.com/help/app-store-connect/reference/app-information/app-and-submission-statuses/)
before editing. If the version is already submitted or approved, report its
status and stop.

- Track the **Release** archive for the exact merge SHA. If no run starts,
  check the workflow before triggering one. Reuse the Xcode Cloud upload
  and wait for processing to finish. If no upload exists or is in progress,
  the assistant may [upload the verified binary](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/)
  to App Store Connect.
- While it runs, [open or create the iOS version](https://developer.apple.com/help/app-store-connect/update-your-app/create-a-new-version/).
  Draft What's New from the changelog for each active locale. Group questions
  about missing metadata, review details and screenshots in one message.
  Save the localized notes, metadata and review details. Keep existing
  images unless the user approves replacements. Upload approved screenshots
  and verify their language, device size and order.
- Match the processed, eligible build to the archive by app, version and build
  number. Stop if the link to the merge SHA is unclear. Select the verified
  build for the iOS version.
- Under **App Store Version Release**, select [Automatically release this version](https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/select-an-app-store-version-release-option/)
  and save. For the API, set [`releaseType`](https://developer.apple.com/documentation/appstoreconnectapi/appstoreversionupdaterequest/data-data.dictionary/attributes-data.dictionary)
  to `AFTER_APPROVAL`. Reload the exact iOS version and confirm the saved
  setting. Stop and report any mismatch or missing access.
- Use [Add for Review](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-app/)
  to add only this version to a draft. Reuse a matching draft. Check the
  version, build and draft contents, then stop at **Ready for Review**.

## 4. Hand off submission to a human

Send the release owner the App Store Connect draft link, version, build
number and release setting. State clearly that the draft is **not submitted**.
Only the release owner clicks **Submit for Review**. Approval in chat does
not delegate this action. Apple releases the version automatically after
App Review approval.

## Workflow history

The project [adopted GitHub Flow](https://github.com/el-hoshino/QuickshaRe/pull/50).
Follow the [branch rules](AGENTS.md#branch-workflow) and the
[release PR pattern](https://github.com/el-hoshino/QuickshaRe/pull/56).
Include the changelog in the same PR to avoid a [separate fix](https://github.com/el-hoshino/QuickshaRe/pull/48).
