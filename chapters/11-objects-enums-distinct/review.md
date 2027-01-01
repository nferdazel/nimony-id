# Chapter 11 review sheet — Objects, Enums, and Distinct Types

## Re-pin to nimony 6.0.0 (2026-12-31, status drafting, tech_review pending)

Pin: nimony 6.0.0, tag `v6.0.0`, commit `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`. Toolchain `~/.local/opt/nimony/6.0.0`.
Source lines were re-located in a clone of that tag (`~/.local/opt/nimony/src-6.0.0`); the archive `~/.local/opt/nimony/6.0.0`
ships no compiler sources. Probes ran with `nimony c -r`, each in its own directory. Each probe is labelled
`probes/ch11/<label>`; sources and raw output are in the last part of this section. Nim 2 behaviour was re-run in a
later closing pass under Homebrew Nim 2.4.4 (`nim c -r --hints:off`); Nim 2.4.0 is not installed. The phase-1 probe sources were lost from scratch, so the ch11 probes were
written again from the book text and checked against it.

### Sample verification

`samples/11-objects-enums-distinct/objects.nim`, run in a scratch copy of `samples/`.

| Backend | Command | Exit | Output lines | Identical to book block |
| --- | --- | --- | --- | --- |
| c | `nimony c -r samples/11-objects-enums-distinct/objects.nim` | 0 | 36 | yes |
| n | `nimony n -r samples/11-objects-enums-distinct/objects.nim` | 0 | 36 | yes (identical to c) |

Output (36 lines, both backends):

```
1
2
9
0
0
new
4
a
1
b
99
10
11
(11, 9)
0
2
true
green
1
5
3
red
green
blue
2
89
word
number
symbol
4
4
8
8
5
4m
7
```

### Probe pairs in en.md and id.md

Each `nim` block followed directly by an output block was compiled with `nimony c -r` and compared after
normalizing the user home and the lib path. en.md: 24 pairs, 24 match. id.md: 24 pairs, 24 match. The two files
have the same code blocks in the same order (53 blocks each). Exit codes are in the appendix.

### Claim table

Verdicts: *Holds* = the 6.0.0 result matches the text; *Changed* = the text was rewritten to the 6.0.0 result;
*Removed* = the claim was dropped; *Carried* = a Nim 2 fact kept from the 0.6.3 edition, not re-measured;
*Doc reading* / *Source reading* = supported by the manual or the source, not by a probe.

| # | Claim in en.md (6.0.0 text) | 6.0.0 result | Evidence | Verdict |
| --- | --- | --- | --- | --- |
| 1 | An object is a named set of fields, each with its own type; declaring one names a new type | holds | `doc/language.md:541-544`; `defaults` | Holds |
| 2 | An omitted `int` field takes `0` | prints 0 | `defaults` | Holds |
| 3 | An omitted `bool` field is `false`; an omitted `string` is empty | `Q()` prints `false`, `0` (`q.name.len`), `[]`; exit 0 | closing-pass probe `zero-bool-string` (object with `flag: bool`, `name: string`, `n: int`) | Removed from the text; holds at 6.0.0 and can return |
| 4 | A field default (`label: string = "new"`) applies to `Badge()` and to fields the constructor leaves out | prints `new`, `4`, `new`, `x` | `defaults`; `doc/language.md:717-731` | Holds |
| 5 | A field the type does not have is rejected: `undeclared field: 'z' for type P` | exit 1 | `undeclared-field` | Holds |
| 6 | An unmarked field read from another module: `undeclared field: 'hidden' for type Widget` | exit 1 | `hidden-field` (with `widget.nim`); `doc/language.md:612-613` | Holds |
| 7 | Assignment copies an object; the copy is independent | prints `1`, `99` | `copy-plain`; `doc/language.md:629` | Holds |
| 8 | A `seq` field is copied on assignment; writing through the copy leaves the original alone | prints `1`, `99` | `copy-seq-field` | Holds |
| 9 | Two objects with identical fields are different types; `a = b` is refused, `type mismatch: got: B but wanted: A` | exit 1, at (8, 5) | `nominal-assign`; `doc/language.md:613-614` | Holds |
| 10 | `==` between two values of one object type compares field by field, sequences included | prints `true`, `false` | `eq-same`; `lib/std/system.nim:506-510`, `:512` | Holds |
| 11 | `==` between two object types is refused | `Type mismatch at [position]`, 24 candidate lines; second-to-last candidate `system.nim(506, 1)` (2026-12-31: candidate 23 of 24) | `eq-different` | Changed: the old text quoted `does not match constraint Enum` |
| 12 | `doc/language.md` has no paragraph on object equality | no such paragraph | grep of `doc/language.md`; ERRATA row for Chapter 11 (objects) | Holds (documentation gap) |
| 13 | `echo p` on an object is a type error that lists the `write` overloads | exit 1; eleven candidates | `echo-object` | Changed: the count was nine |
| 14 | `echo $p` with a user `$` prints `(11, 9)` | prints `(11, 9)` | `echo-dollar` | Holds |
| 15 | `echo p` still fails after a `$` is defined | exit 1 | `echo-plain-after-dollar` | Holds |
| 16 | For a distinct type with `$`, `echo $m` prints and `echo m` fails | prints `4m`; exit 1 | `distinct-dollar-echo`, `distinct-echo-plain` | Holds |
| 17 | Nim 2: `echo p` applied the user `$` and printed `P1` | Nim 2.4.4: prints `P1`, exit 0 | closing-pass `n2_ch11_echo.nim` (object `P`, `proc $(p: P) = "P" & $p.x`, `echo P(x: 1)`) | Holds (Nim 2.4.4; the text cites 2.4.0) |
| 18 | Enum: `ord`, comparison, qualified name, `for`, array index | `0`, `2`, `true`, `green`, `3`, `red`, `green`, `blue` | `enum-basic`; `doc/language.md:197-201` | Holds |
| 19 | Explicit ordinals keep their values; `$` prints the string of a pair | `2`, `89`, `word` | `enum-explicit`; `doc/language.md:243-258` | Holds |
| 20 | Descending explicit ordinals (`a = 5, b = 3, c`) compile | rejected: `enum field values must be in ascending order` at (3, 14) | `enum-descending`; `src/nimony/semdecls.nim:946-949` | Changed: now rejected |
| 21 | An enum with holes is not ordinal: no array index, no `inc` | exit 1: `Token does not match constraint T` | `enum-hole-inc`; `doc/language.md:238-240` | Holds |
| 22 | On a hole-free enum, `inc` works and `succ(blue)` leaves the set (empty line) | prints `green`, then an empty line | `enum-inc` | Holds |
| 23 | `inc` past the last member gives ordinal 3, an empty line, and a value unequal to `red` | prints `3`, `false`, empty line | `enum-past-last` | Holds |
| 24 | An enum member named `low`: `ord(low)` fails, `auto does not match constraint T (system.nim(220, 1))` | exit 1 | `enum-low-name`; `lib/std/system.nim:220` | Changed: line 207 became 220 |
| 25 | `ord(Level.low)` is `0` | prints `0` | `enum-low-qualified` | Holds |
| 26 | `Color(7)` on a three-value enum builds and prints an empty line | exit 0; empty line | `enum-literal-7` | Holds (ERRATA row 63 says it prints `7`; see open items) |
| 27 | `Color(-1)` built from a variable builds and prints an empty line | exit 0; empty line | `enum-computed-neg` | Holds |
| 28 | No runtime check for enum conversion, because the checks key on range types | the probes show no check; a range conversion is checked: `Small(n)` with `Small = range[0..2]`, `n = 7` gives `cannot prove 'n' is in range 0..2` at (4, 15), exit 1 | `src/nimony/contracts_fir.nim:879-890` (`staticRangeBounds` returns bounds only for `RangetypeT`, test at line 890); the message text is built at `:2780-2781` and at four similar sites; closing-pass probe `range-conv` | Source reading, supported by a probe |
| 29 | Nim 2: literal `Color(7)` refused at compile time; computed value raises `RangeDefect`; `inc blue` raises `OverflowDefect` | Nim 2.4.4: `Error: 7 can't be converted to Color` at (2, 11); `value out of range: 7 notin 0 .. 2 [RangeDefect]`; `over- or underflow [OverflowDefect]`; each exit 1 | closing-pass `n2_ch11_lit7.nim`, `n2_ch11_comp.nim`, `n2_ch11_inc.nim` | Holds (Nim 2.4.4; the text says "not re-measured") |
| 30 | `Meters(4)`: `int(m)` is 4; `sizeof` gives 8 and 8 | `4`, `8`, `8` | `distinct-basic`; `doc/language.md:1123-1131` | Holds |
| 31 | `var m: Meters = 5` is refused: `got: int64 but wanted: Meters` | exit 1, at (3, 17) | `distinct-literal` | Holds |
| 32 | `var i: int = Meters(4)` is refused: `got: Meters but wanted: int64` | exit 1, at (2, 20) | `distinct-to-int` | Holds |
| 33 | An `int` literal names `int64` for `distinct int32`; an `int32` value names `int32` | exit 1 both; `int64` and `int32` | `distinct-int32-literal`, `distinct-int32-value` | Holds |
| 34 | `Meters(2) + Meters(3)` and `Meters(2) == Meters(2)` are type errors until operators are written | exit 1; 17 and 24 candidate lines | `distinct-plus-none`, `distinct-eq-none` | Holds |
| 35 | With hand-written `+` and `$`: `5`, `4m` | prints `5`, `4m` | `distinct-with-bodies` | Holds |
| 36 | `{{.borrow.}}` on `+` works | prints `5` | `distinct-borrow` | Holds |
| 37 | A borrowed operator does not carry `noSideEffect`, so an operator that should be pure is a `func` | `proc == {.borrow.}` called from a `func`: `cannot call a routine with side effects from a .noSideEffect context` at (4, 35), exit 1; the same with `func == {.borrow.}` prints `true`, exit 0 | `doc/porting.md:61-77` (line 68); closing-pass probes `borrow-proc-from-func`, `borrow-func-from-func` | Holds |
| 38 | `$` is not borrowed automatically for a distinct type | `echo $m` for `Meters = distinct int` with no `$`: `Type mismatch at [position]` at (4, 6), exit 1; `echo $int(m)` prints `4` | `doc/porting.md:390`; closing-pass probes `dollar-distinct`, `dollar-distinct-base` | Holds |
| 39 | `echo` needs `import std/syncio` | every echo block now imports it | `doc/porting.md:386`; chapter 9 and 10 probes | Holds |
| 40 | Sample `objects.nim` runs under `c` and `n`, 36 lines, equal to the book block | exit 0 both; identical | sample verification above | Holds |

