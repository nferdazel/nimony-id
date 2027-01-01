---
appendix: A
title: Nim 2 to Nimony: the delta table
job: One consolidated table of everything at the pin that a Nim 2 habit gets wrong, each row traceable to the chapter that proved it.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: []
glossary_added: []
---

# Nim 2 to Nimony: the delta table

## What this appendix is for

Every chapter that changes a Nim 2 habit ends with a *Nim 2 delta* box. Read one at a time they are the right
teaching order and the wrong lookup order: a reader porting a file wants one page that says what moved. This is
that page.

Nothing here is new. Each row is the chapter delta box compressed to two contrast clauses, and the last column
names the chapter whose technical review settled it plus the source line that review cited where it cited one.
The chapter is the authority for the wording; the source file is the authority for the behaviour. Where a row's
source column carries a chapter and no line, the behaviour was demonstrated by a run at the pin. The probe names in the
Nimony column (`m02`, `o03b`, and the like) are scratch probes from the 2026-12-31 run and are not kept in the repository.

## How to read a row

*Nim 2.4.4* is what the same source does on Nim 2.4.4, the Homebrew build on the verifier host. *Nimony at `6.0.0`* is what it does
on the pinned toolchain, `nimony 6.0.0`. Every Nim 2 result in this table was measured on Nim 2.4.4 for this edition, except the one value marked as carried from 0.6.3; the 0.6.3 edition keeps its Nim 2.4.0 results in its frozen text. Neither column is a recommendation; the third column of the book is the
route, and it is the chapter, not this table.

Two kinds of row sit in this table, and they read the same way but fail differently. A **removed** row means the
Nim 2 lines no longer compile. A **changed** row means they still compile and now do something else, which is the
expensive kind. A third kind, marked **message changed**, is refused on both sides: the Nim 2 lines never compiled, so nothing breaks, and only the diagnostic differs.

## Spelling and constants

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| Identifier spelling (changed) | Style-insensitive: `myValue`, `my_value` and `myvalue` are one name. | Exact spelling; `{.feature: "ignoreStyle".}` restores the old reading per module. | Ch 3; `doc/language.md:7` |
| What `const` may contain (changed) | Evaluated by a restricted compile-time evaluator. | A routine call is accepted while every argument can be evaluated at compile time, so `const Twice = double(4)` builds. | Ch 3; `doc/language.md:24-31` |
| A `const` that names a `var` (removed) | Compile error, reported at the `const`. | Still an error, now reported as `undeclared identifier` against the `var`. | Ch 3; ERRATA watch list |

## Numbers

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| Signed overflow (changed) | Raised `OverflowDefect` with checks on, which a debug build and a `-d:release` build both did; only `-d:danger` (or `overflowChecks: off`) wrapped. | Wraps always; the C backend is built with `-fwrapv`. | Ch 4; `doc/differences.md:26`, `doc/language.md:76-90` |
| Noticing an overflow (removed) | `try`/`except OverflowDefect`, or `overflowChecks: off`. | Refused at 6.0.0: `OverflowDefect` is an `undeclared identifier` (probe `n03`), so the `try` does not build; `{.keepOverflowFlag.}` plus `overflowFlag()` is the explicit route. | Ch 4; `doc/language.md:76-90` |
| An overflowing constant (message changed) | Refused at compile time: `127'i8 + 1'i8` gives `value out of range`, and an `int` overflow such as `high(int) + 1` gives `over- or underflow`. | `expression overflow at compile time`. | Ch 4, Ch 18 |

## Strings and C strings

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| Terminator (removed) | A `'\0'` past the last character, which `cstring(s)` hands to C; `s[s.len]` raises `IndexDefect` (`index 5 not in 0 .. 4`) in a debug or release build and reads the `'\0'` only under `-d:danger`. | No terminator. `s[s.len]` is refused at compile time as `contract violated: i < len(s) and 0 <= i`, and so is a literal index past the end (`"hello"[5]`). An index the compiler cannot relate to `len`, such as `let s = "hello"; s[5]`, stops the program with an `AssertionDefect` (probes `st01b`, `y04`). | Ch 5; `doc/differences.md:16-19` |
| `cstring(s)` on a `var string` (removed) | A cast. | Refused: only a string literal or a `const` string converts (probe `st02`; `src/nimony/sem.nim:1017` at `6.0.0`); `toCString(s)` writes the zero on demand and refuses a `let` (probe `st03`). | Ch 5, Ch 22; `lib/std/system/stringimpl.nim:1095-1109` at `4ba90a7` |
| Writing the terminator back (changed) | Implicit in the conversion. | `toCString(var string)` may make the buffer unique first; `fromCString` copies back. | Ch 5; `lib/std/system/stringimpl.nim:1095-1109` |

