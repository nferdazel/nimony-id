title: Nimony: A Pinned Guide subtitle: Learning the language against one fixed commit title decided: 2026-11-12
by the editor, on the owner's delegation. The title lives in `_quarto.yml` only, and the preface heading stays "Nimony" in
both editions. pin: nimony 6.0.0 @ tag v6.0.0, commit a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff. The new edition is book version 0.2.0. Its status is drafting, re-pinned 2026-12-31, tech_review pending. toolchain: the official nimony 6.0.0 archive, unpacked at ~/.local/opt/nimony/6.0.0. CI checks the archive against tools/nimony-6.0.0.sha256 before unpacking it. The archive needs no Nim compiler, and gcc or clang must be on PATH. samples run through: `nimony c -r` and `nimony n -r`. The one exemption is samples/04-numbers-types-conversion/numbers.nim under `nimony n`, because the native backend stops with an arkham assertion on its overflow expression. 0.6.3 record (frozen at git tag v0.1.29): pin nimony 0.6.3 @ commit 4ba90a781b0b22d0821efaa153c129c37cef6143 (2026-11-12). pin decided: 2026-11-12 by Engineering. Momo verified it, and Raka verified it again. Wira gates the book scope. pin source build: official Nim 2.4.0 tarball, sha256 93a1e638289077b972b684e6e71cb11b2029602ccac4f8fd8dfa70f193fac7df. Never Homebrew Nim. samples ran through: nimony c. `nimony n` was not available at that pin and was out of scope. language
policy: one id/en pair per chapter. `en` is the manuscript of record and `id` is the mirror. A chapter cannot freeze
with one side missing. The heading rule is set 2026-11-12 by the owner's call. The `id.md` heading is the Indonesian
title of that chapter. A term that reads worse translated stays English. The `title:` frontmatter stays this file's
English title in both files, so the two editions pair by one name. Headings carry no hand-typed chapter number,
because the PDF takes it from the counter. reader: an experienced programmer who has never used Nimony. This is
not a learn-to-program book, and it is not a sequel to nim-id.

# Nimony Book Outline

This outline is the chapter sequence for a **standalone** book. Nothing in it assumes that the reader has read
nim-id, and no chapter can refer to nim-id as a prerequisite. The reader arrives able to program in some other
language. The book teaches Nimony on its own terms.

Ordering rule: a chapter can use only concepts introduced in the chapters listed as its prerequisites. Every
chapter carries the "Nim 2 delta" box where a Nim 2 habit actively misleads. The delta box is never the main path.

The **Job:** line of each chapter keeps its wording, because each chapter frontmatter copies that line.

## What this book is not

- Not a Nim 2 book with a new cover. Exceptions, closure iterators and `var T` indexing are gone or unimplemented, and
  macros survive only as compatibility surface. The book teaches the replacements, not the old forms.
- Not a compiler-internals book. NIF and the plugin model appear as *why the language behaves this way*, not as
  a tour of the passes.
- Not a second copy of `doc/language.md`. The book owns sequence and teaching order. The manual stays the
  reference.

## Part I — Orientation

### Chapter 1: What Nimony Is
- **Job:** Give the reader a working mental model — Nimony is the Nim 3 line, built on a NIF pipeline, with plugins instead of macros — so later rules read as design choices rather than surprises.
- **Prerequisites:** none
- **Nim 2 delta:** yes — Nimony is not a drop-in replacement.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/01-what-nimony-is/review.md).
- **Status (0.6.3 record):** frozen — draft 2026-11-12, tech_review Momo 2026-11-12, editorial_pass 2026-11-12

### Chapter 2: The Pinned Toolchain
- **Job:** Install the pinned release from its official archive, check the archive against the checksum in `tools/nimony-6.0.0.sha256`, compile and run a first program with `nimony c` and with `nimony n`, and say which backend each later sample uses.
- **Prerequisites:** 1
- **Nim 2 delta:** no
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/02-the-pinned-toolchain/review.md).
- **Status (0.6.3 record):** frozen — draft 2026-11-12, tech_review Momo 2026-11-12, editorial_pass 2026-11-12. `id.md` is written
  and dated in the same pass.

## Part II — The Core Language

### Chapter 3: Values, Names, and Mutability
- **Job:** Introduce `let`, `var`, `const`, lexical scope, and the fact that names are case-sensitive.
- **Prerequisites:** 2
- **Nim 2 delta:** yes — case sensitivity, and what `const` evaluates at.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/03-values-names-mutability/review.md).
- **Status (0.6.3 record):** frozen — draft 2026-11-12 (Aksara), tech_review Momo 2026-11-12: 11 claims, 6 PASS, 2 PASS as
  documented, 2 corrected, and 1 rewritten for scope. Editorial_pass 2026-11-12. `id.md` is written in the same pass.

### Chapter 4: Numbers, Types, and Conversion
- **Job:** Cover integers, floats, booleans, characters, ranges, and explicit conversion, including the fact that integer overflow wraps instead of raising.
- **Prerequisites:** 3
- **Nim 2 delta:** yes — overflow wraps, and there is no `OverflowDefect` rescue.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/04-numbers-types-conversion/review.md).
- **Status (0.6.3 record):** frozen — draft 2026-11-12 (Aksara), tech_review Momo 2026-11-12. Of 14 claims, 13 are PASS, three of
  them with citation fixes, and 1 is corrected, because `toInt`/`toFloat` exist only for `Rational[T]`. Editorial_pass 2026-11-12. `id.md`
  is written in the same pass, and `samples/04-numbers-types-conversion/numbers.nim` passes.

