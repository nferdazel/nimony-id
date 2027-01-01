# Nimony: A Pinned Guide

Editorial home of the Nimony book. This folder holds the plan and the manuscript of the book. The folder is
never inside a project repository, and no chapter work happens outside it.

**Title:** *Nimony: A Pinned Guide* (*Learning the language against one fixed commit*). The editor decided
this title on 2026-11-12, on the owner's delegation. The title stays English in both editions, because it is a
label and not prose. It lives in `_quarto.yml` as `book.title` and `book.subtitle`.

## What this is

The book teaches the Nimony language against one fixed commit (`a02d1c5`, `nimony 6.0.0`, tag `v6.0.0`), through both backends: `nimony c -r` and `nimony n -r`.
Every claim can then be checked against a single snapshot. The claims do not drift with the compiler. The book
ships two editions, Indonesian and English. A parity gate keeps the two editions in step.

What it is not: it is not a general Nim book, because that book is [`nim-id`](https://github.com/nferdazel/nim-id).
It covers only the two backends that the verifier runs, `nimony c` and `nimony n`. Nothing outside the pin appears here
on purpose, because a newer compiler is a different book.

## Status

Version `VERSION` sits at the root, tagged `vX.Y.Z`. The new edition is book version 0.2.0. The root file still
reads `0.1.29` until the next release. Chapters 1 to 24 and Appendices A to D are in the book in two editions.
Each chapter has `en.md` and `id.md`.

The 6.0.0 edition, at pin `a02d1c5` (tag `v6.0.0`), is drafting. It waits for a human technical review that
names a reviewer. The 0.6.3 edition is frozen at git tag `v0.1.29`, at pin `4ba90a7`.

The verifier runs 24 sample files, in 23 chapters (samples 02-24; Chapter 1 has none, Chapter 15 has two), under
both backends. It prints one `SUMMARY` line for `c` and one for `n`. The `n` line reports the exempt sample
separately.

The 0.6.3 review notes in this file cover Chapters 1 to 8. Every later chapter carries the same record in its own
`review.md`. `ERRATA.md` holds the pin-level findings that outlived the chapter.

- Chapter 1, `chapters/01-what-nimony-is/`: draft 2026-11-12, tech_review Momo 2026-11-12,
  editorial_pass 2026-11-12. The chapter has no code samples, so the compile gate does not apply.
- Chapter 2, `chapters/02-the-pinned-toolchain/`: same dates.
  `samples/02-pinned-toolchain/hello.nim` passes under `tools/verify-samples.sh`.
- Chapter 3, `chapters/03-values-names-mutability/`: same dates, with
  `samples/03-values-names-mutability/values.nim`. Its review corrected the initialization rule: a
  module-level `var` is zeroed, and a local must be proven written.
- Chapter 4, `chapters/04-numbers-types-conversion/`: same dates, with
  `samples/04-numbers-types-conversion/numbers.nim`. Its review corrected the `toInt`/`toFloat` claim, because
  both exist only for `Rational[T]` at the pin. The review recorded signed narrowing as intended and as a guide
  gap.
- Chapter 5, `chapters/05-strings/`: same dates, with `samples/05-strings/strings.nim`. Its review corrected
  the rune claim, because the pin does ship `std/unicode`'s `runes` and `runeLen`. The review tightened four
  citations, restored the `ensureTerminatingZero` excerpt verbatim, and recorded the `$c`-needs-`strutils` gap
  as a guide gap.
- Chapter 6, `chapters/06-branching/`: same dates, with `samples/06-branching/branching.nim`. Its review kept
  all 24 claims and corrected one mechanism. An unmatched string `case` expression executes the last `of`
  branch as its fallback, side effects included. That is a defect at the pin, so the chapter requires `else` on
  every string `case` expression. The `elif`-in-`case` rejection also produces a third error line, with an
  ordinal selector.
- Chapter 7, `chapters/07-loops-ranges/`: draft 2026-11-12, tech_review Momo 2026-11-12,
  editorial_pass 2026-11-12, with `samples/07-loops-ranges/loops.nim`. Its review corrected two claims.
  `countup` takes `step: Positive`, while `countdown` takes an unconstrained ordinal step, so a negative step
  climbs away from `b`. A `n + 0` after a guard needs no new proof, but `n + 1` needs one, because it outruns
  the guard's bound. Three findings of record live in `ERRATA.md`. The loop variable is writable and moves the counter. A
  stored `0..3` slice is not loop-iterable. An `in 0..9` guard does not prove a `range` on a procedure
  parameter, while two comparisons do.
- Chapter 8, `chapters/08-procedures/`: draft 2026-11-12, tech_review Momo 2026-11-12,
  editorial_pass 2026-11-12, with `samples/08-procedures/procedures.nim`. Its review held 27 of 30 claims.
  One claim was wrong as written: reading an `out` parameter returns the caller's current value, not a zero
  value. Two claims were narrowed. Five findings of record live in `ERRATA.md`. The `[Bug]` on a default that names an earlier parameter is
  the first. An `out` parameter is readable before it is written. A plain `proc` cannot touch a
  module-level `var`. The two-argument command form reports `invalid indentation`. Named arguments have no
  doc section.

## Architecture

One Quarto project, two editions, one pin.

| Part | Contents |
|---|---|
| `chapters/NN-slug/` | one folder per chapter, `en.md` and `id.md` |
| `chapters/aN-slug/` | the back matter, listed under `book.appendices` so the PDF letters them A-D |
| `samples/` | one sample per code block, run by the verifier at the pin |
| `tools/` | build, verification and release scripts |
| `ops/` | Caddy block and the static deploy script |
| `public/` | render output: the Indonesian edition at the root, the English one under `public/en/`, one PDF in each. Not tracked |

The build strips the dated chapter checklist line before rendering. It fails closed on an unpaired chapter.
`tools/check-parity.py` reads the chapter list out of the two PDFs and out of the latest release's assets.
A content merge can then not leave the release one chapter behind.

## Repository layout

| File or folder | What it is |
|---|---|
| `OUTLINE.md` | The contract for this book: reader, pin, language policy, 24 chapters with one job each, prerequisites, status |
| `CHAPTER_TEMPLATE.md` | Frontmatter, section order, and the six gates a chapter must pass before `frozen` |
| `GLOSSARY.md` | Every term used with a special meaning, plus the terms Nimony retired |
| `ERRATA.md` | Breaks found after a chapter froze, plus the watch list of known pin-level constraints |
| `DEVIATIONS.md` | Every place this book departs from the nim-id writing baseline |
| `DESIGN.md` | The design direction: the palette and type hierarchy the series shares, and the cover device that is this book's own |
| `chapters/` | One folder per chapter: `NN-slug/en.md` and `NN-slug/id.md`, plus the `aN-slug/` back matter |
| `index.en.qmd`, `index.id.qmd` | The book's preface, one file per edition, same shape and the same pin statement |
| `CONTRIBUTING.md` | What a reader can send, the gate before sending it, and how a chapter change reaches `frozen` |
| `SECURITY.md` | What counts as a security report in a book repository, and what to send to Nimony instead |
| `LICENSE`, `LICENSE-CODE` | Book text is CC BY-SA 4.0. Samples, `task` and `tools/` are MIT. |
| `VERSION` | The book's version. `./task release` bumps it and tags the commit, and CI refuses a tag that does not match it |
| `public/` | Render output, generated by `./task build`. Not tracked |
| `.github/` | The CI workflow, Dependabot for the action pins, a pull-request checklist, and two issue forms: errata and chapter proposal |

## Local development

### Prerequisites

Quarto at the version CI pins (1.10.19), Python 3, and `poppler-utils` for the PDF parity check. The toolchain is
the official nimony 6.0.0 archive (tag `v6.0.0`, commit `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`). Unpack it
into `$HOME/.local/opt/nimony/6.0.0`, so that `bin/nimony` exists. The archive needs no Nim compiler. Its README
requires a C compiler, `gcc` or `clang`, on `PATH`. CI downloads the Linux archive, checks it against
`tools/nimony-6.0.0.sha256`, and unpacks it before the sample gate runs.

### Quickstart

```sh
./task build      # render both editions into public/
./task verify     # run the sample verifier
./task check      # every gate in CI order
./task version    # print VERSION
./task release    # bump VERSION and tag
```

## Configuration

`./task release` and the CI tag check both read `VERSION`. A tag that does not match it fails the job. The
deploy script reads its host-side values from the environment on the VPS. No secret is committed, and no
`.env` file belongs in this repository.

## Quality gates

`./task check` is the gate before any change. CI runs the same scripts, plus a gitleaks job and the shared
golden CI/CD contract check over `ops/`.

| Gate | Guards |
|---|---|
| sample verifier (`tools/verify-samples.sh`) | every sample runs under `nimony c -r` and `nimony n -r` at the pin, except the one exemption in `NATIVE_EXEMPT`. The script checks the toolchain version and that `NIGHTLY.txt` names the pin commit. It writes a transcript to `tools/verify-samples.log` |
| chapter shape | both editions carry the same chapter set, order and section shape |
| `VERSION` versus tag | a `v*` tag must equal `VERSION`, checked in the workflow |
| PDF parity | the site and the latest release list the same chapters |
| gitleaks | no secret is committed, and the check fails on its own |

## Deployment

Both editions are served from Cloudflare at <https://nimony.qouver.com>. The origin is the VPS, not GitHub
Pages. A webhook on push to `main` calls `ops/scripts/deploy-static.sh`. That script renders both editions and
publishes them to `/srv/qouver/apps/nimony-id/releases/<sha>`, with a `web` symlink that Caddy reads. The site
root serves the Indonesian edition, and `/en/` serves the English one. The two PDFs are assembled in `public/`
and `public/en/`. A pull request cannot reach the deploy script.

Anything published there is a render of `main`. The deploy fails closed on an unpaired chapter. The DNS A
record already points at the VPS. The Caddy block is mirrored in `ops/caddy/Caddyfile.nimony-id.example`, so
nothing in this repository touches DNS.

## Documentation

- [`OUTLINE.md`](OUTLINE.md): the editorial contract, chapter by chapter.
- [`CHAPTER_TEMPLATE.md`](CHAPTER_TEMPLATE.md): what a chapter must satisfy before `frozen`.
- [`GLOSSARY.md`](GLOSSARY.md), [`ERRATA.md`](ERRATA.md), [`DEVIATIONS.md`](DEVIATIONS.md): the term list,
  the post-freeze findings, and where this book departs from nim-id.
- [`DESIGN.md`](DESIGN.md): palette, type hierarchy and the cover device.
- [`CONTRIBUTING.md`](CONTRIBUTING.md): what a reader can send and how a change reaches `frozen`.

## Security

There is no server application in this repository. The surface is the workflows, the deploy script and the
tooling. A leaked credential is a security report, and so is a workflow that can run foreign code. A
wrong statement about the language is an errata issue. See [`SECURITY.md`](SECURITY.md).

## Contributing

The gate before any change is `./task check`. What a reader can send, and what a chapter change must satisfy,
is in [`CONTRIBUTING.md`](CONTRIBUTING.md). A correction to a `frozen` chapter goes to `ERRATA.md` instead of
rewriting the chapter. New terms go to `GLOSSARY.md` in the same change.

## License

The book text (`chapters/`, `index.*.qmd`, this repository's Markdown) is CC BY-SA 4.0, see
[`LICENSE`](LICENSE). The samples, `task` and `tools/` are MIT, see [`LICENSE-CODE`](LICENSE-CODE). Both
mirror nim-id, so the two books share one license pair.
