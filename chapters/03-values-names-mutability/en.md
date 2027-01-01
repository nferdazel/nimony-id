---
chapter: 3
title: Values, Names, and Mutability
job: Introduce `let`, `var`, `const`, lexical scope, and the fact that names are case-sensitive.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/03-values-names-mutability/values.nim"]
glossary_added: ["let variable", "case-sensitive identifier", "scope (of a name)", "zero value"]
---

# Values, Names, and Mutability

## What this chapter is for

Nimony gives you three ways to put a name on a value, and they differ in one question only: *can this name be
written again after the line that declares it goes by?* `const` says no and fixes the value before the program
starts. `let` says no and fixes it when the declaration runs. `var` says yes.

That is the whole rule, and it is worth learning precisely now because nearly every later chapter reads better
when you know which names are allowed to change. The chapter also covers two things about names themselves:
spelling is exact, which Nimony does differently from Nim 2, and a name lives only in the block that declared it,
which is the same in both.

## Three declarations, three promises

### `const`: fixed before the program runs

A `const` is bound to a constant expression. `doc/language.md` at the pin restricts those to literals, built-in
operators, previously declared constants, and calls to routines whose arguments can all be evaluated at compile
time (`doc/language.md:25-32`). The value is settled while compiling, so by the time your program starts there is
nothing left to compute.

```
const Language = "nimony"
const Banner = Language & " / names and values"
```

The concatenation happens during compilation. So does a call, when nothing in it needs the program to be running:

```
proc double(x: int): int = x * 2
const Twice = double(4)          # 8, computed while compiling
```

The const section changes the subject after that: a constant's symbol can be used as a constant expression, and the
value part of each constant opens its own scope, so a name declared inside one does not leak into the next line
(`doc/language.md:1837-1840`).

### `let`: single assignment

`let` binds a value once, at the point where the declaration runs, and refuses every write afterwards. It is the
declaration to reach for by default: most values in a well-shaped program are read many times and written once.

```
let limit = 3
```

Writing to it is a compile error, not a runtime one:

```
Error: invalid reassignment to `let` variable
```

The language guide makes two claims about `let` that do not both hold at 6.0.0. It says a `let` variable is not an
l-value, so it cannot be passed to a `var` parameter, and that its address cannot be taken (`doc/language.md:1760-1761`).
The first part holds: passing a `let` to a `var` parameter is refused with `cannot pass x to var/out T parameter`
(`src/nimony/derefs.nim:1192`). The second part does not. The `addr` section of the same guide says that retrieving
the address of a `let` variable is allowed (`doc/language.md:2315-2317`), and `let p = addr x` compiles at 6.0.0. This
book follows the compiler here and records the contradiction for the human tech review.

The guide also says a `let` must define a value when it is declared, with an exception for `importc`-style pragmas
(`doc/language.md:1765-1768`). The compiler does not enforce that rule in the form the guide gives. A module-level
`let x: int` with no value compiles and reads as `0`. A local `let x: int` compiles when every path assigns it before
use, and the strict-definitions section allows that form (`doc/language.md:2497-2499`). If some path does not assign
it, the compiler stops with `cannot prove that x has been initialized` (`src/nimony/contracts_fir.nim:4668`). The
`importc` exception holds at module level. A module-level
`let maxPath {.importc: "PATH_MAX", header: "<limits.h>".}: cint` with no value compiles under both backends, but
they print different values: `nimony c` reads the header and prints `1024` on macOS, and `nimony n` prints `0`,
because the native backend does not take the value from the C header. Inside a proc the same `let` is refused, with
`an importc/exportc variable must be global` (`src/nimony/semdecls.nim:602-603`), unless it also has `{.global.}`. With
`{.global.}` the proc version builds and shows the same split: `1024` under `nimony c`, `0` under `nimony n`.

### `var`: the one that can be written again

`var` declares a mutable name. This is the declaration that changes, and in Nimony it is also the one with the
most checking attached:

```
var total = 0
for i in 1 .. limit:
  total = total + i
```

A `var` at module level starts at its type's zero value whether or not you write one: `int` reads `0`, `string`
reads `""`, an object built from them is all-zero.

A module-level `var` is a global, and a global carries one more rule. A routine that reads or writes a global is
refused unless the access is synchronised. For a routine that reads one, the compiler reports:

```
Error: unsynchronized access to global variable 'g'; pass it to a `.sync` routine or use `{.cast(assumeSync).}`
```

(`src/nimony/contracts_fir.nim:4588`). The examples in this chapter touch globals only from module-level code, so the
rule does not fire here. Concurrency is Chapter 24.

Inside a routine the rule comes from the control flow analysis (`doc/language.md:1737`): a local must be proven
written before it is read. `var chosen: int` that no path writes stops the build with `Error: cannot prove that chosen
has been initialized`; writing in both branches satisfies the analysis, writing in only one does not.