### Citations re-located (old → new)

25 doc or source citations were re-located or replaced, and 20 references to phase-1 probe files (`ch11-probes/*.nim`)
were replaced by `probes/ch11/<label>`. No doc or source citation was left unlocated. The Nim 2 facts (row 17 and 29)
have no source citation; they were re-measured under Nim 2.4.4 in the closing pass instead.

| Old citation (0.6.3 text) | New citation (6.0.0) | Note |
| --- | --- | --- |
| `doc/language.md:476` (object defined as named fields) | `doc/language.md:541-544` | |
| `doc/language.md:568-583` (construction leaves the rest alone) | `doc/language.md:649` | The old range covered tuple examples, not object construction |
| `doc/language.md:652` (field default) | `doc/language.md:717-731` | |
| `doc/language.md:546-549` (`*` export) | `doc/language.md:612-613` | |
| `doc/language.md:564` (assignment copies) | `doc/language.md:629` | |
| `doc/language.md:548-549` (nominal) | `doc/language.md:613-614` | |
| `lib/std/system.nim:463` (`==` for tuple or object) | `lib/std/system.nim:506-510` | |
| `lib/std/system.nim:470-480` (seq equality) | `lib/std/system.nim:512` | |
| `system.nim(463, 1)` (candidate in the error text) | `system.nim(506, 1)` | |
| `doc/language.md:466-471` (`echo` writes arguments) | `lib/std/syncio.nim:513-516` | |
| `lib/std/syncio.nim:465-468` (`echo` template) | `lib/std/syncio.nim:513-516` | |
| `doc/porting.md:346-347` (no generic `$`) | `doc/porting.md:393-394` | |
| `doc/language.md:182` (enumeration) | `doc/language.md:197-201` | |
| `doc/language.md:223-224` (ordinal, array index, `for`) | `doc/language.md:238-240` and probe `enum-basic` | |
| `doc/language.md:213-224` (explicit ordinals) | `doc/language.md:225-236` | |
| `doc/language.md:213-215` (ascending required) | `doc/language.md:225-228`; enforced at `src/nimony/semdecls.nim:946-949` | |
| `doc/language.md:228` (`$` prints the name) | `doc/language.md:243-245` | |
| `doc/language.md:228-240` (string values) | `doc/language.md:243-258` | |
| `doc/language.md:223-225` (holes, `inc` unavailable) | `doc/language.md:238-240` | |
| `lib/std/system/basic_types.nim:113-116` (`low`, `high`) | `lib/std/system/basic_types.nim:116-119` | |
| `system.nim(207, 1)` (constraint for `ord`) | `system.nim(220, 1)` | |
| `src/nimony/contracts_fir.nim:2551-2569`, `:2492-2500` (range checks) | `src/nimony/contracts_fir.nim:879-890` (`staticRangeBounds`); `checkInRange` at 2516, `checkRangeAssign` at 2886 | |
| `doc/language.md:1058-1065` (distinct type) | `doc/language.md:1123-1131` | |
| `src/nimony/semborrow.nim:17-60` (borrow body) | `src/nimony/semborrow.nim:17-73` | |
| `doc/porting.md:51-62` (`func` vs `proc`) | `doc/porting.md:61-77` | |
| (new) `doc/porting.md:386`, `:390` | `echo` needs an import; `$` is not borrowed | |

### Claims changed or removed