### Chapter 5: Strings
- **Job:** Treat `string` as an ordinary value with no null terminator: build, index, slice, and compare it, and know where `cstring` still appears.
- **Prerequisites:** 4
- **Nim 2 delta:** yes — no null terminator, so C-string habits break.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/05-strings/review.md).
- **Status (0.6.3 record):** frozen — draft 2026-11-12 (Aksara), tech_review Momo 2026-11-12 (18/18 hold), editorial_pass
  2026-11-12. `samples/05-strings/strings.nim` passes at the pin. Its review added the rune iterator (`std/unicode`, `runes`, `runeLen`) after the draft assumed
  that none existed.

### Chapter 6: Branching That Returns a Value
- **Job:** Use `if`, `case` and `when` as expressions, rely on exhaustive `case`, and label `break` because unlabelled `break` only leaves the innermost loop.
- **Prerequisites:** 4
- **Nim 2 delta:** yes — a labelled `break` is required to leave an outer loop. An `elif` after the `of` branches of a `case`
  is rejected, so nest an `if` in `else`.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/06-branching/review.md).
- **Status (0.6.3 record):** frozen 2026-11-12 — tech review by Momo 2026-11-12 (24 verdicts, 6 fixes applied), both editions
  written. `samples/06-branching/branching.nim` passes at the pin (`5/5`). One finding of record: a string `case` expression with no match **executes**
  the last `of` branch as its fallback. That is an unfixed defect, not a rule, and it is the reason the chapter
  requires `else` on every string `case` expression.

### Chapter 7: Loops and Ranges
- **Job:** Iterate ordinals with `for`, control repetition with `while` and `continue`, and prove a `range` only in the local form the compiler accepts.
- **Prerequisites:** 6
- **Nim 2 delta:** yes — a `range` proof must be visible where the value is used, written as two comparisons on a
  parameter. It does not travel into another routine (see the ERRATA watch list).
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/07-loops-ranges/review.md).
- **Status (0.6.3 record):** frozen 2026-11-12. `en.md` and `id.md` are written, 28 claims are probed at the pin, and `samples/07-loops-ranges/loops.nim` passes (`6/6` in
  the book verifier). Tech review by Momo 2026-11-12, editorial pass 2026-11-12. Review corrections: `countup`'s step is
  `Positive`. `countdown`'s step is an unconstrained ordinal. `n + 0` needs no new range proof, because the offset has to clear the
  guard's bound. Four findings of record. The loop variable is writable and moves the counter (observation only).
  A stored `0..3` slice is not loop-iterable. An `in 0..9` guard does not prove a `range` on a parameter, while two
  comparisons do. A negative `countdown` step climbs instead of descending. Correction 2026-11-13 (`ERRATA.md`): the
  inclusive-loop output block now shows the `a`, `b`, `c` printed before the assertion.

## Part III — Procedures and Data

### Chapter 8: Procedures, Parameters, and Results
- **Job:** Define `proc` and `func`, return through `result`, pass by `var` and `sink`, and use default and named arguments.
- **Prerequisites:** 7
- **Nim 2 delta:** no
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/08-procedures/review.md).
- **Status (0.6.3 record):** frozen — draft 2026-11-12 (Aksara), tech review Momo 2026-11-12 (27 of 30 claims held, one
  corrected, two narrowed), editorial pass 2026-11-12. `samples/08-procedures/procedures.nim` passes (`7/7`). Five findings of record in `ERRATA.md`. A default
  that names an earlier parameter dies in the backend with `[Bug] could not find symbol: x.0` (defect candidate, to file). The compiler can read
  an `out` parameter before the routine writes it, and the guide says it cannot. A `proc` that touches a module-level
  `var` is rejected as unsynchronized access. The two-argument command form reports `invalid indentation` where the guide predicts
  `too many arguments`. Named arguments are undocumented.

### Chapter 9: Overloading and UFCS
- **Job:** Resolve overload sets by argument type, call either form with method-call syntax, and know what is no longer overloadable (`var T` for `[]`).
- **Prerequisites:** 8
- **Nim 2 delta:** yes — `var T` indexing overloads are removed. Two checks carry the removal, not one. Resolution has
  no `var`-ness dimension, so a `var T`/`T` pair is one ambiguity. `validBorrowsFrom` decides where a `var` result can point.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/09-overloading-and-ufcs/review.md).
- **Status (0.6.3 record):** frozen 2026-11-12 — draft 2026-11-12 (Aksara), tech review Momo 2026-11-12. Of 23 claims, 21 held, 1
  is wrong as generalised, and 1 is right in substance with a wrong detail. No claim was left open. Editorial pass
  2026-11-12, 8/8 samples pass. `en.md` + `id.md`.

