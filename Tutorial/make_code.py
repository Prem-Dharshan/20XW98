#!/usr/bin/env python3
"""
make_code.py - bootstrap the FP CA1 submission from the master answers file.

Fetch and run in one shot (no sign-in needed):
    curl -fsSL https://raw.githubusercontent.com/Prem-Dharshan/Functional-Programming-Lab/main/Tutorial/make_code.py |
      python - 2 3 --run

Usage:
    python make_code.py 2 3            # build submission for Q2 and Q3
    python make_code.py 2 3 --run      # also execute it and write the output txt
    python make_code.py 1 4 --roll 22PW29
    python make_code.py 2 3 --url <some other raw url>
    python make_code.py 2 3 --local "haskell answers ca1.hs"

Produces, relative to this script:

    22PW29/
      22PW29.hs           <- submission code file (roll comment + `-- Q<n>` blocks, no main)
      22PW29_output.txt   <- only with --run (otherwise you make it from the runner's output)
    22PW29_run.hs         <- NOT for submission; run this to print the exact output-file text

The runner prints exactly what `<Roll>_output.txt` must contain, so:

    runghc 22PW29_run.hs            # copy the console text, or
    python make_code.py 2 3 --run   # let this script write the file for you
"""

from __future__ import annotations

import argparse
import base64
import json
import re
import string
import subprocess
import sys
from pathlib import Path

# ---------------------------------------------------------------------------
# Public repo holding the master answers file. Both endpoints below work
# without signing in.
#
# raw.githubusercontent.com is CDN-cached and can serve a stale revision for a
# few minutes after a push, so the default fetch goes through the contents API
# (never cached, always latest) and falls back to the raw URL, then to the
# on-disk cache. Override with --url, or skip the network with --local.
REPO = "Prem-Dharshan/Functional-Programming-Lab"
BRANCH = "main"
ANSWERS_PATH = "Tutorial/fp_ca1_answers.hs"
CONTENTS_API = f"https://api.github.com/repos/{REPO}/contents/{ANSWERS_PATH}?ref={BRANCH}"
RAW_URL = f"https://raw.githubusercontent.com/{REPO}/{BRANCH}/{ANSWERS_PATH}"
# ---------------------------------------------------------------------------

DEFAULT_ROLL = "22PW29"
PARTS_PER_QUESTION = 7

# Works both as a saved file and when piped straight in (`curl ... | python - 2 3`),
# where __file__ does not exist and output belongs in the current directory.
HERE = Path(__file__).resolve().parent if "__file__" in globals() else Path.cwd()
CACHE = HERE / ".source_cache.hs"

QUESTION_MARKER = re.compile(r"(?m)^\{-\s*question\s+(\d+)\s*-\}[ \t]*$")
MAIN_START = re.compile(r"(?m)^main\s*(::|=)")
TOP_LEVEL_SIG = re.compile(r"(?m)^([a-z]\w*)\s*::")


def fetch_source(url: str | None, local: Path | None) -> str:
    """Get the master answers file, normalised to LF endings."""
    return _fetch_raw(url, local).replace("\r\n", "\n").replace("\r", "\n")


def curl(url: str) -> str | None:
    """Fetch a URL with curl. Returns None on any failure or empty body."""
    try:
        proc = subprocess.run(
            ["curl", "-fsSL", url],
            capture_output=True,
            text=True,
            encoding="utf-8",
        )
    except FileNotFoundError:
        sys.exit("error: curl not found on PATH.")
    if proc.returncode != 0 or not proc.stdout.strip():
        return None
    return proc.stdout


def _fetch_raw(url: str | None, local: Path | None) -> str:
    """--local, then --url, then contents API, then raw URL, then cache."""
    if local is not None:
        if not local.is_file():
            sys.exit(f"error: --local file not found: {local}")
        return local.read_text(encoding="utf-8")

    if url is not None:
        text = curl(url)
        if text is None:
            sys.exit(f"error: curl failed for {url}")
        CACHE.write_text(text, encoding="utf-8")
        return text

    # Preferred: the contents API, which is never CDN-cached.
    body = curl(CONTENTS_API)
    if body is not None:
        try:
            entry = json.loads(body)
            if entry.get("encoding") == "base64":
                text = base64.b64decode(entry["content"]).decode("utf-8")
                CACHE.write_text(text, encoding="utf-8")
                return text
            print(
                f"warning: unexpected contents-API encoding {entry.get('encoding')!r}.",
                file=sys.stderr,
            )
        except (ValueError, KeyError, UnicodeDecodeError) as exc:
            print(f"warning: could not read the contents API response ({exc}).", file=sys.stderr)

    text = curl(RAW_URL)
    if text is not None:
        print("warning: contents API unavailable; used the raw URL.", file=sys.stderr)
        CACHE.write_text(text, encoding="utf-8")
        return text

    if CACHE.is_file():
        print(f"warning: network unavailable; using {CACHE.name}.", file=sys.stderr)
        return CACHE.read_text(encoding="utf-8")

    sys.exit("error: could not fetch the answers file (API, raw URL and cache all failed).")


def split_questions(src: str) -> dict[int, str]:
    """Carve the source into {question number: block text} on `{- question N -}`."""
    marks = list(QUESTION_MARKER.finditer(src))
    if not marks:
        sys.exit("error: no `{- question N -}` markers found in the source file.")

    blocks: dict[int, str] = {}
    for i, m in enumerate(marks):
        end = marks[i + 1].start() if i + 1 < len(marks) else len(src)
        blocks[int(m.group(1))] = src[m.end():end]
    return blocks