1. Descending explicit ordinals were stated as compiling. At 6.0.0 they are rejected (row 20). The paragraph about `a = 5, b = 3, c` was rewritten.
2. The object `==` error was quoted as `does not match constraint Enum`. The output is `Type mismatch at [position]` with candidate lines (row 11).
3. The `echo` candidate count for an object went from nine to eleven (row 13).
4. The `ord(low)` constraint moved from `system.nim(207, 1)` to `system.nim(220, 1)` (row 24).
5. The zero values of `bool` and `string` were removed. Only the `int` value was measured (row 3).
6. The `echo` blocks now start with `import std/syncio`, which 6.0.0 requires. The `Reading` block in the distinct section has the import too.
7. The `distinct-to-int` block no longer calls `echo`; its output is one error line.
8. The Samples section shows `nimony c -r` and `nimony n -r`. The `verify-samples.sh` lines and the dated toolchain path were removed. This worker did not run `tools/verify-samples.sh`, and the closing pass did not either: the script writes into the repository, which the brief forbids. The sample itself was run under both backends (sample verification above).
9. The dated "Chapter checklist" line and its heading were removed, as the brief asked (see open item 1).
10. The Nim 2 box keeps its three-line shape. Its facts were re-measured under Nim 2.4.4 in the closing pass (open item 2).

### Open items for the human tech review

1. **Template conflict.** `CHAPTER_TEMPLATE.md` says the dated checklist line "stays in the source as the record of the process" and keeps its `## Chapter checklist` heading (lines 41-46 and 106-116). The brief asked for both to be removed. This draft follows the brief. The owner should decide, and the template may need a change.
2. **Nim 2 facts re-measured under Nim 2.4.4 (closing pass).** All hold (rows 17 and 29): `echo p` prints `P1`; literal `Color(7)` gives `7 can't be converted to Color`; a computed `Color(n)` raises `RangeDefect`; `inc` past `blue` raises `OverflowDefect`. Nim 2.4.0 is not installed, so the 2.4.0 path in the box (`~/.local/opt/nim-2.4.0`) was not re-run. **Prose note for the owner:** en.md lines 436-438 say these facts "were not re-measured at 6.0.0, because no Nim 2 host compiler is installed". That is now false: Nim 2.4.4 is installed and the facts were measured. The prose was not changed here.
3. **ERRATA.md rows for the ERRATA owner (not edited here).** Row 224 ("explicit ordinals are not required to ascend") is stale at 6.0.0: they are rejected (row 20 above). Row 63 says `Color(7)` "builds and prints `7`", but the 6.0.0 probe prints an empty line (row 26). The old 0.6.3 text also said empty. Row 222 (the enum watch row) still holds at 6.0.0. Row 223 (object equality, documentation gap) still holds.
4. **Sentence "That is documented, not a bug."** It rests on `doc/porting.md:393-394` and `lib/std/syncio.nim:513-516`. The reviewer should confirm that the manual or the porting guide makes this a documented behaviour, not only a note.
5. **Range mechanism (row 28).** VERIFIED in part by a probe. A conversion to a range type is checked (`cannot prove 'n' is in range 0..2`, probe `range-conv`), and the enum conversions are not (rows 26-27). That matches the reading of `src/nimony/contracts_fir.nim:879-890`. The probe does not show which routine skips the enum; that part stays a source reading.
6. **`hidden-field` needs two files.** The reader needs a `widget.nim` next to the main file, with the content shown in the appendix. The probe directory has both.
7. **Dropped claims.** The zero values of `bool` and `string` were removed. They are now measured (row 3: `false` and an empty string) and can come back.
8. **Indonesian edition.** `id.md` is a first pass with the same code blocks as en.md. The Nim 2 box and the phrase "Dua sisi kasar" need a glossary check in the editorial pass.
9. **Glossary.** The `glossary_added` terms (`nominal type`, `enum type`, `borrow`) are unchanged. `GLOSSARY.md` was not edited.

### Probe sources and raw output

Each probe was compiled with `nimony c -r <file>` inside `probes/ch11/<label>/`. The file name is the one shown in the output.
Sources are the book's own code blocks where the book has one; otherwise they are the probe text used for the prose.

#### probes/ch11/defaults/defaults.nim — exit 0

```nim
import std/syncio

type Point = object
  x: int
  y: int
type Badge = object
  label: string = "new"
  level: int = 1

var empty = Point()
echo empty.x
echo empty.y
echo Point(x: 1).y
echo Badge().label
echo Badge(level: 4).level
echo Badge(level: 4).label
echo Badge(label: "x").label
```

```
0
0
0
new
4
new
x
```

#### probes/ch11/undeclared-field/undeclared-field.nim — exit 1

```nim
import std/syncio
type P = object
  x: int
echo P(z: 1).x
```

```
undeclared-field.nim(4, 1) Trace: instantiation from here
undeclared-field.nim(4, 8) Error: undeclared field: 'z' for type P
```

#### probes/ch11/hidden-field/hidden-field.nim — exit 1

```nim
import std/syncio
import widget
var w = Widget(shown: 1)
echo w.shown
echo w.hidden
```

With `widget.nim` next to it:

```nim
type Widget* = object
  shown*: int
  hidden: int
```

```
hidden-field.nim(5, 1) Trace: instantiation from here
hidden-field.nim(5, 7) Error: undeclared field: 'hidden' for type Widget
```

#### probes/ch11/copy-plain/copy-plain.nim — exit 0

```nim
import std/syncio
type Point = object
  x: int
  y: int
var a = Point(x: 1, y: 2)
var b = a
b.x = 99
echo a.x
echo b.x
```

```
1
99
```

#### probes/ch11/copy-seq-field/copy-seq-field.nim — exit 0

```nim
import std/syncio
type Bag = object
  items: seq[int]
var a = Bag(items: @[1, 2])
var b = a
b.items[0] = 99
echo a.items[0]
echo b.items[0]
```

```
1
99
```

#### probes/ch11/nominal-assign/nominal-assign.nim — exit 1

```nim
import std/syncio
type A = object
  x: int
type B = object
  x: int
var a = A(x: 1)
var b = B(x: 2)
a = b
```

```
nominal-assign.nim(8, 5) Error: type mismatch: got: B but wanted: A
```

#### probes/ch11/eq-same/eq-same.nim — exit 0

```nim
import std/syncio
type Point = object
  x: int
  y: int
echo Point(x: 1, y: 2) == Point(x: 1, y: 2)
echo Point(x: 1, y: 2) == Point(x: 1, y: 3)
```

```
true
false
```

#### probes/ch11/eq-different/eq-different.nim — exit 1

```nim
import std/syncio
type A = object
  x: int
type B = object
  x: int
echo A(x: 1) == B(x: 1)
```

```
eq-different.nim(6, 1) Trace: instantiation from here
eq-different.nim(6, 14) Error: Type mismatch at [position]
A(x: 1) == B(x: 1)
[1] A does not match constraint Enum (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(5, 1))
[1] A does not match constraint Enum (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(7, 1))
[1] expected: pointer but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(9, 1))
[1] expected: char but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(12, 1))
[1] expected: bool but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(14, 1))
[1] expected: set[T] but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(16, 1))
[1] expected: ref T but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(19, 1))
[1] expected: ptr T but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(21, 1))
[1] expected: int8 but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(61, 1))
[1] expected: int16 but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(62, 1))
[1] expected: int32 but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(63, 1))
[1] expected: int64 but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(64, 1))
[1] expected: uint8 but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(86, 1))
[1] expected: uint16 but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(87, 1))
[1] expected: uint32 but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(88, 1))
[1] expected: uint64 but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(89, 1))
[1] expected: float32 but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(99, 1))
[1] expected: float64 but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(100, 1))
[1] A does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(198, 1))
[1] A does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(204, 1))
[1] expected: string but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/stringimpl.nim(947, 1))
[1] expected: openArray[T] but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/openarrays.nim(117, 1))
[2] expected: A but got: B (declared in ~/.local/opt/nimony/6.0.0/lib/std/system.nim(506, 1))
[1] expected: seq[T] but got: A (declared in ~/.local/opt/nimony/6.0.0/lib/std/system.nim(512, 1))
```