### Chapter 10: Arrays, Sequences, and Tuples
- **Job:** Choose between fixed-size `array`, growable `seq` and heterogeneous `tuple`, with their slicing and unpacking rules.
- **Prerequisites:** 8
- **Nim 2 delta:** no
- **Carries from 9:** the rule for a `var` accessor result. It needs a path it can borrow: a `var`/`out`/`lent` parameter,
  or indirection such as a `seq` field. An inline field of a by-value object is not a path. Chapter 9 owns the rule,
  and Chapter 10 points at it rather than restating it.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/10-arrays-sequences-tuples/review.md).
- **Status (0.6.3 record):** frozen 2026-11-12 — draft 2026-11-12 (Aksara), tech review Momo 2026-11-12. Of 32 claims, 27 held,
  and 2 are half held (the observable half only). 3 are wrong: `newSeq` wording, the mangled-suffix claim, and the
  21-line candidate count. No claim was left open. 13 text corrections applied, editorial pass 2026-11-12, `9/9`
  samples pass. `en.md` + `id.md`. Rulings of record in `ERRATA.md`. Different tuple field names are a documentation gap (`sigmatch.nim:2435`).
  `high` of an empty `seq` is `-1` by contract, so that candidate was dropped. No sequence concatenation is a watch row.
  A by-value `seq` parameter cannot be grown. That last one is a Nim 2 delta stated in the body, not as a delta box
  (Wira's call).

### Chapter 11: Objects, Enums, and Distinct Types
- **Job:** Model data with nominal `object` types, ordinal `enum` types and representation-sharing `distinct` types, and explain value copy at assignment.
- **Prerequisites:** 10
- **Nim 2 delta:** no — one inline box for `echo` and `$`. The outline flag stays "no".
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/11-objects-enums-distinct/review.md).
- **Status (0.6.3 record):** **FROZEN 2026-11-12.** `en.md` is final after 13 corrections from the tech review, `id.md` is written from
  that final text, and both are `frozen`. Verifier 10/10 at pin `4ba90a7`, with sample `samples/11-objects-enums-distinct/objects.nim`. Rulings of record in `ERRATA.md`. `echo`
  does not apply a user-defined `$`. The manual documents this (`doc/language.md:466-471`), and it becomes the chapter's one delta box.
  Enum values are not bounds-checked, which is a watch row (`contracts_fir.nim:2551-2569`). Object `==` is `lib/std/system.nim:463`, a documentation gap.
  Explicit ordinals need not ascend at the pin (`rv11`, a documentation gap). Further changes go to `ERRATA.md`, not to the
  chapter. Chapter 12 opens next. The borrow rule that it shares with 9, 10 and 14 is already in `ERRATA.md`.

### Chapter 12: Sum Types and Exhaustive `case`
- **Job:** Express alternatives as variants and match the discriminator with an exhaustive `case`, preferring that over sentinel fields and flags.
- **Prerequisites:** 11
- **Nim 2 delta:** yes — this is the shape that Nim 2 readers reach for `case` objects and inheritance to fake.
- **Proof gate (0.6.3 record):** **CLOSED 2026-11-12** (Momo, pin `4ba90a7`). A variant object with payload-carrying alternatives
  compiles and runs. Omitting a variant from `case` is rejected with `not all cases are covered; missing: {Triangle}`. One correction to the gate as first
  written. There is no `match` construct at the pin (no `Match` tag in `src/models/nimony_tags.nim`). The chapter therefore says `case`, and the
  chapter title changed with it. A `match` chapter waits on the syntax. The book does not promise it as "later".
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/12-sum-types-case/review.md).
- **Status (0.6.3 record):** **FROZEN 2026-11-12.** `en.md` is final after the tech review: 34 of 36 claims held. The two wrong
  numbers were the inactive-branch read printing `1.0` and `sizeof(Shape)` being `32`. `id.md` is written from that final text, and
  both are `frozen`. Verifier 11/11 at pin `4ba90a7`, with sample `samples/12-sum-types-case/sumtypes.nim`. Rulings of record in `ERRATA.md`. The union layout does not
  check the branch at runtime by design, and that stays a watch row. A name-spelled discriminator is
  constructor-only narrowness with a defective message (`doc/language.md:629-641` is the documentation gap). The `xelim` assertion is a
  missing diagnostic, filed as a low-priority defect candidate with repro `rv8`. The wrapped `illformed AST` line is message
  quality only and is not filed. Further changes go to `ERRATA.md`, not to the chapter.

## Part IV — Ownership and Failure

### Chapter 13: References, Pointers, and Explicit Nilability
- **Job:** Separate managed `ref` from raw `ptr`, write the nil-ability into the type (`nil ref T`), and dereference only after proving non-nil.
- **Prerequisites:** 12
- **Nim 2 delta:** yes — nilability is in the type, not a runtime surprise.
- **Proof gate (0.6.3 record):** **CLOSED 2026-11-12** (Momo, pin `4ba90a7`). `nil ref T` accepts `nil` and a not-nil `ref T`, and a dereference
  under `if x != nil` runs. An unguarded dereference is rejected with `cannot prove expression is not nil: x`. The probe also hit a companion rule that the
  chapter must teach. A module-level `var base: ref int` is rejected with "no default value (it contains a not-nil pointer)". The
  same declaration inside a proc is legal once a write reaches it first.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/13-references-pointers-nil/review.md).
