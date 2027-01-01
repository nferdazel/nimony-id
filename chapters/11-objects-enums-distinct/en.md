---
chapter: 11
title: Objects, Enums, and Distinct Types
job: Model data with nominal `object` types, ordinal `enum` types and representation-sharing `distinct` types, and explain value copy at assignment.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/11-objects-enums-distinct/objects.nim"]
glossary_added: ["nominal type", "enum type", "borrow"]
---

# Objects, Enums, and Distinct Types

## What this chapter is for

Chapter 10 chose a container by what the data has to do. This chapter names the data itself. An `object`
gives a shape of related fields one name, so a routine can take a `Point` instead of two integers in a fixed
order. An `enum` names a fixed set of values and orders them, so `Color` is not a stand-in for `int`. A
`distinct` type keeps one representation and refuses to mix with its base, so a distance in metres cannot be
added to a duration in seconds by accident.

All three are ordinary value types, and the rule from Chapter 10 holds: assignment copies. What changes is
what the compiler is willing to let you mix. An object is nominal, so two objects with identical fields are
still two types. An enum's values are ordered and can be walked. A distinct type shares bytes with its base
and shares nothing else.

## Objects

An object is a named set of fields, each with its own type (`doc/language.md:541-544`). Declaring one names a new
type. Two objects that happen to look alike are still different types.

```nim
type Point = object
  x: int
  y: int
```

A field that the constructor does not name still has a value. The manual says that the constructor does not
need every field (`doc/language.md:649`). The probe below measures the value of an omitted `int` field at 6.0.0
(`probes/ch11/defaults`). This chapter does not state the zero values of `bool` or `string`, because they are
not measured here.

A field may also declare its own default. The default applies to `Badge()` and to any field the constructor
leaves out (`doc/language.md:717-731`). In the same probe, `Badge().label` prints `new`, and `Badge(level: 4).label`
keeps `new`, because the constructor sets only `level`.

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

Two mistakes are worth knowing by their message. Naming a field the type does not have is rejected at the
constructor (`probes/ch11/undeclared-field`). Leaving a field out is not a mistake. It takes its default.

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

A field is reachable from another module only if it is marked with `*` (`doc/language.md:612-613`). From
outside the module, an unmarked field reads as `undeclared field: 'hidden' for type Widget`
(`probes/ch11/hidden-field`, where `widget.nim` declares `hidden: int` without `*`). The compiler does not
distinguish "hidden" from "not there", and that is the point.

### Copy at assignment

Objects are values. The assignment operator for tuples and objects copies each component
(`doc/language.md:629`). After the copy, the two objects are independent (`probes/ch11/copy-plain`):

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

The copy reaches inside a field. An object that holds a `seq` copies the sequence's elements, so writing through
the copy leaves the original alone (`probes/ch11/copy-seq-field`):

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

This also explains the parameter rule from Chapter 10. A by-value object parameter is not a place, so a routine
cannot write the caller's object. `var` is what makes it writable.

### Objects are nominal

This is the part a reader with a C background has to unlearn. A tuple is structural: two tuples with the same
field types in the same order are the same type. An object is nominal: two objects with identical fields are
different types (`doc/language.md:613-614`). The compiler refuses the assignment (`probes/ch11/nominal-assign`):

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

The same rule governs comparison. `==` works between two values of the *same* object type and compares field
by field, sequences included (`probes/ch11/eq-same`):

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

That equality is not compiler magic. It is the library generic `func ==*[T: tuple|object](x, y: T): bool` at
`lib/std/system.nim:506-510`. It walks `fields(x, y)` and returns false on the first unequal field. A `seq`
field compares through the `seq` equality at `lib/std/system.nim:512`. Comparing two different object types
is refused (`probes/ch11/eq-different`). The compiler prints `Type mismatch at [position]` and 24 candidate
lines. The second-to-last candidate names the generic: `[2] expected: A but got: B (system.nim(506, 1))`.
`doc/language.md` has no paragraph on object equality. That is a documentation gap, recorded in `ERRATA.md`,
not a defect in the language.