#### probes/ch11/echo-object/echo-object.nim — exit 1

```nim
import std/syncio
type P = object
  x: int
echo P(x: 1)
```

```
echo-object.nim(4, 1) Trace: instantiation from here
~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(516, 5) Error: Type mismatch at [position]
write stdout, P(x: 1)
[2] expected: string but got: P (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(378, 1))
[2] expected: bool but got: P (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(381, 1))
[2] expected: int64 but got: P (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(385, 1))
[2] expected: int32 but got: P (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(388, 1))
[2] expected: uint64 but got: P (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(391, 1))
[2] expected: uint32 but got: P (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(394, 1))
[2] P does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(397, 1))
[2] expected: char but got: P (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(400, 1))
[2] expected: float64 but got: P (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(404, 1))
[2] expected: float32 but got: P (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(413, 1))
[2] expected: cstring but got: P (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(419, 1))
```

#### probes/ch11/echo-dollar/echo-dollar.nim — exit 0

```nim
import std/syncio
type Point = object
  x: int
  y: int
func `$`(v: Point): string =
  "(" & $v.x & ", " & $v.y & ")"
var p = Point(x: 11, y: 9)
echo $p
```

```
(11, 9)
```

#### probes/ch11/echo-plain-after-dollar/echo-plain-after-dollar.nim — exit 1

```nim
import std/syncio
type Point = object
  x: int
  y: int
func `$`(v: Point): string =
  "(" & $v.x & ", " & $v.y & ")"
var p = Point(x: 11, y: 9)
echo p
```

```
echo-plain-after-dollar.nim(8, 1) Trace: instantiation from here
~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(516, 5) Error: Type mismatch at [position]
write stdout, p
[2] expected: string but got: Point (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(378, 1))
[2] expected: bool but got: Point (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(381, 1))
[2] expected: int64 but got: Point (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(385, 1))
[2] expected: int32 but got: Point (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(388, 1))
[2] expected: uint64 but got: Point (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(391, 1))
[2] expected: uint32 but got: Point (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(394, 1))
[2] Point does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(397, 1))
[2] expected: char but got: Point (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(400, 1))
[2] expected: float64 but got: Point (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(404, 1))
[2] expected: float32 but got: Point (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(413, 1))
[2] expected: cstring but got: Point (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(419, 1))
```

#### probes/ch11/distinct-dollar-echo/distinct-dollar-echo.nim — exit 0

```nim
import std/syncio
type Meters = distinct int
func `$`(v: Meters): string = $int(v) & "m"
let m = Meters(4)
echo $m
```

```
4m
```

#### probes/ch11/distinct-echo-plain/distinct-echo-plain.nim — exit 1

```nim
import std/syncio
type Meters = distinct int
func `$`(v: Meters): string = $int(v) & "m"
let m = Meters(4)
echo m
```

```
distinct-echo-plain.nim(5, 1) Trace: instantiation from here
~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(516, 5) Error: Type mismatch at [position]
write stdout, m
[2] expected: string but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(378, 1))
[2] expected: bool but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(381, 1))
[2] expected: int64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(385, 1))
[2] expected: int32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(388, 1))
[2] expected: uint64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(391, 1))
[2] expected: uint32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(394, 1))
[2] Meters does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(397, 1))
[2] expected: char but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(400, 1))
[2] expected: float64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(404, 1))
[2] expected: float32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(413, 1))
[2] expected: cstring but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/syncio.nim(419, 1))
```

#### probes/ch11/enum-basic/enum-basic.nim — exit 0

```nim
import std/syncio
type Color = enum
  red, green, blue
echo ord(red)
echo ord(blue)
echo red < blue
echo Color.green
var counts: array[Color, int]
counts[green] = 5
echo counts.len
for c in Color:
  echo c
```

```
0
2
true
green
3
red
green
blue
```

#### probes/ch11/enum-descending/enum-descending.nim — exit 1

```nim
import std/syncio
type T = enum
  a = 5, b = 3, c
echo ord(c)
```

```
enum-descending.nim(3, 14) Error: enum field values must be in ascending order
```

#### probes/ch11/enum-explicit/enum-explicit.nim — exit 0

```nim
import std/syncio
type Token = enum
  word = (2, "word")
  number = 4
  symbol = 89
echo ord(word)
echo ord(symbol)
echo word
```

```
2
89
word
```

#### probes/ch11/enum-hole-inc/enum-hole-inc.nim — exit 1

```nim
import std/syncio
type Token = enum
  word = (2, "word")
  number = 4
var t = word
inc t
echo t
```

```
enum-hole-inc.nim(6, 1) Error: Type mismatch at [position]
inc t
[1] Token does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(17, 1))
[1] Token does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(21, 1))
```

#### probes/ch11/enum-inc/enum-inc.nim — exit 0

```nim
import std/syncio
type Color = enum
  red, green, blue
var c = red
inc c
echo c
echo succ(blue)
```

```
green
```

#### probes/ch11/enum-past-last/enum-past-last.nim — exit 0

```nim
import std/syncio
type Color = enum
  red, green, blue
var c = blue
inc c
echo ord(c)
echo c == red
echo c
```

```
3
false
```

#### probes/ch11/enum-low-name/enum-low-name.nim — exit 1

```nim
import std/syncio
type Level = enum
  low, high
echo ord(low)
```

```
enum-low-name.nim(4, 1) Trace: instantiation from here
enum-low-name.nim(4, 9) Error: Type mismatch at [position]
ord(low)
[1] auto does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system.nim(220, 1))
```

#### probes/ch11/enum-low-qualified/enum-low-qualified.nim — exit 0

```nim
import std/syncio
type Level = enum
  low, high
echo ord(Level.low)
```

```
0
```

#### probes/ch11/enum-literal-7/enum-literal-7.nim — exit 0

```nim
import std/syncio
type Color = enum
  red, green, blue
echo Color(7)
```

```

```

#### probes/ch11/enum-computed-neg/enum-computed-neg.nim — exit 0

```nim
import std/syncio
type Color = enum
  red, green, blue
var n = -1
echo Color(n)
```

```

```

#### probes/ch11/distinct-basic/distinct-basic.nim — exit 0

```nim
import std/syncio
type Meters = distinct int
let m = Meters(4)
echo int(m)
echo sizeof(Meters)
echo sizeof(int)
```

```
4
8
8
```

#### probes/ch11/distinct-literal/distinct-literal.nim — exit 1

```nim
import std/syncio
type Meters = distinct int
var m: Meters = 5
```

```
distinct-literal.nim(3, 17) Error: type mismatch: got: int64 but wanted: Meters
```

#### probes/ch11/distinct-to-int/distinct-to-int.nim — exit 1

```nim
type Meters = distinct int
var i: int = Meters(4)
```

```
distinct-to-int.nim(2, 20) Error: type mismatch: got: Meters but wanted: int64
```

#### probes/ch11/distinct-int32-literal/distinct-int32-literal.nim — exit 1

```nim
import std/syncio
type Meters = distinct int32
var m: Meters = 5
```

```
distinct-int32-literal.nim(3, 17) Error: type mismatch: got: int64 but wanted: Meters
```

