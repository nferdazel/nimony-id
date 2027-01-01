---
chapter: 1
title: What Nimony Is
job: Give the reader a working mental model — Nimony is the Nim 3 line, built on a NIF pipeline, with plugins instead of macros — so later rules read as design choices rather than surprises.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: []
glossary_added: [NIF, plugin, passive proc, polymorphic accessor, ErrorCode]
---

# What Nimony Is

Nimony is a new implementation of Nim, written to explore what Nim 3 should be. It is not Nim 2 with
patches, and it is not finished. Both facts shape how you read everything that follows: the language you are
about to learn is deliberately different from the Nim you may find in books, blog posts and Stack Overflow
answers, and it is still moving.

This chapter has no code. It gives you the model the rest of the book assumes, and it tells you what to do
when the rest of the world disagrees with us.

## One language line, two names

The project's own differences document is split down the middle. Its first half is titled "The Future: Nim 3
(the good)", and it opens by naming the relationship: *Nimony* is the work-in-progress implementation for
**Nim 3** (`doc/differences.md:1-3`, tag `v6.0.0`).

That sentence does a lot of work, so read it twice. Nimony is an **implementation**, not a dialect: it is a
compiler you run, with its own standard library, its own build model and its own bugs. Its target is
**Nim 3**, which does not exist yet as a released language. The Nim 2 you can install today is a different
language line. The project website calls Nimony the home of the Nim 3 language. Nim 3 is design intent: the
compatibility work it needs has no schedule in this book.

The second half of the same document is titled "The present: Nimony (the bad)", and it lists what the
compiler cannot do yet. We will get to that list shortly. The split is worth noticing because it is honest in
a way most language documentation is not: the design and the deficit are printed side by side, by the people
who own both.

## What the compiler is built to do well

The README states the highlights without much ceremony (`README.md:11-16`, tag `v6.0.0`):

- incremental recompilations
- fully parallel builds
- no forward declarations for procs and types
- type-checked generics
- one concurrency model for the event loop and for threads
- editor support

Those are not marketing adjectives; each one removes work you may be used to doing. In Nim 2 you order
declarations so the compiler meets a definition before its use. Here you do not. In Nim 2 a rebuild of a large
project is mostly a rebuild. Here the pipeline is arranged so that most of it is not.

Underneath sits **NIF**, the interchange format that every stage of the pipeline reads and writes.
`doc/design.md:21,23` calls it the format used to communicate between compiler phases, and passes work on
streams of NIF tokens. The design philosophy page argues the payoff: with NIF, many transformations become
simpler and can be written without recursion, and plugins run incrementally and in parallel like the rest of
the pipeline (nim-lang.org/araq/nimony.html, read 2026-12-31). Read that as the design's argument rather than
as a measured property of this release. The page is dated 2025-05-03, with a minor edit on 2025-05-10, and it
is written in the future tense. Chapter 19 goes into what it means when you write a plugin. For now the
consequence is smaller and more useful: the compiler's stages are separable, which is why the build behaves
the way the README says.

## The language you will actually write

Seven differences decide most of what this book teaches. Each has a chapter; none is a footnote. Most are
argued in the design half of the differences document rather than in its list of what ships today, so a chapter
teaches one only after it has been re-proven at the pin. That is what its `tech_review` line is for.

**Nil-ability lives in the type.** A reference that may be nil is written `nil ref T`, and a reference that
cannot be nil is a different type. A plain `ref T` cannot be nil (`doc/differences.md:5`), and a module-level
`ref T` has no default value (`src/nimony/contracts_fir.nim:6857-6859`). Dereferencing without a check is a compile-time error, not a runtime crash
(`src/nimony/contracts_fir.nim:3713`; Chapter 13).

**Alternatives are data.** The `case` inside an `object` gets new syntax, and that is what enables built-in
pattern matching. You model "one of these shapes" as a type instead of as a flag plus a comment
(`doc/differences.md:7`; Chapter 12).

**Generics are checked, and concepts are how you constrain them.** You write `proc f[T: Concept](x: T)`, and
the constraint is checked when the generic body is declared, not when it is instantiated
(`doc/differences.md:6`; Chapter 17).

**Concurrency lost its colour.** Where Nim 2 wrote `async`, Nimony writes `passive`; where Nim 2 wrote
`await`, you write nothing. The event loop and multi-threading share one model (`doc/differences.md:8-11`;
`doc/passive_procs.md:226`; Chapter 24).

**Side effects are declared, not inferred.** `func`, `iterator` and `converter` are side-effect free by
default; `proc` is not; there is no inference (`doc/differences.md:31-35`). A `func` that calls `echo` is
refused (`src/nimony/derefs.nim:801`; Chapters 8 and 15).

**Accessors are polymorphic.** Nim 2 needed one accessor for a mutable container and another for an immutable one.
Nimony declares one, ``func `[]`(x: Container, i: int): var int``, over a container that holds a `seq`, and the type
system decides whether a write is allowed. On a `var` container, `(c[1]) = 5` writes. On a `let d`, a read `d[0]` works and
the write `(d[0]) = 5` is refused with `cannot mutate expression d[0]`. A bare `c[1] = 5` still needs a `[]=` (`doc/differences.md:36-51`;
Chapter 9). This edition checked those forms at 6.0.0 under both backends.

