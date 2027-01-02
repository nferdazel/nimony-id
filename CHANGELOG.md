# Changelog

All notable changes to *Nimony: A Pinned Guide* are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html). `VERSION` is the single source of the version.
`./task release` bumps it and tags `vX.Y.Z`, and CI refuses a tag that does not match it. Both editions ship in
one version.

This file starts here. The release history before it is on the releases page, with one entry per tag and the
two PDFs attached. The README carries the narrative for the early versions. That history is not copied back
into this file.

## [Unreleased]

## [0.2.1] - 2027-01-02

### Changed

- `ERRATA.md` and the A4 source table record that two upstream findings are fixed on master: #3802 by #3789 (merged
  2026-12-31), and #3803 by PR #3812 (merged 2027-01-01, commit `fa63242b`). Both issues are closed. The results in
  the chapters still describe nimony 6.0.0, which does not contain these fixes.

## [0.2.0] - 2027-01-01

### Changed

- New edition on nimony 6.0.0 (tag `v6.0.0`, commit `a02d1c5c4f8c`), book version 0.2.0. The 0.6.3 edition
  stays frozen at tag `v0.1.29`, at pin `4ba90a7`. Chapters 1 to 24, Appendices A to D, `GLOSSARY.md`,
  `OUTLINE.md`, `README.md`, `CONTRIBUTING.md`, `SECURITY.md`, `DESIGN.md`, `CHAPTER_TEMPLATE.md`, the index
  files and the GitHub templates now name the 6.0.0 pin. Each chapter's `review.md` keeps the 0.6.3 review text
  below a new 6.0.0 section. The 6.0.0 technical review is an AI review by Claude Opus, not a human review. Each chapter's
  `tech_review` says so, and every chapter stays `drafting` until the owner decides otherwise.
- The verifier (`tools/verify-samples.sh`) runs every sample under `nimony c -r` and under `nimony n -r`.
  `samples/04-numbers-types-conversion/numbers.nim` is exempt from the `n` run, and its reason is in `ERRATA.md`.
  It checks the toolchain's `--version` and the `nimony-commit:` line in `NIGHTLY.txt`.
- The pinned archive is checked against `tools/nimony-6.0.0.sha256`, which holds our own SHA-256 values. The
  release publishes no checksums. CI (`.github/workflows/ci.yml`) downloads the Linux archive, checks it the same
  way, and caches it. CI no longer builds Nim 2 or `hastur`.
- Samples changed for 6.0.0: `collections.nim` uses `toMutOpenArray` for the write, `ownership.nim` guards a
  `nil` reference, `stdlib.nim` catches `ErrorCode` without a name, `strings.nim` adds the slice-assignment and
  `cstring` examples that Chapter 5 now teaches, and `passive.nim` gains a rendezvous section.
- Supporting documents only, with no change to book content. README, CONTRIBUTING, SECURITY, DESIGN,
  DEVIATIONS, CHAPTER_TEMPLATE, OUTLINE, GLOSSARY, ERRATA, this file, the GitHub templates and the notes in
  `reviews/` now follow ASD-STE100. The pass splits long sentences, removes modal verbs outside the allowed
  set, removes contractions and removes semicolons. Every command, path, citation, count and date stays as
  written. Chapter text, `index.*.qmd`, the samples and the code keep their wording.
- `CONTRIBUTING.md` gains a Prose standard section, so the rule is written down for the next change.
  `CHAPTER_TEMPLATE.md` names the standard in the editorial gate.
- `CODE_OF_CONDUCT.md` stays verbatim as upstream Contributor Covenant 2.1 text, because the attribution
  requires the original wording. A note in the file states this.

## [0.1.29] - 2026-11-27

### Changed

