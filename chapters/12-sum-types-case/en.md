---
chapter: 12
title: Sum Types and Exhaustive `case`
job: Express alternatives as variants and match the discriminator with an exhaustive `case`, preferring that over sentinel fields and flags.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/12-sum-types-case/sumtypes.nim"]
glossary_added: ["sum type", "discriminator", "exhaustive case"]
---

# Sum Types and Exhaustive `case`

## What this chapter is for

A shape is a circle, a rectangle or a triangle, and each one needs different data to describe it. The
temptation is one object with every field and a `kind` flag, where half the fields are dead on any given
value. The next temptation is a boolean: `isCircle`, then `isRectangle`, then a third flag for the case
neither one covers.

A **sum type** — a variant object — says it once. The object has a **discriminator**: a field holding which
alternative this value is. Each alternative owns its fields, and the fields of the other alternatives are not
part of that value at all. A `case` over the discriminator then lists every alternative, and the compiler
refuses to build a `case` that misses one.

That refusal is the point of the chapter. It is a compile-time check, and it is the reason to prefer this
shape over flags: a new alternative breaks every `case` that forgot it, in the build, not in production.

## The shape of a variant

A `case` section inside an object declares the alternatives (`doc/language.md:657-700`):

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
```

`kind` is the discriminator. It must be an ordinal type: an enum, an integer or a `bool` (`doc/language.md:692`).
A `string` selector is rejected with `selector must be of an ordinal type` (`src/nimony/sem.nim:3829`):

```nim
type
  Shape = object
    case kind: string
    of "circle":
      radius: float
```

```
string-selector.nim(3, 5) Error: selector must be of an ordinal type
```

A holey enum, the kind Chapter 11 showed with explicit ordinals and gaps, is rejected with the same message.
`isOrdinalType` (`src/nimony/typeprops.nim:17-30`) admits a holey enum only when the caller allows holes. The
selector check calls it without that allowance (`src/nimony/sem.nim:3828-3829`):

```nim
type
  TokenType = enum
    a = 2, b = 4, c = 89
  Shape = object
    case kind: TokenType
    of a:
      x: int
```

```
holey-selector.nim(5, 5) Error: selector must be of an ordinal type
```

The section must cover every value, or end in `else` (`doc/language.md:692-693`). Omitting one is a build error
at the declaration, and the message lists what is missing:

```nim
type
  Kind = enum Circle, Rectangle, Triangle
  Shape = object
    case kind: Kind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
```

```
missing-branch.nim(4, 5) Error: not all cases are covered; missing: {Triangle}
```

A construction that names the missing alternative reports the same information through the object's error
node. The line is the `case` line, and the message arrives wrapped and escaped:

```nim
type
  Kind = enum Circle, Rectangle, Triangle
  Shape = object
    case kind: Kind
    of Circle:
      radius: float
    of Rectangle:
      width, height: float
var s = Shape(kind: Circle, radius: 1.0)
```

```
[Error] construct-missing.nim(4, 5) illformed AST inside case object: (err . "not all cases are covered; missing\3A \7BTriangle\7D")
```

Read that as `not all cases are covered; missing: {Triangle}`. In the escaped text, `\3A` is `:` and `\7B` and `\7D` are the
braces. The object section keeps an error node from the declaration, and building a value of the type reports `illformed AST inside case object` (`src/nimony/sem.nim:5464`), which is why the
wrapper appears only when the type is used. The packaging is ugly, and it is recorded in `ERRATA.md` rather than
taught as normal output.

`else` is accepted in the section, and its fields belong to every value the `of` branches did not name:

```nim
import std/syncio
type
  Kind = enum Circle, Rectangle, Triangle
  Shape = object
    case kind: Kind
    of Circle:
      radius: float
    else:
      width: float
