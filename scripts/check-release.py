"""Check a release candidate or wait for its reviewed PR to merge."""

import json
import re
import subprocess
import sys
import time
from urllib.request import urlopen

REPO = "el-hoshino/QuickshaRe"
PROJECT = "QuickshaRe.xcodeproj/project.pbxproj"
VERSION = r"(0|[1-9][0-9]*)(\.(0|[1-9][0-9]*)){2}"


def git(*args):
    try:
        return subprocess.check_output(["git", *args], text=True)
    except subprocess.CalledProcessError:
        sys.exit("Cannot verify the release. Fetch main, the release branch and tags first")


def version_parts(value):
    if not re.fullmatch(VERSION, value):
        sys.exit("Expected a version in X.Y.Z format")
    return tuple(map(int, value.split(".")))


def wait_for_merge(number, version, head_sha):
    if not re.fullmatch("[1-9][0-9]*", number):
        sys.exit("Expected a PR number")
    url = f"https://api.github.com/repos/{REPO}/pulls/{number}"
    print(f"Waiting for PR #{number} to merge into main at head {head_sha}", flush=True)
    while True:
        with urlopen(url, timeout=15) as response:
            pr = json.load(response)
        head, base = pr["head"], pr["base"]
        if (
            pr["number"] != int(number)
            or base["repo"]["full_name"] != REPO or base["ref"] != "main"
            or head["repo"]["full_name"] != REPO or head["sha"] != head_sha
            or head["ref"] != f"feature/bump-version-{version}"
        ):
            sys.exit("Release PR or head changed. Review it again before continuing")
        # GitHub also exposes a temporary merge_commit_sha for open PRs.
        if pr["state"] == "closed" and pr["merged"] is True:
            return pr["merge_commit_sha"]
        if pr["state"] != "open" or pr["merged"] is not False:
            sys.exit("PR closed without merging or merge status unknown")
        time.sleep(90)


if not ((len(sys.argv) == 4 and sys.argv[1] in ("pr", "tag"))
        or (len(sys.argv) == 5 and sys.argv[1] == "watch")):
    sys.exit("Usage: python3 scripts/check-release.py {pr|tag|watch} X.Y.Z FULL_SHA [PR_NUMBER]")

_, stage, version, sha, *args = sys.argv
target = version_parts(version)
if not re.fullmatch("[0-9a-f]{40}", sha):
    sys.exit("Supply the full commit SHA from GitHub or git rev-parse HEAD")

if stage == "watch":
    try:
        sha = wait_for_merge(args[0], version, sha)
    except (OSError, ValueError, KeyError, TypeError) as error:
        sys.exit(f"Cannot verify the release PR ({error})")
    except KeyboardInterrupt:
        sys.exit("Stopped waiting for the release PR")
    if not isinstance(sha, str) or not re.fullmatch("[0-9a-f]{40}", sha):
        sys.exit("Missing or invalid merge SHA")
    git("fetch", "--quiet", "origin", "main", "--tags")
    stage = "tag"

main = git("rev-parse", "refs/remotes/origin/main").strip()
if stage == "pr":
    if git("merge-base", main, sha).strip() != main:
        sys.exit("Update the release branch to include the latest origin/main")
    base = main
else:
    if sha not in git("rev-list", "--first-parent", main).splitlines():
        sys.exit("The release commit is not on the first-parent history of origin/main")
    base = sha + "^1"

tag = "v" + version
if git("tag", "--list", tag):
    if stage == "pr" or git("rev-parse", f"refs/tags/{tag}^{{commit}}").strip() != sha:
        sys.exit(f"{tag} already exists. Do not move it")

changes = git("diff", "--no-renames", "--name-status", base, sha).splitlines()
if set(changes) - {f"M\t{PROJECT}", "M\tCHANGELOG.md"}:
    sys.exit("A release may only edit the project version and CHANGELOG.md")

before = git("show", f"{base}:{PROJECT}")
versions = re.findall(r"^\s*MARKETING_VERSION = (.+);$", before, re.MULTILINE)
if len(versions) != 2 or versions[0] != versions[1]:
    sys.exit("Check the existing Debug and Release marketing versions")
old = versions[0]
if target <= version_parts(old):
    sys.exit(f"The version must be newer than {old}")
expected = before.replace(f"MARKETING_VERSION = {old};", f"MARKETING_VERSION = {version};")
if git("show", f"{sha}:{PROJECT}") != expected:
    sys.exit(f"Change only the Debug and Release MARKETING_VERSION to {version}")

print(f"Checked {stage} {sha} for {tag}")
