---
chapter: 18
title: Templates and Compile-Time Evaluation
job: Remove repetition with hygienic templates and evaluate work at compile time with `const`.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/18-templates-compiletime/templates.nim]
glossary_added: [template, hygienic template, injection, constant expression, compile-time evaluation]
---

# Templates and Compile-Time Evaluation

## What this chapter is for

Two ways to write something once, and they are not the same tool. A template removes repetition in the source: the
compiler substitutes its body at each call site, with the names inside it bound to where they were written. A
`const` removes repetition in the values: the compiler works the value out before the program starts, and the
program carries the result. A template can change which code exists; a `const` can only produce a value. That split
decides which one to reach for: a template when the shape repeats, a `const` when a number or a string repeats.

## A template is substituted, not called

The manual states the mechanism plainly at `doc/language.md:4954-4956`: a template is "a simple substitution
mechanism that operates on Nim's abstract syntax trees", processed in the semantic pass, and invoked with call
syntax. The body is not a routine body.

```nim
template twice(x: untyped): untyped = x + x

echo twice(3)      # 6
```

There is no call here in the compiled program, no parameter slot, no frame. `twice(3)` becomes `3 + 3`. That is why
the parameter type is not a type: `x` is `untyped`, so the argument arrives as source and is substituted where the
parameter is written.

Each expansion is checked on its own. Give the template a type it cannot satisfy and the error arrives inside the
body, with a trace to the call site:

```
main.nim(5, 1) Trace: instantiation from here
main.nim(4, 41) Error: Type mismatch at [position]
Plain(n: 1) + Plain(n: 1)
```

The second line of that message is the substituted source, not a call, and the trace names the line you have to fix.
A template is therefore checked where it is used, against the argument it is used with, not once at its definition.

## The names it declares are not your names

```nim
template bump(): untyped =
  var tmp = 99
  tmp

var tmp = 1
echo bump()      # 99
echo tmp         # 1
```

Two different `tmp`. The template's declaration is renamed to a template-private symbol when the template is
compiled, so a module-level name of the same spelling cannot collide with it and the template cannot take over the
caller's variable. The renaming is the default for every local a template declares, and `{.inject.}` is the way to
opt out of it for one declaration (`src/nimony/semuntyped.nim:213-231`; the name is built by `makeTemplateSym`,
`src/nimony/sembasics.nim:497`, and the gensym set in `semuntyped.nim` records it).

`declared` shows the same fact without needing a collision to demonstrate it:

```nim
template twice(x: untyped): untyped =
  var acc = x
  acc + acc

echo twice(21)          # 42
echo declared(acc)      # false
```

## Where a template's names come from

Hygiene has a second half: a name the body uses is resolved in the scope the template was written in, not in the
scope it is expanded in.

```nim
proc helper() = echo "module helper"

template callHelper() =
  helper()

proc scope() =
  proc helper() = echo "local helper"
  callHelper()          # module helper

scope()
```

The local `helper` has the same name, the same arity and the nearer scope, and it still does not win: the body's
`helper` was written at module level, so that is where it is looked up. Deferral is real, though: a routine declared
below the template but above the call resolves normally, so the rule is deferred in time and fixed in place.

That matters most in a library. A template cannot be hijacked by a caller that happens to declare a name of the same
spelling, which is the whole point of writing it hygienic; the price is that the template cannot borrow anything
from the caller either.

## What you pass in cannot see what the template declares

The passed block is not text pasted after the template's declarations. It was written at the call site and is
checked there.

```nim
template withValue(v: int, body: untyped) =
  block:
    let local = v
    body

withValue(5):
  echo local      # Error: undeclared identifier: local
```

The message comes with two Trace lines, one for the `withValue(5)` call and one for the block, and then
`undeclared identifier: local`. The template's `local` never existed in the block's scope.

The manual's own example of this section (`doc/language.md:4991-5041`) says the block works when the parameter is
`untyped` and fails when it is `typed`. The compiler disagrees with the manual on the `untyped` case. At nimony 6.0.0
the `untyped` version is refused with `undeclared identifier: 'p'` (`probes/g5/w18/manual_untyped.nim`), because the
`proc p` the block calls is declared inside the template and is therefore hygienic like every other local. The
`typed` version is refused with ``expression of type `typed` must be discarded`` and with the same
`undeclared identifier: 'p'` (`probes/g5/w18/manual_typed.nim`). Neither shape is a route to the name; injection is.