**The small rules changed too**, and these are the ones that quietly break code you copy from the internet:
`string` lost its terminating zero, and a `string` held in a `var` or a `let` no longer converts to `cstring`
without a copy (`doc/differences.md:16-19`; `doc/language.md:367`). Identifiers are case-sensitive by default
(`doc/language.md:7`). An unlabelled `break` leaves a loop and never a block
(`src/nimony/sem.nim:1629`). Signed integer overflow wraps instead of raising `OverflowDefect`
(`doc/language.md:79-84`).

Two of those have a per-module restore switch: `{.feature: "ignoreStyle".}` and `{.feature: "anonBlockBreaks".}`
bring back the Nim 2 behaviour for the module that uses them (`src/nimony/identstyle.nim:9`,
`src/nimony/sem.nim:1584`). `{.feature: "v2".}` enables all of the Nim 2 switches at once
(`src/nimony/features.nim:121`). The `string` change has none, and `{.keepOverflowFlag.}` is not a
compatibility mode. It is a block that makes `overflowFlag()` report the last signed `+`, `-` or `*` that
wrapped, so that you can detect the wrap you just had. Detection is not restoration
(`doc/differences.md:26`). The book teaches the default in all four cases (Chapters 3, 4, 5 and 6).

> **Nim 2 delta — this is not a drop-in replacement**
>
> *What Nim 2 did* → one toolchain, `nim c`, and a set of habits that carry across versions.
> *What Nimony does* → a separate implementation, pinned to one release, where `string`, integer overflow, the
> effect system and the macro system all behave differently from the Nim 2 you may know.
> *What breaks if you keep the habit* → pasting Nim 2 snippets and expecting them to compile unchanged, building
> with a package manager's Nim, or reading today's documentation as if it described this release.

## What is missing at this pin, and why that is a boundary

At the release this book uses, Nimony lacks (`doc/differences.md:62-69`):

- an exception system compatible with Nim's. It raises `ErrorCode` values or one `ref` type. `IOError` is an
  `ErrorCode` value, not a type (`doc/differences.md:64-66`)
- a working effect system. `tags` and `gcsafe` are ignored, `raises: []` is accepted, and a `raises` list such as
  `raises: [ValueError]` is rejected with `not a type` (`doc/differences.md:13, 65-68`)
- implicit generics, where a routine omits `[T]` and becomes generic through a type class such as `SomeInt`,
  unless the module enables `{.feature: "implicitGenerics".}` (`doc/differences.md:69`;
  `src/nimony/features.nim:120`)

Closure iterators are no longer on this list. The compiler accepts `{.closure.}` iterators at this release
(`src/nimony/sem.nim:2095`).

Two Nim 2 features are on their way out rather than gone. The design replaces macros with plugins and points to
single dispatch methods (`doc/differences.md:20-21`). But `macro` and `method` still compile and run for Nim 2
compatibility. Each macro is compiled into a separate executable (`doc/differences.md:20`). The book teaches
plugins and procs, and it treats a working `macro` as compatibility surface, not as evidence that the design did
not change. A plugin with a `typed` parameter receives the whole block as typed, semantically checked NIF
(`doc/plugins.md:217-227`). The guide's passage does not describe the `untyped` form; Chapter 19 runs both forms at 6.0.0.

Read that as the edge of the map, not as a to-do list for you. If a technique you know depends on one of those
features, the answer in this book is the replacement, not a workaround that pretends the feature exists. The
one place where the replacement is genuinely a different skill rather than a renaming is Chapter 19: a plugin
is not a macro with a new name, and the sooner you stop reaching for `macro` the less painful that chapter is.

## Why every claim here carries a commit

The newest release tag is `v6.0.0`. Its commit is `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`. The compiler
reports the version from `doc/version.md` (`src/lib/nimversion.nim:29`), so `nimony --version` prints
`6.0.0 [macosx; arm64]`. The commit is the identity, and the version is a check.

So this book pins one release and one commit. The install path is the official macOS arm64 archive (Chapter 2).
A source build is a separate path; Chapter 2 records one run of it at the pin, on macOS arm64. Every sample compiles and runs
through `nimony c`. The same samples also run through `nimony n`, the native backend, with one exemption
(Chapter 4).

Two rules follow from that, and you should expect both while reading:

1. A claim about the language is only as good as its source at the pin: a file in the Nimony repository, a
   compiled and run sample, or a review from Engineering that names one. Where this book could not settle a
   question, the chapter stays open and says so.
2. When the pin moves and a frozen chapter breaks, the break is recorded in the errata, not quietly patched.
   You can check the errata against the chapter you are reading and know exactly which one is older.

## How to read the rest of the book

The chapters run in one order, because each leans on the one before. Three conventions are worth knowing now.

**The delta box.** Where a Nim 2 habit actively misleads, the chapter contains a box named "Nim 2 delta":
*what Nim 2 did → what Nimony does → what breaks if you keep the habit*. It appears only where it earns its
place, and it is never the main path. If you have never written Nim, skip it; the chapter teaches Nimony
without it. If you have, read it first, then go back and read the chapter as if you had not.

**Samples are evidence.** Every code block that claims to run was compiled and run at the pin. Where a sample
is illustrative rather than verified, the text says so.

**Terms are fixed.** A word with a special meaning is in the book's glossary, and a chapter that needs a new
one adds it in the same breath. If a term feels slippery, that is a bug, not a style choice.

Chapter 2 installs the toolchain and gets a program to run. Everything after it assumes you have that working,
because a book about a compiler that cannot compile is a very long opinion.
