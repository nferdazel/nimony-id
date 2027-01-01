# Chapter 12 review sheet — Sum Types and Exhaustive `case`

## Re-pin to nimony 6.0.0 (2026-12-31, status drafting, tech_review pending)

Pin: nimony 6.0.0, tag `v6.0.0`, commit `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`. Toolchain `~/.local/opt/nimony/6.0.0`.
Source lines were re-located in a clone of that tag (`~/.local/opt/nimony/src-6.0.0`); the archive `~/.local/opt/nimony/6.0.0`
ships no compiler sources. Probes ran with `nimony c -r`, each in its own directory. Each probe is labelled
`probes/ch12/<label>`; sources and raw output are in the appendix of this section. Nim 2 behaviour was re-run in a later
closing pass under Homebrew Nim 2.4.4 (`nim c -r --hints:off`); Nim 2.4.0 is not installed. The phase-1 probe sources were lost from scratch, so the ch12 probes were written again from
the book text (and from the 0.6.3 probe names where the text named them) and checked against it.

### Sample verification

`samples/12-sum-types-case/sumtypes.nim`, run in a scratch copy of `samples/`.

| Backend | Command | Exit | Output lines | Identical to book block |
| --- | --- | --- | --- | --- |
| c | `nimony c -r samples/12-sum-types-case/sumtypes.nim` | 0 | 19 | yes |
| n | `nimony n -r samples/12-sum-types-case/sumtypes.nim` | 0 | 19 | yes (identical to c) |

Output (19 lines, both backends):

```
circle(1.0)
rect(2.0x3.0)
tri(3.0,4.0,5.0)
3.141592653589793
6.0
6.0
boxy
0
4
0.0
0.0
2.0
99.0
Rectangle
true
Branch
2
a
6
```

### Probe pairs in en.md and id.md

Each `nim` block followed directly by an output block was compiled with `nimony c -r` and compared after normalizing the
user home, the lib path and the directory of parse errors. en.md: 30 pairs, 30 match. id.md: 30 pairs, 30 match. The two
files have the same code blocks in the same order (65 blocks each). Exit codes are in the appendix.

### Claim table

Verdicts: *Holds* = the 6.0.0 result matches the text; *Changed* = the text was rewritten to the 6.0.0 result; *New* = a claim
added for 6.0.0; *Carried* = a Nim 2 fact kept from the 0.6.3 edition, not re-measured; *Source reading* / *Doc reading* =
supported by the source or the manual, not by a probe.

| # | Claim in en.md (6.0.0 text) | 6.0.0 result | Evidence | Verdict |
| --- | --- | --- | --- | --- |
| 1 | A `case` section in an object declares the alternatives | builds | `doc/language.md:657-700`; sample | Holds |
| 2 | A `string` selector is rejected: `selector must be of an ordinal type` | exit 1, plain line | `string-selector`; `src/nimony/sem.nim:3829` | Holds |
| 3 | A holey enum selector is rejected with the same message | exit 1, plain line (no `illformed AST` wrapper) | `holey-selector`; `src/nimony/typeprops.nim:17-30`, `src/nimony/sem.nim:3828-3829` | Changed: the 0.6.3 wrapper is gone |
| 4 | The section must cover every value or end in `else` | declaration alone: `not all cases are covered; missing: {Triangle}` at (4, 5), no wrapper | `missing-branch`; `doc/language.md:692-693` | Changed: the 0.6.3 declaration wrapper is gone |
| 5 | A construction that names the missing alternative reports the message wrapped and escaped | `[Error] ... illformed AST inside case object: (err . "...missing\3A \7BTriangle\7D")` | `construct-missing`; `src/nimony/deferstmts.nim:38` | Holds (cite moved) |
| 6 | `else` in the section is accepted, and its fields belong to the other values | builds; `2.0` | `else-in-section` | Holds |
| 7 | One field name in two branches: `attempt to redeclare: radius` | exit 1, (8, 7) | `redeclare`; `src/nimony/sem.nim:3895` | Holds |
| 8 | `case bool` with no name: `':' or '=' expected, but got 'keyword of'` | exit 1; the line appears twice | `case-bool` | Holds (the duplicate line is new in the text) |
| 9 | The anonymous sum type's `else` is refused: `sum type case objects cannot have an else branch` | exit 1, plain line (no wrapper) | `anon-else`; `src/nimony/sem.nim:3668` | Changed: wrapper gone, cite moved from `sem.nim:3075` |
| 10 | A construction leaves the other alternatives' fields out; the left-out fields take their default | `0.0`, `0.0` | `construct-fields`; `doc/language.md:694-698` | Holds |
| 11 | `Shape(kind: Circle, width: 3.0)` is refused: `a case selecting discriminator 'kind' ...` | exit 1 at (12, 14) | `reject-conflict`; `src/nimony/sem.nim:5379-5380` | Holds (cite moved from `sem.nim:4559-4578`) |
| 12 | `Shape(kind: Circle, radius: 1.0, width: 3.0)` is refused: `cannot be initialized together` | exit 1 at (12, 14) | `reject-together`; `src/nimony/sem.nim:5366` | Holds |
| 13 | `Shape(radius: 1.0)` is refused: `cannot prove that it's safe ...` | exit 1 at (12, 14) | `reject-nodisc`; `src/nimony/sem.nim:5371` | Holds |
| 14 | A `const` discriminator (`Shape(kind: k, radius: 1.0)`) is refused with a false conflict line | builds; prints `1.0`, `1.0` | `const-disc` | **Changed: the 0.6.3 claim is broken at 6.0.0** |
| 15 | With no branch field, a runtime discriminator builds; branch fields start at defaults | prints `0.0`, `Rectangle` | `runtime-disc` | Holds |
| 16 | The `case` statement lists the alternatives (`area`); the expression form yields a value | the sample builds and prints `boxy` | `doc/language.md:1891-1986`, `doc/language.md:2203-2215`; sample | Holds |
| 17 | A missing enum member stops the build at the `case` head with the list | exit 1 at (4, 3), `missing: {Triangle}` | `case-missing`; `src/nimony/sem.nim:3209`, `:3920` | Holds |
| 18 | An `int` `case` without `else` gives `not all cases are covered`, with no list | exit 1 at (2, 3) | `int-case` | Holds |
| 19 | A duplicated label gives `value already handled` at the duplicate | exit 1 at (6, 6) | `dup-label` | Holds |
| 20 | A misspelled label gives `undeclared identifier: Cirlce`, then the missing list | exit 1; the list names `{Circle}` | `misspell` | Holds |
| 21 | `of Rectangle, Triangle:` and `of 0..3:` are legal | prints `poly`, `few` | `multi-label` | Holds |
| 22 | `else` is allowed when the enum is fully covered | prints `round` | `else-full` | Holds |
| 23 | A `bool` with `of true:` and `of false:` needs no `else` | prints `no` | `bool-case` | Holds |
| 24 | A `case` statement accepts a holey enum as selector | builds; prints `other` | `holey-case-stmt` | Holds |
| 25 | Reading a field of the inactive branch is not checked and returns storage | prints `1.0`, `0.0` | `no-check-read` | Holds |
| 26 | Writing the inactive field changes the shared storage; the discriminator is left alone | prints `99.0`, `Circle` | `write-inactive` | Holds |
| 27 | Assigning the discriminator on a `var` is legal and reinterprets the bytes | prints `3.0` | `kind-assign` | Holds |
| 28 | On a `let`, the discriminator assignment is refused: `cannot mutate expression s.kind` | exit 1 at (14, 2) | `let-kind`; `src/nimony/derefs.nim:1385` | Holds (cite moved) |
| 29 | `FieldDefect` appears nowhere in `lib/` or `src/` | one comment only, `src/arkham/risc/value.nim:749`; no raise | grep of `lib/` and `src/` | **Changed: the 0.6.3 claim is "nowhere"** |
| 30 | `sizeof(ShapeKind)` is 1 and `sizeof(Shape)` is 32 for the three-branch shape | `1`, `32` | `sizeof-3` | Holds |
| 31 | A two-branch shape of the same kind measures 24 | `24` | `sizeof-2` | Holds |
| 32 | A `case` with a bare value and a `for` loop that assigns `result` dies in `xelim` | exit 1: `xelim.nim(122, 3)` assertion, long dump, `[AssertionDefect]` | `xelim-crash`; `src/hexer/xelim.nim:122` | Changed: line 118 became 122, and the form is now stated exactly |
| 33 | A bare value in a routine without a result is refused: ``expression of type `int64` must be discarded`` | exit 1 at (4, 5) | `bare-value`; `src/nimony/sem.nim:762` | Changed: the 0.6.3 text did not state the routine form |
| 34 | A loop that only discards its value gives `type mismatch: got: void but wanted: int64` | exit 1 at (8, 12) | `loop-discard` | New |
| 35 | Assigning `result` in every branch builds (`1`, `3`) | prints `1`, `3` | `assign-builds` | Holds |
| 36 | A tree with a `seq` branch prints `2`, `a`, `6` | prints `2`, `a`, `6` | `tree`; `doc/language.md:700-716` | Holds |
| 37 | A `ref object` variant works with the same construction and `case` | prints `7`, `x` | `ref-variant` | Holds |
| 38 | A variable of the type with no construction takes the first branch | prints `Circle`, `0.0`, `0.0`, `Circle` | `default-value` | New |
| 39 | Without a discriminator, the branch names construct and match; the default is the first branch | prints `2.0`, `0.0` | `sum-decl`; `doc/differences.md:7` | New |
| 40 | A qualified branch name in a pattern is refused: `identifier expected for sum type branch name` | exit 1, four lines | `sum-qualified`; `src/nimony/sem.nim:3600` | New |
| 41 | Nim 2: reading the inactive branch raised `FieldDefect`; assigning the discriminator raised `FieldDefect` | Nim 2.4.4: `field 'width' is not accessible for type 'Shape' using 'kind = Circle' [FieldDefect]`; `assignment to discriminant changes object branch; compile with -d:nimOldCaseObjects for a transition period [FieldDefect]`, after a compile-time `Warning: Potential object case transition` at (8, 2); each exit 1 | closing-pass `n2_ch12_read.nim`, `n2_ch12_disc.nim` | Holds (Nim 2.4.4); the second message has a tail the box does not quote |
| 42 | The sample `sumtypes.nim` runs under `c` and `n` and prints the 19 lines of the book | exit 0 both; identical | sample verification above | Holds |