The check is about proof, not about the type: `int` fails it too. A module-level `var` of a type with no default
value is a different case and is refused at the declaration:

```
Error: 'base' is of type 'ref int64 not nil', which has no default value (it contains a not-nil pointer): give it an initial value
```

`{.noinit.}` turns the check off and hands you the raw storage: a read before a write returns whatever was in
memory, which need not be `0` (`doc/language.md:1722-1723`).

A local that is declared and never read is also an error at 6.0.0, with the message
``'v' is declared but not used; mark it `{.used.}` if that is intended`` (`src/nimony/derefs.nim:768`). Module-level
variables are not checked this way.

## Names are case-sensitive

This is the first real difference from Nim 2, and it is a difference in spelling only.

Nimony is case-sensitive: two identifiers that differ in case are two identifiers (`doc/language.md:7`;
`doc/differences.md:23`). So this compiles, and both names stay live:

```
let step = 2
let Step = 5
echo step      # 2
echo Step      # 5
```

Nothing is "close enough". Using a spelling that does not exist is an error at the use site:

```
Error: undeclared identifier: my_value
```

where the declaration was `let myValue = 1`. The reason for the change is stated plainly in the language guide —
implementation simplicity — and it may change in the future, which is exactly why the book states it at the pin
rather than as a permanent truth.

If you are porting a module and need Nim 2's rules back, the escape hatch exists and is per module:

```
{.feature: "ignoreStyle".}
```

With that line at the top, `myValue`, `my_value` and `myvalue` resolve to the same symbol (the lookup lives in
`src/nimony/identstyle.nim:9`). It is a compatibility switch, not a style the book teaches; code written fresh should
spell names exactly.

## Where a name lives

An identifier is valid from the point of its declaration to the end of the block it was declared in
(`doc/language.md:5204-5215`). An inner block may declare the same spelling again, and inside that block the inner
declaration is the one you get:

```
block:
  let step = 100
  echo step     # 100

echo step       # 2 — the outer let, untouched
```

Two rules keep this from becoming a puzzle. An identifier cannot be redeclared in *the same* block, only in a
nested one — the compiler says `Error: attempt to redeclare: step` (`src/nimony/sembasics.nim:575,676`). And the
special name `_` is never added to scope at all, so `let _ = 123` is evaluated and then discarded, and you can write
it again as often as you like.

## Nim 2 delta: spelling

> **What Nim 2 did.** Identifiers were style-insensitive: `myValue`, `my_value` and `myvalue` were one name, and
> mixed spellings in one file were normal. `const` values were also computed at compile time, and a call such as
> `const Twice = double(4)` already worked.
>
> **What Nimony does.** Identifiers are exact (`doc/language.md:7`), with `{.feature: "ignoreStyle".}` available
> per module for ported code. `const` follows the same rule (`doc/language.md:25-32`): a routine call is accepted
> when every argument can be evaluated while compiling. This part is not a delta.
>
> **What breaks if you keep the habit.** Ported code stops at `undeclared identifier` on a spelling variant that
> Nim 2 accepted — a mechanical fix, but one that arrives as a hundred errors, not one. And a `const` whose value
> depends on a `var` is still a compile error, so computing a "constant" from runtime data stays impossible; the
> fix is `let`, not a pragma.

## Samples

- `samples/03-values-names-mutability/values.nim` — one program that declares all three, computes a `const` with a
  call, keeps two case-differing names alive, shadows one in a nested block, and declares a module-level `var`
  without a value that both branches then write. Proven by `tools/verify-samples.sh` under both `nimony c -r` and
  `nimony n -r`, which compile and run it and check the exit code. The output is identical under both backends.

  Expected output, in order — the verifier checks compile, run and exit code, not stdout, so this list is the
  check:

  ```
  nimony / names and values
  8
  6
  2
  5
  100
  2
  1
  ```

## Checks

1. Declare `let n = 1` and then `n = 2`. Expected: a compile error reading `invalid reassignment to \`let\` variable`,
   reported at the assignment, not at the declaration.
2. Declare `let step = 2` twice in the same block. Expected: `attempt to redeclare: step`. Move the second one
   inside a `block:` and both compile.
3. Declare `let myValue = 1`, then `echo my_value`. Expected: `undeclared identifier: my_value`. Add
   `{.feature: "ignoreStyle".}` above the declaration and run it again: expected, it compiles and prints `1`.
4. Compute `const Twice = double(4)` where `double` is a one-line proc. Expected: it compiles and prints `8`.
   Then change the argument to a module-level `var` and build again. Expected: a compile error at the `const`
   line, `undeclared identifier: x`. If the `var` is inside a proc, the message is
   `cannot evaluate expression at compile time: double(x)`. Read the first error; later lines can come from `std/syncio`.
5. Write `var chosen: int` inside a proc, no path writing it, then read it. Expected:
   `cannot prove that chosen has been initialized`. Then make every path write first and build again: expected, it
   compiles. Note that the same block at module level does not fail — there the value is `0`.
