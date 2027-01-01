---
appendix: B
title: The sample verification record
job: Record the exact command, pin and output format behind every code sample in this book, so a reader can reproduce a chapter's evidence instead of trusting the page.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: []
glossary_added: []
---

# The sample verification record

## What this appendix is for

A programming book is a claim about a compiler. This book makes that claim in one form only: every sample under
`samples/` is compiled and run by one script against one toolchain, and a chapter does not freeze until that run
is green. This appendix is the record of what "green" means, what the command was, and what the output looked
like at the pin — the same information a reader needs to check the book rather than believe it.

## The pin

| Item | Value |
| --- | --- |
| Compiler | `nimony` 6.0.0 |
| Commit | `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` (2026-12-29) |
| Toolchain path | `~/.local/opt/nimony/6.0.0`, fixed; `$NIMONY_HOME` overrides it and is checked against the same pin |
| Host compiler | None for the verifier, which runs the archive and needs no host Nim. The Nim 2 checks in this edition ran on Nim 2.4.4 (Homebrew) |
| Backend used | `nimony c` and `nimony n`. The verifier runs both; `numbers.nim` is on the `NATIVE_EXEMPT` list and is skipped under `n` |

The path is fixed on purpose. A toolchain under a temporary directory, a Homebrew Nim, or a second checkout of the
same commit is not the pin: the script refuses a compiler whose version or commit does not match, and it refuses it
before it compiles anything.

## The command

From the root of the book's repository:

```
./task verify            # or: bash tools/verify-samples.sh
```

`./task check` runs the same verifier and then renders both editions, which is the gate before a commit. Both
commands resolve the toolchain through `$NIMONY_HOME` and fall back to `~/.local/opt/nimony/6.0.0`.

## What the output means

The verifier reads every `samples/*/*.nim`, compiles each one with `nimony c -r` and then with `nimony n -r` (on Linux the `n` run adds `-d:useLibc`, because the native backend cannot bind libc symbols otherwise; see Chapter 22), and
prints one line per sample and backend, followed by a summary line for each backend. A sample on the `NATIVE_EXEMPT`
list prints a `SKIP n` line with its reason. A skip is not a failure.

```
toolchain ~/.local/opt/nimony/6.0.0/bin/nimony 6.0.0 pin a02d1c5 (tag v6.0.0)
PASS c samples/02-pinned-toolchain/hello.nim exit=0
PASS n samples/02-pinned-toolchain/hello.nim exit=0
...
SUMMARY c 24/24 passed, 0 failed
SUMMARY n 23/23 passed, 0 failed, 1 exempt
```

Three exit codes, and they are not interchangeable:

- **0** — every sample compiled and ran.
- **1** — at least one sample failed; the failing line names the sample and its exit code.
- **2** — the toolchain is missing or is not the pin. This is not a verdict on the samples, and a green-looking
  summary is impossible: the script stops before compiling.

A sample's **exit code is the whole verdict**. A chapter's expected output is checked against the block printed in
that chapter, byte for byte, by the editor and independently by the reviewer; the verifier itself judges exit
status only, because a printed value that is merely plausible is exactly what a book must not accept.

The gate's scope is worth stating in the same breath: it runs one program per sample file — 24 files for the 23 chapters
that have code — not every listing printed on the pages, so a green run says those programs
compile and exit 0, not that every block in the book would.

One consequence of `nimony c -r` matters when reading any exit code in this book: the driver turns a non-zero exit
of the child into `1` and prints `FAILURE: <binary path>`, while the compiled binary keeps the real code. Where a
chapter teaches a specific exit status, it says the status came from the binary under `nimcache/c/<hash>/main`, not
from the driver. Chapter 23 carries that finding.

## The run at 6.0.0

The verifier ran twice in a row on 2026-12-31, on macOS arm64, with the toolchain at `~/.local/opt/nimony/6.0.0`.
Both runs printed the same lines and the same two summaries. The output below is the second run, with the home
directory abbreviated to `~`.