let s = Shape(kind: Rectangle, width: 2.0)
echo s.width
```

```
2.0
```

For an enum, writing every member is the better habit: `else` hides the member a later edit adds.

Two more rules, both rejected at the declaration:

- One name may not appear in two branches. `of Circle: radius: float` beside `of Rectangle: radius: float` gives
  `attempt to redeclare: radius`. The branches share storage, as the `sizeof` numbers below measure, so one field
  name cannot stand for two branches of a single value (`src/nimony/semdecls.nim:770`):

  ```nim
  type
    Kind = enum Circle, Rectangle
    Shape = object
      case kind: Kind
      of Circle:
        radius: float
      of Rectangle:
        radius: float
  ```

  ```
  redeclare.nim(8, 7) Error: attempt to redeclare: radius
  ```

- In this form the discriminator is a named field. Leaving the name out is a parse error: `case bool` with no name
  gives `':' or '=' expected, but got 'keyword of'`. The
  anonymous form — `case` with no name and no selector — is the sum type of a later section, and its `else` is
  refused (`src/nimony/sem.nim:3668`):

  ```nim
  type
    Flag = object
      case bool
      of true:
        x: int
      of false:
        y: int
  ```

  ```
  case-bool.nim(4, 5) Error: ':' or '=' expected, but got 'keyword of'
  case-bool.nim(4, 5) Error: ':' or '=' expected, but got 'keyword of'
  ```

## Constructing a variant

A construction names the discriminator and the fields of that one alternative. The fields of other alternatives are
not written, and the ones left out take their default (`doc/language.md:694-698`):

```nim
import std/syncio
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
echo Shape(kind: Rectangle, width: 1.0).height
echo Shape(kind: Rectangle).width
```

```
0.0
0.0
```

The discriminator is checked against the fields you name. Three rejections are worth recognising by their message
(`src/nimony/sem.nim:5366-5380`). Each probe uses the `Shape` declaration above:

| What you wrote | What the compiler says |
| --- | --- |
| `Shape(kind: Circle, width: 3.0)` (`probes/ch12/reject-conflict`) | `a case selecting discriminator 'kind' with value 'Circle' appears in the object construction, but the field(s) 'width' are in conflict with this value.` |
| `Shape(kind: Circle, radius: 1.0, width: 3.0)` (`probes/ch12/reject-together`) | `The fields 'radius' and 'width' cannot be initialized together, because they are from conflicting branches in the case object.` |
| `Shape(radius: 1.0)`, no discriminator (`probes/ch12/reject-nodisc`) | `cannot prove that it's safe to initialize 'radius' with the runtime value for the discriminator 'kind'.` |

Each of these is reported at the construction line with column 14.

At this pin a `const` discriminator builds, and the branch field follows the value of the constant. A qualified
name such as `ShapeKind.Circle` builds too (`probes/ch12/const-disc`):

```nim
import std/syncio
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
const k = Circle
let s = Shape(kind: k, radius: 1.0)
echo s.radius
let ok = Shape(kind: ShapeKind.Circle, radius: 1.0)
echo ok.radius
```

```
1.0
1.0
```

With no branch field named, a runtime discriminator builds, and the branch fields start at their defaults
(`probes/ch12/runtime-disc`):

```nim
import std/syncio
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
var k = Rectangle
let s = Shape(kind: k)
echo s.width
echo s.kind
```

```
0.0
Rectangle
```

A variable of the type that no construction sets takes the first branch: `kind` is `Circle`, and that branch's fields
are zero (`probes/ch12/default-value`):

```nim
import std/syncio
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
var d: Shape
echo d.kind
echo d.radius
echo d.width
echo Shape().kind
```

```
Circle
0.0
0.0
Circle
```

## Matching with a `case`

The `case` statement from Chapter 6 is the tool here. It takes the discriminator and lists the alternatives
(`doc/language.md:1891-1986`):

```nim
func area(s: Shape): float =
  case s.kind
  of Circle:
    result = PI * s.radius * s.radius
  of Rectangle:
    result = s.width * s.height
  of Triangle:
    let p = (s.a + s.b + s.c) / 2.0
    result = sqrt(p * (p - s.a) * (p - s.b) * (p - s.c))
```

`PI` and `sqrt` come from `std/math`, which the sample imports.

The expression form works the same way and yields a value (`doc/language.md:2203-2215`):

```nim
let label =
  case r.kind
  of Circle: "round"
  of Rectangle: "boxy"
  else: "pointy"
```

### What the compiler checks

At this pin the check is `checkExhaustiveness` (`src/nimony/sem.nim:3209`). The `case` statement and the `case`
expression reach it through `semCaseImpl` (`src/nimony/sem.nim:3920`). Leave an enum member out and the build stops
at the `case` head with the missing values named:

```nim
type
  ShapeKind = enum Circle, Rectangle, Triangle
proc name(k: ShapeKind): string =
  case k
  of Circle: "circle"
  of Rectangle: "rect"
```

```
case-missing.nim(4, 3) Error: not all cases are covered; missing: {Triangle}
```

That list is the reason to prefer this shape. Add a fourth alternative to `ShapeKind` and every `case` that
switches on it fails to build until it is handled. With a `bool` and two flags, nothing fails.

The rest of the rules a reader will hit:

- A selector that is not an enum gets the same message without a list. An `int` `case` without `else` gives
  `not all cases are covered` (`probes/ch12/int-case`, at `int-case.nim(2, 3)`). An `int` can never be covered, so
  the compiler does not pretend to name what is missing.