## Injection: taking one name out on purpose

```nim
template setup() =
  proc report() {.inject.} = echo "report ready"
  let limit {.inject.} = 3

setup()
report()          # report ready
echo limit        # 3
```

`{.inject.}` on a declaration inside a template keeps the name instead of renaming it, so the caller's scope sees
`report` and `limit` after the expansion. `{.gensym.}` says the opposite explicitly, and is useful where you want the
default to be visible in the source. Both pragmas are read by `symBinding` (`src/nimony/semuntyped.nim:184-193`) and
applied in `addDecl` (`:213-231`). Object *fields* are the standing exception: `addDecl` defaults a field name to
`inject` (`:216-219`), because a field is not a local. The chapter's samples do not exercise this rule.

`{.dirty.}` is a different switch, and one that does nothing on its own. `doc/porting.md:281-296` describes it as the
pragma for a template body that must reference identifiers belonging to the *caller's* scope, and says such a
template needs `{.feature: "untyped".}` at module top level. Both halves are needed: without the feature the pragma is
inert and the template's local stays invisible to the caller, and with it the local is injected into the caller and
the caller's own names resolve in the body. The `feature` pragma must sit at module top level. Inside a routine body
the compiler refuses it with `` `feature` pragma is only allowed at module top level ``. That cuts both ways, so it is an escape hatch for porting old code and
not an incoming-only switch: a dirty template does publish its names. Treat it as a last resort rather than the way
to get a name out of a template.

## Which parameter type to write

`untyped` is the working choice for a block or for any expression you intend to substitute, and it is what the
sample uses. The alternatives each have one job:

- **A real type** when the argument must be checked before substitution. `template addOne(x: int): int = x + 1`
  accepts `addOne(41)` and refuses `addOne("s")` with `[1] expected: int64 but got: string (declared in main.nim(2,
  1))`, naming the template's own parameter list as the place the mismatch came from. Prefer this when the argument
  is an expression of known type: the error arrives at the argument instead of inside the body.
- **`var`** when the template must write back through the parameter: `template bump(x: var int) = x = x + 2` leaves
  the caller's variable at `7`.
- **Arity** distinguishes templates that share a name, exactly as it does for routines: a one-argument `tag` and a
  two-argument `tag` coexist and each call picks its own.

Two shapes look available and are not:

- **`varargs[untyped]`** accepts the call and leaves the parameter unreadable. Anything that inspects the values
  fails at nimony 6.0.0: `args.len` with `undeclared field: 'len' for type varargs[untyped]`, `echo args` with a type
  mismatch on `write stdout, args`, and `for a in args`, which the compiler refuses at `items(args)` with
  `expected: typedesc[T] but got: varargs[untyped]`. Only `discard args` was seen to build in this pass. Do not write
  it.
- **`typed`** is refused when the body uses it as a value. `template typedSlot(x: typed) = echo x` fails at its definition with a type mismatch, even
  when nothing calls it, and `template passThrough(x: typed): int = x` fails with `got: typed but wanted: int64`. A body of
  `discard x` builds with a valid argument such as `typedSlot(41)`. The argument is resolved only when the body mentions it. With a body that never mentions `x`, `typedSlot(notDeclared)` builds
  with no diagnostic; with `template typedSlot(x: typed) = discard x`, the same call reports
  `undeclared identifier: notDeclared`. The Nim 2 side prints `41` and `42` for `typedSlot(41)` and
  `typedSlot(42)` on Nim 2.4.4, this edition's Nim 2 host; the 0.6.3 edition recorded the same output on Nim 2.4.0.
  The error names `typed`, the meta-type, which suggests the body sees `typed` rather than the argument's type. That
  is an inference from the messages, not a claim checked in the source. Write `untyped`, or a real type.

## Statement or expression, and the parentheses