- Indonesian edition, body prose of the 24 chapters and appendices A–D. One vocabulary pass ran over the
  frozen text. Every `en.md`, code block, sample and claim is untouched. The pass used one narrator (`ia` over `dia`) and `compiler` over `kompiler`. It uses `berkas` over `file`
  in prose, and `file` survives in code spans, paths and quoted diagnostics. It uses `modul` over `module`
  in prose, and `expression` over `ekspresi` so that it matches `statement`. It uses `panggilan` over
  `pemanggilan`, and `hanya`, `mudah` and `buatan` over their colloquial forms. An English stem under an
  Indonesian prefix keeps the book's hyphen form (`di-pin`, `ter-compile`, `meng-compile`). The pass also
  moved 16 calque lines off `datang`. Three headings carried no translated term, and they name it now. Each pair was consistent inside a chapter and split across chapters, so the pass
  moved wording and no technical statement.
- `GLOSSARY.md`: eight vocabulary entries fix those choices, plus the hyphen rule. An English term with an
  Indonesian suffix keeps its hyphen (`compiler-nya`, `error-nya`), and an Indonesian stem closes up
  (`tipenya`, `modulnya`, `babnya`).

### Added

- `samples/15-errors-as-values/result.nim`: the `?` operator of `std/result`. Chapter 15 now has two sample files.
- `tools/nimony-6.0.0.sha256`: the SHA-256 values of the macOS arm64 and Linux amd64 archives.
- `ERRATA.md`: a 6.0.0 status section that re-checks the 0.6.3 rows at 6.0.0 and records the rows that are new at 6.0.0.
  It adds the `numbers.nim` native-backend crash as a row.
- `ERRATA.md`: one editorial-corrections row for the Indonesian pass, dated 2026-11-27. The row also records
  the id-only process ruling, so that a later reader can tell a language correction from an erratum.

## [0.1.28] - 2026-11-25

### Fixed

- Chapter 10 (both editions): one sentence after the runtime index example names the three shapes where
  `4ba90a7` drops the bounds check. The check is dropped in three shapes. The first is a read in an `except` handler after the body
  rewrote the index. The second is a store that runs a side-effecting hook. The third is a call that passes
  a value to a `sink` parameter. The
  paragraph therefore no longer implies that the check always holds. Chapter 15 is unchanged: it makes no
  bounds claim, and `IndexError` appears there only in the `ErrorCode` member list.

### Changed

- `ERRATA.md`: the Chapters 10 and 15 watch row becomes an open erratum. It is dated 2026-11-25 on
  `0.6.3` / `4ba90a7`. The ruling records that the `try` body is checked, and that the `except` handler is not. The earlier
  plan, to narrow Chapter 10 to "checked outside a `try` body", is withdrawn as wrong.
- Appendix C (both editions): the errata index lists two open rows.

### Added

- `reviews/2026-11-25-3001-index-check.md`: the probe set behind the ruling. It holds the two checked controls
  and the three escaping shapes, run by Engineering at the pin and partly re-run by the editor.

## [0.1.27] - 2026-11-25

### Fixed

- `ERRATA.md`: the Chapter 11 (objects) watch row lost a cell, because the source signature `[T: tuple|object]`
  carried an unescaped pipe. It renders as one four-column row again.
- `README.md`: the status paragraph no longer hardcodes a version number, so it cannot fall one release behind
  `VERSION`.

### Added

- `ERRATA.md`: a watch row for `nim-lang/nimony#3001` (index checks dropped across `try` handlers,
  hook-running assignments and `sink` parameters). Until now it was recorded only in
  `reviews/2026-11-16-corpus-at-head.md`. Chapter 10's runtime index claim is unchanged, and the ruling sits
  with the Head of Engineering.

### Changed

- CI: `jiro4989/setup-nim-action` is bumped to 2.5.1 (`08957181`), pinned by full commit SHA as before.

## [0.1.26] - 2026-11-20

### Changed

- CI/CD v2.0: one local gate (`./task gate`, `./task gate-full`) and one release mechanism
  (`./task release`, with no push without `--push`). The golden contract job is renamed to `preflight`, and
  every expensive job requires it.

## [0.1.25] - 2026-11-14

Current edition: 24 chapters and Appendices A-D at pin `4ba90a7`, both editions frozen.
