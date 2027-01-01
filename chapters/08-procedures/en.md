---
chapter: 8
title: Procedures, Parameters, and Results
job: Define `proc` and `func`, return through `result`, pass by `var` and `sink`, and use default and named arguments.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/08-procedures/procedures.nim"]
glossary_added: ["proc", "func", "result", "var parameter", "out parameter", "sink parameter", "default argument", "named argument"]
---

# Procedures, Parameters, and Results

## What this chapter is for

Every chapter so far has been a program made of statements. A routine gives a run of statements a name and a
signature, so the rest of the book can call it instead of repeating it. Nimony has two declarations for that:
`proc`, which may do anything, and `func`, which may not touch anything outside its own arguments and result.

The job here is the whole boundary of a call — how arguments arrive, how the result leaves, and which parameter
form to reach for. Overloading and method dispatch are Chapter 9; this chapter assumes one routine per name.

## A proc is a statement block with a name

```
proc greet(name: string) =
  echo "hi ", name

greet("nimony")
```

```
hi nimony
```

The `=` starts the body, and the body is a block of statements at one deeper indent
(`doc/language.md:2329-2331`). No return type after `)` means the routine produces nothing: you call it for
what it does.

Parameters go in the parentheses as `name: type`. The type applies to every name before it, across commas, and
stops at a semicolon (`doc/language.md:2331-2336`). So this is legal and `c` has its own type:

```
proc add(a, b: int; c: float): float =
  float(a + b) + c
```

`add(1, 2, 0.5)` prints `3.5`. The guide's warning is real at 6.0.0: drop the type from the first group and
the declaration is rejected — `proc bad(a; b: int)` fails with `type or init value expected`, reported at the
parameter name.

A return type comes after the closing parenthesis. The body can then be written in two shapes. The block form
is what `greet` used. The single-expression form writes the value on the same line:

```
proc triple(x: int): int = x * 3
```

`triple(5)` is `15`. This is not a second declaration form to choose by taste — it is the same routine with a
one-expression body, and both forms appear in the standard library: `lib/std/colors.nim:20` writes one this way,
`lib/std/syncio.nim:282` uses the block.

## The body's last expression is the result

A block body is a statement list expression, and a statement list expression evaluates to its last expression
(`doc/language.md:1669-1673` defines the parenthesised `(stmt1; stmt2; …; ex)` form; applying it to a proc body is
probe `g2/c8/d02.nim`). So this compiles and returns `5`:

```
proc f(): int =
  echo "body"
  5
```

The `echo` is a statement that runs first; the `5` is the value the body produces. Nothing marks the last line
as special, which is why a stray trailing expression in a routine that already assigns `result` is a mistake
worth watching: it becomes the result even after `result` was set. `proc f(): int = result = 1` followed by `5`
returns `5`, not `1`. Write `discard` if that is not what you mean.

## `result` is a variable

A routine with a return type has an implicitly declared variable named `result` that holds the return value
(`doc/language.md:2358-2360`). Assign to it anywhere in the body; when the body ends, `result` is what the
caller gets:

```
proc f(a, b: int): int =
  result = a + b

echo f(2, 3)
```

That prints `5` with no `return` anywhere. Because `result` is an ordinary variable, the assignment can be
split across branches, and Chapter 3's rule applies to it: every path that reaches the end must have written
it. A routine that never does fails to build:

```
proc counter(): int =
  discard

echo counter()
```

```
Error: cannot prove that result has been initialized
```

That is the same definite-assignment check that catches an `if` expression without `else`; the name in the
message is `result` because that is genuinely the variable this time (`src/nimony/contracts_fir.nim:7130-7131`,
which builds this wording for `result`; the out parameters use the same wording at `:7133-7134`).

## `return`

`return expr` is sugar, and the guide says so in as many words: it means `result = expr` followed by `return`
(`doc/language.md:2034-2041`). `return` without an expression is short for `return result`
(`doc/language.md:2034-2041`), which is only useful after something has already set `result`:

```
proc sign(n: int): int =
  if n > 0:
    result = 1
    return
  result = 0
```

`sign(4)` is `1`, `sign(-4)` is `0`. The bare `return` leaves at that line with whatever `result` holds.

With a value it leaves earlier, skipping the rest of the body:

```
proc grade(n: int): string =
  if n >= 50:
    return "pass"
  echo "checked ", n
  "fail"
```