def split_code_and_main(block: str) -> tuple[str, str]:
    """Separate a question's definitions from its trailing `main` demo block."""
    m = MAIN_START.search(block)
    if m is None:
        return block.strip("\n"), ""
    return block[: m.start()].strip("\n"), block[m.start():]


def parse_prints(main_src: str, qnum: int) -> list[tuple[str, str]]:
    """Turn the demo `main` into [(kind, expression)] where kind is 'show' or 'str'."""
    calls: list[tuple[str, str]] = []
    for raw in main_src.splitlines():
        line = raw.strip()
        if not line or line.startswith("main"):
            continue
        for prefix, kind in (
            ("print $ ", "show"),
            ("print ", "show"),
            ("putStrLn $ ", "str"),
            ("putStrLn ", "str"),
            ("putStr $ ", "str"),
            ("putStr ", "str"),
        ):
            if line.startswith(prefix):
                calls.append((kind, line[len(prefix):].strip()))
                break
        else:
            sys.exit(
                f"error: Q{qnum} main has a line this script can't translate:\n    {line}\n"
                "Expected `print $ <expr>` / `print <expr>` / `putStrLn <expr>`."
            )
    return calls


def haskell_string(text: str) -> str:
    """Render a Python string as a Haskell string literal."""
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"') + '"'


def build_submission(roll: str, qnums: list[int], blocks: dict[int, str]) -> str:
    parts = [f"-- Roll number: {roll}"]
    for n in qnums:
        code, _ = split_code_and_main(blocks[n])
        parts.append(f"-- Q{n}")
        parts.append(code)
    return "\n".join(parts) + "\n"


def build_runner(roll: str, qnums: list[int], blocks: dict[int, str]) -> str:
    body = [f"-- generated by make_code.py -- NOT part of the submission"]
    out_lines: list[str] = []

    for n in qnums:
        code, main_src = split_code_and_main(blocks[n])
        body.append(code)

        calls = parse_prints(main_src, n)
        if len(calls) != PARTS_PER_QUESTION:
            print(
                f"warning: Q{n} has {len(calls)} printed parts, expected {PARTS_PER_QUESTION}.",
                file=sys.stderr,
            )

        out_lines.append(f'    putStrLn {haskell_string(f"Q{n}")}')
        for letter, (kind, expr) in zip(string.ascii_lowercase, calls):
            label = haskell_string(f"{letter} ")
            rendered = f"show ({expr})" if kind == "show" else f"({expr})"
            out_lines.append(f"    putStrLn ({label} ++ {rendered})")

    main = ["main :: IO ()", "main = do", f"    putStrLn {haskell_string(roll)}"]
    main.extend(out_lines)
    body.append("\n".join(main))
    return "\n\n".join(body) + "\n"


def warn_on_collisions(qnums: list[int], blocks: dict[int, str]) -> None:
    """Two questions defining the same top-level name would not compile together."""
    seen: dict[str, int] = {}
    for n in qnums:
        code, _ = split_code_and_main(blocks[n])
        for name in set(TOP_LEVEL_SIG.findall(code)):
            if name in seen and seen[name] != n:
                print(
                    f"warning: `{name}` is defined in both Q{seen[name]} and Q{n} "
                    "-- the combined file will not compile.",
                    file=sys.stderr,
                )
            seen[name] = n


def main() -> None:
    ap = argparse.ArgumentParser(description="Bootstrap the FP CA1 submission files.")
    ap.add_argument("questions", nargs="+", type=int, help="assigned question numbers, e.g. 2 3")
    ap.add_argument("--roll", default=DEFAULT_ROLL, help=f"roll number (default {DEFAULT_ROLL})")
    ap.add_argument("--url", help="fetch this raw URL instead of the gist API")
    ap.add_argument("--local", type=Path, help="use a local answers file instead of curl")
    ap.add_argument("--run", action="store_true", help="run the generated file and write the output txt")
    args = ap.parse_args()

    roll = args.roll
    qnums = args.questions

    src = fetch_source(args.url, args.local)
    blocks = split_questions(src)

    missing = [n for n in qnums if n not in blocks]
    if missing:
        sys.exit(
            f"error: question(s) {missing} not in the source. "
            f"Available: {sorted(blocks)}"
        )
    if len(set(qnums)) != len(qnums):
        sys.exit("error: duplicate question numbers.")

    warn_on_collisions(qnums, blocks)

    folder = HERE / roll
    folder.mkdir(exist_ok=True)

    hs_path = folder / f"{roll}.hs"
    hs_path.write_text(build_submission(roll, qnums, blocks), encoding="utf-8", newline="\n")

    run_path = HERE / f"{roll}_run.hs"
    run_path.write_text(build_runner(roll, qnums, blocks), encoding="utf-8", newline="\n")

    label = " and ".join(f"Q{n}" for n in qnums)
    print(f"wrote {hs_path.relative_to(HERE)}  ({label}, submission code file)")
    print(f"wrote {run_path.relative_to(HERE)}  (runner -- do not submit)")

    if args.run:
        proc = subprocess.run(
            ["runghc", str(run_path)],
            capture_output=True,
            text=True,
            encoding="utf-8",
            cwd=HERE,
        )
        if proc.returncode != 0:
            sys.exit(f"error: runghc failed:\n{proc.stderr}")
        text = proc.stdout.replace("\r\n", "\n")
        out_path = folder / f"{roll}_output.txt"
        out_path.write_text(text, encoding="utf-8", newline="\n")
        print(f"wrote {out_path.relative_to(HERE)}\n")
        print(text, end="")
    else:
        print(f"\nnext: runghc {run_path.name}   (its stdout IS {roll}_output.txt)")


if __name__ == "__main__":
    main()