- **Status (0.6.3 record):** **FROZEN 2026-11-13.** `en.md` is final after the tech review: 38 of 40 claims held. Claim 27 was the
  one wrong claim, and 28 needed scoping. `id.md` is written from that final text, and both are `frozen`. Verifier 12/12 at
  pin `4ba90a7` (`samples/13-references-pointers-nil/refs.nim`). The chapter's Allocation section was rewritten: `new` takes `out T` for any `T: ref`, so a not-nil local is
  a legal destination (`rv26`, `rv34`). Nullable-plus-guard is the sample's variant, not a requirement. Rulings of
  record in `ERRATA.md`: the `new` row is withdrawn as written, because the chapter was wrong and the compiler was right.
  Field narrowing and unanalysed globals are current limitations and are stated as such. The manual's `doc/lenientnils.md:92-98` example
  is a documentation defect: it is module-level and fails as `rv27`, while the same shape in a proc prints `42`.
  Reference equality is taught in one sentence with `src/nimony/magics.nim:64`. Further changes go to `ERRATA.md`, not to the chapter.

### Chapter 14: Ownership and Borrow Checking
- **Job:** Show who owns a value, which aliasing and escaping-borrow shapes the compiler rejects, and why `move` is not a checked operation at this pin.
- **Prerequisites:** 13
- **Nim 2 delta:** yes — the compiler rejects code that Nim 2 accepted.
- **Carries from 9:** `validBorrowsFrom` (`src/nimony/derefs.nim:258-314`) is where the `var`-result rule lives. Chapter 9 states the rule, and this chapter
  generalises it and cites the source.
- **Proof gate (0.6.3 record):** **PARTLY CLOSED 2026-11-12** (Momo, pin `4ba90a7`). Two rejections are proven verbatim: `mutable argument aliases with immutable parameter`, and `borrow of 'a' escapes the proc; it does not live long enough`.
  The first half of the gate failed as written: a use-after-move is **not** rejected. `let b = move(a)` compiles, and `a` reads
  as an empty string at runtime. The chapter teaches the two rules that exist, and it never teaches "the compiler
  catches use-after-move". Move-as-checked-operation stays open and is not promised.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/14-ownership-borrow/review.md).
- **Status (0.6.3 record):** **FROZEN 2026-11-13.** `en.md` is final after the tech review: 35 of 38 claims stood. Claims 10 and 35
  were narrowed, and 13 had a wrong note with a correct chapter text. `id.md` is written from that final text, and
  both are `frozen`. Verifier 13/13 at pin `4ba90a7` (`samples/14-ownership-borrow/ownership.nim`). Two content corrections landed. The aliasing rule is the four
  conditions of `passedByPointer` (`src/nimony/contracts_fir.nim:4340-4351`). It also covers the 24-byte `passByConstRef` branch (`src/nimony/sizeof.nim:282-288`, `:306-318`). The move half is scoped: `move` is
  never diagnosed, and `ensureMove` is (`not the last usage of:`, `src/hexer/duplifier.nim:1611`). Rulings of record in `ERRATA.md`. The manual's `doc/language.md:2507-2517` example is a
  documentation defect. `:2452-2462` is a message gap. Two watch rows follow: the inherited/variant blind spot at `:4328-4329`,
  and `ensureMove` refusing module-level names at `duplifier.nim:124-129`. The `sink` mechanism is not explained, only observed (`c06`, `rv39`,
  `rv40`). Further changes go to `ERRATA.md`, not to the chapter.

### Chapter 15: Errors as Values
- **Job:** Report failure with `ErrorCode`, `{.raises.}` and `except ErrorCode`, and explain why there is no exception object to catch.
- **Prerequisites:** 8, 13
- **Nim 2 delta:** yes — no `raise`/`try`/`except` exception hierarchy.
- **Proof gate (0.6.3 record):** **CLOSED 2026-11-12** (Momo, pin `4ba90a7`). An `ErrorCode`-returning proc, a `{.raises.}` proc, `except ErrorCode as e` and the no-raise
  path compile and run. A call to a `{.raises.}` proc outside `try` is rejected with `cannot call a routine marked as `.raises` outside of a `try`..`except` block`.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/15-errors-as-values/review.md).
- **Status (0.6.3 record):** frozen 2026-11-13 — draft 2026-11-13 (Aksara), tech_review Momo 2026-11-13: 42/42 claims stand, and
  no claim is open. It made two sentence-level corrections. The `porting.md` construction row is the Nim 2 column, and only
  row `:106` is wrong. The `ref`-arm escape has a cause in `emitDispatcher`. Editorial_pass 2026-11-13. `id.md` is written in the same
  pass, and sample `samples/15-errors-as-values/errors.nim` passes 14/14 at `4ba90a7`. Three ERRATA rows were added. The first is catch shape (a
  documentation defect, one row). The second is two bound `except ErrorCode as` arms (a compiler defect, repro `mc2`). The third is
  `canraise` (a defect candidate plus a documentation gap).

## Part V — Scale

