#!/usr/bin/env python3
"""Validate the example configs in configs/ (standard library only).

Checks: valid JSON, loopback-only baseURL, every referenced model exists in the
provider block, context/output limits are positive integers, no non-placeholder
credentials. Exit code 1 on failure.
"""
import json
import os
import re
import sys
from urllib.parse import urlparse

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
errors = []


def err(msg):
    errors.append(msg)
    print("FAIL:", msg)


def check_opencode(path):
    with open(path, encoding="utf-8") as fh:
        cfg = json.load(fh)
    for name, prov in cfg.get("provider", {}).items():
        url = urlparse(prov.get("options", {}).get("baseURL", ""))
        if url.hostname not in ("127.0.0.1", "localhost", "::1"):
            err(f"{path}: provider '{name}' baseURL is not loopback: {url.geturl()}")
        models = prov.get("models", {})
        if not models:
            err(f"{path}: provider '{name}' has no models")
        for mid, m in models.items():
            lim = m.get("limit", {})
            for k in ("context", "output"):
                if not isinstance(lim.get(k), int) or lim[k] <= 0:
                    err(f"{path}: {name}/{mid} limit.{k} must be a positive integer")
        for key in ("model", "small_model"):
            ref = cfg.get(key)
            if ref:
                p, _, m = ref.partition("/")
                if p not in cfg["provider"] or m not in cfg["provider"][p].get("models", {}):
                    err(f"{path}: {key} '{ref}' is not defined under provider")
    for name, mcp in cfg.get("mcp", {}).items():
        if mcp.get("type") == "local" and not mcp.get("command"):
            err(f"{path}: mcp '{name}' has no command")
    return cfg


def check_env(path):
    with open(path, encoding="utf-8") as fh:
        for n, line in enumerate(fh, 1):
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            if "=" not in line:
                err(f"{path}:{n}: not KEY=VALUE")
                continue
            k, v = line.split("=", 1)
            if not re.fullmatch(r"[A-Z][A-Z0-9_]*", k):
                err(f"{path}:{n}: bad variable name '{k}'")
            if re.search(r"KEY|TOKEN|SECRET", k) and v and not v.startswith("<"):
                err(f"{path}:{n}: credential-looking variable must use a <placeholder>")


def main():
    cfgdir = os.path.join(ROOT, "configs")
    for f in sorted(os.listdir(cfgdir)):
        p = os.path.join(cfgdir, f)
        if f.endswith(".json"):
            check_opencode(p)
            print("checked", f)
        elif f.endswith(".env.example"):
            check_env(p)
            print("checked", f)
    if errors:
        print(f"\n{len(errors)} problem(s).")
        return 1
    print("OK: all example configs valid.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
