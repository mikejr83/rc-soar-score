#!/usr/bin/env python3
"""Writes the Microsoft Store "What's new" text for a release (#225).

Used by .github/workflows/release-windows.yml; see docs/releasing.md.

  scripts/store_whats_new.py TAG

Needs GH_TOKEN and GITHUB_REPOSITORY (gh CLI) and ANTHROPIC_API_KEY. Collects
the pull requests merged since the previous release like the release notes do
and asks Claude for one short plain-text paragraph. Prints only the paragraph.
If anything fails it prints a generic line and a warning, so a release is
never blocked on this. Standard library only.
"""
import json
import os
import sys
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import generate_release_notes as notes  # noqa: E402

FALLBACK = "Bug fixes and improvements."
MAX_CHARS = 1500  # the Store's limit for "What's new"

PROMPT = """You write the "What's new" text shown in the Microsoft Store for \
RC Soar Score, an application for running radio controlled sailplane contests. \
Readers are contest directors and pilots, not developers.

Below are the changes merged since the previous release. Write three or four \
sentences of plain text (no Markdown, no bullets, no headings, no links, no \
pull request numbers) on what users can now do or what got fixed. No filler, \
no marketing language, no invented features, nothing about internal tooling. \
Output only the paragraph.
"""


def ask(tag, prev, details):
    payload = {
        "model": notes.MODEL,
        "max_tokens": 600,
        "messages": [{
            "role": "user",
            "content": f"{PROMPT}\nRelease: {tag} (previous: {prev})\n\n"
                       f"Changes:\n{details}",
        }],
    }
    req = urllib.request.Request(
        "https://api.anthropic.com/v1/messages",
        data=json.dumps(payload).encode(),
        headers={
            "x-api-key": os.environ["ANTHROPIC_API_KEY"],
            "anthropic-version": "2023-06-01",
            "content-type": "application/json",
        },
    )
    with urllib.request.urlopen(req, timeout=120) as resp:
        data = json.load(resp)
    return "".join(b["text"] for b in data["content"] if b["type"] == "text").strip()


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    tag = sys.argv[1]
    try:
        prev = notes.previous_tag(tag)
        text = ask(tag, prev, notes.pull_details(notes.github_notes(tag, prev)))
        text = " ".join(text.split())
        if not text:
            raise ValueError("empty answer")
        if len(text) > MAX_CHARS:
            text = text[: MAX_CHARS - 1].rsplit(" ", 1)[0] + "."
    except BaseException as exc:  # never block the Store upload on this
        print(f"::warning::Store notes failed ({type(exc).__name__}); using a generic line",
              file=sys.stderr)
        text = FALLBACK
    print(text)


if __name__ == "__main__":
    main()