### Citations re-located (old → new)

About 25 doc or source citations were re-located, replaced or removed, and 46 references to phase-1 probe files (`c40.nim`,
`rv17.nim`, and so on, counted in the 0.6.3 text) were replaced by `probes/ch12/<label>`. Two source citations could not be
kept as written, because the code they named changed: the `const` restriction (`sem.nim:4601-4612`) is gone, and the
`checkExhaustiveness` call that the 0.6.3 text placed for the object section is now only the `case` path (see below).
The Nim 2 facts (row 41) have no source citation; they were re-measured under Nim 2.4.4 in the closing pass instead.

| Old citation (0.6.3 text) | New citation (6.0.0) | Note |
| --- | --- | --- |
| `doc/language.md:592-655` (case section) | `doc/language.md:657-700` | |
| `src/nimony/sem.nim:3207` (selector) | `src/nimony/sem.nim:3828-3829` | |
| `src/nimony/typeprops.nim:17-33` (ordinal test) | `src/nimony/typeprops.nim:17-30` | |
| `doc/language.md:627` (cover or `else`) | `doc/language.md:692-693` | |
| `src/nimony/sem.nim:4705` (constructor meets the error node) | `src/nimony/deferstmts.nim:38` | |
| `src/nimony/sem.nim:3075` (sum type `else`) | `src/nimony/sem.nim:3668` | |
| `doc/language.md:629-641` (construction) | `doc/language.md:694-698` | |
| `src/nimony/sem.nim:4559-4578` (three rejections) | `src/nimony/sem.nim:5366-5380` | |
| `src/nimony/sem.nim:4601-4612` (literal-only discriminator) | removed | The restriction is gone at 6.0.0 |
| `doc/language.md:1776-1840` (case statement) | `doc/language.md:1891-1986` | |
| `doc/language.md:2086-2100` (case expression) | `doc/language.md:2203-2215` | |
| `src/nimony/sem.nim:2699-2748` (`checkExhaustiveness`) | `src/nimony/sem.nim:3209`; called from `semCaseImpl` at `:3920` | |
| `src/nimony/sem.nim:3290` (one call for the object section too) | removed | The object section reports through an error node (`src/nimony/deferstmts.nim:38`) |
| `doc/language.md:635-655` (nested variants) | `doc/language.md:700-716` | |
| `src/nimony/sem.nim` (`FieldDefect` "nowhere") | `src/arkham/risc/value.nim:749` (one comment) | |
| `xelim.nim(118, 3)` | `src/hexer/xelim.nim:122` | |
| `rv12.nim` (bare value message) | `probes/ch12/bare-value` and `probes/ch12/loop-discard` | Routine form stated |
| `c36.nim` (let assignment) | `src/nimony/derefs.nim:1385` | Mechanism cited |
| `doc/differences.md:7` | cited again for the sum type section | Not in 0.6.3 |
| 46 probe-file references (`cNN.nim`, `rvNN.nim`, `rN.nim`, `nim2/n1.nim`, `nim2/n2.nim` kept for the Nim 2 box) | `probes/ch12/<label>` | Nim 2 files stay as names only |

### Claims changed or removed

1. The named `const` discriminator was refused, with a false conflict line. At 6.0.0 it builds (row 14). The section and the
   checks were rewritten, and the `sem.nim:4601-4612` cite was removed.
2. The holey selector and the anonymous sum type's `else` lost their `illformed AST` wrapper. The declaration of a missing
   alternative lost its wrapper too. The construction still shows the wrapper (rows 3, 4, 5, 9).
3. The bare-value and `for` form: the 0.6.3 text said the bare value is refused with the `int64` message and that the `for`
   crashed. At 6.0.0 the crash needs a value-returning routine whose loop assigns `result`. A void routine and a loop that only
   discards its value both give clean messages (rows 32-34).