### Chapter 16: Modules and Visibility
- **Job:** Split a program across files, mark what leaves a module with `*`, and import selectively.
- **Prerequisites:** 8
- **Nim 2 delta:** no
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/16-modules-visibility/review.md).
- **Status (0.6.3 record):** frozen 2026-11-13 — draft 2026-11-13 (Aksara), tech_review Momo 2026-11-13: 48 of 50 claims stand.
  #37 and #42 are corrected, and none are open. Editorial_pass 2026-11-13. `id.md` is written from that final
text. Sample `samples/16-modules-visibility/modules.nim` (four files under `support/`) passes 15/15 at `4ba90a7`. Two content corrections landed. An `export` operand that
is not a name spins the front end with no diagnostic (minimal repro `export 3`, not the path as such). The shared-global
check is syntactic, so "refused" holds for a direct write, and a `let` pointer to the global escapes it. Two prose
corrections. `.sync` is a real fourth route through a `var` parameter. Your own proc counts too. A one-sided `from` does
not settle an ambiguity while the other side is a plain import. ERRATA: import-in-a-proc is a documentation
defect, and the `export` operand is a compiler defect. The missing-module message is a gap, and the alias escape is a
watch row.

### Chapter 17: Generics and Concepts
- **Job:** Parameterize routines, types and constraints that are checked structurally, using concepts instead of implicit type-class generics.
- **Prerequisites:** 12, 16
- **Nim 2 delta:** yes — implicit generics through type classes are not available.
- **Proof gate (0.6.3 record):** **CLOSED 2026-11-12** (Momo, pin `4ba90a7`). A concept constrains a generic proc, and the conforming
  call runs. A non-conforming type is rejected with the type, the constraint and where it was declared (`NoAdd does not match constraint Addable (declared in …)`). Do
  not promise the `missing: proc …` detail for every failure, because this shape does not print it.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/17-generics-concepts/review.md).
- **Status (0.6.3 record):** **FROZEN 2026-11-13.** `en.md` is final after the tech review: 24 of 30 claims stood. Claims 4, 15, 18
  and 19 were corrected, and 17 and 24 were narrowed. The `[N]` sentence was rewritten. `id.md` is written from that
  final text, and both are `frozen`. Verifier 17/17 at pin `4ba90a7` (`samples/17-generics-concepts/generics.nim`, with 17 because Chapter 18's sample is already in
  the folder). Two content corrections landed. `Box(v: 3)` builds, so the field does tell `T`. The manual's `proc find[T](x: Findable[T]; elem: T)` is refused
  at its definition, not at the call. Rulings of record in `ERRATA.md`: `doc/language.md:4477-4499` (the `var T` restriction) and `:4472` (`process` is
  never declared) are documentation defects. A concept in a plain parameter position is a compiler defect (`src/nimony/sigmatch.nim:1825-1827`
  matches it on purpose, and `g24` asserts in the backend). `:4324` (`var Self`) is a watch row, because the qualifier is
  not enforced at satisfaction. Further changes go to `ERRATA.md`, not to the chapter.

### Chapter 18: Templates and Compile-Time Evaluation
- **Job:** Remove repetition with hygienic templates and evaluate work at compile time with `const`.
- **Prerequisites:** 17
- **Nim 2 delta:** yes — templates are the supported repetition tool. `macro` still compiles at this pin but is
  compatibility surface, not a technique that the book teaches.
- **Proof gate (0.6.3 record):** **CLOSED 2026-11-13** (Momo, pin `4ba90a7`). `const Nine = square(3)` folds to `9`. A `for` with an `if` folds to `30`, and
  recursion folds to `120`. `const Overflow = 127'i8 + 1'i8` is refused with `expression overflow at compile time`. The evaluator does not fold `.len` of a seq reached through a
  named `const`. Do not promise a bounds error for an out-of-range constant index, because it reports
  cannot-evaluate.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/18-templates-compiletime/review.md).
- **Status (0.6.3 record):** **FROZEN 2026-11-13.** `en.md` is final after the tech review: 42 of 45 claims stood. Claims 14 and 19
  were corrected, and 41 was narrowed. `id.md` is written from that final text, and both are `frozen`. Verifier 17/17 at
  pin `4ba90a7` (`samples/18-templates-compiletime/templates.nim`). Three prose passages changed with the verdict. `{.dirty.}` is inert without `{.feature: "untyped".}` and then injects in both
  directions (`semdecls.nim:1183`). `varargs[untyped]` is accepted and unreadable rather than refusing every use. A routine that is folded does
  run its effects, so a `writeFile` writes during compilation. Rulings of record in `ERRATA.md`: `doc/language.md:4566-4583` (the `untyped` block example)
  and `doc/porting.md:255-262` (the quoted bare-call message) are documentation defects. A `typed` template parameter is a compiler
  defect (`typedSlot(notDeclared)` builds, and `m21` is the repro), and `{.dirty.}` is a watch row. Further changes go to `ERRATA.md`, not to the
  chapter.

### Chapter 19: Plugins and the NIF Pipeline
- **Job:** Replace the macro habit with plugins that operate on NIF, and explain what NIF buys in incremental and parallel builds.
- **Prerequisites:** 18
- **Nim 2 delta:** yes — the design replaces macros with plugins. A `macro` that still compiles at this pin is
  compatibility surface, not the sanctioned route.
