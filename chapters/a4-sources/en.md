---
appendix: D
title: Sources and references
job: Name the sources this book cites, in the form its own pages cite them, so a reader can check a claim at its source instead of trusting the page.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review:
editorial_pass:
samples: []
glossary_added: ["references", "daftar pustaka"]
---

# Sources and references

## What this appendix lists

A sentence in this book rests on one of three things: what the pinned compiler does, what Nim 2 did instead, or a
decision the book makes about its own shape. The first two are checkable by anyone with the repository and one
download. The third is written down in `OUTLINE.md` and `ERRATA.md`. This appendix names the sources once, so a
reader who doubts a page does not have to reconstruct where the page came from.

## How the book cites

A claim about the language carries a path and a line range, relative to the root of the compiler's repository at
the pin: `doc/language.md:126-140`, `src/nimony/sem.nim:3935`, `lib/std/system.nim:118-154`. The address of one
citation is the tree at that commit, then the path, then the range:

`https://github.com/nim-lang/nimony/blob/a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff/doc/language.md#L126-L140`

The compiler prints only the short form, `a02d1c5`. The full hash is in every chapter's frontmatter as
`nimony_commit`, and it is the one that appears in these addresses.

Two limits belong on the same page as the convention:

- The audit behind the 0.6.3 edition checked that every cited path exists at `4ba90a7` and every range falls inside its
  file. It did not check that the line supports the sentence drawing on it. That is the job of the per-chapter
  `review.md` probe table, which prints what was run and what came back, one row per claim.
- The re-audit for the 6.0.0 edition (2026-12-31) checked the 506 unique `path:line` citations in Chapters 1 to 24
  against the 6.0.0 clone (commit `a02d1c5`, dated 2026-12-29). Three ranges fall outside their file:
  `src/hexer/cps.nim` (the file has 120 lines; the delay logic now sits in `src/hexer/coro_transform.nim`) and
  `src/nimony/typeallowed.nim:218-235` (232 lines). Several paths are illustrative and are not in the compiler's tree,
  and `tools/verify-samples.sh` belongs to this book's repository, not the compiler's.
- A citation is not a quotation. The book paraphrases the reference and quotes the compiler. A chapter's evidence
  is therefore the output block and the citation together, never the citation alone.

## The pinned compiler

| Item | Value |
| --- | --- |
| Repository | `https://github.com/nim-lang/nimony` |
| Commit | `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`, dated 2026-12-29 |
| Version | `nimony 6.0.0`, as the compiler reports itself |
| Backend | `nimony c` and `nimony n` both build and run the samples at this commit; `numbers.nim` crashes under `n` and is exempt in the verifier |
| Licence | MIT, the `license.txt` file at that commit |

The sources inside that tree, ordered by how often the chapters lean on them. The count is `path:line`
citations in the English edition of Chapters 1 to 24, taken on 2026-12-31 by counting `path:line` occurrences in
`chapters/[0-2][0-9]-*/en.md`. The counts move while those chapters are edited, so re-take them before a release.

| Source | What it is | Where the book leans on it |
| --- | --- | --- |
| `doc/language.md` | The language reference shipped with the compiler; 159 citations | The description most chapters start from, before a sample or a probe confirms or corrects it |
| `lib/std/system.nim` | `system`, including the hooks `move` and `=wasMoved` are built from; 34 citations | Chapters 3, 14 and 20, and the moved-from state Chapter 14 teaches |
| `doc/differences.md` | Everything removed or changed from Nim 2; 34 citations | Every "Nim 2 delta" box, and the rows of Appendix A |
| `src/nimony/contracts_fir.nim` | The analysis behind definite assignment and the checked contracts; 30 citations | Chapters 8, 15 and 24 |
| `src/nimony/sem.nim` | The semantic pass; 25 citations | Where a chapter explains a refusal the reference does not, such as the `elif` rule in Chapter 6 |
| `lib/std/syncio.nim` | The output layer `echo` and `quit` go through; 21 citations | Chapter 21's `quit(msg)` row, where the pin wrote stdout and 6.0.0 writes stderr, as `doc/stdlib.md` says |
| `doc/plugins.md` | The plugin interface; 11 citations | Chapter 19 |
| `doc/porting.md` | Porting notes for code arriving from Nim 2; 7 citations | Chapters 11, 15 and 18 |