- A duplicated label is `value already handled`, reported at the duplicate (`probes/ch12/dup-label`, at (6, 6)).
- A misspelled label is `undeclared identifier: Cirlce`, and the missing list follows it (`probes/ch12/misspell`):

  ```nim
  type
    ShapeKind = enum Circle, Rectangle, Triangle
  proc name(k: ShapeKind): string =
    case k
    of Cirlce: "a"
    of Rectangle: "b"
    of Triangle: "c"
  ```

  ```
  misspell.nim(5, 6) Error: undeclared identifier: Cirlce
  misspell.nim(4, 3) Error: not all cases are covered; missing: {Circle}
  ```

- Two enum values in one `of` are legal, and so is a range on an ordinal selector (`probes/ch12/multi-label`):

  ```nim
  import std/syncio
  type
    ShapeKind = enum Circle, Rectangle, Triangle
  proc name(k: ShapeKind): string =
    case k
    of Rectangle, Triangle: "poly"
    of Circle: "round"
  echo name(Triangle)
  proc small(n: int): string =
    case n
    of 0..3: "few"
    else: "many"
  echo small(2)
  ```

  ```
  poly
  few
  ```

- An `else` is allowed even when the enum is fully covered. It is dead code, so prefer the full list
  (`probes/ch12/else-full`):

  ```nim
  import std/syncio
  type
    ShapeKind = enum Circle, Rectangle, Triangle
  proc name(k: ShapeKind): string =
    case k
    of Circle: "round"
    of Rectangle: "boxy"
    of Triangle: "pointy"
    else: "never"
  echo name(Circle)
  ```

  ```
  round
  ```

- A `bool` has two values, so `of true:` and `of false:` need no `else` (`probes/ch12/bool-case`):

  ```nim
  import std/syncio
  proc f(b: bool): string =
    case b
    of true: "yes"
    of false: "no"
  echo f(false)
  ```

  ```
  no
  ```

- A `case` statement also accepts a holey enum as its selector. The statement path does not run the
  discriminator test, so the type is admitted because nothing checks it (`probes/ch12/holey-case-stmt`):

  ```nim
  import std/syncio
  type
    TokenType = enum
      a = 2, b = 4, c = 89
  proc f(t: TokenType): string =
    case t
    of a: "a"
    else: "other"
  echo f(b)
  ```

  ```
  other
  ```

### What the compiler does not check

This is the part that costs a debugging session if it is not said plainly. The branch fields share one block
of storage, and the pin emits **no runtime check** on which branch is active. Reading a field of the inactive
branch compiles and returns whatever the storage holds (`probes/ch12/no-check-read`):

```nim
import std/syncio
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
let s = Shape(kind: Circle, radius: 1.0)
echo s.width
echo s.height
```

```
1.0
0.0
```

The first value is the radius, because the radius occupies that slot. The second slot is untouched. Writing goes
the other way, into the same storage, and leaves the discriminator alone (`probes/ch12/write-inactive`):

```nim
import std/syncio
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
var s = Shape(kind: Circle, radius: 1.0)
s.width = 99.0
echo s.width
echo s.kind
```

```
99.0
Circle
```

Assigning the discriminator directly is legal on a `var`. It does not clear or rebuild anything, and the old bytes
stay and are reinterpreted (`probes/ch12/kind-assign`):

```nim
import std/syncio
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
var s = Shape(kind: Circle, radius: 1.0)
s.kind = Rectangle
s.width = 3.0
echo s.radius
```

```
3.0
```

On a `let`, the same assignment is rejected earlier with `cannot mutate expression s.kind`
(`probes/ch12/let-kind`, `src/nimony/derefs.nim:1385`):

```nim
import std/syncio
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
let s = Shape(kind: Circle, radius: 1.0)
s.kind = Rectangle
```

```
let-kind.nim(14, 2) Error: cannot mutate expression s.kind
```

Nothing checks the branch on access. The layout below is why: the branches are a union with no tag read at access.
The name `FieldDefect`, which Nim 2 used for a check of this kind, appears only in one comment in the source
(`src/arkham/risc/value.nim:749`), and no check in `lib/` or `src/` raises it. The guard is yours to write. A `case`
is how you write it; what the branch reads must be the branch that matches `kind`.

`sizeof` shows the layout the cost comes from: one byte for the discriminator, then the largest branch, rounded
to the alignment of `float`. For the three-branch `Shape` above, `sizeof(ShapeKind)` is `1` and `sizeof(Shape)`
is `32`: one byte plus the 24-byte triangle branch, padded to 8 (`probes/ch12/sizeof-3`):