`grade(70)` is `pass` and prints nothing else; `grade(10)` prints `checked 10` and then returns `fail` through
the body's last expression. The early exit is a control-flow tool, not a style — reach for `result` plus the
last expression when the routine reads top to bottom.

## Default values

A parameter may carry a default (`doc/language.md:2349-2354`):

```
proc pad(n: int; width: int = 3): int = n * width

echo pad(7)
echo pad(7, 2)
```

`21` and `14`. The guide adds a detail that is easy to skim past: the default is **re-evaluated every time the
routine is called**, not once at declaration (`doc/language.md:2349-2352`). A module-level counter would show
it, but this pin refuses that shape from a plain `proc`:

```
var counter = 0
proc bump(): int =
  counter = counter + 1
  counter
proc show(x: int = bump()) = echo x
```

```
Error: unsynchronized access to global variable 'counter'; pass it to a `.sync` routine or use `{.cast(assumeSync).}`
```

(`src/nimony/contracts_fir.nim:4588`). The demonstration is therefore not shown here. The book's rule is in
`CONTRIBUTING.md`: a chapter that shows module-level mutable state states the `.sync` rule at first use.

One shape is refused at this pin: a default written in terms of an earlier parameter.

```
proc scaled(x: int; factor: int = x): int = x * factor
```

```
Error: a default value cannot refer to parameter 'x'
```

The compiler reports this at the default (`src/nimony/sem.nim:2446`). The build stops with exit 1, and the body
adds a follow-on `Type mismatch` at `x * factor`. The 0.6.3 record of this chapter had a C-backend `[Bug]` for the
same shape. At 6.0.0 the error comes from the front end, before any backend runs. The book's rule is that a default
is a literal or an expression that names no parameter of the same routine.

## Named arguments

An argument may be given by name instead of by position. The guide does not describe the form — the only trace
of it in `doc/` is the NIF tag for "explicitly named arguments in function calls" (`doc/tags.md:33`) — so
everything in this section is probed at 6.0.0, not quoted:

```
proc pad(n: int; width: int = 3): int = n * width

echo pad(width = 2, n = 7)
```

`14`. Names may appear out of order, and parameters you skip still take their defaults: `pad(n = 7)` is `21`.
The name is checked — `pad(count = 1)` fails with `named argument not found` — and the count is too:
`pad(1, 2, 3)` fails with `too many arguments`. Both are reported at the call site with the declaration named
underneath (`src/nimony/sigmatch.nim:314` and `:310`), which is the useful half when a default lured you into
passing one argument too many.

Use names when a call has two arguments of the same type and the order is not obvious from the function name.
`pad` is symmetric, so `pad(2, 7)` and `pad(7, 2)` are both `14`, and so is `pad(width = 2, n = 7)`. Order
matters for a routine that is not symmetric. With `proc sub(a, b: int): int = a - b`, `sub(7, 2)` is `5`,
`sub(2, 7)` is `-5`, and `sub(b = 2, a = 7)` is `5`. The named form says which number is which, so a reader who
mistook the order cannot misread the call.

## `var` parameters

Prefix the type with `var` and the parameter becomes a handle on the caller's variable
(`doc/language.md:2519-2522`):

```
proc bump(x: var int) =
  x = x + 1

var n = 5
bump(n)
echo n
```

`6`. The write inside the routine is visible outside it, because a `var` parameter is a hidden pointer to the
argument (`doc/language.md:2519-2522`).

The argument has to be a place, not a value. `bump(7)` is rejected:

```
Error: cannot pass 7 to var/out T parameter
```

The rule is the same one Chapter 3 used for assignment: the thing on the left has to be a variable with
storage. A `let` will not do either.

## `out` parameters

`out T` is the writing-only sibling (`doc/language.md:2989-2991`). It exists for the case where a routine must
produce more than one result and a return value is not enough:

```
proc split(a, b: int; q, r: out int) =
  q = a div b
  r = a mod b

var q, r: int
split(8, 5, q, r)
echo q, " ", r
```

`1 3`. The compiler checks the routine rather than each call: every path before the return has to set every
`out` parameter (`src/nimony/contracts_fir.nim:7133-7134`). Move the assignment to `r` inside an `if false:` block and
the routine stops building with `cannot prove that r has been initialized` — the same wording as a local that a
branch may leave unwritten.