## Control flow

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| Unlabelled `break` (changed) | Could leave a `block` that sat inside a loop. | Always the innermost loop; a named `block` plus `break <name>` says what it leaves, and `{.feature: "anonBlockBreaks".}` restores the old reading per module. | Ch 6; `doc/differences.md:25` |
| `elif` after a `case` `of` branch (removed) |Accepted. | Rejected: the `elif` branch in a `case` is not supported, and the hint says to nest an `if` in the `else` (probe `f03`; `src/nimony/sem.nim:3935` at `6.0.0`). | Ch 6; `src/nimony/sem.nim:3305` at `4ba90a7` |
| A `range` value (changed) | Defended at run time, so a correct value was accepted however far it travelled. | Proven by the contracts engine at compile time; an unprovable value is an error even when it is in range. | Ch 7; `doc/differences.md:28` |
| How the proof is written (changed) | Any guard that ran first. | Visible where the value is used, and on a parameter as two comparisons: `n in 0..9` does not count. | Ch 7; ERRATA watch list |

## Procedures and types

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| `var T` overloading (removed) | Two `[]` accessors, one on `var Container` returning `var Element`, one on `Container` returning `lent Element`. | One accessor, polymorphic on the location; a `var`/non-`var` pair is a single ambiguity. | Ch 9; `doc/differences.md:31-43` |
| A `var` result (message changed) | Refused too, with `expression has no address` at the definition, even through a `seq` field; only a `var` parameter could return a `var` field. | Rejected with ``a `var` result must be derived from the first parameter, but 'Box' is a plain value that cannot be borrowed from`` (probe `p05`; `src/nimony/typeallowed.nim:231` at `6.0.0`) unless the result has a path to borrow — a `var`, `out` or `lent` parameter, or indirection such as a `seq` field. | Ch 9; `src/nimony/derefs.nim:571-583`, `:279` |
| Write-through indexing (removed) | Went through the `var` overload automatically. | Needs a `[]=` you declare; without one the assignment fails with a built-in candidate list. | Ch 9; `src/nimony/semcall.nim:1487` |
| `echo` of a custom type (changed) | Found and applied the user's `$`, printing `P1`. | Refused with a type mismatch (probe `p01`). The user's `$` is a routine you call, so write `echo $p`, which prints `P1` (probe `p01b`). | Ch 11; probes `p01`, `p01b` at `6.0.0` |
| Reading a variant field (changed) | `FieldDefect: field 'width' is not accessible …` when the branch is not active. | Unchecked: the read returns the union's storage. | Ch 12; watch row |
| Assigning the discriminator (changed) | `FieldDefect: assignment to discriminant changes object branch`. | A plain field write; the old bytes stay. | Ch 12; watch row |

## Pointers, ownership and errors

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| Nil-ability (removed) | Every `ref`, `ptr`, `pointer` and `cstring` may be nil, and declarations are zeroed, so a module-level `var x: ref int` is legal and silently nil. | In the type: a plain `ref T` cannot be nil, a not-nil pointer has no default value, and an unguarded dereference does not compile. `nil T` is the nullable form. | Ch 13; `doc/lenientnils.md:141-155` |
| Nil as "absent" (changed) | A nil argument. | The parameter must be written `nil T`. | Ch 13 |
| Aliasing in one call (removed) | `take(s, s)` compiled and printed `1` (carried from 0.6.3; not re-measured). | `mutable argument aliases with immutable parameter`. | Ch 14; `src/nimony/contracts_fir.nim:4825` |
| Mutating while iterating (changed) | Compiled, then died with `the length of the seq changed while iterating over it`. | `'s' is borrowed and cannot be mutated`, at the line. | Ch 14 |
| `move` and `sink` (changed) | Same behaviour, including the empty value left behind. | The value left behind is the type's default: `""` for a `string`, `0` for an `int`, `nil` for a `nil ref`; a plain `ref` cannot be moved from (`expected non-nil value`). Probes `o01`, `o02`, `o03b`. `ensureMove`'s refusal is worded differently (`not the last usage of: a`, probe `o05`). | Ch 14; `src/hexer/duplifier.nim:1611`, `lib/std/system.nim:154` at `6.0.0` |
| Exceptions (changed) | `raise newException(IOError, "msg")`, `.msg`, a stack trace, `except IOError as e`. | `ErrorCode` values, or one `ref object of Exception` type named in `{.raises: T.}` (probe `e05b`). `.msg` on an `ErrorCode` is a compile error (probe `e03`), and `newException(IOError, …)` is refused (probe `e02`). | Ch 15; `doc/porting.md:106` (ERRATA); `doc/differences.md:12` at `6.0.0` |
| Declaring what raises (changed) | Optional `{.raises: [].}`. | The default is non-raising; a raising routine says `{.raises.}` and its callers sit in `try`/`except`. | Ch 15 |