What a reader needs is the consequence: a different type is a different type, so a name for the data buys you a
check, not a comment.

### Printing an object costs a `$`

`echo` writes built-in types. A user-defined object is not one of them, so `echo p` is a type error. The error
lists the `write` overloads the compiler tried. The excerpt below shows the first two of eleven candidates
(`probes/ch11/echo-object`):

```
write stdout, P(x: 1)
[2] expected: string but got: P
[2] expected: bool but got: P
...
```

`echo` does not apply `$` for you. Define `$` and apply it yourself (`probes/ch11/echo-dollar`):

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

Without the `$` call, `echo p` fails the same way (`probes/ch11/echo-plain-after-dollar`).

The same holds for a distinct type with a defined `$`: `echo $m` prints, and `echo m` does not
(`probes/ch11/distinct-dollar-echo` and `probes/ch11/distinct-echo-plain`). That is documented, not a bug.
Nimony's `echo` template loops over `unpack()` and writes each argument, with no `$` converter
(`lib/std/syncio.nim:513-516`). `doc/porting.md:393-394` says objects have no generic `$`, so
define one for the object type. For a distinct type, `doc/porting.md:390` says `$` is not borrowed automatically.

> **Nim 2 delta — `echo` no longer applies your `$`**
>
> *What Nim 2 did* → `echo p` found the `$` overload and printed `P1`, with the same source
> (measured in the 0.6.3 edition, at `~/.local/opt/nim-2.4.0`, probe `nim2check.nim`).
> *What Nimony does* → the `echo` template above writes the value itself; a user-defined `$` is a routine you
> call, so write `echo $p`.
> *What breaks if you keep the habit* → `echo` of an object fails with `write stdout, P(x: 1)` and a candidate
> list, and the fix is not to define `$` but to apply it.

## Enums

An enum names a fixed set of values and gives them an order (`doc/language.md:197-201`). The order is the order
of declaration, and `ord` returns the position. An enum without holes is ordinal, so it can index an array and
`for` can walk it. The probe below shows both (`probes/ch11/enum-basic`):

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

The built-in `$` prints the value's name (`doc/language.md:243-245`). Explicit ordinals and string values change
what `$` prints, as the next two sections show.

### Explicit ordinals, holes, and names

A value may be given an explicit ordinal. The values must ascend, and a value without one gets the previous
value plus one. Gaps are allowed (`doc/language.md:225-236`). At 6.0.0 the compiler enforces the ascending rule
(`src/nimony/semdecls.nim:946-949`, `probes/ch11/enum-descending`):

```nim
import std/syncio
type T = enum
  a = 5, b = 3, c
echo ord(c)
```

```
enum-descending.nim(3, 14) Error: enum field values must be in ascending order
```

Write the list in ascending order. A list in ascending order builds and keeps the ordinals you gave
(`probes/ch11/enum-explicit`):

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

The pair form attaches a string to the value, and `$` prints that string (`doc/language.md:243-258`).

A hole is the price of explicit ordinals. An enum with a hole is not ordinal. It cannot index an array, and
`inc`, `dec`, `succ` and `pred` are unavailable (`doc/language.md:238-240`). The probe shows the `inc` error
(`probes/ch11/enum-hole-inc`):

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

On a hole-free enum, `inc` is available, and nothing stops it from leaving the set (`probes/ch11/enum-inc`):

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

`succ(blue)` returns ordinal 3, which is not a member, so it prints as an empty line. The next probe shows the
same value with its ordinal and a comparison (`probes/ch11/enum-past-last`):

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

Two rough edges, both measured at 6.0.0. First, `low` and `high` are built-in procs over a `typedesc`
(`lib/std/system/basic_types.nim:116-119`). In argument position, the unqualified name resolves to the proc, not
to the enum member. So an enum with a member named `low` fails in `ord(low)`, and the message never names your
enum (`probes/ch11/enum-low-name`):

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