```nim
import std/syncio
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
echo sizeof(ShapeKind)
echo sizeof(Shape)
```

```
1
32
```

A two-branch shape of the same kind measures `24` (`probes/ch12/sizeof-2`). Branches whose fields overlap in size
share that space, and nothing tags each access.

One more shape to avoid, and it is a missing diagnostic rather than a rule. In a routine that returns a value, a
`case` statement whose `of` branch is a bare value, and whose other branch is a `for` loop that assigns `result`,
dies inside the compiler with the assertion `result.typeKind != AutoT` (`src/hexer/xelim.nim:122`, probe
`probes/ch12/xelim-crash`). The output is a long dump that ends in `[AssertionDefect]`. The same bare value gets a
clean message in other forms. In a routine without a result, it is refused with ``expression of type `int64` must be
discarded`` (`probes/ch12/bare-value`):

```nim
proc f(b: bool) =
  case b
  of true:
    1
  else:
    discard
```

```
bare-value.nim(4, 5) Error: expression of type `int64` must be discarded
```

A loop that only discards its value gets a different clean message in a routine that returns `int`
(`probes/ch12/loop-discard`):

```nim
proc f(b: bool): int =
  case b
  of true:
    1
  else:
    for i in 0..2:
      discard i
    result = 2
```

```
loop-discard.nim(8, 12) Error: type mismatch: got: void but wanted: int64
```

So the crash is not the compiler's message for this code. Write the assignment in every branch instead, and the
statement builds (`probes/ch12/assign-builds`):

```nim
import std/syncio
proc f(b: bool): int =
  case b
  of true:
    result = 1
  else:
    result = 0
    for i in 0..2:
      result = result + 1
echo f(true)
echo f(false)
```

```
1
3
```

Recorded in `ERRATA.md`: the 0.6.3 watch row, and the 6.0.0 re-check that shows the assertion still fires for this
shape. At 6.0.0 it is at `src/hexer/xelim.nim:122` (probe `probes/ch12/xelim-crash`).

## Nested variants

A branch may hold a `seq` of the same type, which is how a tree is written (`doc/language.md:700-716`). The probe
builds the tree and prints the number of children, the first leaf's value and the total (`probes/ch12/tree`):

```nim
import std/syncio
type
  NodeKind = enum
    Leaf, Branch

  Node = object
    id: int
    case kind: NodeKind
    of Leaf:
      value: string
    of Branch:
      children: seq[Node]

func total(n: Node): int =
  case n.kind
  of Leaf:
    result = n.id
  of Branch:
    result = n.id
    for child in n.children:
      result = result + total(child)

let tree = Node(id: 1, kind: Branch, children: @[
  Node(id: 2, kind: Leaf, value: "a"),
  Node(id: 3, kind: Leaf, value: "b")])
echo tree.children.len
echo tree.children[0].value
echo total(tree)
```

```
2
a
6
```

A `ref object` variant works too, with the same construction and the same `case` (`probes/ch12/ref-variant`):

```nim
import std/syncio
type
  NodeKind = enum
    Leaf, Branch
  Node = ref object
    id: int
    case kind: NodeKind
    of Leaf:
      value: string
    of Branch:
      children: seq[Node]
let n = Node(id: 7, kind: Leaf, value: "x")
echo n.id
echo n.value
```

```
7
x
```

## Sum types without a discriminator

A `case` section can leave out the discriminator name. The branch names then construct the object, and a `case` on
the object matches them. A sum type's default is its first branch, with that branch's fields defaulted
(`doc/differences.md:7`):

```nim
import std/syncio
type
  Shape = object
    case
    of Circle:
      r: float
    of Rect:
      w, h: float
let s = Circle(r: 2.0)
case s
of Circle(r):
  echo r
of Rect(w, h):
  echo w
var d: Shape
case d
of Circle(r):
  echo r
of Rect(w, h):
  echo w
```

```
2.0
0.0
```

Two rejections in this form. A qualified branch name in a pattern is refused with `identifier expected for sum type branch name`
(`src/nimony/sem.nim:3600`), and it leaves the following errors behind (`probes/ch12/sum-qualified`):

```nim
import std/syncio
type
  Shape = object
    case
    of Circle:
      r: float
    of Rect:
      w, h: float
let s = Circle(r: 2.0)
case s
of Shape.Circle(r):
  echo r
of Rect(w, h):
  echo w
```