## Modules, globals and visibility

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| `echo` without an import (removed) | `system` was injected everywhere. | Import `std/syncio` before the first `echo`. | Ch 16 |
| A mutable global touched from a routine (removed) | Allowed. | Refused: pass it as a `var` or `ptr` parameter, use an `{.cast(assumeSync).}:` block, or a `{.feature: "assumeSync".}` module. Declaring the routine `{.sync.}` is not enough. | Ch 16, Ch 23 |
| An import inside a routine (changed) | Refused: imports sit at the top level. | Accepted, and the import takes effect for the rest of the module: a routine or a top-level call after the importing routine sees it. A routine declared before the importing routine still reports `undeclared identifier` (probe `m02`). The manual says `The import statement is only allowed at the top level.` (`doc/language.md:5096` at `6.0.0`). | Ch 16; `doc/language.md:4646` (ERRATA), `src/nimony/sem.nim:5947-5953` at `4ba90a7` |

## Generics, templates and macros

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| A type class in a parameter position (changed) | An implicit generic, substituted per call. | Refused: `type class 'SomeInteger' cannot be used as a parameter type` (probe `g01`; `src/nimony/semdecls.nim:541` at `6.0.0`). It is accepted only under `{.feature: "implicitGenerics".}` (probe `g02b`). Write `[T: Addable]`. | Ch 17; `doc/differences.md:69` at `6.0.0`; `src/nimony/sigmatch.nim:1825-1827` at `4ba90a7` |
| A `typed` template parameter (changed) | Worked; Nim 2.4.4 prints `41` and `42` for `typedSlot(41)` and `typedSlot(42)`. | Refused when the body passes it where a concrete type is expected, such as `echo x`; an `untyped` result that returns `x` builds. Write `untyped` or a real type. | Ch 18 |
| Code generation (changed) | A `macro` returning a `NimNode` from `std/macros`. | A plugin: a separate program, NIF in and NIF out, no in-process tree. A `macro` with an `untyped` parameter still compiles at 6.0.0 (probe `x01`) — compatibility surface, not the route. | Ch 18, Ch 19; `doc/differences.md:20` |
| `{.dirty.}` (changed) | The escape hatch for a body that needs the caller's names. | Inert without `{.feature: "untyped".}`, and then it injects in both directions. Probes `d1`-`d3` at `6.0.0`: inert without the feature (`undeclared identifier: tmp`), and with it the body reads the caller's identifier. | Ch 18; `doc/porting.md:283-293` at `6.0.0`; `src/nimony/semuntyped.nim:217` |

## Standard library, files and processes

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| `std/strformat` and `std/re` (removed) | Ordinary imports. | Absent at 6.0.0 (`cannot open file`, probes `l01`, `l02`); `%` from `std/strutils` covers the first, and `std/rex` is the regex module (imports at 6.0.0, probe `l03`). | Ch 20 |
| Sequence concatenation (changed) | `xs & ys`. | `&` also joins two `seq`s at 6.0.0 (`lib/std/system/seqimpl.nim:413`, probe `l04`), as well as strings; `concat` from `std/sequtils` also works (probe `l05`). | Ch 20 |
| Atomics (changed) | A wrapper type, `Atomic[int]`, with `load()` and `store()` members. | An operation on a plain `var`; lowers to `__atomic_*` builtins. | Ch 20 |
| `removeFile` (changed) | `std/os.removeFile(file: string)`, silent on a missing file. | `std/files.removeFile(file: Path)`, `{.raises.}`, `tryRemoveFile` for the reason (`lib/std/files.nim:81`, `:101` at `6.0.0`; probes `l08`, `l08b`) — and still silent on a missing file, so the delta is the module and the type, not the tolerance. | Ch 21; `lib/std/files.nim:65`, `:68-70` at `4ba90a7` |
| `quit(msg)` (same at 6.0.0) | Writes the message to stderr. | Writes it to stderr at 6.0.0 too (probe `l09b`; `lib/std/syncio.nim:595`, `doc/stdlib.md:274`). The 0.6.3 pin (`4ba90a7`) wrote it to stdout (ERRATA). | Ch 21 |