The member itself is intact. `ord(Level.low)` is `0` (`probes/ch11/enum-low-qualified`). So qualify the value as
`Level.low`, or avoid the two names.

```nim
import std/syncio
type Level = enum
  low, high
echo ord(Level.low)
```

```
0
```

Second, an enum has no upper-bound check on `inc` or on conversion. `Color(7)` on a three-value enum builds and
prints an empty line (`probes/ch11/enum-literal-7`). `Color(-1)` built from a variable does the same
(`probes/ch11/enum-computed-neg`):

```nim
import std/syncio
type Color = enum
  red, green, blue
echo Color(7)
```

```

```

```nim
import std/syncio
type Color = enum
  red, green, blue
var n = -1
echo Color(n)
```

```

```

The probes show no runtime check at 6.0.0. The reason is in the compiler's range logic, which is a reading of
the source and not a measurement: `staticRangeBounds` in `src/nimony/contracts_fir.nim:879-890` returns bounds
only for a range type (`RangetypeT`), and an enum is not one.

Nim 2 refuses a literal `Color(7)` at compile time, raises `RangeDefect` for a computed value, and raises
`OverflowDefect` on `inc blue`. Those Nim 2 facts were measured again on Nim 2.4.4 (Homebrew) for this edition, and they hold there. Nim 2.4.0,
the host of the 0.6.3 edition, is not installed here, so its measurements are carried from 0.6.3. The enum case is recorded in `ERRATA.md` as a watch row,
not taught as correct behaviour. Do not walk an enum past its last value, and validate a converted integer
before you trust it.

## Distinct types

A distinct type is a new type derived from a base type. It is incompatible with its base, and explicit
conversions are allowed in each direction (`doc/language.md:1123-1131`). It shares the base's representation and
nothing else (`probes/ch11/distinct-basic`):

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

The conversions must be written. Neither direction is implicit (`probes/ch11/distinct-literal`):

```nim
import std/syncio
type Meters = distinct int
var m: Meters = 5
```

```
distinct-literal.nim(3, 17) Error: type mismatch: got: int64 but wanted: Meters
```

The other direction fails the same way (`probes/ch11/distinct-to-int`):

```nim
type Meters = distinct int
var i: int = Meters(4)
```

```
distinct-to-int.nim(2, 20) Error: type mismatch: got: Meters but wanted: int64
```

The `int64` in those messages is not a typo. At this pin `int` and `int64` are the same type, which Chapter 9
established. Which name a message uses follows the expression, not the base of the distinct type. An `int`
literal names `int64` even for `distinct int32` (`probes/ch11/distinct-int32-literal`). A value already held in
`int32` names `int32` (`probes/ch11/distinct-int32-value`):

```nim
import std/syncio
type Meters = distinct int32
var m: Meters = 5
```

```
distinct-int32-literal.nim(3, 17) Error: type mismatch: got: int64 but wanted: Meters
```

```nim
import std/syncio
type Meters = distinct int32
var v: int32 = 5
var m: Meters = v
```

```
distinct-int32-value.nim(4, 17) Error: type mismatch: got: int32 but wanted: Meters
```

Read the message you get. Do not assume it says `int64`.

Operators are not inherited either. `Meters(2) + Meters(3)` is a type error, and so is `Meters(2) == Meters(2)`,
until you write the operator (`probes/ch11/distinct-plus-none` and `probes/ch11/distinct-eq-none`). The first
error lists 17 candidate lines for `+` and 24 for `==`. Write the body first. It states the operation
(`probes/ch11/distinct-with-bodies`):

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

When the operation is exactly the base's, `{.borrow.}` is the shortcut (`probes/ch11/distinct-borrow`):

```nim
import std/syncio
type Meters = distinct int
func `+`(lhs, rhs: Meters): Meters {.borrow.}
echo int(Meters(2) + Meters(3))
```

