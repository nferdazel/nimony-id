## Re-pin to nimony 6.0.0 (2026-12-31, status drafting, tech_review pending)

Pin: `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` (nimony `6.0.0`, tag `v6.0.0`). Toolchain: `~/.local/opt/nimony/6.0.0`,
installed from the official archive `nimony-6.0.0-a02d1c5c4-macos_arm64.tar.xz` (release `nightly-6.0.0-a02d1c5c4` on
nim-lang/nimony-website). Checksum: `tools/nimony-6.0.0.sha256`. Citations resolve against the clone
`~/.local/opt/nimony/src-6.0.0`. Probe labels `probes/ch02/...` name scratch work that was not kept: the scratch area was lost when the session was interrupted. The archive was downloaded again after the interruption and checked (sha256 `08e64da7...`, OK); the sample runs were repeated in a fresh scratch copy and match the blocks below. Nothing is committed.
The writer read the verifier and did not run it, as the writer brief requires. The editor ran it twice on 2026-12-31 from the installed toolchain; both runs were clean (`SUMMARY c 24/24`, `SUMMARY n 23/23 ... 1 exempt`). The output is in Appendix A2.

### Claim table

| # | Claim in en.md | Verdict | Evidence |
|---|---|---|---|
| 1 | Pin identity: release `6.0.0`, commit `a02d1c5c4f8c`, reported as `6.0.0` | CHANGED (0.6.3 text: commit `4ba90a7`, version `0.6.3`) | `nimony --version` exit 0 (`6.0.0 [macosx; arm64]`); `NIGHTLY.txt` line `nimony-commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`; clone HEAD and tag `v6.0.0` both at `a02d1c5c` |
| 2 | Official archive exists for macOS arm64; sha256 `08e64da7…` | HOLDS (0.6.3 text said "There is no download", BROKEN) | `probes/ch02/dl`: `curl -fL` of the release URL, exit 0, 9.2 MB; `shasum -a 256` = `08e64da7…`; `grep macos_arm64 tools/nimony-6.0.0.sha256 \| shasum -a 256 -c -` = OK |
| 3 | Repository has tags but no GitHub release binaries | HOLDS | `gh api repos/nim-lang/nimony/releases` returns 0 releases; tags `v6.0.0`, `v0.6.4`, `v0.6.2`, `v0.2.0` |
| 4 | Newest tag is `v0.6.2`; master reports `0.6.3` | BROKEN | `gh api repos/nim-lang/nimony/tags`: newest is `v6.0.0` |
| 5 | "Engineering's toolchain record, 2026-11-12" | UNVERIFIED | Internal record, not available to the writer. Removed from en.md |
| 6 | Archive installs to `~/.local/opt/nimony/6.0.0` by moving the `nimony/` directory | HOLDS | `probes/ch02/install`: extract to an empty folder, `mv nimony` to the target; `nimony --version` exit 0 |
| 7 | `NIGHTLY.txt` names the commit | HOLDS | `grep '^nimony-commit:'` prints `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` |
| 8 | Archive `bin/` ships the pipeline plus `arkham`, `nifasm`, `nifler2` | HOLDS | `tar tJf` listing: `nimony/bin/` holds lengc, shoggoth, validator, nifler, niflink, pnak, nimony, arkham, nifmake, nifler2, nifasm, nimsem, jorogumo, dagon, hastur |
| 9 | `nimony n -r hello.nim` works | CHANGED (0.6.3: "not available") | `probes/ch02/hello` n exit 0, prints `hello, world` |
| 10 | `nimony c -r hello.nim` prints `hello, world` | HOLDS | exit 0, one line |
| 11 | `import std/syncio` is needed; `echo` is not in scope for free | HOLDS | Every probe imports `std/syncio` explicitly; `README.md` names `std/syncio` for `echo` |
| 12 | Homebrew `nim 2.4.0` fails at `nifler` (`compiler/ast2nif.nim(19, 42)`) | UNVERIFIED at 6.0.0 (not re-run); described as the 4ba90a7 failure | The 6.0.0 clone has no `compiler/ast2nif.nim`. `src/nifler2/nifler2.nim` header: parser "without linking Nim 2's compiler". `src/hastur/builders.nim:259-263` builds `nifler2` last. Homebrew nim 2.4.4 here has no `dist/` tree |
| 13 | Source build: `git checkout v6.0.0` then `nim c -r src/hastur/hastur build all` | UNVERIFIED (not run) | `README.md:23-28` documents the same command; `doc/install.md:3` says "Nimony must be built from source" and "Nim version 2.0 or later" |
| 14 | `build all` stops at the first failing tool; `nifler2` is built after the host tools | HOLDS by reading (not run) | `src/hastur/builders.nim:259-262` (`quit "FAILURE "`), `:263` (`buildNifler2`) |
| 15 | Verifier prints `PASS c|n <rel> exit=N` lines and `SUMMARY c 24/24`, `SUMMARY n 23/23 ... 1 exempt`; exit 0/1/2 | HOLDS by reading; RUN 2026-12-31 by the editor, twice, both clean | `tools/verify-samples.sh:60` (toolchain line), `:99`, `:116` (PASS lines), `:127-128` (SUMMARY lines), `:33-58` (exit 2 cases), `:129` (exit status) |
| 16 | Verifier does not compare stdout | HOLDS by reading | `run_one` (lines 77-88) checks only the exit code |
| 17 | Verifier resolves its own paths from any directory | UNVERIFIED (not run) | `ROOT` comes from `$0` (line 30). The check is listed for the reader, not run by the writer |
| 18 | Book has 24 sample `.nim` files, in 23 chapters (Chapter 15 has two) | HOLDS | `ls samples/*/*.nim` |
| 19 | Sample `hello.nim` prints `hello, world` under `c` and `n` | HOLDS | Sample block below |
| 20 | Job line from OUTLINE (corrected text) | Frontmatter matches OUTLINE; the body covers the archive install and both backends | en.md frontmatter `job:` |

