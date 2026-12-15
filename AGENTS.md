# Repository Guidelines

## Coding conventions

Read and follow [CONTRIBUTING.md](CONTRIBUTING.md) when writing or reviewing code.

## Branch workflow

- Follow GitHub Flow.
- Create branches from the latest `origin/main`.
- Use `feature/<short-kebab-case-description>` for branch names.
- Target `main` when opening a pull request.

## Releases

Follow [RELEASING.md](RELEASING.md). Start a new release with
`./scripts/release.sh -v X.Y.Z` using the requested version. Share the PR
link and watch that PR in the same session unless the user requested only
a PR. Leave the merge to the maintainer. Continue only after the merge
check passes. To resume, verify the existing PR and store status first.
Stop on a failed check or an ambiguous target.

In App Store Connect, you may upload the verified app binary, select the
build, save metadata and review details, and upload screenshots. You may
also use **Add for Review**. These steps are allowed through the UI, API
or automation. Verify automatic release after approval and hand off the
draft link at **Ready for Review**.

Reserve the final **Submit for Review** action for a human. Never send the
draft to Apple for review by clicking that button, setting `submitted` to
`true` on a review submission or triggering an equivalent action. This
includes resubmissions and resumed releases.
