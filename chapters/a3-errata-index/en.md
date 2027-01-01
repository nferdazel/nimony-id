---
appendix: C
title: The errata index
job: Say what an erratum is in this book, where the list lives, and how a reader reports one, so a frozen page is corrected in public rather than quietly rewritten.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: []
glossary_added: []
---

# The errata index

## The rule

A frozen chapter is not rewritten. Chapters 1 to 24 of the 0.6.3 edition are frozen at book tag `v0.1.29`, which pins nimony `4ba90a7`, and that pin does not move under them:
when a later compiler build changes a behaviour this book teaches, the chapter keeps teaching what was true when it
shipped, and the change is recorded as an erratum. A reader who checks a claim against a newer `nimony` finds the
explanation at the page they were reading, not a silent difference.

That is a deliberate cost. A book that edits itself to follow the compiler has no verifiable editions, and the whole
wording of this one rests on a single commit.

## Where the list lives

`ERRATA.md` in the book's repository. It has four parts:

- **Open errata** — breaks found after a chapter froze. Two of the six rows in the open section date from 0.6.3, and the other four were found at 6.0.0. The first two: Chapter 23 said a statement
  `{.assert: cond.}` is accepted, when at the pin the claim must also be provable, and the sentence was corrected in
  `v0.1.19`; Chapter 10 said a variable index out of range is always caught at runtime, when at the pin three shapes
  escape the check (`nim-lang/nimony#3001`), and one sentence was added in `v0.1.28`. At 6.0.0 the handler shape is checked, but two shapes still escape, and `nim-lang/nimony#3001` is open. The Chapter 23 claim is still provable-only at 6.0.0 (probe `half.nim`: `cannot prove assertion: x mod 2 == 0`).
- **Watch list** — issues known at the pin before any chapter shipped. These are constraints on how a chapter may
  be written, not corrections: a documented behaviour the pin does not have, a message that names the wrong reason,
  a check that does not exist. Each row names the evidence, the sentence the book is therefore allowed to print,
  and the chapter it binds.
- **Editorial corrections** — changes made to a frozen chapter without touching the pin, where the chapter was right
  about the compiler and the page was wrong: the edition, the quotation marks on a quoted diagnostic, or a listing
  that printed something the sample does not produce.

## How a row is written

One row per break, with the chapter and section, what broke, the version or commit it broke on, the date, and the
status. A row carries a source line whenever the behaviour can be read in the compiler's own code, and a raw run
whenever it has to be observed. A break with neither does not go in: "it stopped working" is not an erratum until
someone names what changed.

Defects found while writing the book are separated from errata. A documentation gap is a row that says the manual
is wrong and the book's sentence stands. A compiler defect is a row that says the compiler is wrong and the chapter
teaches around it — and, where it is worth filing, an upstream issue. Upstream defects filed so far: from 0.6.3, `nim-lang/nimony#2985`
(`delay()` with no following suspension point stops code generation on an assertion instead of a diagnostic; closed
2026-11-13, with the fix in `nim-lang/nimony#2988`, merged 2026-11-13). From 6.0.0, `nim-lang/nimony#3797` (the native
`numbers.nim` crash), with the diagnostic PR `nim-lang/nimony#3799` merged 2026-12-31 after the 6.0.0 tag, and `nim-lang/nimony#3801` to `#3804`, all filed 2026-12-31. At 6.0.0 the `delay()` input gets the
diagnostic (`src/hexer/coro_transform.nim:659`), so the watch row no longer describes the compiler. The 0.6.3 Chapter 24
still quotes the assertion, because the 0.6.3 pin still produces it; the 6.0.0 Chapter 24 quotes the diagnostic.

## Reporting one

Open an issue on the book's repository with the chapter, the sentence, the toolchain version and commit, and the
command whose output contradicts the page. A claim about the compiler needs the source file or the commit behind it;
a claim about the prose needs the page. The editor decides whether it is an erratum, a defect, or an editorial
correction, and writes the row with the next edition.
