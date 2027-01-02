"""Promote a release from a testing track to production on Google Play.

The AAB is not rebuilt: production gets the exact versionCode the testers
have (with its release notes), so what goes out is what was tested.

Env: PLAY_SERVICE_ACCOUNT_JSON (the service account key, whole JSON).
Used by .github/workflows/produkcja.yml; see store/PLAY_CONSOLE.md §3b.
"""

import argparse
import json
import os
import sys

from google.oauth2 import service_account
from googleapiclient.discovery import build

PACKAGE = "io.github.dombearx.hit10"
SCOPE = "https://www.googleapis.com/auth/androidpublisher"


def summary(line: str) -> None:
    print(line)
    path = os.environ.get("GITHUB_STEP_SUMMARY")
    if path:
        with open(path, "a", encoding="utf-8") as f:
            f.write(line + "\n")


def pick_release(releases: list, version_code: str | None) -> dict:
    """The release holding version_code, else the newest completed one."""
    if version_code:
        for r in releases:
            if version_code in r.get("versionCodes", []):
                return r
        sys.exit(f"::error::versionCode {version_code} is not on the track.")
    done = [r for r in releases if r.get("status") == "completed"]
    if not done:
        sys.exit("::error::No completed release on the track.")
    return max(done, key=lambda r: max(int(v) for v in r["versionCodes"]))


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--from-track", default="Testerzy")
    p.add_argument("--version-code", default="")
    p.add_argument("--rollout", type=float, default=100.0,
                   help="percent of users; 100 = everyone")
    p.add_argument("--dry-run", action="store_true",
                   help="validate the edit with Google, do not publish")
    a = p.parse_args()
    if not 0 < a.rollout <= 100:
        sys.exit("::error::Rollout must be in (0, 100].")

    creds = service_account.Credentials.from_service_account_info(
        json.loads(os.environ["PLAY_SERVICE_ACCOUNT_JSON"]), scopes=[SCOPE])
    edits = build("androidpublisher", "v3", credentials=creds,
                  cache_discovery=False).edits()

    edit_id = edits.insert(packageName=PACKAGE, body={}).execute()["id"]
    source = edits.tracks().get(packageName=PACKAGE, editId=edit_id,
                                track=a.from_track).execute()
    rel = pick_release(source.get("releases", []), a.version_code or None)

    prod = edits.tracks().get(packageName=PACKAGE, editId=edit_id,
                              track="production").execute()
    live = [int(v) for r in prod.get("releases", [])
            for v in r.get("versionCodes", [])]
    codes = [int(v) for v in rel["versionCodes"]]
    if live and max(codes) <= max(live):
        sys.exit(f"::error::versionCode {max(codes)} is not newer than "
                 f"production ({max(live)}).")

    new = {"name": rel.get("name", ""), "versionCodes": rel["versionCodes"],
           "releaseNotes": rel.get("releaseNotes", [])}
    if a.rollout < 100:
        new.update(status="inProgress", userFraction=a.rollout / 100)
    else:
        new["status"] = "completed"
    edits.tracks().update(packageName=PACKAGE, editId=edit_id,
                          track="production",
                          body={"track": "production",
                                "releases": [new]}).execute()

    what = (f"{new['name'] or '?'} (versionCode {', '.join(rel['versionCodes'])})"
            f" from {a.from_track} → production, {a.rollout:g}% of users")
    if a.dry_run:
        edits.validate(packageName=PACKAGE, editId=edit_id).execute()
        edits.delete(packageName=PACKAGE, editId=edit_id).execute()
        summary(f"Dry run OK, nothing published: {what}")
    else:
        edits.commit(packageName=PACKAGE, editId=edit_id).execute()
        summary(f"Sent to Google for review: {what}")
    notes = ", ".join(n["language"] for n in new["releaseNotes"]) or "none"
    summary(f"Release notes: {notes}")


if __name__ == "__main__":
    main()
