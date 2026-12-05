#!/usr/bin/env python3
"""Token length of UI description formats: OpenUI Lang, A2UI Express and JSON variants.

Measures only the length of finished text files. No model is called.

Usage:
    python bench_tokens.py --openui ./openui --a2ui ./a2ui --qwen-tokenizer ./qwen_tok.json --card ./card

Expected checkouts (public repositories):
    openui  https://github.com/thesysdev/openui       commit 1d0c9f5
    a2ui    https://github.com/a2ui-project/a2ui      commit aaf3b14
Qwen tokenizer: tokenizer.json of Qwen/Qwen2.5-7B-Instruct from Hugging Face, saved as qwen_tok.json.
"""
import argparse
import glob
import json
import os
import re
import subprocess
import sys

import tiktoken

PINNED = {"openui": "1d0c9f5", "a2ui": "aaf3b14"}


def pct(a, b):
    """How much shorter a is than b, in percent."""
    return "%.1f%%" % (100 * (1 - a / b))


def minified(path):
    with open(path, encoding="utf-8") as fh:
        return json.dumps(json.load(fh), separators=(",", ":"))


def read(path):
    with open(path, encoding="utf-8") as fh:
        return fh.read()


def check_commit(name, path):
    try:
        head = subprocess.check_output(["git", "-C", path, "rev-parse", "--short", "HEAD"],
                                       text=True, stderr=subprocess.DEVNULL).strip()
    except Exception:
        print(f"note: {name}: cannot read git commit, expected {PINNED[name]}")
        return
    if not head.startswith(PINNED[name]):
        print(f"warning: {name} is at {head}, numbers in the article are for {PINNED[name]}")


def part_a(count, openui):
    """OpenUI repository samples: the same UI in four formats, 7 scenarios."""
    samples = os.path.join(openui, "benchmarks", "samples")
    names = sorted({os.path.basename(p).split(".")[0] for p in glob.glob(samples + "/*.oui")})
    total = {"OpenUI Lang": 0, "YAML": 0, "json-render JSONL": 0,
             "C1 JSON pretty": 0, "C1 JSON minified": 0}
    print(f"[A] OpenUI repo samples ({len(names)} scenarios)")
    for name in names:
        row = {
            "OpenUI Lang": count(read(f"{samples}/{name}.oui")),
            "YAML": count(read(f"{samples}/{name}.yaml")),
            "json-render JSONL": count(read(f"{samples}/{name}.vercel.jsonl")),
            "C1 JSON pretty": count(read(f"{samples}/{name}.c1.json")),
            "C1 JSON minified": count(minified(f"{samples}/{name}.c1.json")),
        }
        for key, value in row.items():
            total[key] += value
        print(f"    {name:20s}", row)
    print("    TOTAL", total)
    for key in total:
        if key != "OpenUI Lang":
            print(f"    OpenUI Lang vs {key} = {pct(total['OpenUI Lang'], total[key])}")


def part_b(count, a2ui):
    """A2UI Express examples against the official A2UI v1.0 JSON examples, matched by name."""
    express = os.path.join(a2ui, "specification", "proposals", "express", "examples")
    official = os.path.join(a2ui, "catalogs", "basic", "v1", "examples")
    te = tm = tp = pairs = 0
    for path in sorted(glob.glob(express + "/*.a2ui")):
        name = re.sub(r"^\d+_", "", os.path.basename(path)[:-5])
        json_path = f"{official}/{name}.json"
        if not os.path.exists(json_path):
            continue
        messages = json.loads(read(json_path))["messages"]
        pairs += 1
        te += count(read(path))
        tm += count(json.dumps(messages, separators=(",", ":")))
        tp += count(json.dumps(messages, indent=2))
    print(f"[B] A2UI official pairs ({pairs}): Express={te} JSON-min={tm} JSON-pretty={tp}; "
          f"Express vs min {pct(te, tm)}, vs pretty {pct(te, tp)}")


def part_c(count, card):
    """One hand-written stat card in five formats. An illustration, not a proof."""
    files = [
        ("OpenUI Lang", "card.oui"),
        ("A2UI Express", "card.express.a2ui"),
        ("A2UI JSON v1.0", "card.a2ui.json"),
        ("json-render spec JSON", "card.jsonrender.json"),
        ("fixed tool-call args (CopilotKit/AI SDK style)", "card.toolcall.json"),
    ]
    result = {label: count(read(os.path.join(card, name)).strip()) for label, name in files}
    print("[C] hand-written stat card:", result)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--openui", default="openui")
    ap.add_argument("--a2ui", default="a2ui")
    ap.add_argument("--qwen-tokenizer", default="qwen_tok.json")
    ap.add_argument("--card", default="card")
    args = ap.parse_args()

    check_commit("openui", args.openui)
    check_commit("a2ui", args.a2ui)

    o200k = tiktoken.get_encoding("o200k_base")
    counters = {"o200k_base (GPT-5 family)": lambda s: len(o200k.encode(s))}
    if os.path.exists(args.qwen_tokenizer):
        from tokenizers import Tokenizer
        qwen = Tokenizer.from_file(args.qwen_tokenizer)
        counters["Qwen2.5 BPE"] = lambda s: len(qwen.encode(s).ids)
    else:
        print(f"note: {args.qwen_tokenizer} not found, Qwen2.5 run skipped", file=sys.stderr)

    for label, count in counters.items():
        print("\n=====", label)
        part_a(count, args.openui)
        part_b(count, args.a2ui)
        part_c(count, args.card)


if __name__ == "__main__":
    main()
