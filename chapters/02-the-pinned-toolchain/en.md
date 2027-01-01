---
chapter: 2
title: The Pinned Toolchain
job: Install the pinned release from its official archive, check the archive against the checksum in `tools/nimony-6.0.0.sha256`, compile and run a first program with `nimony c` and with `nimony n`, and say which backend each later sample uses.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/02-pinned-toolchain/hello.nim"]
glossary_added: ["pinned toolchain"]
---

# The Pinned Toolchain

Nimony is under active development, and a language that changes weekly will quietly invalidate any book that
describes "Nimony" without saying which one. So this book names one release and one commit — `6.0.0`, commit
`a02d1c5c4f8c`, reported by the compiler as `6.0.0` — and every statement in it is true of that release or is
marked as design intent or as unverified.

This chapter gets you that exact compiler from the official archive, and gets one program running through it
under both backends. It also explains the one shortcut that looks reasonable and breaks the build: compiling
Nimony from source with a package manager's Nim.

Do this chapter once. Later chapters assume the path is in place and the verifier reports no failed samples.

## The pin is a release and a commit

The official archive for 6.0.0 is on the `nim-lang/nimony-website` releases page. The release is named
`nightly-6.0.0-a02d1c5c4`, and the release list marks it as the latest. The `nim-lang/nimony` repository has tags
but no GitHub releases. Its newest tag is `v6.0.0`, an annotated tag on commit `a02d1c5c4f8c`.

Five values identify the pin, and you should check them after installing:

| What | Value |
|---|---|
| release | `nightly-6.0.0-a02d1c5c4` on `nim-lang/nimony-website` |
| commit | `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` (tag `v6.0.0`) |
| reported version | `6.0.0 [macosx; arm64]` |
| archive | `nimony-6.0.0-a02d1c5c4-macos_arm64.tar.xz` |
| archive sha256 | `08e64da75fade440039fde60fe0bb4b3046e095478db871d307567ea5fed093f` |

The archive is published for macOS arm64, and that is the only macOS build this book checks.

The version string is the weaker of the two. It comes from the source tree, so a neighbouring build can report
`6.0.0` while behaving differently. The archive gives you a stronger check: its `NIGHTLY.txt` names the commit on a
`nimony-commit:` line. Treat that line as the identity, and the version as a sanity check.

## Install the archive

Download the archive into a new, empty folder, and check its checksum:

```
mkdir -p ~/Downloads/nimony-6.0.0 && cd ~/Downloads/nimony-6.0.0
curl -LO https://github.com/nim-lang/nimony-website/releases/download/nightly-6.0.0-a02d1c5c4/nimony-6.0.0-a02d1c5c4-macos_arm64.tar.xz
shasum -a 256 nimony-6.0.0-a02d1c5c4-macos_arm64.tar.xz
# expect 08e64da75fade440039fde60fe0bb4b3046e095478db871d307567ea5fed093f
```

The repository file `tools/nimony-6.0.0.sha256` lists the same value. If the hash differs, stop and download again.

The archive unpacks into a single `nimony/` directory. Unpack it into a new folder, then move that directory to the
fixed install path. The target path must not exist yet:

```
mkdir unpacked && tar -xJf nimony-6.0.0-a02d1c5c4-macos_arm64.tar.xz -C unpacked
mkdir -p ~/.local/opt/nimony && mv unpacked/nimony ~/.local/opt/nimony/6.0.0
```

Install it somewhere stable. A toolchain under a system temp directory works until macOS clears that folder on its
own schedule, and then your verification goes with it. The fixed path is `~/.local/opt/nimony/6.0.0`, named for the
release. Add its `bin` directory to your `PATH`; the examples in this book call `nimony` by that name.

Check it:

```
$ nimony --version
6.0.0 [macosx; arm64]
$ grep '^nimony-commit:' ~/.local/opt/nimony/6.0.0/NIGHTLY.txt
nimony-commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
```

## Source build (verified at 6.0.0, macOS arm64)

The archive is the path this book uses. The source repository describes another path. `doc/install.md:3` says
Nimony "must be built from source" and asks for Nim 2.0 or later, and the README builds with `hastur`
(`README.md:23-28`). This edition ran that path at the pin, on macOS arm64, with the host Nim 2.4.4 described in
the next section:

```
git clone https://github.com/nim-lang/nimony.git
cd nimony
git checkout v6.0.0
nim c -r src/hastur/hastur build all
```

The build exited 0 after about one minute and forty seconds. It left fourteen tools in `bin/`, among them
`nifler`, `nifler2` and `nimony`. `nimony --version` printed `6.0.0 [macosx; arm64]`, and a hello-world program
ran under `nimony c -r` and under `nimony n -r`. Linux was not built, so that claim is not made here.

The archive path needs no host Nim and no build. Only the source path needs one.

## The trap: a package manager's Nim in a source build

At the earlier pin, `4ba90a7`, a Homebrew `nim 2.4.0` compiled Nimony's build tool and then failed at `nifler`:

```
compiler/ast2nif.nim(19, 42) Error: cannot open file: ../dist/checksums/src/checksums/sha1
FAILURE nim c ... -o:bin/nifler src/nifler/nifler.nim
```

At that pin the cause was packaging, not a version mismatch. `nifler` imported `ast2nif.nim` from the host compiler,
and that module needed a sibling `dist/checksums` tree. The official Nim tarball ships that tree, and Homebrew's
formula did not.

The trap still holds at 6.0.0. A Homebrew `nim 2.4.4` installs only `bin`, `compiler`, `config`, `doc`, `lib` and
`nim.nimble`, with no `dist/` beside `compiler/`. Run the same `build all` with it and the build fails at the same
tool, with the path now under the 2.4.4 Cellar:

```
/opt/homebrew/Cellar/nim/2.4.4/nim/compiler/ast2nif.nim(19, 42) Error: cannot open file: ../dist/checksums/src/checksums/sha1
FAILURE nim c ... -o:bin/nifler src/nifler/nifler.nim
```

Adding only `dist/checksums` moves the failure on to `compiler/nifstreams.nim(30, 33)`, which needs
`../dist/nimony/src/lib/nifpools`. So at 6.0.0 two `dist/` trees are missing, not one.

The build that worked used the same Nim 2.4.4 binary, placed in the directory layout of the official
`nim-2.4.4.tar.xz`, which includes its `dist/` trees. The binary was the same in both runs (same checksum); only the
directory around it differed.

Why it matters: `build all` stops at the first failing tool (`src/hastur/builders.nim:259-262`), and the parser
`nifler2` is built after the host tools, last of all (`src/hastur/builders.nim:263`). A build that dies early has no
working parser. The fix is still the official tarball's layout, not a flag.

## `nimony n` works at this pin

`nimony --help` lists five backends at 6.0.0 (`c`, `l`, `n`, `w`, `j`). This book teaches two, `c` and `n`,
and the native one is the one people assume is missing. At 6.0.0 on macOS
arm64 it is present. The archive ships `arkham` and `nifasm` in `bin/`, and the native backend compiles and runs the
hello program below:

```
$ nimony n -r hello.nim
hello, world
```

The book runs every sample through both backends. The one exception is `samples/04-numbers-types-conversion/numbers.nim`
under `nimony n`, which fails with an arkham assertion. Chapter 4 explains that case.

## Your first program

```
import std/syncio

echo "hello, world"
```

```
$ nimony c -r hello.nim
hello, world
$ nimony n -r hello.nim
hello, world
```

That is the whole loop the rest of the book runs on: `c` compiles, `-r` runs the result, and the second command
gives the same answer through the native backend. Two details are worth knowing now, because they explain later
surprises. `std/syncio` is imported explicitly, since Nimony does not put `echo` in scope for free. And `echo`
writes a line; Chapter 5 gets to what a `string` is at this pin, which is not what Nim 2 code assumes.

## Verify the whole book, not just your chapter

The book keeps its samples in `samples/NN-slug/` and proves them with one script, so a claim in Chapter 14 does not
depend on which chapter you happened to read:

```
$ ./tools/verify-samples.sh
```

The script first checks the toolchain. It needs the binary at `~/.local/opt/nimony/6.0.0/bin/nimony`, a version of
`6.0.0`, and a `nimony-commit:` line in `NIGHTLY.txt` that matches the pin. Then it compiles and runs every sample
through `nimony c -r`, and runs every sample except the exempt one through `nimony n -r`. It prints one line for each
run:

```
PASS c samples/02-pinned-toolchain/hello.nim exit=0
PASS n samples/02-pinned-toolchain/hello.nim exit=0
```

It ends with one summary line for each backend:

```
SUMMARY c 24/24 passed, 0 failed
SUMMARY n 23/23 passed, 0 failed, 1 exempt
```

The counts are for the whole book, so your numbers will match these only when your checkout has the same samples.
What has to match is `0 failed`. The exit code is `0` when every run passes, `1` when a sample fails, and `2` when
the toolchain is missing or is not the pin. The script writes a full transcript to `tools/verify-samples.log`.

One honest limit: the verifier proves compile, run and exit code. It does not compare stdout. Where a chapter teaches
observable output, the chapter states the expected output and the check that proves it.

## Samples

- `samples/02-pinned-toolchain/hello.nim` — proven by `tools/verify-samples.sh` under both `nimony c` and
  `nimony n`.

## Checks

1. Run `nimony --version`. Expected: `6.0.0 [macosx; arm64]`. Then run
   `grep '^nimony-commit:' ~/.local/opt/nimony/6.0.0/NIGHTLY.txt`. Expected: `nimony-commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`.
   If either line differs, you have a different archive. Download it again and compare the checksum.
2. Run `nimony c -r hello.nim`. Expected: `hello, world`, exit `0`.
3. Run `nimony n -r hello.nim`. Expected: `hello, world`, exit `0`. If it fails with `arkham: command not found`,
   your install is incomplete; the archive contains `bin/arkham`.
4. Run `tools/verify-samples.sh` from a directory other than the book folder, using its full path. Expected: the same
   two summary lines as above.