- **Proof gate (0.6.3 record):** **CLOSED 2026-11-12** (Momo, pin `4ba90a7`), both halves. A `typed` parameter receives semantically
  checked, lowered NIF. `a + 1` arrives as `(add (i 64)a.0.… 1)`, with the operand already resolved to a symbol that carries its type.
  The plugin's output replaces the call in the compiled program. An `untyped` parameter receives raw syntax before name
  resolution, so a node with an undeclared identifier compiles.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/19-plugins-nif/review.md).
- **Status (0.6.3 record):** **FROZEN 2026-11-13.** `en.md` is final after the tech review: 29 of 33 claims stood, three of those
  with a corrected citation, and four were corrected. `id.md` is written from that final text, and both are `frozen`.
  Verifier 18/18 at pin `4ba90a7` (`samples/19-plugins-nif/plugins.nim`). Four passages changed with the verdict. A for-loop plugin's variable is typed
  from the iterator's declared yield type, and the body is transformable when one is declared. The plugin
  executable lands in the running build's nimcache, not in the declaring module's. `errorTree` works nested inside a
  builder (the assert was `tagText` on a symbol). The arithmetic tags take a type node as slot 0, before the two
  operands. Rulings of record in `ERRATA.md`. `doc/plugins.md:8-20` (the for-loop row) and `doc/plugins.md:673-678` ("and nothing else") are documentation
  defects. The missing-plugin message is a gap row. The `.nim`-extension candidate is withdrawn, because `splitFile` strips
  it. Further changes go to `ERRATA.md`, not to the chapter.

## Part VI — Programs

### Chapter 20: The Standard Library You Can Rely On
- **Job:** Tour only the modules proven at the pin (`syncio`, `strutils`, sequence helpers from `system` and `sequtils`, `tables`, `sets`, `atomics`) and state the rule for using any other.
- **Prerequisites:** 16
- **Nim 2 delta:** yes — `std/strformat` and `std/re` are absent at the pin, and `&` is string-only. An atomic is an operation on a
  plain `var`, not a wrapper type. The editor changed this from "no" on 2026-11-13. The chapter's job is to say what
  a Nim 2 reader can rely on, and these three are exactly the habits that mislead.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/20-stdlib/review.md).
- **Status (0.6.3 record):** frozen 2026-11-13 — draft 2026-11-13 (Aksara), 65 claims probed at the pin, tech review by Momo the
  same day. 59 of the claims stood, 2 stood with a source-line fix, and 2 were narrowed. 2 paragraphs were
  rewritten, and no claim is open. Momo re-ran the verifier himself: `19/19 passed` at `4ba90a7`, and the sample output was 26
  lines byte-identical. Corrections in the text. Iteration order at the pin is insertion order (with the guide
  still silent on it). `Keyable` also requires `==`. `HashSet` wraps a table rather than being a `Table[T, bool]`. `std/json` reads through `tree{"a"}` not
  `[]`. The `echo` overload set is the module default, because a declared `write` overload is found. Atomics lower to
  `__atomic_*` builtins. `id.md` is written from the final text. ERRATA rows: the `strtabs` `See also`, the missing `json` section, and
  `getOrQuit`.

### Chapter 21: Files, Processes, and the Outside World
- **Job:** Read and write files, read arguments and environment, return exit codes, and run a subprocess.
- **Prerequisites:** 20
- **Nim 2 delta:** yes — at the pin `removeFile` is not in `std/os` any more but in `std/files`, and it takes a `Path`. `fileExists` still takes a
  `string`. `quit(msg)` writes to stdout where Nim 2.4.0 writes stderr. A Nim 2 file program compiles in half its lines.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/21-files-processes/review.md).
- **Status (0.6.3 record):** frozen 2026-11-13 — draft 2026-11-13 (Aksara), 52 claims probed at the pin, tech review by Momo the
  same day. 44 stood as written, 5 stood with a source-line fix, and 3 were narrowed. No claim is open. Momo
  re-ran the verifier himself: `20/20 passed` at `4ba90a7`, and the sample output was 16 lines byte-identical. Corrections in the
  text: `removeFile` still ignores a missing file, so the delta is the module and the type, not the tolerance. `quit(msg)` writes
  to stdout at the pin, while `doc/stdlib.md:232` and Nim 2.4.0 say stderr. `createTempFile` returns an open handle that the caller must close,
  and a path that the caller must remove. `execShellCmd` is the one routine that reports a launch failure as `-1`. The `execProcess`
  defaults are the Nim 2 defaults, so the cancelled ERRATA row was withdrawn rather than filed. `id.md` is written
  from the final text. ERRATA rows: the `open`-returns-`File` docstring, the missing `files` section in the guide, and
  `quit(msg)`'s stream.

### Chapter 22: The C Boundary
- **Job:** Bind a C function, map its types, and cross the `cstring` boundary deliberately.
- **Prerequisites:** 13, 20
- **Nim 2 delta:** yes — only a string literal converts to `cstring` (`toCString` for a `var`), and `$` for `cstring` comes from `std/strutils`.
  There is no `allocCStringArray`. `ptr`/`pointer`/`cstring` are non-null unless the type is written `nil cstring`.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/22-cinterop/review.md).