4. `FieldDefect` no longer "appears nowhere": it appears in one comment (row 29).
5. The `xelim` line moved from 118 to 122, and the crash output is now a long dump (row 32).
6. The `case bool` message is printed twice at 6.0.0. The text says so (row 8).
7. The `checkExhaustiveness` call placement changed (see the citation table). The object section reports through an error node.
8. Added: the default value of the discriminated `Shape` (row 38), the discriminator-less sum type section (rows 39-40), and
   the loop-discard form (row 34).
9. The Samples section shows `nimony c -r` and `nimony n -r`. The `verify-samples.sh` lines and the dated toolchain path were
   removed. This worker did not run `tools/verify-samples.sh`, and the closing pass did not either: the script writes
   into the repository, which the brief forbids. The sample itself was run under both backends (sample verification above).
10. The dated "Chapter checklist" line and its heading were removed, as the brief asked (see open item 1).
11. The `echo` blocks now start with `import std/syncio`, which 6.0.0 requires.

### Open items for the human tech review

1. **Template conflict.** `CHAPTER_TEMPLATE.md` (lines 41-46 and 106-116) keeps the dated checklist line and its heading in
   the source. The brief asked for both to be removed. This draft follows the brief. The owner should decide.
2. **ERRATA.md rows that now disagree with the 6.0.0 probes (not edited here).**
   - Row 68 and row 151 say the bare value with a `for` loop gives a clean diagnostic at 6.0.0 and that the `xelim` assertion is
     gone. The probe form in this chapter (a value-returning routine whose loop assigns `result`, `probes/ch12/xelim-crash`)
     still crashes at 6.0.0. The clean result comes from the void form and the discard-loop form (rows 33-34 above). The ERRATA
     owner should check which form row 68 and row 151 used.
   - Row 67 and row 150 say the `const` discriminator is accepted and prints `1.0`. That matches row 14 of this review.
   - Row 226 says the named `const` discriminator is refused "when a branch field is named". That is no longer true at 6.0.0.
   - Row 227 keeps the `xelim` assertion as a defect candidate at `xelim.nim(118, 3)`. The line is now 122 and the form is
     stated in the chapter.
   - Row 225 says the inactive-branch read and write are not checked. That still holds at 6.0.0 (rows 25-27 above).
   - Row 194 is about `match`. Nothing in the chapter depends on it.
3. **Nim 2 facts re-measured under Nim 2.4.4 (closing pass).** Both hold (row 41). The read message matches the box
   word for word. The discriminator message matches up to `changes object branch`; Nim 2.4.4 adds `; compile with
   -d:nimOldCaseObjects for a transition period` and a compile-time `CaseTransition` warning. Nim 2.4.0 is not
   installed, so the `nim2/n1.nim`, `nim2/n2.nim` runs on 2.4.0 were not repeated. **Prose note for the owner:** en.md
   lines 820-821 say these facts "were not re-measured at 6.0.0, because no Nim 2 host compiler is installed". That is
   now false. The prose was not changed here.
4. **Is a `const` discriminator intended?** At 6.0.0 it builds, and the value follows the constant. The text now teaches that as
   the behaviour at this pin. The reviewer should decide whether the manual should say so, since `doc/language.md:692-694` does
   not mention it.
5. **Long compiler dump.** The `xelim` example prints about eleven lines, including the internal IR. The reviewer should decide
   whether the chapter keeps it, shortens it to the first line, or drops it.
6. **An unlisted crash.** A qualified-looking branch in a sum type, `of Circle.x:` in the discriminator-less form, crashes the
   compiler with an assertion at `src/lib/nifcore.nim:1294` (`c.rem != 0`). It is not in the chapter. It is a candidate for
   the ERRATA owner.