#### probes/ch11/distinct-int32-value/distinct-int32-value.nim — exit 1

```nim
import std/syncio
type Meters = distinct int32
var v: int32 = 5
var m: Meters = v
```

```
distinct-int32-value.nim(4, 17) Error: type mismatch: got: int32 but wanted: Meters
```

#### probes/ch11/distinct-plus-none/distinct-plus-none.nim — exit 1

```nim
import std/syncio
type Meters = distinct int
echo int(Meters(2) + Meters(3))
```

```
distinct-plus-none.nim(3, 20) Error: Type mismatch at [position]
Meters(2) + Meters(3)
[1] expected: int8 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(30, 1))
[1] expected: int16 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(31, 1))
[1] expected: int32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(32, 1))
[1] expected: int64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(33, 1))
[1] expected: int8 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(48, 1))
[1] expected: int16 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(49, 1))
[1] expected: int32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(50, 1))
[1] expected: int64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(51, 1))
[1] expected: uint8 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(153, 1))
[1] expected: uint16 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(154, 1))
[1] expected: uint32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(155, 1))
[1] expected: uint64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(156, 1))
[1] expected: float32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(228, 1))
[1] expected: float32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(230, 1))
[1] expected: float64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(235, 1))
[1] expected: float64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/arithmetics.nim(237, 1))
[1] expected: set[T] but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/setops.nim(20, 1))
```

#### probes/ch11/distinct-eq-none/distinct-eq-none.nim — exit 1

```nim
import std/syncio
type Meters = distinct int
echo Meters(2) == Meters(2)
```

```
distinct-eq-none.nim(3, 1) Trace: instantiation from here
distinct-eq-none.nim(3, 16) Error: Type mismatch at [position]
Meters(2) == Meters(2)
[1] Meters does not match constraint Enum (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(5, 1))
[1] Meters does not match constraint Enum (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(7, 1))
[1] expected: pointer but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(9, 1))
[1] expected: char but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(12, 1))
[1] expected: bool but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(14, 1))
[1] expected: set[T] but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(16, 1))
[1] expected: ref T but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(19, 1))
[1] expected: ptr T but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(21, 1))
[1] expected: int8 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(61, 1))
[1] expected: int16 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(62, 1))
[1] expected: int32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(63, 1))
[1] expected: int64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(64, 1))
[1] expected: uint8 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(86, 1))
[1] expected: uint16 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(87, 1))
[1] expected: uint32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(88, 1))
[1] expected: uint64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(89, 1))
[1] expected: float32 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(99, 1))
[1] expected: float64 but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(100, 1))
[1] Meters does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(198, 1))
[1] Meters does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/comparisons.nim(204, 1))
[1] expected: string but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/stringimpl.nim(947, 1))
[1] expected: openArray[T] but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system/openarrays.nim(117, 1))
[1] Meters does not match constraint T (declared in ~/.local/opt/nimony/6.0.0/lib/std/system.nim(506, 1))
[1] expected: seq[T] but got: Meters (declared in ~/.local/opt/nimony/6.0.0/lib/std/system.nim(512, 1))
```

#### probes/ch11/distinct-with-bodies/distinct-with-bodies.nim — exit 0

```nim
import std/syncio
type Meters = distinct int
func `+`(lhs, rhs: Meters): Meters = Meters(int(lhs) + int(rhs))
func `$`(v: Meters): string = $int(v) & "m"
echo int(Meters(2) + Meters(3))
echo $Meters(4)
```

```
5
4m
```

#### probes/ch11/distinct-borrow/distinct-borrow.nim — exit 0

```nim
import std/syncio
type Meters = distinct int
func `+`(lhs, rhs: Meters): Meters {.borrow.}
echo int(Meters(2) + Meters(3))
```

```
5
```

---

## Edisi 0.6.3 (tag v0.1.29)

Draft: `chapters/11-objects-enums-distinct/en.md` (`status: drafting`).
Sample: `samples/11-objects-enums-distinct/objects.nim`.
Toolchain: `~/.local/opt/nimony/4ba90a7`, pin `4ba90a781b0b22d0821efaa153c129c37cef6143` (nimony 0.6.3).
Verifier: `./tools/verify-samples.sh` → `SUMMARY 10/10 passed, 0 failed`, exit 0.

Each claim below is what the chapter teaches. The probe is the file in
`probes/ch11/`, run with
`$NIMONY_HOME/bin/nimony c -r <file>`; output is pasted raw, trimmed to the lines that matter. `nim2check.nim`
is the same file compiled with the host compiler `~/.local/opt/nim-2.4.0`, used only where the chapter claims a
Nim 2 difference.

Every claim you verify replaces a row with `held` or `wrong, because …`; do not rewrite the rows I cite.

