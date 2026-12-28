# QuickshaRe
QuickshaRe is an application that instantly generates and displays a QR code image of data you'd like to share

## Continuous integration

[Verification](.github/workflows/verify.yml) runs on the QuickshaRe runner
labelled `maria.local` for same-repository pull requests, pushes to `main`
and manual runs. Run `./scripts/verify.sh` to reproduce it locally. It runs
AppPackageTests and QuickshaRe on a temporary iPhone simulator, then creates
an unsigned iOS archive. Set `IPHONE_MODEL` to use a different installed
device type. The simulator and build products are removed on exit.

Keep GitHub Actions approval enabled for **all external contributors**.
Inspect workflow changes before approving fork runs. Fork PRs run only the
GitHub Flow check on GitHub-hosted Ubuntu. To run iOS verification for a fork,
review the changes first and push a trusted branch in this repository.

Xcode Cloud's **Release** workflow archives and uploads release tags to
App Store Connect.

See [Releasing QuickshaRe](RELEASING.md) to prepare a release PR and an App Review draft. A human submits the draft for review. The app releases automatically after approval.