7. **Dropped claim, now re-probed.** The 0.6.3 sentence "an `else` is not needed to trigger it: `of false` does the same
   (rv8.nim)" holds at 6.0.0. Closing-pass probe `of-false` (the `xelim-crash` source with `else:` replaced by
   `of false:`) exits 1 with ``xelim.nim(122, 3) `result.typeKind != AutoT` cannot compute type of: (expr (for ...``
   and `[AssertionDefect]`, the same as `xelim-crash` (`src/hexer/xelim.nim:122` is that `assert`). The sentence can
   return to the chapter if the owner wants it.
8. **Indonesian edition.** `id.md` is a first pass with the same code blocks as en.md. The Nim 2 box and the new section need a
   glossary check in the editorial pass.
9. **Glossary.** The `glossary_added` terms (`sum type`, `discriminator`, `exhaustive case`) are unchanged. `GLOSSARY.md` was not
   edited.

### Probe sources and raw output

Each probe was compiled with `nimony c -r <file>` inside `probes/ch12/<label>/`. The file name is the label with `.nim`.
Sources are the book's own code blocks where the book has a pair; otherwise they are the probe text used for the prose. The
probe `xelim-crash` prints a long dump, which is kept here as raw output.

#### probes/ch12/string-selector/string-selector.nim — exit 1

```nim
string-selector.nim(3, 5) Error: selector must be of an ordinal type
```

```
string-selector.nim(3, 5) Error: selector must be of an ordinal type
```

#### probes/ch12/holey-selector/holey-selector.nim — exit 1

```nim
holey-selector.nim(5, 5) Error: selector must be of an ordinal type
```

```
holey-selector.nim(5, 5) Error: selector must be of an ordinal type
```

#### probes/ch12/missing-branch/missing-branch.nim — exit 1

```nim
missing-branch.nim(4, 5) Error: not all cases are covered; missing: {Triangle}
```

```
missing-branch.nim(4, 5) Error: not all cases are covered; missing: {Triangle}
```

#### probes/ch12/construct-missing/construct-missing.nim — exit 1

```nim
[Error] construct-missing.nim(4, 5) illformed AST inside case object: (err . "not all cases are covered; missing\3A \7BTriangle\7D")
```

```
[Error] construct-missing.nim(4, 5) illformed AST inside case object: (err . "not all cases are covered; missing\3A \7BTriangle\7D")
```

#### probes/ch12/else-in-section/else-in-section.nim — exit 0

```nim
2.0
```

```
2.0
```

#### probes/ch12/redeclare/redeclare.nim — exit 1

```nim
redeclare.nim(8, 7) Error: attempt to redeclare: radius
```

```
redeclare.nim(8, 7) Error: attempt to redeclare: radius
```

#### probes/ch12/case-bool/case-bool.nim — exit 1

```nim
case-bool.nim(4, 5) Error: ':' or '=' expected, but got 'keyword of'
case-bool.nim(4, 5) Error: ':' or '=' expected, but got 'keyword of'
```

```
case-bool.nim(4, 5) Error: ':' or '=' expected, but got 'keyword of'
case-bool.nim(4, 5) Error: ':' or '=' expected, but got 'keyword of'
```

#### probes/ch12/anon-else/anon-else.nim — exit 1

```nim
anon-else.nim(6, 5) Error: sum type case objects cannot have an else branch
```

```
anon-else.nim(6, 5) Error: sum type case objects cannot have an else branch
```

#### probes/ch12/construct-fields/construct-fields.nim — exit 0

```nim
0.0
0.0
```

```
0.0
0.0
```

#### probes/ch12/reject-conflict/reject-conflict.nim — exit 1

```nim
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
let s = Shape(kind: Circle, width: 3.0)
```

```
reject-conflict.nim(12, 14) Error: a case selecting discriminator 'kind' with value 'Circle' appears in the object construction, but the field(s) 'width' are in conflict with this value.
```

#### probes/ch12/reject-together/reject-together.nim — exit 1

```nim
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
let s = Shape(kind: Circle, radius: 1.0, width: 3.0)
```

```
reject-together.nim(12, 14) Error: The fields 'radius' and 'width' cannot be initialized together, because they are from conflicting branches in the case object.
```

#### probes/ch12/reject-nodisc/reject-nodisc.nim — exit 1

```nim
type
  ShapeKind = enum
    Circle, Rectangle, Triangle
  Shape = object
    case kind: ShapeKind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
    of Triangle:
      a, b, c: float
let s = Shape(radius: 1.0)
```

```
reject-nodisc.nim(12, 14) Error: cannot prove that it's safe to initialize 'radius' with the runtime value for the discriminator 'kind'.
```

#### probes/ch12/const-disc/const-disc.nim — exit 0

```nim
1.0
1.0
```

```
1.0
1.0
```

#### probes/ch12/runtime-disc/runtime-disc.nim — exit 0

```nim
0.0
Rectangle
```

```
0.0
Rectangle
```

#### probes/ch12/case-missing/case-missing.nim — exit 1

```nim
case-missing.nim(4, 3) Error: not all cases are covered; missing: {Triangle}
```

```
case-missing.nim(4, 3) Error: not all cases are covered; missing: {Triangle}
```

#### probes/ch12/int-case/int-case.nim — exit 1

```nim
proc f(n: int): int =
  case n
  of 1: 10
  of 2: 20
```

```
int-case.nim(2, 3) Error: not all cases are covered
```

#### probes/ch12/dup-label/dup-label.nim — exit 1

```nim
type
  ShapeKind = enum Circle, Rectangle, Triangle
proc name(k: ShapeKind): string =
  case k
  of Circle: "a"
  of Circle: "b"
  of Rectangle: "c"
  of Triangle: "d"
```

```
dup-label.nim(6, 6) Error: value already handled
```

#### probes/ch12/misspell/misspell.nim — exit 1

```nim
misspell.nim(5, 6) Error: undeclared identifier: Cirlce
misspell.nim(4, 3) Error: not all cases are covered; missing: {Circle}
```

```
misspell.nim(5, 6) Error: undeclared identifier: Cirlce
misspell.nim(4, 3) Error: not all cases are covered; missing: {Circle}
```

#### probes/ch12/multi-label/multi-label.nim — exit 0

```nim
poly
few
```

```
poly
few
```

#### probes/ch12/else-full/else-full.nim — exit 0

```nim
round
```

```
round
```

#### probes/ch12/bool-case/bool-case.nim — exit 0

```nim
no
```

```
no
```

#### probes/ch12/holey-case-stmt/holey-case-stmt.nim — exit 0

```nim
other
```

```
other
```

#### probes/ch12/no-check-read/no-check-read.nim — exit 0

```nim
1.0
0.0
```

```
1.0
0.0
```

#### probes/ch12/write-inactive/write-inactive.nim — exit 0

```nim
99.0
Circle
```

```
99.0
Circle
```

#### probes/ch12/kind-assign/kind-assign.nim — exit 0

```nim
3.0
```

```
3.0
```

#### probes/ch12/let-kind/let-kind.nim — exit 1

```nim
let-kind.nim(14, 2) Error: cannot mutate expression s.kind
```

```
let-kind.nim(14, 2) Error: cannot mutate expression s.kind
```

#### probes/ch12/sizeof-3/sizeof-3.nim — exit 0

```nim
1
32
```

```
1
32
```

#### probes/ch12/sizeof-2/sizeof-2.nim — exit 0

```nim
import std/syncio
type
  K = enum Circle, Rectangle
  Shape2 = object
    case kind: K
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
echo sizeof(Shape2)
```

```
24
```

#### probes/ch12/xelim-crash/xelim-crash.nim — exit 1

```nim
proc f(b: bool): int =
  case b
  of true:
    1
  else:
    for i in 0..2:
      result = result + 1
```

```
assertions.nim(38)       raiseAssert
Error: unhandled exception: xelim.nim(122, 3) `result.typeKind != AutoT` cannot compute type of: (expr
 (for
  (infix \2E..0.Ibdympw.xel2kdowa1 0 2)
  (unpackflat
   (let :i.0 . .
    (i 64).))
  (stmts
   (asgn result.0
    (add
     (i 64)result.0 1))))) [AssertionDefect]
```

#### probes/ch12/bare-value/bare-value.nim — exit 1

```nim
bare-value.nim(4, 5) Error: expression of type `int64` must be discarded
```

```
bare-value.nim(4, 5) Error: expression of type `int64` must be discarded
```

#### probes/ch12/assign-builds/assign-builds.nim — exit 0

```nim
1
3
```

```
1
3
```

#### probes/ch12/tree/tree.nim — exit 0

```nim
2
a
6
```

```
2
a
6
```

#### probes/ch12/ref-variant/ref-variant.nim — exit 0

```nim
7
x
```

```
7
x
```

#### probes/ch12/default-value/default-value.nim — exit 0

```nim
Circle
0.0
0.0
Circle
```

```
Circle
0.0
0.0
Circle
```

#### probes/ch12/sum-decl/sum-decl.nim — exit 0

```nim
2.0
0.0
```

```
2.0
0.0
```

#### probes/ch12/sum-qualified/sum-qualified.nim — exit 1

```nim
sum-qualified.nim(11, 16) Error: identifier expected for sum type branch name
sum-qualified.nim(12, 3) Trace: instantiation from here
sum-qualified.nim(12, 8) Error: undeclared identifier: r
sum-qualified.nim(10, 1) Error: not all cases are covered; missing: {Circle}
```

```
sum-qualified.nim(11, 16) Error: identifier expected for sum type branch name
sum-qualified.nim(12, 3) Trace: instantiation from here
sum-qualified.nim(12, 8) Error: undeclared identifier: r
sum-qualified.nim(10, 1) Error: not all cases are covered; missing: {Circle}
```

#### probes/ch12/loop-discard/loop-discard.nim — exit 1

```nim
loop-discard.nim(8, 12) Error: type mismatch: got: void but wanted: int64
```

```
loop-discard.nim(8, 12) Error: type mismatch: got: void but wanted: int64
```

---

## Edisi 0.6.3 (tag v0.1.29)

Draft: `chapters/12-sum-types-case/en.md` (`status: drafting`).
Sample: `samples/12-sum-types-case/sumtypes.nim`.
Toolchain: `~/.local/opt/nimony/4ba90a7`, pin `4ba90a781b0b22d0821efaa153c129c37cef6143` (nimony 0.6.3).
Verifier: `./tools/verify-samples.sh` → `SUMMARY 11/11 passed, 0 failed`, exit 0.

Each claim below is what the chapter teaches. The probe is the file in
`probes/ch12/`, run with
`$NIMONY_HOME/bin/nimony c -r <file>`; output is pasted raw, trimmed to the lines that matter. Files under
`ch12-probes/nim2/` are the same shapes compiled with the host compiler `~/.local/opt/nim-2.4.0`, used only
where the chapter claims a Nim 2 difference.

Every claim you verify replaces a row with `held` or `wrong, because …`; do not rewrite the rows I cite.

| # | Claim in the chapter | Probe | Raw output at the pin | Source in chapter |
| --- | --- | --- | --- | --- |
| 1 | A `case` section inside an object declares alternatives; each branch owns its fields. | `c1.nim` | `12.566370614359172` / `12.0` / `Circle` / `2.0`, exit 0 | §The shape of a variant; `doc/language.md:592-655` |
| 2 | The discriminator must be an ordinal type; a `string` selector is rejected. | `c40.nim` | `c40.nim(4, 5) Error: selector must be of an ordinal type`, exit 1 | §The shape of a variant; `src/nimony/sem.nim:3207` |
| 3 | A holey enum cannot be a discriminator. | `c38.nim` | `[Error] c38.nim(8, 5) illformed AST inside object: (err . "selector must be of an ordinal type")`, exit 1 | §The shape of a variant |
| 4 | The `case` section must cover every value or end in `else`; a missing member is a build error, reported wrapped and escaped. | `c2.nim` | `[Error] c2.nim(5, 5) illformed AST inside case object: (err . "not all cases are covered; missing\3A \7BTriangle\7D")`, exit 1 | §The shape of a variant; `doc/language.md:627` |
| 5 | `else` is accepted in the section and covers the remaining values; its fields are constructible. | `c3.nim`, `c17.nim` | `c3`: `24`, exit 0. `c17`: `1.5` / `x` / `24`, exit 0 | §The shape of a variant |
| 6 | One field name may not appear in two branches. | `c24.nim` | `c24.nim(9, 7) Error: attempt to redeclare: radius` + `c24.nim(12, 11) Error: expected key/value pair in object constructor`, exit 1 | §The shape of a variant |
| 7 | The discriminator must be named; `case bool` without a name is a parse error. | `c30.nim` | `c30.nim(5, 5) Error: ':' or '=' expected, but got 'keyword of'`, exit 1 | §The shape of a variant |
| 8 | Construction names the discriminator and the active branch's fields; the rest default. | `c10.nim`, `c35.nim` | `c10`: `Circle` / `0.0` / `0.0`, exit 0. `c35`: `2.0`, exit 0 | §Constructing a variant; `doc/language.md:629-641` |
| 9 | A field from another branch, with a literal discriminator, is rejected with the "in conflict" message. | `c4.nim` | `c4.nim(11, 14) Error: a case selecting discriminator 'kind' with value 'Circle' appears in the object construction, but the field(s) 'width' are in conflict with this value.`, exit 1 | §Constructing a variant; `sem.nim:4570-4578` |
| 10 | Two branches' fields together are rejected. | `c5.nim` | `c5.nim(11, 14) Error: The fields 'radius' and 'width' cannot be initialized together, because they are from conflicting branches in the case object.`, exit 1 | §Constructing a variant; `sem.nim:4559` |
| 11 | Omitting the discriminator while naming a branch field is rejected. | `c51.nim` | `c51.nim(11, 14) Error: cannot prove that it's safe to initialize 'radius' with the runtime value for the discriminator 'kind'.`, exit 1 | §Constructing a variant; `sem.nim:4564-4568` |
| 12 | A discriminator held in a `const` or `let` is refused even when the value is right, and the message names the variable. | `c29.nim`, `c49.nim` | `c29.nim(12, 14) Error: a case selecting discriminator 'kind' with value 'k' appears in the object construction, but the field(s) 'radius' are in conflict with this value.`, exit 1; `c49` identical with `'width'` | §Constructing a variant |
| 13 | A qualified literal discriminator is accepted. | `c50.nim` | `Circle`, exit 0 | §Constructing a variant |
| 14 | With no branch field, a runtime discriminator is allowed. | `c31.nim` | `Circle` / `0.0`, exit 0 | §Constructing a variant |
| 15 | A `case` statement over an enum must be exhaustive; the message names the missing members. | `c13.nim` | `c13.nim(14, 3) Error: not all cases are covered; missing: {Triangle}`, exit 1 | §What the compiler checks; `sem.nim:2699-2748` |
| 16 | The check also runs on the `case` expression form. | `c55.nim` | `c55.nim(3, 3) Error: not all cases are covered`, exit 1 | §What the compiler checks |
| 17 | A non-enum selector gets the message with no missing list. | `c55.nim`, `c19.nim` | `c55` above; `c19.nim(4, 5) Error: not all cases are covered`, exit 1 | §What the compiler checks |
| 18 | A duplicated label is `value already handled`, reported at the duplicate. | `c57.nim`, `c37.nim` | `c57.nim(8, 6) Error: value already handled`, exit 1; `c37` also `missing: {Circle2}` | §What the compiler checks |
| 19 | A misspelled label is `undeclared identifier`, followed by the missing list. | `c59.nim` | `c59.nim(13, 6) Error: undeclared identifier: Cirlce` + `c59.nim(12, 3) Error: not all cases are covered; missing: {Circle}`, exit 1 | §What the compiler checks |
| 20 | One `of` may name several values, and a range is legal on an ordinal selector. | `c16.nim`, `c62.nim` | `c16`: `2.0` / `24`, exit 0. `c62`: `low` / `mid` / `high`, exit 0 | §What the compiler checks |
| 21 | `else` is allowed on a fully covered enum. | `c28.nim` | `circle`, exit 0 | §What the compiler checks |
| 22 | A `bool` has two values, so `of true` / `of false` need no `else`. | `c54.nim` | `yes`, exit 0 | §What the compiler checks |
| 23 | `case` accepts a holey enum as a selector even though such a type cannot be a discriminator. | `c39.nim`, `c56.nim` | `c39`: `number`, exit 0. `c56`: `wordish`, exit 0 | §What the compiler checks |
| 24 | A `discard` branch is legal. | `c58.nim` | `2.0`, exit 0 (Circle branch discarded) | §What the compiler checks |
| 25 | Reading a field of the inactive branch compiles and returns the shared storage; no runtime check. | `c7.nim` | `Circle` / `1.0` / `0.0`, exit 0 | §What the compiler does not check |
| 26 | Writing a field of the inactive branch compiles and leaves the discriminator alone. | `c8.nim` | `99.0` / `Circle`, exit 0 | §What the compiler does not check |
| 27 | Assigning the discriminator is legal on a `var` and reinterprets the old storage. | `c9.nim`, `c42.nim` | `c9`: `Rectangle` / `3.0` / `3.0`. `c42`: `Rectangle` / `1.0` / `1.0`, both exit 0 | §What the compiler does not check |
| 28 | On a `let`, the discriminator is not mutable. | `c36.nim` | `c36.nim(12, 2) Error: cannot mutate expression s.kind`, exit 1 | §What the compiler does not check |
| 29 | `sizeof` is one byte for a three-value enum plus the largest branch: `1` and `24`. | `c44.nim` | `1` / `24` / `8`, exit 0 | §What the compiler does not check |
| 30 | `==` between two values of the same variant type compares field by field. | `c22.nim` | `true` / `false`, exit 0 | §Samples; Chapter 11 (`lib/std/system.nim:463`) |
| 31 | A `$` is needed to print a variant. | `c26.nim` | `rect(2.0x3.0)`, exit 0 | §Samples; Chapter 11 |
| 32 | A variant is a value: assignment copies it, and a whole-value assignment replaces the branch. | `c11.nim`, `c61.nim` | `c11`: `1.0` / `99.0` / `Rectangle`, exit 0. `c61`: `Rectangle` / `3.0` / `4.0`, exit 0 | §Constructing a variant |
| 33 | A branch may hold a `seq` of the same type; the recursive walk builds and runs. | `c12.nim`, `c45.nim` | `c12`: `2` / `a` / `6`, exit 0. `c45`: `1` / `1`, exit 0 | §Nested variants |
| 34 | A `ref object` variant is constructed and matched the same way. | `c25.nim` | `Circle` / `1.5`, exit 0 | §Nested variants |
| 35 | A bare-value `of` branch plus an `else` branch holding a `for` loop crashes the compiler; writing `result =` in every branch builds. | `r2.nim`, `r3.nim`, `c46.nim`, `c47.nim` | `r2`: `Error: unhandled exception: xelim.nim(118, 3) \`result.typeKind != AutoT\` cannot compute type of: (expr (for …))`, exit 1. `r3`: `3`, exit 0 | §Nested variants; ERRATA candidate 3 |
| 36 | Nim 2 raises `FieldDefect` on a wrong-branch read and on a discriminator assignment, and accepts a `const` discriminator. | `nim2/n1.nim`, `n2.nim`, `n4.nim` (nim 2.4.0) | `n1`: `Error: unhandled exception: field 'width' is not accessible for type 'Shape' using 'kind = Circle' [FieldDefect]`. `n2`: `assignment to discriminant changes object branch … [FieldDefect]`. `n4`: `1.0`, exit 0 | Nim 2 delta box |

Sample output: 19 lines, identical to the block in `en.md` under §Samples, produced by
`nimony c -r samples/12-sum-types-case/sumtypes.nim` at the pin.

## Questions for the reviewer

**A. No runtime branch check (claims 25-27).** At the pin, reading or writing a field of the inactive branch
compiles and touches the shared storage, and assigning the discriminator reinterprets it; Nim 2 raised
`FieldDefect` on all three. Is the absence intended at this pin, or a defect? I could only prove absence by
grep — there is no `FieldDefect` symbol anywhere under `lib/` or `src/` — and a negative grep is the weakest
evidence in this sheet. If a source line states the policy, name it and I will cite it instead. If it is
intended, check that the chapter's wording (a guard you write, not one the compiler gives you) is right.

**B. The `const` discriminator (claim 12).** `const k = Circle; Shape(kind: k, radius: 1.0)` is refused with
the "in conflict" message, although nothing conflicts; Nim 2 accepts the same source (`nim2/n4`). The source
comment above `isConstDiscriminator` (`sem.nim:4600-4618`) says the constant evaluation is avoided deliberately
because it can re-run sem. Is that intended narrowness with an unacceptable message, a defect, or documented
somewhere I missed? Which line should the chapter cite?

**C. The `xelim` crash (claim 35).** `r2.nim` is minimal: `case b of true: 1 else: (result = 0; for …)`. The
compiler reports itself (`AssertionDefect` in `nimsem`, `xelim.nim:118`) rather than a diagnostic. Defect
candidate to file at `nim-lang/nimony`? The chapter currently tells the reader to assign in every branch and
points at `ERRATA.md`.

**D. The wrapped object message (claim 4).** The missing-member error for the object's own `case` section comes
out as `[Error] … illformed AST inside case object: (err . "not all cases are covered; missing\3A
\7BTriangle\7D")` — an error node left in the type body, printed with `\3A` and `\7B` escapes. Is that a
message-quality bug worth filing, or accepted output the chapter should quote verbatim (as it does now, with
the reading underneath)?

**E. `else` in a case section (claim 5).** `synthSumTypeDiscriminator` has `sum type case objects cannot have
an else branch` (`sem.nim:3075`), but a named discriminator with `else` builds here (`c3`), and the anonymous
form is a parse error before it can reach that line (`c30`). Is `else` in the section supported policy, or a
path that happens to work? The chapter says it works and prefers the full list.

**F. One check or two (claim 4 vs 15).** Both the object's section and the `case` statement go through
`checkExhaustiveness` (`sem.nim:2699-2748`, called at `:3290` for `NormalCase` and `ObjectCase`). The
difference in the message is the error node's location, not the check. Confirm that, so the chapter does not
promise a separate object checker — and, if the missing list is built by walking the enum declaration, say
whether its order is guaranteed.

**G. Holey enums (claim 3 vs 23).** A holey enum is refused as a discriminator (`c38`) but accepted as a
`case` selector (`c39`, `c56`). The chapter states both and blames ordinality. Is that the right cause, or is
the discriminator rejection a separate restriction I should name?

## ERRATA candidates

1. **No runtime branch check.** `c7` (read), `c8` (write), `c9`/`c42` (discriminator assignment) all build and
   run; Nim 2 raises `FieldDefect` for each (`nim2/n1`, `n2`). The chapter teaches the guard. Decide whether
   this is a watch row (intended) or a defect candidate — if a defect, it is the same family as Nim's
   `FieldDefect` and the repro is `c7`.
2. **A `const` discriminator is refused.** `c29`, `c49`; message claims a conflict that does not exist;
   `nim2/n4` accepts the same source. Defect candidate or documentation gap — `doc/language.md:629-641` says
   nothing about the discriminator having to be a literal.
3. **`xelim` assertion on a value branch plus an `else` with a `for` loop.** Minimal `r2.nim`; same crash from
   `c46`/`c47` through an enum selector. File at `nim-lang/nimony` with `r2`, not `c46`.
4. **The object case-section message is machine text.** `c2.nim` prints an `(err . …)` node inside the type
   body with `\3A` and `\7B`. Message-quality gap; the information is correct.

Two smaller things, for the record and not for ERRATA unless you disagree: `alignof` is an undeclared
identifier at the pin (`c21`), so the chapter does not mention alignment; and the two construction rejections
(`wrongBranchError` vs `badDiscriminatorError`) fire on different inputs — a named variable gives the "in
conflict" wording (`c6`), an absent discriminator gives "cannot prove that it's safe" (`c51`).

## Statements in `en.md` with no source, commit or probe behind them

None in the teaching text. Every compiler claim has a probe row above and, where one exists, a source line.
The two editorial sentences the chapter does not support with a source — that the missing-member list is the
reason to prefer a sum type over flags, and that `else` hides the member a later edit adds — are arguments
about the reader's workflow, not statements about the compiler, and are written that way.

## Technical review — Momo

Reviewer: Momo (Head of Engineering), 2026-11-12. Pin
`4ba90a781b0b22d0821efaa153c129c37cef6143` (nimony 0.6.3), toolchain
`~/.local/opt/nimony/4ba90a7`; Nim 2 contrasts with `~/.local/opt/nim-2.4.0`.

I ran every probe in `ch12-probes/` myself with `$NIMONY_HOME/bin/nimony c -r`; every line I quote below is
from my own run. I added `rv1`, `rv2`, `rv8`, `rv10`–`rv12`, `rv14`–`rv17` and `rv19` to the same folder for
the checks this review needed.

```
$ ./tools/verify-samples.sh
PASS samples/12-sum-types-case/sumtypes.nim exit=0
SUMMARY 11/11 passed, 0 failed
VERIFY_EXIT=0
```

The sample's 19 output lines are byte-identical to `en.md:303-321` (`diff` empty, exit 0).

### Verdict per claim

| # | Verdict | Evidence from my run |
| --- | --- | --- |
| 1 | held | `c1`: `12.566370614359172` / `12.0` / `Circle` / `2.0`, exit 0. |
| 2 | held | `c40`: `c40.nim(4, 5) Error: selector must be of an ordinal type`, exit 1 (`sem.nim:3207`). |
| 3 | held, packaging differs | `c38`: `[Error] c38.nim(8, 5) illformed AST inside object: (err . "selector must be of an ordinal type")`, exit 1. The cause is `isOrdinalType`, which excludes `HoleyEnumT` unless `allowEnumWithHoles` is set (`typeprops.nim:17-33`), called at `sem.nim:3207`. "Rejected the same way" at `en.md:54-55` has to name the wrapper. |
| 4 | held for `c2`, example pairing wrong | `c2`: exact wrapped line, exit 1. The wrapper is `sem.nim:4705` in the constructor's field walk (`fieldsPresentInBranch`), which meets the `(err)` node the check left in the type body. The chapter's snippet is a bare declaration: that alone prints the clean line, `rv17.nim(5, 5) Error: not all cases are covered; missing: {Triangle}` (`rv17`), and the wrapper needs a construction (`rv19`, which also has no branch field). Add a construction to the snippet or quote the clean line first. |
| 5 | held | `c3`: `24`, exit 0; `c17`: `1.5` / `x` / `24`, exit 0. `doc/language.md:627` documents `else` in the section. |
| 6 | held | `c24`: `c24.nim(9, 7) Error: attempt to redeclare: radius`, plus `expected key/value pair in object constructor`, exit 1. |
| 7 | held for the field form | `c30`: `':' or '=' expected, but got 'keyword of'`, exit 1. Not a language-wide rule: the anonymous sum type has no name (`tests/nimony/object/tjson_sumtype.nim:5-15`) and rejects `else` at `sem.nim:3075` (`rv14`). Scope the sentence. |
| 8 | held | `c10`: `Circle` / `0.0` / `0.0`, exit 0; `c35`: `2.0`, exit 0. |
| 9 | held | `c4`: exact `a case selecting discriminator 'kind' with value 'Circle' ... field(s) 'width' are in conflict` line, exit 1. |
| 10 | held | `c5`: exact `The fields 'radius' and 'width' cannot be initialized together` line, exit 1. |
| 11 | held | `c51`: exact `cannot prove that it's safe to initialize 'radius'` line, exit 1. |
| 12 | held (behaviour), message defective | `c29`/`c49` refuse. `rv1` (a `let`) and `rv2` (a qualified `const`) are refused identically; `rv15`/`rv16` show consts still work as `of` labels, so the restriction is constructor-only. `caseBranchMatchesExpr` builds the real diagnostic into a scratch buffer and then shrinks it (`sem.nim:4615-4624`), leaving only the false "in conflict" line. `en.md:115-117` says "variable" while its example is a `const`; say "a name". |
| 13 | held | `c50`: `Circle`, exit 0. |
| 14 | held | `c31`: `Circle` / `0.0`, exit 0. |
| 15 | held | `c13`: `c13.nim(14, 3) Error: not all cases are covered; missing: {Triangle}`, exit 1. |
| 16 | held | `c55`: `c55.nim(3, 3) Error: not all cases are covered`, exit 1. |
| 17 | held | `c55` and `c19`: no list for a non-enum selector, exit 1. |
| 18 | held | `c57`: `c57.nim(8, 6) Error: value already handled`, exit 1; `c37`: same plus `missing: {Circle2}`, exit 1. |
| 19 | held | `c59`: `undeclared identifier: Cirlce` then `not all cases are covered; missing: {Circle}`, exit 1. |
| 20 | held | `c16`: `2.0` / `24`, exit 0; `c62`: `low` / `mid` / `high`, exit 0. |
| 21 | held | `c28`: `circle`, exit 0. |
| 22 | held | `c54`: `yes`, exit 0. |
| 23 | held | `c39`: `number`, exit 0; `c56`: `wordish`, exit 0. |
| 24 | held | `c58`: `2.0`, exit 0. |
| 25 | **wrong (printed value)** | The rule holds — `c7` compiles and exits 0 — but the value is not `0.0`: `c7` prints `Circle` / `1.0` / `0.0`. `echo s.width` is `1.0` because the radius occupies that slot; only `s.height` is `0.0`. `en.md:194` and Check 8 are wrong. |
| 26 | held | `c8`: `99.0` / `Circle`, exit 0. |
| 27 | held | `c9`: `Rectangle` / `3.0` / `3.0`, exit 0; `c42`: `Rectangle` / `1.0` / `1.0`, exit 0. |
| 28 | held | `c36`: `cannot mutate expression s.kind`, exit 1. |
| 29 | **wrong (numbers)** | `c44` is a two-branch shape: `1` / `24` / `8`. The chapter's three-branch `Shape` is `1` / `32` / `8` (`rv10`): one byte for the discriminator plus the 24-byte payload, rounded to the 8-byte alignment of `float`. `en.md:221-223` and Check 13 are wrong. |
| 30 | held | `c22`: `true` / `false`, exit 0; source `lib/std/system.nim:463`. |
| 31 | held | `c26`: `rect(2.0x3.0)`, exit 0. `echo` has no generic `$` (Chapter 11, `lib/std/syncio.nim:465-468`). |
| 32 | held | `c11`: `1.0` / `99.0` / `Rectangle`, exit 0; `c61`: `Rectangle` / `3.0` / `4.0`, exit 0. |
| 33 | held | `c12`: `2` / `a` / `6`, exit 0; `c45`: `1` / `1`, exit 0. |
| 34 | held | `c25`: `Circle` / `1.5`, exit 0. |
| 35 | held, wording | `r2` asserts at `xelim.nim:118`; `rv8` shows the `else` keyword is not required — an `of false` branch ending in `for` crashes the same way. The input is already invalid by the pin's own rule: `rv12` gives `expression of type int64 must be discarded` for the bare value, so this is a missing diagnostic, not valid code rejected. Say "another branch", not "the `else` branch". |
| 36 | held | `n1`: `field 'width' is not accessible for type 'Shape' using 'kind = Circle' [FieldDefect]`; `n2`: `assignment to discriminant changes object branch ... [FieldDefect]`; `n4`: `1.0`, exit 0 (nim 2.4.0). |

### Answers A–G

**A.** Intended at this pin by construction, not a defect: the payload is a union whose size is the maximum of
its branches (`sizeof.nim:83-105`, `combineCaseObject` at `:34-37`) and no access carries a tag; cite that
layout instead of the negative grep (0 `FieldDefect` hits in `lib/` and `src/`), keep the watch row, and the
chapter's "the guard is yours" wording is correct.

**B.** Intended narrowing with a bad message: the constructor recognises only literal spellings
(`isConstDiscriminator`, `sem.nim:4601-4612`, states that constant evaluation is deliberately avoided), while
consts still work as `of` labels (`rv15`, `rv16`), so the restriction is constructor-only; the "in conflict"
line is a message defect because the real diagnostic is thrown away with the scratch buffer
(`sem.nim:4615-4624`), and `doc/language.md:629-641` is the documentation gap.

**C.** Defect, but not "valid code crashes": `rv12` shows the bare value is already rejected with `expression of
type int64 must be discarded`; the assertion replaces that diagnostic when another branch ends in `for` (`rv8`,
no `else` needed). File it as a missing-diagnostic assertion with `rv8` or `r2`; the chapter's assignment
advice stands.

**D.** Message quality, not a rule: `checkExhaustiveness` leaves an `(err)` node in the type body; a bare
declaration reports the clean line (`rv17`), and the wrapper appears only when a constructor walks the body and
hits the node at `sem.nim:4705` (`rv19`). The information is correct, so quote the wrapped line together with
the construction and do not file.

**E.** `else` in a named section is supported and documented (`doc/language.md:627`); the rejection at
`sem.nim:3075` is the anonymous sum type only (`rv14`), a separate form, so the chapter's claim holds and only
"the discriminator must be named" needs scoping.

**F.** One checker: the single call at `sem.nim:3290` serves `NormalCase` and `ObjectCase`; only the place the
`(err)` is left differs (statement body vs type body), which is why the same node renders as the clean
diagnostic in a `case` statement and as the wrapped line when a constructor walks the type body
(`sem.nim:4705`). The missing list is in declaration order because the loop walks the enum body from its first
field (`sem.nim:2719-2748`); that is the implementation, not a documented guarantee.

**G.** The cause is ordinality as the discriminator path defines it: `sem.nim:3207` calls `isOrdinalType` with
holes disallowed (`typeprops.nim:17-33`), while the `case` statement never calls it, so a holey enum is accepted
because nothing checks it, not because it counts as ordinal; say that rather than implying a positive rule.

### ERRATA rulings

1. **No runtime branch check — keep as a watch row, drop "defect candidate".** Intended by construction at
   this pin: the union is sized by the max of its branches and accesses are plain field writes/reads
   (`sizeof.nim:83-105`, `:34-37`); there are 0 `FieldDefect` occurrences in `lib/` and `src/`. Cite the
   layout, not just the absence. Do not file.
2. **A `const` or `let` discriminator is refused — keep, rewritten.** The behaviour is intended
   constructor-only narrowness (literal spellings only; `sem.nim:4601-4612`), and the "in conflict" message is
   the defect: the real diagnostic is discarded by `caseBranchMatchesExpr` (`sem.nim:4615-4624`). Not a
   behaviour defect; the documentation gap is `doc/language.md:629-641`. File nothing, or file only the
   message as low priority.
3. **The `xelim` assertion — keep as a defect candidate, reframed.** It is a missing diagnostic, not a
   rejected valid program: `rv12` rejects the same bare value properly, and `rv8` shows `else` is not needed.
   File at `nim-lang/nimony` with `rv8` (smaller) or `r2`; low priority. The book's assignment advice stands.
4. **The object case-section machine text — drop as a defect candidate.** The wrapper is the constructor
   walk's generic error (`sem.nim:4705`), the information is correct, and the chapter quotes it with a reading.
   Fix the row and the example: the declaration alone prints the clean line (`rv17`); the wrapped form needs a
   construction (`rv19`). Quote the wrapped line with the construction present. No issue.

### Statements in `en.md` with no source, commit or probe behind them

- `194` and Check 8: `# 0.0` for `echo s.width` — a probe exists and contradicts it (`c7` prints `1.0`).
- `221-223` and Check 13: `sizeof(Shape)` is `24` for the three-branch shape — `c44` is a two-branch shape;
  `rv10` gives `32`.
- `326`: "the triangle's `a`" — no probe; the sample never prints a triangle default. The two `0.0` lines are
  the rectangle's omitted `height` and then its omitted `width`.
- `89`: "The discriminator must be named" — no source, and false as a general rule (the anonymous sum type
  has no name).
- `54-55`: "rejected the same way" — the packaging differs: `c38` wraps the message inside
  `illformed AST inside object: (err . ...)`.
- `86-88`: "Branches share storage, so two live fields cannot have one name" — the storage sharing is probed
  (24/32 layout); the causal clause is reasoning, not a source claim.

Everything else that states compiler behaviour has a probe row above and, where one exists, a source line.

### Text corrections in `en.md`

1. `60-73`: the wrapped message needs a construction. A bare declaration prints the clean line,
   `c2.nim(5, 5) Error: not all cases are covered; missing: {Triangle}` (`rv17`); the wrapper appears when a
   constructor walks the type body (`rv19`, `sem.nim:4705`). Add `let s = Shape(kind: Circle, radius: 1.0)`
   to the snippet, or show the clean line first and the wrapped one as what the constructor reports.
2. `54-55`: for the holey enum, give the actual output — `[Error] c38.nim(8, 5) illformed AST inside object:
   (err . "selector must be of an ordinal type")` — and cite `sem.nim:3207` with `typeprops.nim:17-33`.
3. `89-90`: scope the rule to a field-style section: in this form the discriminator is a named field, and
   `case bool` is a syntax error. The anonymous sum type has no name and is a separate feature.
4. `115-117`: "a discriminator held in a variable" → "a discriminator spelled as a name (`let` or `const`)";
   `rv1` and `rv2` show both are refused, and `rv15`/`rv16` show consts still work as `of` labels, so the
   restriction is constructor-only.
5. `194`: `echo s.width` prints `1.0`, not `0.0` (`c7`: `Circle` / `1.0` / `0.0`); the radius occupies the
   slot. Only `height` is `0.0` there.
6. `221-223`: use the three-branch numbers — `sizeof(ShapeKind)` is `1`, `sizeof(Shape)` is `32` (`rv10`):
   1 byte discriminator + 24 bytes of payload, rounded to the 8-byte alignment of `float`. If `24` stays, say
   explicitly that it is the two-branch shape from `c44`.
7. `225-227`: say "another branch", not "the `else` branch" (`rv8`), and add that the bare value is already an
   error ("expression of type int64 must be discarded", `rv12`); the defect is that the `for` hides the
   diagnostic. Keep the assignment-in-every-branch advice.
8. `326`: the two `0.0` lines are the rectangle's omitted `height` and `width`, not "the triangle's `a`".
9. Check 8 (`347`): expected `1.0`, not `0.0`.
10. Check 13 (`353`): expected `1` and `32` for the three-branch version, not `1` and `24`.

### Left open

None. Every verdict above is one compile-and-run at the pin; the Nim 2 rows were run with 2.4.0. The two
unproven-by-source rulings (A and B) are marked as such and rest on the code path, not on a sentence in the
manual.