| # | Claim in the chapter | Probe | Raw output at the pin | Source in chapter |
| --- | --- | --- | --- | --- |
| 1 | An object declaration names a new type with named fields. | `o1.nim` | `1` / `2` / `9` / `0` / `0`, exit 0 | §Objects; `doc/language.md:476` |
| 2 | An unwritten field takes its type's default: `0`, `false`, empty string. | `o3.nim` | `0` / `0` / `false` / `3`, exit 0 | §Objects |
| 3 | Construction fills the fields named and leaves the rest at their defaults. | `o10.nim` | `1`, exit 0 (`P(y)` never named) | §Objects; `doc/language.md:568` |
| 4 | A field may carry its own default; it applies to `T()` and to any field the constructor omits. | `o5.nim` | `2` / `hi` / `7`, exit 0 | §Objects; `doc/language.md:652` |
| 5 | A field the type does not have is rejected at the constructor. | `o14.nim` | `o14.nim(4, 11) Error: undeclared field: 'z' for type P`, exit 1 | §Objects |
| 6 | A field is reachable from another module only with `*`; an unmarked field reads as undeclared. | `vis_a.nim`, `vis_b.nim` | `vis_b.nim(3, 26) Error: undeclared field: 'hidden' for type Widget`, exit 1 | §Objects; `doc/language.md:546-549` |
| 7 | Assignment copies every field; the copy is independent. | `o2.nim` | `1` / `99` / `1` / `42`, exit 0 | §Copy at assignment; `doc/language.md:564` |
| 8 | The copy reaches inside a field: a `seq` field's elements are copied, not shared. | `o12.nim` | `1` / `99`, exit 0 (`a.items[0]` stayed `1`) | §Copy at assignment |
| 9 | A by-value object parameter cannot write the caller's object; a `var` parameter can. | `o2.nim` | `bump(a)` prints `1`; `bumpVar(a)` then `a.x` is `42`, exit 0 | §Copy at assignment |
| 10 | Objects are nominal: two objects with identical fields are different types, and assignment between them is rejected. | `n1.nim` | `n1.nim(8, 5) Error: type mismatch: got: B but wanted: A`, exit 1 | §Objects are nominal; `doc/language.md:548-549` |
| 11 | `==` between two values of the same object type compares field by field, a `seq` field's contents included. | `o17.nim`, `o18.nim` | `o17`: `true` / `false`, exit 0. `o18`: `true` / `false` / `false`, exit 0 | §Objects are nominal — **measured, no doc line found** |
| 12 | `==` between two different object types is rejected. | `o16.nim` | `o16.nim(11, 14) Error: Type mismatch` … `[1] A does not match constraint Enum (… comparisons.nim(5, 1))`, exit 1 | §Objects are nominal |
| 13 | `echo` on a user-defined object is a type error listing `write` overloads; it does not apply `$`. | `o6.nim` | `write stdout, P(x: 1)` / `[2] expected: string but got: P` / `[2] expected: int64 but got: P` …, exit 1 | §Printing an object |
| 14 | With a `$` defined, `echo $p` prints and `echo p` still does not. | `o8.nim` | `(1, 2)`, exit 0 (with `$` applied); `o6` above without | §Printing an object |
| 15 | Nim 2 does apply the `$` overload inside `echo`. | `nim2check.nim` (nim 2.4.0) | `P1`, exit 0 | §Printing an object |
| 16 | The same holds for a distinct type with a `$`: `echo $m` prints, `echo m` fails. | `d11.nim`, `d9.nim` | `d11`: `4m` / `4`, exit 0. `d9`: `write stdout, Meters(4)` / `[2] expected: string but got: Meters`, exit 1 | §Printing an object |
| 17 | An enum is ordered; `ord` returns the position, comparison follows the order, a value may be qualified by its type. | `e1.nim` | `0` / `3` / `3` / `true` / `east`, exit 0 | §Enums; `doc/language.md:182-192` |
| 18 | The built-in `$` prints the value's declared name. | `e1.nim`, `e12.nim` | `e1`: `east`. `e12`: `c` / `b`, exit 0 | §Enums; `doc/language.md:228` |
| 19 | An enum indexes an array and `for` walks its values in order. | `e5.nim` | `5` / `3` / `red` / `green` / `blue`, exit 0 | §Enums; `doc/language.md:223-224` |
| 20 | Explicit ordinals must ascend, an unlisted value is the previous plus one, gaps are allowed. | `e8.nim` | `2` / `4` / `89` / `true`, exit 0 | §Explicit ordinals; `doc/language.md:213-222` |
| 21 | The `(ord, "name")` pair form attaches a string that `$` prints. | `e9.nim` | `1` / `5` / `Q`, exit 0 | §Explicit ordinals; `doc/language.md:228-240` |
| 22 | A hole makes the enum non-ordinal: `inc` is unavailable. | `e2.nim` | `e2.nim(10, 1) Error: Type mismatch at [position]` … `[1] TokenType does not match constraint T (… arithmetics.nim(17, 1))`, exit 1 | §Explicit ordinals; `doc/language.md:223-225` |
| 23 | On a hole-free enum `inc`, `succ` and `pred` work. | `e4.nim` | `green` / `1` / `` (blank) / `red`, exit 0 — see claim 25 for the blank line | §Explicit ordinals |
| 24 | Enum values live in the module's ordinary scope, so naming one `low` or `high` shadows the built-in and breaks `ord`. | `e10.nim` | `e10.nim(4, 9) Error: Type mismatch at [position]` … `[1] auto does not match constraint T (… system.nim(207, 1))`, exit 1 | §Explicit ordinals |
| 25 | An enum has no upper bound check: `inc` past the last member and `Color(7)` both build and print an empty line. | `e13.nim`, `e14.nim` | `e13`: `3` / `` / `false`, exit 0. `e14`: `` (one blank line), exit 0 | §Explicit ordinals; ERRATA watch row |
| 26 | Nim 2 raises on the same increment. | `nim2check.nim` (nim 2.4.0) | `2` then `Error: unhandled exception: over- or underflow [OverflowDefect]`, exit 1 | §Explicit ordinals; ERRATA watch row |
| 27 | A distinct type is incompatible with its base, with an explicit conversion each way. | `d2.nim`, `doc/language.md:1058-1065` | `5` / `3`, exit 0 | §Distinct types |
| 28 | A distinct type has the base's size. | `d13.nim` | `8` / `8`, exit 0 | §Distinct types |
| 29 | Neither direction converts implicitly, and both messages name `int64` because `int` and `int64` are the same type at the pin. | `d1.nim`, `d12.nim` | `d1`: `type mismatch: got: int64 but wanted: Meters`, exit 1. `d12`: `type mismatch: got: Meters but wanted: int64`, exit 1 | §Distinct types; Chapter 9 |
| 30 | Operators are not inherited: `+` and `==` on two `Meters` values are both type errors before you write them. | `d3.nim`, `d4.nim` | `d3`: `type mismatch: got: auto but wanted: int64`, exit 1. `d4`: `[1] expected: int64 but got: Meters (… comparisons.nim(64, 1))` …, exit 1 | §Distinct types |
| 31 | `{.borrow.}` gives the base's implementation, typed as the distinct type. | `d10.nim` | `5`, exit 0 | §Distinct types |
| 32 | A hand-written body is the same thing spelled out. | `d6.nim` | `5`, exit 0 | §Distinct types |
| 33 | A distinct type over an object keeps field access through the conversion. | `d5.nim` | `4`, exit 0 | §Distinct types |

Sample output: 36 lines, identical to the block in `en.md` under §Samples, produced by
`nimony c -r samples/11-objects-enums-distinct/objects.nim` at the pin.

## Questions for the reviewer

**A. Object `==` (claims 11-12).** It works between two values of the same object type and compares field by
field, but I could not name the source: `src/nimony/magics.nim` has no `EqObject`, `lib/std/system` has no
generic `==` for object types, and `doc/language.md` does not mention object equality. Is it a compiler-derived
comparison, and what file and line should the chapter cite instead of "measured at the pin"? If it is invisible
on purpose, the chapter should say what to rely on.

**B. `echo` does not apply `$` (claims 13-16).** Nim 2 prints `P1`; the pin writes `P(x: 1)` into the error
instead. Is that intended narrowing (then it is a Nim 2 delta the book should teach, and I move it into a delta
box), or a defect (then it goes to ERRATA and the chapter stops calling it deliberate-looking)?

**C. Enum bounds (claims 25-26).** `inc` past `high` and `Color(7)` produce a value outside the enum with no
check, printed as an empty line; Nim 2 raises `OverflowDefect`. Defect candidate, or intended (and if intended,
which source line states that an enum value may be out of range)?

**D. `borrow` for distinct operators (claims 30-32).** Is `{.borrow.}` the recommended way to give a distinct
type its base's operators at the pin, or should the book teach the hand-written body and treat `borrow` as a
shortcut? Both run; I want the sentence the chapter leads with.

**E. Shadowing (claim 24).** Naming an enum value `low` or `high` breaks `ord` in the whole module with an
error that names `system.nim(207, 1)` and never mentions the enum. Defect candidate or ordinary scoping the
reader should simply be warned about?

## ERRATA candidates

1. **`echo` does not consult a user-defined `$`** — chapter 11, §Printing an object, `4ba90a7`. Keep or drop
   depends on B. Line to cite if kept: `lib/std/syncio.nim:468` (the `write` instantiation that fails),
   probe `o6.nim`.
2. **Enum values are not bounds-checked on `inc` or conversion** — chapter 11, §Explicit ordinals, `4ba90a7`.
   `inc blue` gives ordinal `3`; `Color(7)` builds. Both print an empty line. Cite `e13.nim`, `e14.nim`, and
   Nim 2's `OverflowDefect` from `nim2check.nim`. Watch row if you judge it intended, defect candidate if not.
3. **Objects compare with `==` but no source states it** — chapter 11, §Objects are nominal, `4ba90a7`.
   Documentation gap rather than a defect: the behaviour is useful and field-wise. Cite `o17.nim`, `o18.nim`.

