#!/usr/bin/env python3
"""Check relative links in Relvo documentation.

Scans the Relvo-owned Markdown files (docs/ and the Relvo root documents) and
reports relative links whose target file or directory does not exist.
External links (http, https, mailto) and bare anchors are not checked.
Exit code 1 if any broken link is found or a path leaves the repository. Uses only the Python standard library.
"""
import glob
import os
import re
import sys
from urllib.parse import unquote

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ROOT_DOCS = [
    "AGENTS.md",
    "CHANGELOG.md",
    "PLAN.md",
    "NOTICE.md",
    "SECURITY.md",
    "CONTRIBUTING.md",
    "THIRD-PARTY-NOTICES.md",
]
LINK = re.compile(r"\]\((<[^>]+>|[^)\s]+)(?:\s+\"[^\"]*\")?\)")
FENCE = re.compile(r"^(```|~~~).*?^\1", re.S | re.M)
SKIP = re.compile(r"^(https?:|mailto:|tel:|#|data:)", re.I)


def inside_root(path: str) -> bool:
    """Return whether path, after resolving symlinks, stays inside the repository."""
    real_root = os.path.realpath(ROOT)
    real = os.path.realpath(path)
    try:
        return os.path.commonpath([real_root, real]) == real_root
    except ValueError:
        return False


def main() -> int:
    os.chdir(ROOT)
    files = sorted(glob.glob("docs/**/*.md", recursive=True))
    files += [f for f in ROOT_DOCS if os.path.exists(f)]
    checked = 0
    broken = []
    for path in files:
        if not inside_root(path):
            broken.append((path, "document resolves outside the repository"))
            continue
        with open(path, encoding="utf-8") as fh:
            text = fh.read()
        text = FENCE.sub("", text)
        for match in LINK.finditer(text):
            target = match.group(1).strip("<>")
            if SKIP.match(target):
                continue
            file_part = unquote(target.split("#", 1)[0])
            if not file_part:
                continue
            checked += 1
            if file_part.startswith("/"):
                resolved = os.path.normpath(os.path.join(ROOT, file_part.lstrip("/")))
            else:
                resolved = os.path.normpath(os.path.join(os.path.dirname(path), file_part))
            if not inside_root(resolved) or not os.path.exists(resolved):
                broken.append((path, target))
    for path, target in broken:
        print(f"BROKEN {path}: {target}")
    print(f"Checked {checked} relative links in {len(files)} files; {len(broken)} broken.")
    return 1 if broken else 0


if __name__ == "__main__":
    sys.exit(main())
