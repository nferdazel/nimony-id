# Chapter template

Copy this file to `chapters/NN-slug/en.md` and `chapters/NN-slug/id.md`. The English file is the manuscript of
record, and the Indonesian file mirrors it. Do not write either file from the other at freeze time. Edit both.

```
---
chapter: NN
title: <chapter title, same as OUTLINE.md>
job: <the one-sentence job from OUTLINE.md, verbatim>
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0     # $NIMONY_HOME; fixed install path, never a temp directory
status: planned            # planned | drafting | frozen
tech_review:               # reviewer name + date, or empty
editorial_pass:            # date, or empty
samples: []                # paths under samples/NN-slug/, each one compiled and run by tools/verify-samples.sh
glossary_added: []         # terms this chapter adds in the same handoff
---
```

## The heading

The heading is the title only: `# Overloading and UFCS`, never `# 9. Overloading and UFCS`. The PDF draws the
chapter number from the counter, so a typed prefix prints twice and pushes every section number one higher.
`en.md` uses the outline title verbatim. `id.md` uses the Indonesian title of the same chapter
(`# Overloading dan UFCS`). The `title:` frontmatter stays the outline title in both files, so the two editions
pair by one name. The preface (`index.<lang>.qmd`) is `# Nimony {.unnumbered}`, so the chapters start at 1.

## Section order

1. **What this chapter is for**: the job in the reader's terms, in two or three sentences. No history.
2. **Body**: the teaching sequence. Every claim about compiler behaviour names the Nimony source file or commit
   it rests on, inline or in a footnote.
3. **Nim 2 delta**: present only where the outline says `yes`. One box, fixed shape:
   *what Nim 2 did → what Nimony does → what breaks if you keep the habit*. Never the main path.
4. **Samples**: the files listed in frontmatter, with the exact command that proves them:
   `nimony c -r samples/NN-slug/<file>.nim` and `nimony n -r samples/NN-slug/<file>.nim` at the pinned commit.
   The one exemption from `nimony n` is listed in `tools/verify-samples.sh`, with its reason.
5. **Checks**: short exercises with a stated expected outcome. No open-ended prompts.
6. **Chapter checklist**: the dated line described below. It is written when the chapter freezes, and the build
   strips it, so it never prints as book content. An open chapter has no line; its status is in the frontmatter.

The Indonesian edition uses the same six sections, in the same order. The headings are
`## Untuk apa bab ini`, the body's own headings, `## Nim 2 delta`, `## Samples`, `## Cek`, and
`## Chapter checklist`. `GLOSSARY.md` lists them, and `en.md` keeps the English ones. A chapter that needs
a different name for one of the six sections needs a template change, not a chapter decision.

## Claim provenance

Every claim the chapter teaches belongs to one of two classes, and the text says which:

- **Shipped at the pin**: the behaviour was demonstrated at `nimony_commit`, by a run or by an explicit
  statement in `doc/` at that commit. This is the only class that the body can teach as fact.
- **Design intent**: the claim comes from `doc/design.md`, the "Future: Nim 3" section of
  `doc/differences.md`, or the website. Write it in the future tense, attribute it to the design page, and
  never use it to justify a rule that the reader must follow.

A chapter whose core job rests on design intent does not draft. The outline's **Proof gate** line names what
someone must demonstrate first. "It is in the docs" is not proof of pin behaviour, because the `range` guard
was documented and still failed on a proc parameter.

## Definition of done (all six, or the chapter stays open)

1. **One job.** The chapter does the job in the outline and nothing else. A second job means a split.
2. **Samples run.** Every sample compiles and runs at `nimony_commit` through `nimony c` and through `nimony n`
   (except the one exemption listed in the verifier), proven by
   `tools/verify-samples.sh` output pasted into the review note. A sample that runs on another compiler
   version does not count.

   The verifier is the only accepted proof, and it runs against the fixed install path. It never runs a
   toolchain under a system temp directory:

   ```
   ./tools/verify-samples.sh          # from the repository root; $NIMONY_HOME overrides the default install
   ```

   Exit `0` means all samples pass, `1` means a sample failed, and `2` means the toolchain is missing or has
   the wrong version or commit. Shape of the output at the pin (paths abbreviated to `~`, per-sample lines
   elided). The count is the number of samples that exist when you run it, so paste the real number and never
   this placeholder:

   ```
   toolchain ~/.local/opt/nimony/6.0.0/bin/nimony 6.0.0 pin a02d1c5
   PASS c samples/NN-slug/name.nim exit=0
   PASS n samples/NN-slug/name.nim exit=0
   ...
   SUMMARY c n/n passed, 0 failed
   SUMMARY n n/n passed, 0 failed, 1 exempt
   ```

   The verifier checks compile, run and exit code only. It does not compare stdout. A chapter that teaches
   observable output still states the expected output and the test that checks it.
3. **Technical review.** `tech_review` names the reviewer and the date. Every compiler or language claim cites
   a Nimony source file or commit. A claim that was documented but never demonstrated is recorded as design
   intent rather than fact (see Claim provenance). An empty `tech_review` blocks freeze, with no exceptions.
4. **Editorial pass.** `editorial_pass` is dated. Terminology matches `GLOSSARY.md`, and new terms were added
   in the same handoff. English prose follows ASD-STE100, and `CONTRIBUTING.md` lists the rules. The delta box is present exactly where the outline marks it. Nothing refers to nim-id.
   The frontmatter records the toolchain as `~/.local/opt/nimony/6.0.0`, never with a build machine's home
   directory in it, because the repository is public.
5. **Both languages.** `en.md` and `id.md` both exist, and both carry the same frontmatter and sample list. One
   side missing means the chapter cannot freeze.
6. **Frozen means frozen.** After freeze, a break found on a newer pin goes to `ERRATA.md`. The entry names
   the chapter, the section, what broke, the version it broke on, and the date. The chapter text is not rewritten.

## Chapter checklist line

The last line of the chapter, dated, filled in order. Write it only when the chapter freezes, with all four steps
dated:

```
draft 2026-11-12 · tech_review <name> 2026-11-12 · editorial_pass 2026-11-12 · frozen 2026-11-12
```

An open chapter has no checklist line. The build's `strip-status.py` removes only a complete line, so an
unfinished line would print in the PDF. The chapter's state lives in its frontmatter (`status: drafting` until
frozen, and `tech_review` empty until a named reviewer signs off). The 0.6.3 lines stay at tag `v0.1.29`.

The line is source-only. It keeps its `## Checklist chapter` or `## Chapter checklist` heading, or Chapter 1's
bare backticked form after the closing rule. The build removes the line from the staged copy before rendering. It never becomes a PDF heading, a site
   table-of-contents entry, or a nearly empty page. Keep the line in the
source, and do not expect it to print.
