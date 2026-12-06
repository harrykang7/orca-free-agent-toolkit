#!/usr/bin/env python3
"""Smoke-test a local OpenAI-compatible endpoint (e.g. FreeLLMAPI) -- stdlib only.

    python scripts/check_endpoint.py                       # model "auto"
    python scripts/check_endpoint.py --model gpt-oss-120b --tool-call

Reads the key from $FREELLMAPI_KEY (never pass keys on the command line).
Prints status, latency and which upstream model answered (if the server reports it).
"""
import argparse
import json
import os
import sys
import time
import urllib.error
import urllib.request


def post(base, key, payload, timeout):
    req = urllib.request.Request(
        base.rstrip("/") + "/chat/completions",
        data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json", "Authorization": f"Bearer {key}"},
    )
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read()), time.time() - t0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--base", default=os.environ.get("FREELLMAPI_BASE", "http://127.0.0.1:31415/v1"))
    ap.add_argument("--model", default="auto")
    ap.add_argument("--tool-call", action="store_true", help="also require a tool call")
    ap.add_argument("--timeout", type=float, default=60)
    a = ap.parse_args()
    key = os.environ.get("FREELLMAPI_KEY", "")
    if not key:
        print("Set FREELLMAPI_KEY first (the unified key shown by your FreeLLMAPI dashboard).")
        return 2

    payload = {"model": a.model, "max_tokens": 200,
               "messages": [{"role": "user", "content": "Reply with the single word: pong"}]}
    if a.tool_call:
        payload["messages"] = [{"role": "user", "content": "What is 17*3? Use the calc tool."}]
        payload["tools"] = [{"type": "function", "function": {
            "name": "calc", "description": "Evaluate an arithmetic expression",
            "parameters": {"type": "object", "properties": {"expr": {"type": "string"}}, "required": ["expr"]}}}]
        payload["tool_choice"] = "auto"
    try:
        data, dt = post(a.base, key, payload, a.timeout)
    except urllib.error.HTTPError as e:
        print(f"FAIL: HTTP {e.code}")
        return 1
    except Exception as e:  # connection refused, timeout, ...
        print(f"FAIL: {type(e).__name__}: {e}")
        return 1
    msg = data["choices"][0]["message"]
    ok = bool(msg.get("tool_calls")) if a.tool_call else bool((msg.get("content") or "").strip())
    print(f"{'PASS' if ok else 'FAIL'}: {dt:.2f}s model={data.get('model')} "
          f"{'tool_calls' if a.tool_call else 'text'}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