- **Status (0.6.3 record):** frozen 2026-11-13 — draft 2026-11-13 (Aksara), 48 claims probed at the pin, tech review by Momo the
  same day. 42 stood as written, 3 cited the wrong line, and 3 were corrected. No claim is open. Momo re-ran the
  verifier himself: `21/21 passed` at `4ba90a7`, and the sample output was 11 lines byte-identical. Corrections in the text: `header` is
  not what puts a prototype in front of C. Nimony writes one itself, and the header supplies the real declaration.
  The proof: `major` prints `0` with `<sys/types.h>`, and fails to link with an undefined `_major` without it. The `sizeof(struct stat)` failure is the C
  compiler's, with a header, and a link error without one. Declaring `array[2, cstring]` is refused before any assignment, and `isNil(slots[0])`
  fails the way `!= nil` does. `id.md` is written from the final text. ERRATA rows: the raw `cstring` literal gap and the
  conversion example at `doc/language.md:332-341` that the pin refuses. A watch row covers the callback `const` split (Nim 2 fails
  identically). Two findings shape the chapter. `cstring"…"` is a generalized literal and therefore raw (`cstring"a\nb"` is four
  bytes, `"a\nb"` is three, `p17`). A callback's `void*` parameters are emitted without C's `const`, so clang refuses `qsort`
  until the proc is cast through `pointer` (`p05`, `p11`).

### Chapter 23: Testing and the Sample Verifier
- **Job:** Write checks that run under the pin and use the book's sample verifier so a chapter's claims stay reproducible.
- **Prerequisites:** 20
- **Nim 2 delta:** yes — `assert` is in `std/assertions`, not `system`, and `doAssert` and `static:` are absent. `std/unittest` does not exist. A mutable global
  that a routine touches needs a `var`/`ptr` parameter, an `{.cast(assumeSync).}:` block, or a `{.feature: "assumeSync".}` module. Declaring the routine `{.sync.}` is
  not enough.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/23-testing/review.md).
- **Status (0.6.3 record):** **frozen 2026-11-13** (Momo's verdict in `chapters/23-testing/review.md`: 24 claims stand, four citations fixed, two text
  changes, and none open. Verifier `23/23`, four output lines byte-identical). Draft 2026-11-13 (Aksara), 30 claims
  probed at the pin. The findings that shape the chapter: `assert` needs `import std / [assertions]` because it is not in `system` (a01). A routine
  cannot touch a mutable module-level variable by name, and `{.sync.}` on the routine does not lift that. A `var`/`ptr`
  parameter or an `{.cast(assumeSync).}:` block does (b10, s1, s2). `nimony c -r` flattens a non-zero child exit to `1`, while the binary keeps
  the real code (e01). `{.assert: cond.}` works as a statement in a body, but only when the prover can discharge the claim. That
  is a third correction, 2026-11-13, after Momo's whole-book audit found `{.assert: x mod 2 == 0.}` failing `cannot prove assertion` in a body. It crashes
  the compiler only in the routine-pragma position (v2, v4), which is a compiler defect to file, not a
  documentation erratum. `id.md` is written from the final text.

### Chapter 24: Passive Procs and Concurrency
- **Job:** Suspend and resume work with passive procs, the single mechanism standing in for both async and threaded procedures, and state the scheduling limit instead of implying parallelism.
- **Prerequisites:** 14, 20
- **Nim 2 delta:** yes — no separate `async`/`thread` split.
- **Proof gate (0.6.3 record):** **CLOSED 2026-11-12 with a limit** (Momo, pin `4ba90a7`). Two `.passive` procs each start, call `suspend()` and run
  past it to their end. A third passive proc drives them with `delay`/`complete`, and the source has no `async` or `await`. **Not
  proven: interleaving.** `complete` runs a chain to completion on the default `trivialTick` scheduler, so A finishes before B
  starts. The chapter teaches suspension and resume and never promises concurrency. An interleaving claim waits on
  a `std/threadpool` `submit(delay(...))` sample.
- **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/24-passive-procs/review.md).
- **Status (0.6.3 record):** **frozen 2026-11-13** (Momo's verdict in `chapters/24-passive-procs/review.md`: 43 claims stand, 26 narrowed to "does not guarantee
  overlap", and none are open. Verifier `23/23`, ten output lines byte-identical). Draft 2026-11-13 (Aksara), 43
  claims probed at the pin. The findings that shape the chapter: `complete` on a coroutine that parks never returns
  (`p05`). A `delay()` with no following `suspend()` kills the compiler with a `cps.nim:269` assertion, while a bare `suspend()` is silently a
  synchronous transition (`p09`, `p10`). `delay` refuses both a `var` parameter and a callee that returns a value (`p14`,
  `p12`). Interleaving is the driver's decision, and two tasks that block do overlap, so the chapter says "no
  guarantee" rather than "never" (`e1`, `p20`). `id.md` is written from the final text. Corrections 2026-11-13 (`ERRATA.md`):
  the chain listing declares `var innerCont: Continuation`. The driver sketch is now the sample's own five lines, with the sample's own
  output.

## Back matter

- **Appendix A — Nim 2 to Nimony delta table:**
  - **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/a1-nim2-delta-table/{en,id}.md; no review.md).

  One consolidated table of everything removed or changed at the
  pin. Each row cites `doc/differences.md` or a Nimony source file. **FROZEN 2026-11-13** (0.6.3 record), `chapters/a1-nim2-delta-table/{en,id}.md`. It is assembled only from Chapters
  3-24, so it adds no claim of its own. Its rows still need the reviewer's check at 6.0.0. The rows that it deliberately omits are named in
  its last section.