### Sample verification

Scratch copy of `samples/` (`probes/ch02/s`), toolchain `~/.local/opt/nimony/6.0.0/bin/nimony`, run from the copy root:

```
nimony c -r samples/02-pinned-toolchain/hello.nim   -> exit 0, output: hello, world (1 line)
nimony n -r samples/02-pinned-toolchain/hello.nim   -> exit 0, output: hello, world (1 line)
```

The `c` and `n` outputs are byte-identical, and both equal the chapter's expected output. `hello.nim` was not edited.
The verifier was not run, so no `PASS` lines are claimed from it.

### Citations re-located (old -> new)

The 0.6.3 text of this chapter had no file:line citations. Three were added, each resolved in the clone:
`doc/install.md:3`, `README.md:23-28`, `src/hastur/builders.nim:259-263`.

Re-located: 0. Not re-locatable: 0.

### Open items for the human tech review

1. Job line. The `job:` field follows the OUTLINE line verbatim (corrected text). The body covers the archive install, both
   backends, and the checksum. The Homebrew trap and the source build sections are unverified at 6.0.0 and are marked so.
2. ERRATA.md row for Chapter 2 says `nimony n` "does not exist at this pin". That is now false at 6.0.0. The ERRATA owner
   must update the row. ERRATA.md was not edited.
3. ERRATA.md has no entry for the `numbers.nim` exemption under `nimony n`. The verifier comment at
   `tools/verify-samples.sh:12-15` says the reason is in ERRATA.md. The ERRATA owner must add it.
4. `doc/install.md:3` says Nimony "must be built from source", but the official archive exists. This is an upstream docs
   gap. The chapter follows the archive.
5. Source build (row 13) and the Homebrew trap (row 12) are not re-run at 6.0.0.
6. Release state. A pre-release `nightly-6.0.1-ddcbc2964` (2026-12-30) exists. The site calls 6.0.0 its first stable version
   while the release is named `nightly-6.0.0-a02d1c5c4`. The owner decides whether the pin stays at 6.0.0.
7. The writer did not run `tools/verify-samples.sh`. The script writes `tools/verify-samples.log` into the repo when run.
8. Glossary. The term `pinned toolchain` (in `glossary_added`) may need a definition that names the archive install.
   GLOSSARY.md was not edited.
9. Repository state. Fourteen uncommitted changes from another agent were present at session start. They were not reverted.

## Edisi 0.6.3 (tag v0.1.29)

# Chapter 2 — review record

Draft: 2026-11-12, Aksara. Pin: `4ba90a781b0b22d0821efaa153c129c37cef6143` (nimony `0.6.3`).
Technical review: Momo, 2026-11-12. Nine claims; six PASS, three CORRECT-with-wording, none unproven.

## Sample verification

Run by Momo during the review, from the pinned install path:

```
toolchain ~/.local/opt/nimony/4ba90a7/bin/nimony 0.6.3 pin 4ba90a7
PASS samples/02-pinned-toolchain/hello.nim exit=0
SUMMARY 1/1 passed, 0 failed
```

Exit code `0`. Earlier the same three lines were reproduced by Aksara from `/tmp`, to prove the verifier
resolves its own paths. Verifier author: Raka (Team Lead, Team A). Install path
`~/.local/opt/nimony/4ba90a7`, host compiler `~/.local/opt/nim-2.4.0`.

## Claim verdicts