## What I could not settle in one command

Nothing. Every row above is a single compile-and-run, except claim 11's source attribution, which is question A
rather than an unsettled behaviour — the behaviour itself is measured three ways (`o17`, `o18`, `o16`).

## Technical review — Momo

Reviewer: Momo (Head of Engineering), 2026-11-12. Pin
`4ba90a781b0b22d0821efaa153c129c37cef6143` (nimony 0.6.3), toolchain
`~/.local/opt/nimony/4ba90a7`; Nim 2 contrasts with `~/.local/opt/nim-2.4.0`.

I ran every probe in `ch11-probes/` myself with `$NIMONY_HOME/bin/nimony c -r`; every line I quote
below is from my own run. I added `rv1`–`rv17` to the same folder for the checks this review needed.

My verifier run:

```
$ ./tools/verify-samples.sh
toolchain ~/.local/opt/nimony/4ba90a7/bin/nimony 0.6.3 pin 4ba90a7
PASS samples/11-objects-enums-distinct/objects.nim exit=0
SUMMARY 10/10 passed, 0 failed
VERIFY_EXIT=0
```

The sample's 36 output lines are byte-identical to `en.md:303-338` (`diff` empty, exit 0), and
`nimony c -r samples/11-objects-enums-distinct/objects.nim` exits 0.

### Verdict per claim

| # | Verdict | Evidence from my run |
| --- | --- | --- |
| 1 | held | `o1`: `1` / `2` / `9` / `0` / `0`, exit 0. |
| 2 | held | `o3`: `0` / `0` / `false` / `3`, exit 0. |
| 3 | held | `o10`: `1`; `rv1`: `echo Point(x: 1).y` prints `0`, exit 0. |
| 4 | held | `o5`: `2` / `hi` / `7`; `rv3`: `P(a: 7).b` prints `hi`, exit 0. |
| 5 | held | `o14`: `undeclared field: 'z' for type P`, exit 1. |
| 6 | held | `vis_b`: `undeclared field: 'hidden' for type Widget`, exit 1. |
| 7 | held | `o2`: `1` / `99` / `1` / `42`, exit 0. |
| 8 | held | `o12`: `1` / `99`, exit 0. |
| 9 | held | `o2`: `bump` prints `1`, `bumpVar` then `a.x` is `42`; `rv4` `cannot mutate expression v.x`, `rv5` and `rv6` `cannot pass v.items to var/out T parameter`, all exit 1. |
| 10 | held | `n1`: `type mismatch: got: B but wanted: A`, exit 1. |
| 11 | held, source found | `o17`: `true` / `false`; `o18`: `true` / `false` / `false`. The source is `lib/std/system.nim:463`, `func ==*[T: tuple|object]`, not compiler magic; see A. |
| 12 | held | `o16`: `[1] A does not match constraint Enum (comparisons.nim(5, 1))`, then `[2] expected: A but got: B (system.nim(463, 1))`, exit 1. |
| 13 | held | `o6`: `write stdout, P(x: 1)` plus the `write` candidate list, exit 1. |
| 14 | held | `o8`: `(1, 2)`, exit 0; `rv2`: with `$` defined, `echo P(x: 1)` still fails inside `write`, exit 1. |
| 15 | held | `nim2check` (2.4.0): `P1`, exit 0. |
| 16 | held | `d11`: `4m` / `4`, exit 0; `d9`: `write stdout, Meters(4)` plus candidates, exit 1. |
| 17 | held | `e1`: `0` / `3` / `3` / `true` / `east`, exit 0. |
| 18 | held | `e1`: `east`; `e12`: `c` / `b`, exit 0. |
| 19 | held | `e5`: `5` / `3` / `red` / `green` / `blue`, exit 0. |
| 20 | **wrong** | The pin does not enforce ascending ordinals: `rv11` (`a = 5, b = 3, c`) compiles, prints `5` / `3` / `4` / `false` / `b`, exit 0. "Unlisted = previous + 1" holds (`rv12`: `2` / `3`); gaps hold (`e8`: `2` / `4` / `89` / `true`). See corrections 6 and ERRATA 4. |
| 21 | held | `e9`: `1` / `5` / `Q`, exit 0. |
| 22 | held | `e2`: `inc` rejected with `TokenType does not match constraint T (arithmetics.nim(17, 1))`, exit 1; `rv13`: `invalid array index type: T`, exit 1. |
| 23 | half | `e4`: `green` / `1` / `` (blank) / `red`, exit 0. `inc` and `pred` in range work; `succ(blue)` leaves the set and prints the same empty line as claim 25. The row must not say all three simply "work". |
| 24 | **wrong (cause)** | `e10`: `ord(low)` gives `[1] auto does not match constraint T (system.nim(207, 1))`, exit 1, but the enum member is intact: `rv9` `ord(Level.low/high/mid)` prints `0` / `1` / `2`, exit 0. The built-in `low`/`high` procs (`basic_types.nim:113-116`) win the unqualified name; the member does not shadow them. See E. |
| 25 | held | `e13`: `3` / `` / `false`, exit 0; `e14`: one blank line, exit 0; `rv17`: `Color(7)` and `Color(-1)` from variables both build, two blank lines, exit 0. |
| 26 | held | `nim2check`: `2` then `OverflowDefect`, exit 1. The conversion half is different; see correction 8. |
| 27 | held | `d2`: `5` / `3`, exit 0. |
| 28 | held | `d13`: `8` / `8`, exit 0. |
| 29 | held | `d1`: `got: int64 but wanted: Meters`, exit 1; `d12`: first line `got: Meters but wanted: int64`, exit 1. A cascade follows because the failed declaration poisons `i`; quote the first line only. |
| 30 | held | `d3`: `got: auto but wanted: int64`, exit 1; `d4`: candidate list including `[1] expected: int64 but got: Meters (comparisons.nim(64, 1))`, exit 1. |
| 31 | held | `d10`: `5`, exit 0. |
| 32 | held | `d6`: `5`, exit 0. |
| 33 | held | `d5`: `4`, exit 0. |

### Answers to A–E

One line each:

| Q | Answer |
| --- | --- |
| A | `lib/std/system.nim:463`, `func ==*[T: tuple|object]`, field by field — source exists, doc gap, not an open question. |
| B | Documented narrowing: the `echo` template applies no `$` (`doc/language.md:466-471`, `syncio.nim:465-468`) — Nim 2 delta, drop ERRATA 1. |
| C | Watch row: checks key on `range` types only (`contracts_fir.nim:2551-2569`, `:2492-2500`); no source promises an enum check. |
| D | `borrow` is intended and documented (`doc/porting.md:51-62`, `semborrow.nim:17-60`); lead with the explicit body, use `func`. |
| E | Ordinary scoping: the built-in `low`/`high` procs win the unqualified name (`basic_types.nim:113-116`); qualify `Level.low`, no defect. |

Detail:

**A. Object `==` (claims 11–12).** Not compiler magic and not unmeasured: it is the library generic
`func ==*[T: tuple|object](x, y: T): bool` at `lib/std/system.nim:463`, which walks `fields(x, y)` and
returns false on the first `!=`; a `seq` field therefore compares through the seq `==`
(`lib/std/system.nim:470-480`). `doc/language.md` has no paragraph on object equality — that is a
documentation gap, not an open question. `o16` already cites the decisive candidate:
`[2] expected: A but got: B (system.nim(463, 1))`. The chapter must cite that line and stop calling the
source unknown.