- **Appendix B — Sample verification record:**
  - **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31. The 6.0.0 run is recorded in the appendix (two clean runs: `SUMMARY c 24/24`, `SUMMARY n 23/23 ... 1 exempt`); tech_review pending.
  - **Status (0.6.3 record):** FROZEN 2026-11-13 at tag v0.1.29, `chapters/a2-sample-verification-record/{en,id}.md` at that tag. It carried the `23/23 passed` run of 2026-11-13 verbatim and the chapter-to-sample map. The scope sentence added 2026-11-13 says that the gate proves one program per sample file, not every listing on the page.
  - **Job:** The exact command, pin, and output format that every chapter must reproduce.
- **Appendix C — Errata index:**
  - **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/a3-errata-index/{en,id}.md; no review.md).

  A pointer to `ERRATA.md`. **FROZEN 2026-11-13** (0.6.3 record), `chapters/a3-errata-index/{en,id}.md`. It
  restates the errata rule, the three parts of `ERRATA.md`, and the one filed upstream defect
  (`nim-lang/nimony#2985`, fix in `#2988`).
- **Appendix D — Sources and references:**
  - **Status:** drafting — re-pinned to nimony 6.0.0 on 2026-12-31; tech_review pending (0.6.3 record: tag v0.1.29, chapters/a4-sources/{en,id}.md; no review.md).

  The sources the book cites, in the form that its pages cite them.
  **FROZEN 2026-11-13** (0.6.3 record), `chapters/a4-sources/{en,id}.md`. It holds the citation address at the pin and the eight most-cited files inside the
  compiler tree, with their counts. It also names the host compiler and its role. It also lists the two upstream
  issue numbers, IEEE 754, the book's own record files, and the licences. It adds no claim about the compiler:
  every row restates a location that a chapter already cites. The file lists what an audit checked (paths and
  ranges exist) separately from what it did not (that the line supports the sentence).

The four appendices live under `chapters/aN-slug/` so that the bilingual staging in `tools/build-site.sh`
treats them like a chapter pair. They are listed under `book.appendices` in `_quarto.yml`, so the PDF letters
them A, B, C, D and never numbers them as chapters 25-28.

## Rules the outline enforces

1. One job per chapter. A chapter that needs a second job gets split, not stretched.
2. No chapter text refers to nim-id, and no chapter requires it.
3. Every compiler or language claim cites a Nimony source file or commit, and passes `tech_review`.
4. Every code sample compiles and runs at the pinned commit through both `nimony c -r` and `nimony n -r`. The one exemption is `samples/04-numbers-types-conversion/numbers.nim` under `nimony n`. The native backend stops there with an arkham assertion on the overflow expression. `tools/verify-samples.sh` lists the exemption in `NATIVE_EXEMPT`, with the same reason.
5. A term used with a special meaning is in `GLOSSARY.md` in the same handoff that introduces it. Retired Nim 2
   terms stay listed and marked.
6. A frozen chapter is never rewritten for a newer pin. The break goes to `ERRATA.md`. "Frozen" applies per edition. Each edition is frozen against its own pin. The 0.6.3 edition is kept at git tag `v0.1.29`. A re-pin starts a new edition. Its chapters are rewritten on `main` for the new pin, and the text of the previous edition stays readable at its tag.
7. Design intent is not pin behaviour. A chapter whose core job rests on a feature that was never demonstrated
   at `nimony_commit` stays `planned` and carries a **Proof gate** line. The gate closes only when Engineering
   records the run that proves it, with the verdict and date written into that line.
8. A gate that fails as written is rewritten to what the pin actually does, and the chapter's **Job** changes
   with it. A failed half is never dropped silently and never softened to "coming later". The failed half goes
   to `ERRATA.md` by name. Two gates failed in part on 2026-11-12 (`match`, use-after-move), and both are
   rewritten above.
9. Every sample is proven by `tools/verify-samples.sh` at the fixed install path (`$NIMONY_HOME`, default
   `~/.local/opt/nimony/6.0.0`), never by a toolchain under a temp directory.

## Open questions

1. **Coverage of compiler internals:** whether NIF gets a chapter of its own later. It is currently folded into
   Chapter 19 as motivation, not internals. Owner: Wira / Damar.
2. **`unittest` at the pin:** **closed 2026-11-13.** `lib/std/` carries no `unittest.nim`, and
   `import std / [unittest]` fails in the parser (probe `a09`, `b06`). Chapter 23 teaches an
   assert-and-exit-code harness.
3. **Stdlib surface:** the module list can only grow with a verified sample at the pin, never from Nim 2
   documentation.
4. **id/en pair:** the policy above follows nim-id's baseline. If the owner later wants English-only, that is a
   dated decision in this file, not a silent drift.
