# FP CA1 — exam-day runbook

Roll number **22PW29**. You get assigned 2 of the 6 questions. This gets you from
"which questions?" to a ready-to-upload folder in about a minute.

---

## 0. Getting to the files

Everything lives in one **public** repo, so `curl` works with no sign-in:

```
https://raw.githubusercontent.com/Prem-Dharshan/Functional-Programming-Lab/main/Tutorial/<file>
```

| File | What it is |
|---|---|
| `make_code.py` | Bootstrapper. Give it your two question numbers, it writes the submission. |
| `fp_ca1_all.hs` | All 6 questions in one paste-able file, for the browser-only case. |
| `fp_ca1_answers.hs` | The master answers. `make_code.py` fetches this itself; you rarely touch it. |
| `README.md` | This file. |

Browse it at <https://github.com/Prem-Dharshan/Functional-Programming-Lab/tree/main/Tutorial> if you'd
rather click than curl.

> The repo is public so that unauthenticated `curl` works. That means the answers
> are publicly readable - a deliberate trade for exam-day reliability. Flip it back
> afterwards with `gh repo edit Prem-Dharshan/Functional-Programming-Lab --visibility private`.

---

## Path A — Python **and** GHC available (fastest)

Say you're assigned **Q2 and Q3**. In an empty folder:

```bash
curl -fsSL https://raw.githubusercontent.com/Prem-Dharshan/Functional-Programming-Lab/main/Tutorial/make_code.py | python - 2 3 --run
```

Nothing to save first — it runs straight from the pipe. You get:

```
22PW29/
  22PW29.hs          <- submission code file
  22PW29_output.txt  <- submission output file
22PW29_run.hs        <- scratch, do NOT upload
```

Upload the `22PW29/` folder. Done. Skip to the [checklist](#before-you-upload).

---

## Path B — Python, but **no GHC** locally

Same command, drop `--run`:

```bash
curl -fsSL .../main/Tutorial/make_code.py | python - 2 3
```

That writes `22PW29/22PW29.hs` (the submission file) and `22PW29_run.hs`.

Now paste **`22PW29_run.hs`** into the online Haskell compiler and run it. Its
console output *is* the contents of `22PW29_output.txt`, character for
character — copy the whole thing into the file.

---

## Path C — browser only, no Python

1. Open `.../main/Tutorial/fp_ca1_all.hs` and copy the whole file.
2. Paste into the online Haskell compiler.
3. Find this near the bottom (~line 207) and put your two numbers in:

   ```haskell
   assigned :: [Int]
   assigned = [2, 3]
   ```

4. Run. The console output is exactly `22PW29_output.txt` — copy it out.
5. For the code file, take the same pasted text and delete:
   - every `-- Q<n>` block you were **not** assigned, and
   - everything from the `-- =====` harness banner to the end of the file.

   What's left is `-- Roll number: 22PW29` followed by your two `-- Q<n>` blocks.
   That's `22PW29.hs`.

*(Verified: hand-deleting this way produces a file that compiles clean under
`-Wall` for all 15 possible question pairs.)*

---

## Path D — no network

Carry `fp_ca1_answers.hs` and `make_code.py` on a USB stick, then:

```bash
python make_code.py 2 3 --local fp_ca1_answers.hs --run
```

`make_code.py` also auto-falls back to `.source_cache.hs` (written on every
successful fetch) if the network dies mid-exam.

---

## Before you upload

- [ ] Folder is named exactly `22PW29`, and **both** files are inside it — not loose.
- [ ] `22PW29.hs` line 1 is `-- Roll number: 22PW29`.
- [ ] Exactly **two** `-- Q<n>` markers, using your real assigned numbers.
- [ ] **No `main`** in `22PW29.hs`, and no leftover code from other questions.
- [ ] `22PW29_output.txt` is **17 lines**: roll number, then per question a `Q<n>`
      header + 7 lines `a`–`g`.
- [ ] Output was **copied**, never retyped.

Shape of the output file:

```
22PW29
Q2
a "Not Found"
b "Server Error"
...
g [200]
Q3
a "DANGER"
...
g ["NORMAL","HIGH","EXTREME","DANGER","FREEZING"]
```

---

## Gotchas

**Strings keep their quotes.** `a "Not Found"`, not `a Not Found`. That's what
the compiler prints and what the marking scheme expects — don't "clean it up".

**Don't redirect with `>` in PowerShell.** It writes UTF-16 and will mangle the
file. Use `python make_code.py 2 3 --run` (writes UTF-8/LF itself), or
`runghc 22PW29_run.hs | Out-File -Encoding utf8 22PW29_output.txt`.

**The submitted `.hs` has no `main` on purpose.** The instructions allow only the
roll comment and the two `-- Q<n>` blocks — no room for it, and two `main`s
wouldn't compile anyway. If your evaluator insists the file must run, paste the
`main` from `22PW29_run.hs` onto the end.

**If an assigned question isn't one of the 6 in the master file**, `make_code.py`
stops with `error: question(s) [n] not in the source` and lists what it has.
That means the paper differs from what you prepared — write that one by hand.

**Watch out for accidentally commenting the master file.** It happened once
already (a select-all + toggle-comment saved every line as `--`). If output goes
missing, check that `fp_ca1_answers.hs` still starts with `{- question 1 -}`,
not `-- {- question 1 -}`.

---

## Command reference

| Goal | Command |
|---|---|
| Build + run, Q2 & Q3 | `python make_code.py 2 3 --run` |
| Build only | `python make_code.py 2 3` |
| Straight from the network | `curl -fsSL <raw url>/make_code.py \| python - 2 3 --run` |
| Offline | `python make_code.py 2 3 --local fp_ca1_answers.hs --run` |
| Different roll number | `python make_code.py 2 3 --roll 22PW30` |
| A specific raw URL | `python make_code.py 2 3 --url <url>` |
| Regenerate `fp_ca1_all.hs` | `python build_all.py` |

---

## What's been tested

- All **15** question pairs: built, compiled, and run — output byte-identical to
  a separately-produced reference.
- All 42 answers (6 questions × 7 parts) match the expected values in
  `questions.pdf` exactly.
- Every generated `22PW29.hs` typechecks under `-Wall`.
- `fp_ca1_all.hs` produces exact output for all 15 pairs, and hand-deletion
  leaves a valid submission file in every case.
- Network bootstrap exercised end to end, unauthenticated, against the live repo.