```
toolchain ~/.local/opt/nimony/6.0.0/bin/nimony 6.0.0 pin a02d1c5 (tag v6.0.0)
PASS c samples/02-pinned-toolchain/hello.nim exit=0
PASS n samples/02-pinned-toolchain/hello.nim exit=0
PASS c samples/03-values-names-mutability/values.nim exit=0
PASS n samples/03-values-names-mutability/values.nim exit=0
PASS c samples/04-numbers-types-conversion/numbers.nim exit=0
SKIP n samples/04-numbers-types-conversion/numbers.nim (exempt, see NATIVE_EXEMPT)
PASS c samples/05-strings/strings.nim exit=0
PASS n samples/05-strings/strings.nim exit=0
PASS c samples/06-branching/branching.nim exit=0
PASS n samples/06-branching/branching.nim exit=0
PASS c samples/07-loops-ranges/loops.nim exit=0
PASS n samples/07-loops-ranges/loops.nim exit=0
PASS c samples/08-procedures/procedures.nim exit=0
PASS n samples/08-procedures/procedures.nim exit=0
PASS c samples/09-overloading/overloading.nim exit=0
PASS n samples/09-overloading/overloading.nim exit=0
PASS c samples/10-arrays-sequences-tuples/collections.nim exit=0
PASS n samples/10-arrays-sequences-tuples/collections.nim exit=0
PASS c samples/11-objects-enums-distinct/objects.nim exit=0
PASS n samples/11-objects-enums-distinct/objects.nim exit=0
PASS c samples/12-sum-types-case/sumtypes.nim exit=0
PASS n samples/12-sum-types-case/sumtypes.nim exit=0
PASS c samples/13-references-pointers-nil/refs.nim exit=0
PASS n samples/13-references-pointers-nil/refs.nim exit=0
PASS c samples/14-ownership-borrow/ownership.nim exit=0
PASS n samples/14-ownership-borrow/ownership.nim exit=0
PASS c samples/15-errors-as-values/errors.nim exit=0
PASS n samples/15-errors-as-values/errors.nim exit=0
PASS c samples/15-errors-as-values/result.nim exit=0
PASS n samples/15-errors-as-values/result.nim exit=0
PASS c samples/16-modules-visibility/modules.nim exit=0
PASS n samples/16-modules-visibility/modules.nim exit=0
PASS c samples/17-generics-concepts/generics.nim exit=0
PASS n samples/17-generics-concepts/generics.nim exit=0
PASS c samples/18-templates-compiletime/templates.nim exit=0
PASS n samples/18-templates-compiletime/templates.nim exit=0
PASS c samples/19-plugins-nif/plugins.nim exit=0
PASS n samples/19-plugins-nif/plugins.nim exit=0
PASS c samples/20-stdlib/stdlib.nim exit=0
PASS n samples/20-stdlib/stdlib.nim exit=0
PASS c samples/21-files-processes/files.nim exit=0
PASS n samples/21-files-processes/files.nim exit=0
PASS c samples/22-cinterop/cinterop.nim exit=0
PASS n samples/22-cinterop/cinterop.nim exit=0
PASS c samples/23-testing/testing.nim exit=0
PASS n samples/23-testing/testing.nim exit=0
PASS c samples/24-passive-procs/passive.nim exit=0
PASS n samples/24-passive-procs/passive.nim exit=0
SUMMARY c 24/24 passed, 0 failed
SUMMARY n 23/23 passed, 0 failed, 1 exempt
```

Twenty-four sample files for twenty-three chapters. Chapter 1 has none. It is the chapter that says what Nimony
is, and a sample there would have to run before the reader has a toolchain. Chapter 15 has two files, because the
`?` operator of `std/result` has its own sample.

## Which chapter is behind which sample

| Chapter | Sample | Notes |
| --- | --- | --- |
| 2 | `samples/02-pinned-toolchain/hello.nim` | Proves the build and the run, nothing about the language. |
| 3 | `samples/03-values-names-mutability/values.nim` | |
| 4 | `samples/04-numbers-types-conversion/numbers.nim` | Wrapping is the teaching point, so the sample runs the wrap. |
| 5 | `samples/05-strings/strings.nim` | |
| 6 | `samples/06-branching/branching.nim` | |
| 7 | `samples/07-loops-ranges/loops.nim` | |
| 8 | `samples/08-procedures/procedures.nim` | |
| 9 | `samples/09-overloading/overloading.nim` | |
| 10 | `samples/10-arrays-sequences-tuples/collections.nim` | |
| 11 | `samples/11-objects-enums-distinct/objects.nim` | |
| 12 | `samples/12-sum-types-case/sumtypes.nim` | |
| 13 | `samples/13-references-pointers-nil/refs.nim` | |
| 14 | `samples/14-ownership-borrow/ownership.nim` | |
| 15 | `samples/15-errors-as-values/errors.nim` | |
| 15 | `samples/15-errors-as-values/result.nim` | The second file of Chapter 15: the `?` operator of `std/result`. |
| 16 | `samples/16-modules-visibility/modules.nim` | One of two multi-file samples (Chapters 16 and 19): the support modules sit in `support/`. |
| 17 | `samples/17-generics-concepts/generics.nim` | |
| 18 | `samples/18-templates-compiletime/templates.nim` | |
| 19 | `samples/19-plugins-nif/plugins.nim` | Its plugin lives in `deps/shape` and is built during the run. |
| 20 | `samples/20-stdlib/stdlib.nim` | |
| 21 | `samples/21-files-processes/files.nim` | Creates a temporary directory, reads and writes files, and runs a subprocess. |
| 22 | `samples/22-cinterop/cinterop.nim` | Deliberately single-file, no `{.compile.}` and no callback: the callback form is prose in Chapter 22 because it was measured on clang only. |
| 23 | `samples/23-testing/testing.nim` | |
| 24 | `samples/24-passive-procs/passive.nim` | Single file. The main thread prints, and a two-worker `std/threadpool` rendezvous runs in between (`initPool(2)`, `spawn`). |

Each chapter's `review.md` next to its text holds the claim-by-claim probe table that sits behind these samples:
what was run, the raw output, and the Nimony source line for anything the raw output alone cannot explain.

## Adding a sample

A new sample is one file, `samples/NN-slug/name.nim`, with its expected output printed in that chapter's
**Samples** section and repeated in the review note. It is proven by the same command, and its line joins the
output block above. One sample is exempt from the `n` backend, `numbers.nim`, and its reason sits in the
`NATIVE_EXEMPT` list of the verifier and in `ERRATA.md`. The exemption is not a pass: its `c` run still counts.
No chapter freezes on a sample that was run by hand.