| # | Statement in the draft | Verdict | Evidence | What changed |
| --- | --- | --- | --- | --- |
| 1 | Newest tag is behind master: pin reports `0.6.3`, newest tag `v0.6.2` | PASS | Tags endpoint returns only `v0.6.2` and `v0.2.0`; `v0.6.2...4ba90a7` = ahead 360, behind 0; releases endpoint returns `[]` | none |
| 2 | Version `0.6.3 [macosx; arm64]`; version comes from the source tree, so a nearby branch can report `0.6.3` and behave differently | PASS | `src/lib/nimversion.nim:29` slurps `doc/version.md`, `:43` takes the first field; `doc/version.md` at the pin and on master today are the same string | none |
| 3 | Host build needs official Nim 2.4.0, sha256 `93a1e638…c7df` | PASS | sha256 file fetched from nim-lang.org on review day, exact match; tarball ships `dist/checksums` and `dist/nimony` | none |
| 4 | `build all` takes about a minute on an Apple silicon laptop; exit 0 fills `bin/` with seven named tools | CORRECT — wording | All seven names present (plus `nifler2`, `dagon`, `pnak`, `shoggoth`, `validator`); build record has 1m02s, not re-measured on review day | timing narrowed to the measured machine; "and the rest" already covered the extra names |
| 5 | Homebrew Nim fails on `nifler` with the `../dist/checksums/src/checksums/sha1` error, caused by packaging | PASS (cause re-checked statically on review day, failure not re-run) | `/opt/homebrew/Cellar/nim/2.4.0/nim` holds `bin compiler config doc lib nim.nimble`, no `dist/checksums`; official tarball has both trees | none |
| 6 | "Without `nifler` the compiler cannot parse a file at all" | CORRECT — wording | `build all` quits on the first failing tool (`src/hastur/builders.nim:255-283`) and `nifler2` is built last; but `parserTool()` prefers `nifler2` when present (`src/lib/tooldirs.nim:29-37`) | replaced with the build-ordering reason plus the `nifler2` fallback |
| 7 | `../nativenif not found` build message; `arkham: command not found`, `nifmake` exit 127; `arkham` is the missing native backend | CORRECT — wording | Build log line 1 carries a `[build] ` prefix; `doc/design.md:44` says native code comes from `arkham` + `nifasm`, shipped in `nim-lang/nativenif` | prefix restored and the message made one verbatim line; attribution corrected to "native code generator, ships in the separate repository" |
| 8 | `std/syncio` imported explicitly; Nimony does not put `echo` in scope for free | PASS | `echo` is `template echo*() {.varargs.}` at `lib/std/syncio.nim:465`; `lib/std/system.nim` defines no `echo` | none |
| 9 | Verifier exit codes 0/1/2, does not compare stdout | PASS | script exits 2 for toolchain/pin problems, 1 from the summary check; compares exit codes only | none |

## Applied changes

1. "`build all` takes about a minute on an Apple silicon laptop." → "`build all` took 1m02s on the macOS arm64
   machine this book was pinned on."
2. "without `nifler` the compiler cannot parse a file at all" → "`build all` stops at the first failing tool,
   and the fallback parser `nifler2` is built last, so a build that dies at `nifler` has no parser at all."
3. Build message quoted with its `[build] ` prefix as one verbatim line; "`arkham` is the missing native
   backend." → "`arkham` is the native code generator, and it ships in the separate `nim-lang/nativenif`
   repository." The sentence before it was retightened to avoid saying "separate repository" twice.

`tech_review: Momo 2026-11-12` filled in frontmatter and in the chapter checklist.

## Claim provenance

Every factual statement in the draft, and what it rests on.

| Claim in text | Class | Evidence |
| --- | --- | --- |
| Pin is commit `4ba90a7`, reported version `0.6.3`; newest tag is `v0.6.2`, no release binaries | shipped at pin | Momo's tag/release check 2026-11-12; `nimony --version` |
| `build all` took 1m02s; `bin/` contents | shipped at pin | Engineering build record 2026-11-12 (timing not re-measured) |
| Homebrew Nim fails on `nifler` with the `dist/checksums` error; the build dies before `nifler2` exists | shipped at pin | Build record 2026-11-12; packaging re-checked statically on review day |
| `nimony n` unavailable; `arkham: command not found`, `nifmake` exit 127 | shipped at pin | Re-run by Aksara 2026-11-12; quoted output in the chapter |
| `arkham`/`nifasm` ship in `nim-lang/nativenif` | shipped at pin | `doc/design.md:44`, build message |
| `nimony c -r hello.nim` prints `hello, world` | shipped at pin | verifier PASS line above |
| `echo` is not in implicit scope | shipped at pin | `lib/std/syncio.nim:465`, `lib/std/system.nim` |
| Verifier exit codes, stdout not compared | shipped at pin | verifier script; run above |
| Verified on macOS arm64 only | limit stated | chapter table row "verified on" |

`nimony n` is not a design-intent claim: it is absent, and the chapter says so once.

## Closed before freeze — 2026-11-12

1. `id.md` written 2026-11-12, same frontmatter — including `tech_review`, `editorial_pass`, `toolchain`,
   `host_compiler` and the sample list — and a full mirror of `en.md`, all nine corrected claims included.
2. `editorial_pass` dated 2026-11-12: "pinned toolchain" is in `GLOSSARY.md`; `OUTLINE.md` marks this chapter
   `Nim 2 delta: no` and the chapter carries no delta box; no reference to nim-id; the Indonesian text uses the
   address form recorded in `DEVIATIONS.md` #6.
3. The verifier was re-run from `/tmp` on 2026-11-12 after the edits: `PASS`, `SUMMARY 1/1 passed, 0 failed`,
   exit `0`.
4. Timing and the Homebrew failure still rest on the 2026-11-12 build record rather than a same-day re-run.
   Both are labelled that way in the text and here; the wording was narrowed so neither needs a new number.

Chapter frozen 2026-11-12. A break found on a newer pin goes to `ERRATA.md`; the text is not rewritten.
