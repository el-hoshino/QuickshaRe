# QuickshaRe
QuickshaRe is an application that instantly generates and displays a QR code image of data you'd like to share

## Continuous integration

[Verification](.github/workflows/verify.yml) runs on the QuickshaRe runner
labelled `maria.local` for same-repository pull requests, pushes to `main`
and manual runs. It runs AppPackageTests and creates an unsigned iOS
archive. Reproduce it with `./scripts/verify.sh ci`.

[UI tests](.github/workflows/ui-tests.yml) run separately on the same Mac
on Mondays at 09:00 JST and on manual dispatch. Failures on `main` open
a GitHub issue or add a run link to the existing open issue. Close it
after verifying the fix. Only the reporting job has issue write access.

Run `./scripts/verify.sh ui` for UI tests or `./scripts/verify.sh` for
the full release checks. Tests use a temporary iPhone simulator. Set
`IPHONE_MODEL` to use a different installed device type. The simulator
and build products are removed on exit.

Keep GitHub Actions approval enabled for **all external contributors**.
Inspect workflow changes before approving fork runs. Fork PRs run only the
GitHub Flow check on GitHub-hosted Ubuntu. To run iOS verification for a fork,
review the changes first and push a trusted branch in this repository.

Xcode Cloud's **Release** workflow archives and uploads release tags to
App Store Connect.

See [Releasing QuickshaRe](RELEASING.md) to prepare a release PR and an App Review draft. A human submits the draft for review. The app releases automatically after approval.