Every other path in a chapter appears for one question and is named where the question is: `sizeof.nim` for the
variant layout in Chapter 12, `duplifier.nim` for the last-usage check in Chapter 14, `tables.nim` for the hash
map in Chapter 20, `lib/std/unicode.nim` for runes in Chapter 5. Where the reference and the compiler disagree, the
chapter says so and `ERRATA.md` carries the row.

## The host compiler

| Item | Value |
| --- | --- |
| Compiler | Nim 2.4.4 (Homebrew formula `nim`, for the probes); the official source tarball `nim-2.4.4.tar.xz` supplies the `dist/` trees (Chapter 2) |
| sha256 (source tarball) | `cbca6a1e440c2b76bd79ba0de4930c7095431609f916c99835a96eb9d67418f0` |
| Role | Contrast only |

Nim 2.4.4 is never a source for what Nimony does. It is the compiler the Nim 2 checks in this edition ran on, and the one whose messages the chapters quote on the other side of each row. The "Nim 2 delta" table in Appendix A still uses Nim 2.4.0 as its baseline, the 0.6.3 comparison; a chapter says so when this edition re-ran a fact on 2.4.4. Where the two disagree, the pin is the answer and the host compiler is the observation.

## Upstream issues

| Reference | Kind | What it records |
| --- | --- | --- |
| `nim-lang/nimony#2985` | Issue, filed and closed 2026-11-13 | A `delay()` with no following suspension point hits an assert in `cps.nim` instead of producing a diagnostic |
| `nim-lang/nimony#2988` | Pull request, merged 2026-11-13 | The fix in `#2985`: the assert becomes a call-site diagnostic |

Chapter 24 quotes the assert the issue is about, Appendix A and Appendix C name the pair, and the chapter's
`review.md` records the reproduction. At 6.0.0 the same input gets the diagnostic (`src/hexer/coro_transform.nim:659`), so the quoted assert is what the 0.6.3 pin prints, not what the current compiler prints. Both links resolve at
`https://github.com/nim-lang/nimony/issues/2985` and `https://github.com/nim-lang/nimony/pull/2988`.

## Standards named in the text

IEEE 754 is the one external standard the book names. Chapter 4 says `float` and `float64` follow it and that the
IEEE exceptions are not raised at the pin; the book quotes no clause from the standard and pins no revision of it.
Where a chapter could have cited a document outside the repository, it cites the thing the sample actually meets
instead: Chapter 22 names the C headers it imports from — `<string.h>`, `<stdio.h>`, `<sys/types.h>` — because
the compiler writes a declaration from them and the sample would not link without them.

## The book's own record

| Path in this repository | What it holds |
| --- | --- |
| `OUTLINE.md` | The book's contract: reader, pin, one job per chapter, prerequisites, and the status of every chapter |
| `ERRATA.md` | Open errata, the watch list of pin-level constraints, and the editorial corrections made to frozen chapters |
| `samples/` | One program per chapter, compiled and run at the pin; Appendix B records the gate |
| `chapters/NN-slug/review.md` | The claim-by-claim probe table behind a chapter: what was run, the raw output, the source line |
| `reviews/2026-11-13-*.md` | The whole-book reviews behind `v0.1.21`: editorial, technical, sample coverage, listing coverage, terminology |
| `tools/verify-samples.sh` | The verifier every sample passes through, and the only thing this book calls green |

## Licences

| Material | Licence | Where it is stated |
| --- | --- | --- |
| The text of this book, both editions | CC BY-SA 4.0 | `LICENSE`, and `https://creativecommons.org/licenses/by-sa/4.0/` |
| The code in `samples/` and in every listing | MIT | `LICENSE-CODE`, and `https://opensource.org/license/mit` |
| Quoted compiler source and output | MIT, the licence of Nimony at the pin | Named by file and line at each quotation; the full text is the compiler's `license.txt` at that commit |

Source excerpts are quoted by file and line so the reader can compare them with the commit, and compiler output is
quoted as output. Neither is redistributed here as a file.

## How the pages are built

Both editions render from the same sources through Quarto 1.10.19, the version the build refuses to substitute,
with a Typst template in `assets/typst/`. The toolchain for the samples is the one in Appendix B. A page that
prints a version number or a commit states it where it matters rather than here.