```
sum-qualified.nim(11, 16) Error: identifier expected for sum type branch name
sum-qualified.nim(12, 3) Trace: instantiation from here
sum-qualified.nim(12, 8) Error: undeclared identifier: r
sum-qualified.nim(10, 1) Error: not all cases are covered; missing: {Circle}
```

An `else` in the section is refused with `sum type case objects cannot have an else branch`
(`src/nimony/sem.nim:3668`, `probes/ch12/anon-else`):

```nim
type
  Shape = object
    case
    of Circle:
      r: float
    else:
      w: float
```

```
anon-else.nim(6, 5) Error: sum type case objects cannot have an else branch
```

> **Nim 2 delta — the runtime field check is gone**
>
> *What Nim 2 did* → reading a field of the inactive branch raised `FieldDefect: field 'width' is not
> accessible for type 'Shape' using 'kind = Circle'`, and assigning the discriminator raised `FieldDefect:
> assignment to discriminant changes object branch` (`nim2/n1.nim`, `nim2/n2.nim` on the host compiler).
> *What Nimony does* → neither is checked. The read returns the union's storage, and the assignment is a plain
> field write (`probes/ch12/no-check-read`, `probes/ch12/kind-assign`).
> *What breaks if you keep the habit* → code that leaned on the defect to catch a wrong branch now prints a
> plausible number instead, and a port that switched `kind` on an existing value keeps the old bytes. Guard
> with `case` before every branch read; do not rely on the compiler to catch the others.

The Nim 2 facts in this box were measured again on Nim 2.4.4 (Homebrew) for this edition, and they hold there.
Nim 2.4.0, the host of the 0.6.3 edition, is not installed here, so its measurements are carried from 0.6.3.

## Samples

One file proves the chapter: `samples/12-sum-types-case/sumtypes.nim`. Run it through both backends. The output is
the same under each:

```
$ nimony c -r samples/12-sum-types-case/sumtypes.nim
$ nimony n -r samples/12-sum-types-case/sumtypes.nim
```

Its output, in order:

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

The first three lines are `$` on each variant. Then the three areas: the circle, the `2x3` rectangle, and the
`3-4-5` triangle through Heron's formula. `boxy` is the `case` expression with `else`. `0` and `4` are the two
`sides` answers. `0.0` and `0.0` are the rectangle's omitted fields: `height` when only `width` is written, then
`width` when neither is. Then `2.0` and `99.0`: the copy changed, the original did not, and `Rectangle` and
`true` are the copied discriminator and the field-by-field equality. The last four are the tree: `Branch`, two
children, the first leaf's value, and `6`, the sum of the three `id`s.

## Checks

1. Declare `Shape` from this chapter and construct a `Circle` and a `Rectangle`. Expected: both build; the
   circle has no `width` and the rectangle has no `radius`.
2. Give `ShapeKind` a fourth member and rebuild without touching `area`. Expected:
   `not all cases are covered; missing: {<the new member>}` at the `case` head.
3. Remove `of Triangle` from the `case` section of the object itself. Expected: the declaration reports
   `not all cases are covered; missing: {Triangle}` at the `case` line. A construction that names `Triangle`
   reports the same text inside `illformed AST inside case object`.
4. Construct `Shape(kind: Circle, width: 3.0)`. Expected: the `...field(s) 'width' are in conflict with this
   value.` line.
5. Construct with `radius` and `width` together. Expected: `The fields 'radius' and 'width' cannot be
   initialized together...`.
6. Construct `Shape(radius: 1.0)` with no discriminator. Expected: `cannot prove that it's safe to initialize
   'radius' with the runtime value for the discriminator 'kind'.`
7. Put `Circle` in a `const` and construct `Shape(kind: k, radius: 1.0)`. Expected: it builds, and `radius` reads
   back as `1.0`. `Shape(kind: ShapeKind.Circle, ...)` builds too.
8. Build a `Circle` with `radius: 1.0`, then print `s.width` and `s.height`. Expected: `1.0` and `0.0`, no
   diagnostic — the read is not checked, and the radius occupies the first slot.
9. On a `var` `Circle`, assign `s.kind = Rectangle` and `s.width = 3.0`, then print `s.radius`. Expected:
   `3.0`, from the shared storage.
10. Do the same discriminator assignment on a `let`. Expected: `cannot mutate expression s.kind`.
11. Write a `case` over `ShapeKind` that repeats `of Circle` twice. Expected: `value already handled`.
12. Write `of Cirlce`. Expected: `undeclared identifier: Cirlce` plus the missing list.
13. Print `sizeof(ShapeKind)` and `sizeof(Shape)` for the three-branch version. Expected: `1` and `32`.
14. Build the `Node` tree from this chapter and print `total`. Expected: `6`.
