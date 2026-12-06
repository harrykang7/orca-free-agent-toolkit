#!/usr/bin/env python3
"""Scan a repository for secrets and personal data before publishing.

Standard library only. Exit code 1 if anything is found.

    python scripts/scan_secrets.py [PATH ...]           # default: repo root
    python scripts/scan_secrets.py --extra-term jane    # also flag a private word (repeatable)

Flags: API-key shapes, private keys, e-mail addresses (except obvious
placeholders), Windows/macOS/Linux home-directory paths with a real user name,
and any --extra-term values (e.g. your own user name).
"""
import argparse
import os
import re
import sys

SKIP_DIRS = {".git", "node_modules", "__pycache__"}
SKIP_SELF = {"scan_secrets.py"}  # this file contains the patterns themselves

PATTERNS = {
    "OpenAI-style key": re.compile(r"\bsk-[A-Za-z0-9_\-]{20,}"),
    "Groq key": re.compile(r"\bgsk_[A-Za-z0-9]{20,}"),
    "NVIDIA key": re.compile(r"\bnvapi-[A-Za-z0-9_\-]{20,}"),
    "Google API key": re.compile(r"\bAIza[0-9A-Za-z_\-]{30,}"),
    "GitHub token": re.compile(r"\b(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}"),
    "Slack token": re.compile(r"\bxox[abprs]-[A-Za-z0-9\-]{10,}"),
    "AWS access key": re.compile(r"\bAKIA[0-9A-Z]{16}\b"),
    "Private key block": re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----"),
    "Bearer token": re.compile(r"[Bb]earer\s+[A-Za-z0-9_\-\.]{30,}"),
    "Generic secret assignment": re.compile(
        r"(?i)\b(api[_-]?key|secret|token|password)\b\s*[:=]\s*[\"']?(?!<|\$|\{|your|example|placeholder|changeme|xxx|REDACTED)[A-Za-z0-9_\-\.]{24,}"),
    "E-mail address": re.compile(r"\b[A-Za-z0-9._%+\-]+@(?!example\.(com|org)\b|users\.noreply\.github\.com)[A-Za-z0-9.\-]+\.[A-Za-z]{2,}\b"),
    "Home path with user name": re.compile(
        r"(?i)(?:[A-Z]:[\\/]+Users[\\/]+|/home/|/Users/)(?!<|\$|%|\{|USER|user\b|name\b|you\b|YOUR|Public\b|Default\b|runner\b|\.\.)[^\\/\s\"'`]+"),
}


def iter_files(paths):
    for p in paths:
        if os.path.isfile(p):
            yield p
            continue
        for root, dirs, files in os.walk(p):
            dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
            for f in files:
                if f in SKIP_SELF:
                    continue
                yield os.path.join(root, f)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("paths", nargs="*", default=["."])
    ap.add_argument("--extra-term", action="append", default=[], help="private word to flag (case-insensitive)")
    args = ap.parse_args()

    extra = [re.compile(re.escape(t), re.I) for t in args.extra_term if t]
    hits = 0
    for path in iter_files(args.paths):
        try:
            with open(path, "rb") as fh:
                raw = fh.read()
        except OSError:
            continue
        if b"\x00" in raw[:4096]:
            print(f"NOTE binary file skipped: {path}")
            continue
        text = raw.decode("utf-8", errors="replace")
        for lineno, line in enumerate(text.splitlines(), 1):
            for name, rx in PATTERNS.items():
                if rx.search(line):
                    hits += 1
                    print(f"{path}:{lineno}: {name}")
            for rx in extra:
                if rx.search(line):
                    hits += 1
                    print(f"{path}:{lineno}: private term '{rx.pattern}'")
    if hits:
        print(f"\nFAILED: {hits} finding(s). Values are intentionally not printed.")
        return 1
    print("OK: no findings.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