## The C boundary

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| `cstring(var string)` (removed) | A direct conversion. | Only a string literal or a `const` string converts (probe `st02`); `toCString` for a `var`, and nothing for a `let` (probe `st03`). | Ch 22 |
| Nullability of C types (changed) | `ptr`, `pointer` and `cstring` are nullable unless told otherwise. | The bare type is non-null; the nullable type is written `nil cstring`. | Ch 22 |
| `$` for `cstring` (same at 6.0.0) | Reachable from `system`. | Still reachable from `system` at 6.0.0: `$` on a `cstring` works with only `std/syncio` imported (probes `st05`, `st05b`; `lib/std/system/dollars.nim:8`). | Ch 22 |
| An argument array (removed) | `allocCStringArray`. | `alloc0` plus a `cast` to `ptr UncheckedArray[nil cstring]`, and `dealloc` at the end. | Ch 22 |

## Testing and concurrency

| Area | Nim 2.4.4 | Nimony at `6.0.0` | Established by |
| --- | --- | --- | --- |
| `assert` and `doAssert` (changed) | Templates in `system`. | `assert` and `doAssert` are both in `std/assertions` and must be imported (probes `l10`, `l11`; `lib/std/assertions.nim:26`, `:41` at `6.0.0`). | Ch 23; `lib/std/assertions.nim:3` at `4ba90a7` |
| `static:` blocks (removed) | Ran at compile time. | `unsupported statement: staticstmt`; use `when` with `{.error.}`. | Ch 23 |
| `std/unittest` (removed) | `suite`, `test`, `check`. | Absent: `lib/std/` carries no `unittest.nim`. The harness is a proc and an exit code. | Ch 23; ERRATA watch list |
| `async` and `await` (removed) | `std/asyncdispatch`, futures, `await`. | `.passive` procs, `Continuation`, `delay` and `complete`; `await` is an undeclared identifier. | Ch 24; `doc/differences.md:8-9` |
| `thread` and `spawn` (changed) | Thread procedures for parallel work. | The same `.passive` mechanism. `spawn` is a template over `submit(delay(call))` (`lib/std/threadpool.nim:224` at `6.0.0`). `let h = spawn f(1)` does not build for a `void` routine, and a passive routine that returns `int` is refused because nothing can receive the value (probes `i39`, `i39b`). `complete` runs a chain to its end, so a call from regular code waits. | Ch 24 |

## What is deliberately not in this table

Four classes of thing are left out, and the omission is the point.

**Design intent.** The design pages describe a language further along than the pin. `doc/differences.md` files
"macros replaced by plugins" under the future, so a surviving `macro` is compatibility surface; a row about what
the design will remove would be a promise the pin cannot keep. Every row above is behaviour observed or stated at
`6.0.0`, except where a row's source column says `4ba90a7`.

**Missing diagnostics.** A check that does not exist is a defect candidate in `ERRATA.md`, not a delta: the Nim 2
source compiles on both compilers, and the reader's fix is the same on both. `delay()` with no suspension point is
the example that moved. At `4ba90a7` it was an assertion out of the code generator; at `6.0.0` it is a diagnostic (probe `k05b`; `src/hexer/coro_transform.nim:659`). It was filed upstream as `nim-lang/nimony#2985` (closed 2026-11-13), with the fix in `nim-lang/nimony#2988` (merged 2026-11-13).

**Behaviour that is identical in both compilers.** `cstring"a\nb"` is four bytes on Nim 2.4.4 as well, so the raw
`cstring` literal is a documentation gap inherited by the pin, not a delta. It is in `ERRATA.md` and in Chapter
22's text, and it has no row here.

**Platform behaviour.** A few rows are measured on macOS arm64 only — the C callback's `const` split, the
`dynlib` library name, the value of `errno` after a failed call. Where the chapter measured them it says so; this
table does not generalise them.
