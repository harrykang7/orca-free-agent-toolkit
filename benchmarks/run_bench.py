#!/usr/bin/env python3
"""Re-grade the saved benchmark outputs, or generate fresh ones.

    python benchmarks/run_bench.py grade                 # grade benchmarks/outputs/*
    python benchmarks/run_bench.py generate --model gpt-oss-120b [--outdir DIR]

Grading (objective, no model involved):
  t1, t2 (Luau): `stylua --check` must not report a *parse* error (formatting
                 differences are ignored). This is a syntax check only -- it does
                 NOT test behaviour. Requires `stylua` on PATH.
  t3 (Python)  : the file is executed (`python -I file.py`); its own unittest
                 suite must pass.
`generate` needs FREELLMAPI_KEY (and optionally FREELLMAPI_BASE) in the environment.
"""
import argparse
import glob
import json
import os
import re
import shutil
import subprocess
import sys
import time
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

TASKS = {
    "t1": ("luau", "Write a strict-typed Luau module `InventoryManager` with `new(maxSlots)`, "
           "`addItem(itemId, qty)` returning (boolean, string?), `removeItem(itemId, qty)` returning boolean, "
           "and `getCount(itemId)`. Reject qty <= 0 and respect the slot limit. Output only code."),
    "t2": ("luau", "Write a strict-typed Luau module `LevelSystem` with `addXP(playerData, amount)` where "
           "playerData = {level: number, xp: number}. Level up while xp >= level*100, carrying remaining xp, "
           "and ignore non-positive amounts. Output only code."),
    "t3": ("py", "Write a Python class `CooldownTracker(rpm_limit)` with `allow(now_sec) -> bool` implementing a "
           "sliding 60-second window, raising ValueError for rpm_limit <= 0, plus a unittest suite with an "
           "`if __name__ == '__main__': unittest.main()` block. Output only code."),
}
# NOTE: these prompts are reconstructions. The original prompts used for the saved
# outputs were not preserved; see benchmarks/README.md.


def grade_luau(path):
    if not shutil.which("stylua"):
        return "SKIP(no stylua)"
    r = subprocess.run(["stylua", "--check", path], capture_output=True, text=True, encoding="utf-8", errors="replace")
    return "PARSE_FAIL" if "error parsing" in (r.stderr + r.stdout).lower() else "PARSE_OK"


def grade_py(path):
    try:
        r = subprocess.run([sys.executable, "-I", path], capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=30)
    except subprocess.TimeoutExpired:
        return "TIMEOUT"
    return "TESTS_PASS" if r.returncode == 0 and "OK" in r.stderr else "TESTS_FAIL"


def grade(outdir):
    rows = []
    for f in sorted(glob.glob(os.path.join(outdir, "*"))):
        m = re.match(r"(.+)_(t\d)\.(luau|py)$", os.path.basename(f))
        if not m:
            continue
        model, task, ext = m.groups()
        rows.append((model, task, grade_luau(f) if ext == "luau" else grade_py(f)))
    print(f"{'model':<28}{'task':<6}result")
    for r in rows:
        print(f"{r[0]:<28}{r[1]:<6}{r[2]}")
    return rows


def strip_fence(text):
    m = re.search(r"```[a-zA-Z]*\n(.*?)```", text, re.S)
    return (m.group(1) if m else text).strip() + "\n"


def generate(model, outdir):
    key = os.environ.get("FREELLMAPI_KEY")
    if not key:
        sys.exit("Set FREELLMAPI_KEY.")
    base = os.environ.get("FREELLMAPI_BASE", "http://127.0.0.1:31415/v1").rstrip("/")
    os.makedirs(outdir, exist_ok=True)
    for task, (ext, prompt) in TASKS.items():
        req = urllib.request.Request(
            base + "/chat/completions",
            data=json.dumps({"model": model, "max_tokens": 2000,
                             "messages": [{"role": "user", "content": prompt}]}).encode(),
            headers={"Content-Type": "application/json", "Authorization": f"Bearer {key}"})
        t0 = time.time()
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                body = json.loads(r.read())
            code = strip_fence(body["choices"][0]["message"]["content"])
            with open(os.path.join(outdir, f"{model}_{task}.{ext}"), "w", encoding="utf-8", newline="\n") as fh:
                fh.write(code)
            print(f"{model} {task}: saved ({time.time() - t0:.1f}s, via {body.get('model')})")
        except Exception as e:
            print(f"{model} {task}: ERROR {type(e).__name__}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["grade", "generate"])
    ap.add_argument("--model")
    ap.add_argument("--outdir", default=os.path.join(HERE, "outputs"))
    a = ap.parse_args()
    if a.cmd == "grade":
        grade(a.outdir)
    else:
        if not a.model:
            sys.exit("--model required")
        generate(a.model, a.outdir)
        grade(a.outdir)