One difference from the guide's description is worth stating plainly. `doc/language.md:2991` says an `out`
parameter "must be written to before it can be used"; at 6.0.0 the routine builds if you read it first. What the
read returns is the caller's current value, not a fresh one: `var v = 9` passed to a routine that echoes the
parameter before writing it prints `before 9`. A variable the caller just declared reads `0`, which is
why the shape looks harmless in a first test. The enforcement is the every-path check on the routine, not a read
barrier. Do not write a routine that reads an `out` parameter before assigning it — it builds, and what it reads
is whatever the caller's storage held.

## More than one result, two ways

`var` and `out` parameters are one way to return several values. A tuple is the other, and it keeps the result
in the return type where the caller can see it:

```
proc divmod(a, b: int): (int, int) = (a div b, a mod b)

let t = divmod(8, 5)
echo t[0], " ", t[1]
```

`1 3`. The tuple is constructed in the expression body and indexed at the call site. Chapter 10 covers tuple
access properly; what matters here is the choice: parameters when the routine also has side effects to report,
a tuple when the value is the whole answer.

## `sink` parameters

`sink T` marks a parameter the routine may take over (`doc/language.md:4028-4036`):

```
proc take(s: sink string) =
  echo "sink got ", s

var text = "abc"
take(text)
echo "sink after ", text
```

```
sink got abc
sink after abc
```

The caller's variable still holds `abc` after the call, so at 6.0.0 `sink` on a `string` is a permission,
not an observable move: it tells the compiler the callee may keep the argument's storage instead of copying it,
and nothing at the call site changes. Write it when a routine stores what it is given — the container code in
the standard library does — and do not expect it to empty your variable or to make a call cheaper in a way you
can measure.

## `func` is a proc with no side effects

`func` declares a routine that is treated as `noSideEffect` by default, where `proc` is treated as having side
effects (`doc/language.md:3353-3355`). Side-effect free means, in the guide's words, no access to global or
thread-local variables, no call to a routine that has side effects, and no mutation through a `ref` or `ptr`.

The practical rule is short: if the routine only reads its arguments and computes, write `func`. If it echoes,
writes a file, or changes something the caller can observe, write `proc`.

Trying to cheat is caught. A `func` that echoes fails to build:

```
Error: cannot call a routine with side effects from a `.noSideEffect` context
```

The error points into `syncio`, because `echo` is the side-effecting routine being called. When the effect is
deliberate, the declaration can say so — `{.sideEffect.}` on a `func` restores `proc` behaviour and the call
compile-and-runs (`doc/language.md:3398`).

One nuance the guide spells out and the compiler enforces: a `func` may write its own `var` parameter — the
variable the caller named — but not anything behind a `ref` or `ptr` (`doc/language.md:3367`). A `func` that adds
into a `var seq[int]` passes and the caller's sequence grows; a `func` that writes `n.x` through a `ref` object
is rejected with ``cannot mutate n.x through a ref/ptr in a `.noSideEffect` context``. Summing into `result` over that
sequence is a different matter: the body has to set `result = 0` before the loop, or the routine fails to build
with the same `cannot prove that result has been initialized` as any other path that leaves it unset.

There is no `noSideEffect` inference (`doc/language.md:3392`): a `proc` is not quietly treated as pure because its
body looks pure. The defaults are the declaration's, and the annotations override them.

## A value is not a statement

A statement position does not accept a value. Calling a routine that returns something and ignoring the result
is a static error (`doc/language.md:1692-1693`; `src/nimony/sem.nim:762`):

```
proc add(a, b: int): int = a + b

add(1, 2)
```

```
Error: expression of type `int64` must be discarded
```

Write `discard add(1, 2)` when the value really is unwanted (`doc/language.md:1685-1689`). The same rule makes
a void routine unusable as a value: `let x = greet("a")` does not build, with `expression 'greet("a")' has no type
(or is ambiguous)`, because there is nothing to bind.

## Calling forms

Three forms, all the same call (`doc/language.md:2376-2386`).

**Positional**, with parentheses: `add(1, 2)`.

**Dot form**, where the receiver becomes the first argument (`doc/language.md:3062-3068`): `5.add(6)` is
`add(5, 6)` and prints `11`. It composes with defaults: `1.optarg(optarg(8))` calls `optarg(1, optarg(8))` and
prints `9`.

**Command form**, no parentheses, only where the call is a statement (`doc/language.md:3094-3100`):

```
proc note(msg: string) =
  echo "note ", msg

note "no parens"
```

In an expression position the command form takes exactly one argument: `let single = singlearg 2` builds. Two
arguments in that position is a syntax error at 6.0.0 — `let r = add 1, 2` reports `invalid indentation`. Write
the parentheses in an expression.