A template whose body produces no value is a statement, and using it where a value is expected is an error at the
use, not in the template: `let v = note("hi")` gives `expression 'note("hi")' has no type (or is ambiguous)`, then a
second error from the `echo` of `v` because `v` is `void`. A template that ends in an expression is a value and can
initialize a `const` (`const Six = twice(3)` is `6`).

A call always takes parentheses. A template with no parameters is not called by its bare name: `greet` with no `()` is
`undeclared identifier: greet`.

## A constant is a value the compiler works out

`doc/language.md:27-33` defines the class: a constant is bound to a constant expression, and a constant expression
may depend only on literals, built-in operators, previously declared constants, and a routine call whose arguments
can be evaluated at compile time. The list is short and the consequences are concrete.

```nim
const Start = 10
const Step = Start * 2 + 1       # 21

const Greeting = "hello" & ", " & "world"
const Width = Greeting.len        # 12

const Primes = [2, 3, 5, 7]
const Count = Primes.len          # 4
```

Constants feed constants, string and array operations fold, and `len` folds for an array. `Primes[2]` is `5`, and a
string index folds to a `char`: `const First = Word[0]` on `const Word = "nimony"` is `n`. Object and enum literals work the same way, so
`const Origin = Point(x: 0, y: 0)` is a constant object and `Origin.x` is `0`.

Two ordering rules catch the reader who thinks of `const` as an immutable variable:

- A `const` cannot be initialized from a runtime value, and a `let` written above it does not help. The error is
  `undeclared identifier: runtime`, not "not a constant": only the earlier constants exist at the point the
  constant is evaluated.
- The same is true among constants. `const A = B` before `const B = 2` reports `undeclared identifier: B`, and then
  a second error where `A` is used, because `A` collapsed to `auto`.

A constant is not a variable afterwards: `Floor = 2` on a `const Floor = 1` is `cannot mutate expression Floor`. A
`const` inside a routine body is legal (`probes/g5/p18e/f_const_in_routine.nim` gives `6` and `15`). The design intent
is that such a value is folded once and costs nothing per call. That cost was not measured.

## What the evaluator will actually compute

`doc/language.md:34` says the compile-time engine exists and that "the restrictions for this mechanism are currently
undocumented". A book cannot cite an undocumented boundary, so this section claims only what the pin demonstrates.

A call to a routine you wrote is folded, and the body may contain the ordinary control flow: `const Nine =
square(3)` is `9`; a `for` with an `if` inside is `30`; a `while` accumulating is `6`; recursion is `120` for
`fact(5)`. Containers and strings are built during evaluation as well: a `seq` grown with `add` gives `4` and `9` for
its length and last element, and a string grown with `&` gives `xxxx` and length `4`.

The boundary is not uniform, and one asymmetry is worth knowing before it wastes an afternoon. Reading `.len` of a
`const` array folds, and so does reading `.len` of a seq literal or of an array reached directly. A seq reached
through a named `const` does not:

```
main.nim(3, 18) Error: cannot evaluate expression at compile time: len(Table)

main.nim(2, 15) Error: undeclared field: 'len' for type seq[int64]
```

`(@[4, 5]).len` is `2` and `len(@[1, 2, 3])` is `3`, so the failing shape is the named-const indirection, not seq
versus array. The seq itself is a perfectly good constant: `Table.len` and `Table[1]` work at runtime on the same
value. Only the fold is missing.

When the evaluator cannot produce a value, the message names the expression it gave up on
(`src/nimony/expreval.nim:147-151`). An index outside a constant array is one case: `const Bad = [10, 20, 30][5]`
reports `cannot evaluate expression at compile time: [10, 20, 30][5]`, with no bounds message: the evaluator has no
bounds check, so it declines to fold instead of failing the way a runtime index would. Arithmetic that overflows its
type is another, and that one is a definite error at the pin: `const Overflow = 127'i8 + 1'i8` gives
`expression overflow at compile time: 127'i8 + 1'i8` (`src/nimony/expreval.nim:489-496`).

