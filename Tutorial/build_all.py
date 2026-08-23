#!/usr/bin/env python3
"""Build fp_ca1_all.hs -- the single paste-into-the-online-compiler file.

All six questions in submission order, followed by a dispatcher that prints the
exact `<Roll>_output.txt` text for whichever questions are listed in `assigned`.
Everything below the DELETE banner comes out before submitting.
"""

import pathlib
import string
import sys

import make_code as mc

ROLL = "22PW29"
HERE = pathlib.Path(__file__).resolve().parent


def main() -> None:
    src = mc.fetch_source(None, HERE / "fp_ca1_answers.hs")
    blocks = mc.split_questions(src)

    out: list[str] = [f"-- Roll number: {ROLL}"]
    reports: list[str] = []

    for n in sorted(blocks):
        code, main_src = mc.split_code_and_main(blocks[n])
        out.append(f"-- Q{n}")
        out.append(code)
        out.append("")

        calls = mc.parse_prints(main_src, n)
        entries = []
        for letter, (kind, expr) in zip(string.ascii_lowercase, calls):
            rendered = f"show ({expr})" if kind == "show" else f"({expr})"
            entries.append(f'  , "{letter} " ++ {rendered}')
        entries[0] = "  [" + entries[0][4:]
        reports.append(f"report {n} =\n" + "\n".join(entries) + "\n  ]")

    footer = f"""-- ===========================================================================
-- EVERYTHING BELOW THIS LINE IS THE OUTPUT HARNESS.
-- Delete from this banner to the end of the file before submitting,
-- along with the -- Q<n> blocks you were not assigned.
-- ===========================================================================

-- >>> PUT YOUR TWO ASSIGNED QUESTION NUMBERS HERE <<<
assigned :: [Int]
assigned = [2, 3]

report :: Int -> [String]
{chr(10).join(reports)}
report _ = []

main :: IO ()
main = putStr (unlines ("{ROLL}" : concatMap block assigned))
  where
    block n = ("Q" ++ show n) : report n
"""

    out.append(footer)
    text = "\n".join(out)
    path = HERE / "fp_ca1_all.hs"
    path.write_text(text, encoding="utf-8", newline="\n")
    print(f"wrote {path.name}  ({len(text.splitlines())} lines)")


if __name__ == "__main__":
    main()