And a call with no arguments always needs its parentheses: the bare name is the routine itself, a value of the
routine's type. `echo f` where `f` takes no arguments is a type mismatch; the message lists eleven candidate
`write` overloads in `lib/std/syncio.nim:378-419`, and one line in that list is `expected: int64 but got: proc (): int64`.

## Recursion and declaration order

A routine may call itself (`doc/language.md:2389`):

```
proc fact(n: int): int =
  if n <= 1:
    1
  else:
    n * fact(n - 1)
```

`fact(5)` is `120`. The recursion is ordinary calls, not a special form; the base case is the `if` that returns
without recursing.

Declaration order does not matter at module level. A call may appear above the declaration it resolves to — this
is probed at 6.0.0, not quoted, because the guide has no sentence on it:

```
echo later(4)

proc later(x: int): int = x + 1
```

That prints `5`. The whole module is in scope for name resolution, so a `proc` does not need a forward
declaration the way a C prototype does. A name that exists nowhere is a different error, reported as
`undeclared identifier: 'nothere'` — the module-wide lookup is what makes the call above the declaration work.

## Samples

`samples/08-procedures/procedures.nim` — every construct in this chapter, in order. Run it with both backends:

```
nimony c -r samples/08-procedures/procedures.nim
nimony n -r samples/08-procedures/procedures.nim
```

Both runs exit 0 and print the same 21 lines:

```
block 42
single 15
result hi!!
early pass
late checked 10
fail
bare 1 0
default 21
named 14
var 6
out 1 3
tuple 1 3
sink got abc
sink after abc
func 49
override ran
override 1
dot 11
note no parens
fact 120
later 5
```

Three lines carry their own lesson. `late checked 10` and the `fail` after it are one routine: the `echo` ran,
then the body's last expression became the result, so the label and the value land on separate lines.
`override ran` before `override 1` is the `{.sideEffect.}` func printing before its value is used. `sink after
abc` is the `sink` parameter leaving the caller's variable alone.

## Checks

1. Write `proc double(x: int): int` with a block body `x * 2`, then the single-expression form of the same
   routine. Expected: the same value from both.
2. Write a block body that echoes `body` and then has `5` as its last line. Expected: `body`, then `5`.
3. Write `proc counter(): int` with a body of `discard`. Expected: `cannot prove that result has been
   initialized`.
4. Run the `sign` example. Expected: `1` for `4` and `0` for `-4`. Replace the bare `return` with a `return
   result`. Expected: unchanged.
5. Run the `grade` example with `70` and with `10`. Expected: `pass` alone, then `checked 10` followed by
   `fail`.
6. Write `pad(n: int; width: int = 3)`. Expected: `pad(7)` is `21`, `pad(7, 2)` is `14`, `pad(width = 2, n =
   7)` is `14`. Try `pad(count = 1)`. Expected: `named argument not found`. Try `pad(1, 2, 3)`. Expected: `too
   many arguments`.
7. Write `proc scaled(x: int; factor: int = x): int`. Expected: `a default value cannot refer to parameter 'x'`.
   Replace the default with `3`. Expected: it builds.
8. Run the `bump` example. Expected: `6`. Change the call to `bump(7)`. Expected: `cannot pass 7 to var/out T
   parameter`.
9. Run the `split` example. Expected: `1 3`. Move `r = a mod b` inside `if false:` and rebuild. Expected:
   `cannot prove that r has been initialized`.
10. Run the `divmod` example. Expected: `1 3`.
11. Run the `take` example. Expected: `sink got abc` then `sink after abc`.
12. Write `func square(x: int): int = x * x`. Expected: `49`. Add `echo "side"` to the body. Expected:
    ``cannot call a routine with side effects from a `.noSideEffect` context``. Add `{.sideEffect.}` to the
    declaration. Expected: it builds and prints.
13. Call a routine that returns `int` as a statement. Expected: ``expression of type `int64` must be discarded``.
    Wrap it in `discard`. Expected: it builds.
14. Write the `note` example with `note "no parens"`. Expected: `note no parens`. Try `let r = add 1, 2` with a
    two-argument `add`. Expected: `invalid indentation`. Add the parentheses. Expected: it builds.
15. Write `echo f` where `f` is a no-argument `int` routine. Expected: a type mismatch ending `proc (): int64`.
    Write `echo f()`. Expected: the value.
16. Run the `fact` example. Expected: `120`. Write `echo later(4)` above `proc later(x: int): int = x + 1`.
    Expected: `5`.