A call the in-process folder cannot handle is handed to a sub-compilation (`src/nimony/expreval.nim:286-317`,
`forwardToExecute`), which is how a routine call works at all. A routine that prints while being evaluated prints
nothing at the terminal, and only the value comes back (`probes/g5/p18e/e_noisy_fold.nim`). Printing is not the only side effect. A `writeFile` inside a routine being folded writes the
file during the compilation, but `writeFile` is `.raises`, so the routine needs a `try`..`except` block. Without one,
the constant is refused with `cannot call a routine marked as .raises outside of a try..except block`. With the
`try`, the constant is `40`, and the terminal stays empty.

Where the language requires a constant rather than an expression, the folded value is accepted: an array length
written as `array[Width, int]` for `const Width = 4` builds, and so does `array[Slots, int]` where `Slots` came from
a routine call.

The keys of an array constructor are evaluated the same way, and they must be constants. With `let k = 1`, the
constructor `[k: 5, 2: 7]` is refused with `undeclared identifier: k` in a `const`, and with `cannot evaluate at
compile time: k` in a `var`. With `const k = 1` it builds. A key that comes from a parameter fails inside the proc
body too: `[k: 5, 2: 7]` reports `cannot evaluate at compile time: k`, and with a declared type,
`var c: array[0..2, int] = [k: 5]` reports `type mismatch: got: array[0..0, int64] but wanted: array[0..2, int64]`.

## Nim 2 delta

*What Nim 2 did.* The template syntax was the same, and a `typed` parameter worked: Nim 2.4.4 prints `41` and `42` for
`typedSlot(41)` and `typedSlot(42)`, the calls to the template that nimony 6.0.0 refuses. The 0.6.3 edition recorded the same output under Nim 2.4.0. This edition re-ran it on Nim 2.4.4, the Nim 2 host here. A `macro` was the ordinary way to generate code, and `{.dirty.}` templates were the escape hatch for a body
that needed the caller's names. At nimony 6.0.0 the `{.feature: "untyped".}` that enables them must sit at module top
level.

*What Nimony does.* Templates are the supported repetition tool, checked per call site, with the body's names bound
where they were written. A `typed` parameter that the body uses as a value is refused at its definition, so `untyped` or a real type is the route.
A `macro` with an `untyped` parameter still compiles and runs at the pin, while `doc/differences.md` lists macros as
replaced by plugins: compatibility surface, not the technique this book teaches (Chapter 19). `const` is computed by
an evaluator whose limits the manual leaves undocumented, so keep constant expressions to the shapes shown above.

*What breaks if you keep the habit.* A ported `typed`-parameter template fails with a type error
about `typed` that says nothing about the template, and the fix is to change the parameter type rather than the
body. A ported `macro` keeps compiling while the design moves away from it. And a `let` used to initialize a
`const` fails as `undeclared identifier`, which reads like a typo rather than a rule.

## Samples

`samples/18-templates-compiletime/templates.nim`, compiled and run at nimony 6.0.0. `nimony n -r` on the same file
prints the same seven lines:

```
$ nimony c -r samples/18-templates-compiletime/templates.nim
6
100
report ready
3
3
9
6
```

Seven lines: `twice(3)`, then the module's own `acc` still at `100` although the same template declares a local
spelled `acc`; the injected `report` and `limit` from `setup()`; the folded `Folded.len`; `Table[3]` where `Table`
was built by a routine at compile time; and `Folded[2]`.

## Checks

1. Write `template twice(x: untyped): untyped = x + x`, call it with an `int` and with a `string`, then call it with
   a `seq[int]`. Record which call fails and where the message points.
2. Declare `var total = 1` at module level and a template that declares `var total = 99` and returns it. Confirm the
   module-level `total` still reads `1` after the call, then remove the pragma-free local and use `{.inject.}`
   instead, and say what changed for the caller.
3. Write a template that declares `let local = 1` and takes a `body: untyped` block, expand it, and have the block
   print `local`. Read the two traces, then make the block compile by adding `{.inject.}` to the declaration.
4. Write a `const` whose value comes from a routine with a `for` loop, then try to initialize another `const` from a
   `let` declared just above it. Record both messages.
5. Take a `const` seq, read its `.len` in a second `const`, then read the same `.len` at runtime. Report which of the
   two builds and why the difference matters for where you put the constant.