**B. `echo` does not apply `$` (claims 13–16).** Documented, so intended: `doc/language.md:466-471`
prints Nimony's `echo` template (`for a in unpack(): stdout.write a`), with no `$` converter;
`lib/std/syncio.nim:465-468` is the same code. `doc/porting.md:346-347` says "Objects deliberately have
no generic `$`: define one for the object type instead", and `:341` records `$aDistinct` → `$Base(x)`.
This is a Nim 2 delta the book teaches, not a defect: drop ERRATA candidate 1.

**C. Enum bounds (claims 25–26).** Intended by the machinery, but undocumented. `checkSuccPred`
(`contracts_fir.nim:2551-2569`) returns unless `staticRangeBounds` finds a `range[lo..hi]` type; enums
are not range types. The conversion side is the same: `checkRangeAssign` (`contracts_fir.nim:2492-2500`,
called for `ConvX`/`HconvX` at `:4207-4213`) only checks range targets. No source line promises a check
on enum `inc` or conversion, so keep it as a watch row, not a filed defect. The chapter must keep saying
it is not correct behaviour.

**D. `{.borrow.}` for distinct operators (claims 30–32).** Intended and documented:
`doc/porting.md:51-62` shows exactly `proc ==*(a, b: MyDistinct): bool {.borrow.}` and warns that
`{.borrow.}` does not carry `noSideEffect` — use `func`. `semborrow.nim:17-60` generates the body by
converting each distinct parameter to the base with `dconv`, calling the base operation, and converting
the return back; `tdistinctnoeq.nim` expects the unborrowed `==` to fail. Lead with the hand-written body
because it states the operation, present `borrow` as the shortcut when the operation is exactly the
base's, and add the func/proc caveat.

**E. `low`/`high` shadowing (claim 24).** Ordinary scoping, not a defect. The built-ins are procs over
`typedesc` (`lib/std/system/basic_types.nim:113-116`), so in argument position the unqualified name
resolves to the proc, not the enum member; the member is intact under qualification (`rv9`: `Level.low`
is `0`). The chapter's causal sentence is backwards and its advice is weaker than needed: qualify the
value (or avoid the names). The diagnostic is poor — it names `system.nim(207, 1)` and never the enum —
but a bad message is not a language defect.

### ERRATA rulings

1. **`echo` does not consult a user-defined `$` — drop.** Documented at `doc/language.md:466-471`,
   `lib/std/syncio.nim:465-468`, `doc/porting.md:346-347`. Move it to a Nim 2 delta box; no ERRATA row.
2. **Enum values are not bounds-checked — keep as a watch row.** Cite `contracts_fir.nim:2551-2569` and
   `:2492-2500` for the range-only checks, probes `e13`, `e14`, `rv17`. Sharpen the Nim 2 half: the
   literal `Color(7)` is a compile error (`rv14`: `7 can't be converted to Color`), a computed one raises
   `RangeDefect` (`rv15`), and `inc` raises `OverflowDefect` (`nim2check`).
3. **Object `==` with no source — keep as a documentation-gap row, rewritten.** The source is
   `lib/std/system.nim:463`; the gap is that `doc/language.md` never mentions object equality. Not a
   defect.
4. **New: descending explicit ordinals are accepted**, against `doc/language.md:213-215` ("have to be in
   ascending order"). `rv11`: `a = 5, b = 3, c` compiles, ord `5` / `3` / `4`, `a < b` is `false`, `b`
   prints, exit 0. `takeExplicitValue` (`semdecls.nim:655-660`) only marks a hole when the value is not
   the previous plus one; there is no order check. Watch row, documentation gap — do not file a defect
   without a source that promises the check.

### Text corrections in `en.md`

1. `44`: split the citation. `doc/language.md:568-583` only says fields may be omitted; that an omitted
   field takes its type's default (`0`, `false`, empty string) is measured (`o1`, `o3`), not in that
   paragraph.
2. `128`: after the `A does not match constraint Enum` line, add the decisive candidate the reader will
   see: `[2] expected: A but got: B (system.nim(463, 1))`.
3. `131-134`: replace the "open question for Engineering" sentence. `==` is `lib/std/system.nim:463`,
   `func ==*[T: tuple|object]`, field by field through `fields`; say the manual has no paragraph on it
   (documentation gap) and cite the line.
4. `148-159`: replace "Whether that stays is a question for Engineering" with the documented fact: the
   `echo` template (`doc/language.md:466-471`, `syncio.nim:465-468`) applies no `$`, and
   `doc/porting.md:346-347` says objects deliberately have no generic `$`. Move the Nim 2 contrast into
   a delta box and keep claim 15.
5. `188-189`: "the same text the value was declared with" needs "unless the value carries an attached
   string; see the next section".
6. `193-194`: after the ascending rule, add that the pin does not enforce it. `a = 5, b = 3` compiles
   (`rv11`), the enum becomes holey, ord is `5` / `3` / `4`, and comparisons follow the values (`a < b`
   is `false`). Teach the doc rule, warn that a descending list is not rejected.
7. `218-220`: flip the cause. The enum member does not shadow the built-ins; the `low`/`high` procs
   (`basic_types.nim:113-116`) win the unqualified name, so `ord(low)` sees the proc. `Level.low` is `0`
   (`rv9`). Advise qualification, not just avoidance.
8. `222-226`: "Nim 2 raised on both" is imprecise. A literal `Color(7)` is a compile error in Nim 2
   (`rv14`), a computed one raises `RangeDefect` (`rv15`), and `inc blue` raises `OverflowDefect`
   (`nim2check`). Add the mechanical reason: the checks key on `range` types
   (`contracts_fir.nim:2551-2569`, `:2492-2500`), so an enum is unchecked at the pin.
9. `249-251`: the `int64` naming depends on the expression, not on the distinct's base. An `int` literal
   names `int64` even for `distinct int32` (`rv7`), while a value already held in `int32` names `int32`
   (`rv8`). Reword; do not tell readers porting an `int32` distinct to expect `int64` in every message.
10. `254-267`: lead with the explicit body (`Meters(int(a) + int(b))`) as the definition, then
    `{.borrow.}` as the shortcut; add that `borrow` does not carry `noSideEffect`, so pure operators are
    `func` (`doc/porting.md:51-62`).
11. `265`: "borrow copies the base type's implementation" → the compiler generates a body that converts
    each distinct operand to the base, calls the base operation, and converts the result back
    (`semborrow.nim:17-60`).
12. `215`: `succ(blue)` prints an empty line because it produces ordinal `3` — the same missing check as
    below; say that instead of leaving "(out of range, see below)" unexplained.
13. `367-368` (Check 12): "check `ord` before incrementing" does not prevent anything; replace with "do
    not `inc` a value that is already `high`; compare first".

### Left open

None. Every row above is a single compile-and-run at the pin, except claim 20 (`rv11`), claim 24
(`rv9` plus the source), and the Nim 2 contrasts, which were run with `nim 2.4.0` (`nim2check`, `rv14`,
`rv15`).

One statement in `en.md` had no source and is also wrong at the pin: the "must ascend" rule at line 193
(`rv11`). Everything else that states compiler behaviour now has a probe and, wherever one exists, a
source line.