```
5
```

`borrow` does not copy a body. The compiler generates one that converts each distinct operand to the base, calls
the base operation, and converts the result back (`src/nimony/semborrow.nim:17-73`). It does not carry
`noSideEffect` over from the base type, so an operator that should be pure is declared with `func`
(`doc/porting.md:61-77`). A hand-written body is the same thing spelled out, and it is what you need when the
operation is not the base's.

The base need not be numeric. A distinct type over an object keeps the field access of the base through the
conversion, and adds a name that the field alone does not carry:

```nim
import std/syncio
type Reading = object
  value: int
type Sample = distinct Reading

var s = Sample(Reading(value: 7))
echo s.Reading.value    # 7
```

The sample prints this value as its last line.

What a distinct type buys, in one sentence: the field layout is the base's, the arithmetic is none of it, and
a routine that asks for `Meters` cannot be handed an `int` or a `Seconds` by mistake.

## Samples

One file proves the chapter: `samples/11-objects-enums-distinct/objects.nim`. Run it through both backends. The
output is the same under each:

```
$ nimony c -r samples/11-objects-enums-distinct/objects.nim
$ nimony n -r samples/11-objects-enums-distinct/objects.nim
```

Its output, in order:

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

The first five are the point: `x`, `y`, `y` after assignment, then the two defaults of `Point()`. `new` and
`4` are the declared field default and the constructor's override. Then `a`, `1`, `b`, `99`: the copy's name
and element changed while the original kept its own. `10` and `11` are the by-value sum and `x` after
`moveRight`; `(11, 9)` is `$p`. The enum block runs `0`, `2`, `true`, `green`, `1` for the ordinal, the order,
the qualification and `ord` through method syntax, then `5`, `3`, and the three values `for` walked. `2` and
`89` are the explicit ordinals; `word`, `number`, `symbol` are what `$` prints. Then `4`, `4`, `8`, `8` —
both conversions and both sizes — and `5`, `4m` for the borrowed `+` and the distinct `$`. The last `7` is the
field read through the distinct conversion.

## Checks

1. Declare `type Point = object` with `x, y: int`, then `echo Point(x: 1).y`. Expected: `0`.
2. Give a field a default (`label: string = "new"`), print `Badge().label` and `Badge(label: "x").label`.
   Expected: `new` and `x`.
3. Construct with a field the type does not have. Expected: `undeclared field: 'z' for type P`.
4. Copy an object and change a field on the copy. Expected: the original is unchanged.
5. Copy an object whose field is a `seq`, then write `b.items[0] = 99`. Expected: `a.items[0]` is still `1`.
6. Declare two objects with the same single field and assign one to the other. Expected: `type mismatch:
   got: B but wanted: A`.
7. `echo` an object with no `$`. Expected: `write stdout, P(x: 1)` and a candidate list. Define a `$` for it,
   then print `echo $p`. Expected: it prints.
8. Print `ord(blue)`, `red < blue` and `Color.green` for a three-value enum. Expected: `2`, `true`, `green`.
9. Index an `array[Color, int]` with `green` and print `.len`. Expected: the value you stored, then `3`.
10. Declare an enum with `a = 2, b = 4, c = 89` and call `inc` on one value. Expected: it does not build —
    the enum is no longer ordinal.
11. Name an enum value `low` or `high` and call `ord` on it. Expected: a type error, not a wrong number.
12. `inc` an enum value at its last member. Expected: it builds and the value prints as an empty line —
    do not rely on that; do not `inc` a value that is already `high`, compare first.
13. Build `Meters(4)`, print `int(m)`, `sizeof(Meters)` and `sizeof(int)`. Expected: `4`, `8`, `8`.
14. Write `var m: Meters = 5`. Expected: `got: int64 but wanted: Meters`.
15. Write `Meters(2) + Meters(3)` with no operator defined. Expected: a type error. Add
    `{.borrow.}` to a `+` and print `int(...)`. Expected: `5`.
