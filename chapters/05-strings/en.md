---
chapter: 5
title: Strings
job: Treat `string` as an ordinary value with no null terminator: build, index, slice, and compare it, and know where `cstring` still appears.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: ["samples/05-strings/strings.nim"]
glossary_added: ["string", "null terminator", "cstring", "slice", "escape sequence", "raw string", "concatenation"]
---

# Strings

## What this chapter is for

A `string` in Nimony is an ordinary value: it has a length, it copies when you assign it, and it is a sequence
of bytes you can index. What it does **not** have is an invisible zero byte at the end, and that single change
is where most habits from other languages break.

This chapter teaches the value first — build, index, slice, compare — and then the boundary, where a `cstring`
still appears and what converting costs.

## A string is a value

Every string literal has the type `string` (`doc/language.md:295`), and the builtin `len` returns its length:

```
let title = "Nimony"
echo title.len        # 6
```

Strings are value types. Assignment copies or moves the payload — there are no reference semantics, so two
names never point at the same characters (`doc/language.md:299`):

```
var line = "abc"
var copy = line
copy.add "d"
echo line             # abc
echo copy             # abcd
```

That is not a footnote. It decides what a procedure does with a string it receives: without a `var` parameter
it works on its own copy, and the caller's string is untouched. (Chapter 8 covers parameters in full.)

## Building a string

The `&` operator concatenates (`doc/language.md:318`). `add` appends in place and needs a `var`, so it is the
cheaper form when you are growing one string in a loop:

```
var line = "strings"
line.add " and "
line.add "values"
echo line             # strings and values
```

`add` takes a `string` or a single `char`. `&` also accepts a `char` on either side
(`lib/std/system/stringimpl.nim:1075-1076`), which is the simplest way to turn one character into a string:

```
echo "" & 'z'         # z
```

There is no implicit conversion the other way. `"n=" & 42` does not compile — the compiler tries to fit the
right side into a `char` and reports `expected: char but got: int64`
(`lib/std/system/stringimpl.nim:1075`). Make the number a string first:

```
echo "n=" & $42       # n=42
```

## Length, index, slice

A string is indexed like an array, lower bound `0` (`doc/language.md:302`), and `s[i]` yields the i-th
`char`, a byte (`doc/language.md:314-315`).
The last character is `s[^1]`:

```
echo title[0]         # N
echo ord(title[0])    # 78
echo title[^1]        # y
```

An index is **checked**. The indexing routine carries the contract `i < len(s) and i >= 0`
(`lib/std/system/stringimpl.nim:697`), so reading one past the end is not a quiet `'\0'`. It stops the program:

```
let s = "hello"
echo s[5]   # stringimpl.nim(697, 37): i < len(s) [AssertionDefect]
```

This listing fails by design. It is not part of the sample.

The runner then prints `FAILURE: nimcache/c/.../probe` and the process exits non-zero.

A check for a variable index happens when the program runs, not while it compiles: the compiler accepts `s[5]`
on a five-character string and the assertion fires later. An index you compute is your responsibility.

A literal index is different. The compiler knows the value and rejects it while it compiles:

```
echo "hello"[5]   # Error: contract violated: i < len(s) and 0 <= i
```

Checks stay on under `-d:release`. Only `-d:danger` turns them off (`nimony --help`). Then `s[5]` reads the byte
that follows the payload, and the program carries on. At 6.0.0, the default build and `-d:release` both stop with
the `AssertionDefect` above. `-d:danger` prints one stray byte instead. The same results come from `nimony c`
and `nimony n`.

A **slice** behaves differently. `s[a..b]` and `s[a..<b]` return a new string, and the bounds are clamped
rather than checked (`lib/std/system.nim:706-709` calls `substr`, `lib/std/system/stringimpl.nim:717-742`):
`first` is raised to `0`, `last` is lowered to `high(s)`, and an empty range gives `""`.

```
echo "clamped"[0..20]   # clamped
echo "abc"[2..1]        # (empty line)
```

Every slice is a copy. Slicing is therefore safe, but not free: a loop that slices a long string per iteration
copies per iteration.

A slice can also be **assigned**. `s[a..b] = text` replaces the inclusive range `a..b` with `text`
(`lib/std/system.nim:743-747`). When `text` has another length, the string grows or shrinks. A single character
is written with `s[i] = c` (`lib/std/system/stringimpl.nim:701`):

```
var buffer = "hello"
buffer[0] = 'H'
echo buffer             # Hello
buffer[0..1] = "HE"
echo buffer             # HEllo
buffer[1..2] = "a"
echo buffer             # Halo
```

The sample runs this code (`samples/05-strings/strings.nim`).

## Comparing strings

Strings compare by lexicographical order, and every comparison operator is available
(`doc/language.md:301-302`):

```
echo "abc" == "abc"     # true
echo "abc" < "abd"      # true
echo "ABC" < "abc"      # true
```

The third line is worth pausing on: comparison is byte by byte, and in ASCII an uppercase letter sorts before
its lowercase form. So `"ABC" < "abc"` is `true`, and any "sort these names" code inherits that order unless it
normalizes case first.

A `case` may also match string literals directly (`doc/language.md:303-310`), which makes command
dispatch readable:

```
let command = "start"
case command
of "start": echo "starting"
of "stop": echo "stopping"
else: echo "unknown command: " & command
```

## Escapes, raw strings, triple quotes

Inside a normal string literal a backslash starts an escape sequence:

| Sequence | Meaning |
| --- | --- |
| `\n` | newline |
| `\t` | tab |
| `\\` | a literal backslash |
| `\"` | a literal double quote |
| `\x41` | the byte with that hex value (`A`) |

An `r"..."` raw string disables escapes entirely, which is what you want for a Windows path or a regular
expression:

```
echo "a\tb"   # a, then a tab, then b
echo r"a\tb"  # a\tb
```

A triple-quoted string spans lines and keeps its own line breaks. The fragment below is not part of the sample.
It shows the rule:

```
let blk = """
  first
  second
  """
```

The newline that follows the opening `"""` is dropped; the rest of the indentation is kept as written.

## Characters are bytes

The guide is explicit: strings are UTF-8 **by convention**, not by enforcement, and `s[i]` is the i-th
`char` — a byte — not the i-th unicode character (`doc/language.md:312-315`).

```
let utf = "héllo"
echo utf.len          # 6
echo ord(utf[1])      # 195
```

Five letters, six bytes, and index `1` is the first byte of the two-byte `é`, not `é` itself. Nothing is wrong
with the string; the indexing contract is simply about bytes.

If you need characters rather than bytes, that is a decoding job, and it does not belong to `[]`: `std/unicode`
ships `iterator runes*(s: string): Rune` (`lib/std/unicode.nim:1459`) and `runeLen`.

## The terminator that is not there

Nim 2 stored a `'\0'` after the last character of every string. Nimony removed it
(`doc/differences.md:16-18`): the payload is the payload, and the length lives in the string's own header.

You can see the design from the source rather than from folklore. Converting a string to a C pointer is
`toCString`, and its first act is to **write** the zero:

```
func ensureTerminatingZero*(s: var string) =
  ## Appends '\0' at position s.len then shrinks back, so the null sits just
  ## past the data without changing the logical length — same as terminatingZero
  ## but in-place.
  let oldLen = s.len
  s.add '\0'
  s.shrink oldLen

func toCString*(s: var string): cstring not nil =
  ## Returns a null-terminated cstring pointer.
  ensureTerminatingZero(s)
  result = cast[cstring not nil](rawData(s))
```
(`lib/std/system/stringimpl.nim:1123-1134`)

If a string already carried a terminator, that function would have nothing to do. It also explains the
signature: `toCString` takes `var string`, because it modifies the buffer. A `let` cannot be converted:

```
let s = "hello"
let c = toCString(s)   # Error: cannot pass s to var/out T parameter
```

Appending and shrinking goes through `add`, which makes the storage unique first — so if the string's buffer is
shared, the conversion copies it. That is another reason the conversion is not free and not something to do
inside a loop.

The other half is the same rule: `cstring(s)`, the direct conversion a Nim 2 program would write, is refused
unless `s` is a literal:

```
var s = "hello"
let c = cstring(s)     # Error: Only string literals and const strings can be converted to cstring.
                       #        Use `toCString` for safe conversion.
```
(`src/nimony/sem.nim:1017`)

A literal converts at compile time, so the `cstring` points to read-only memory that lives as long as the program
does (`doc/language.md:356-358`). A runtime string has no zero byte until `toCString` writes one.

## Where `cstring` still appears

`cstring` is the C-compatible pointer type (`doc/language.md:323-329`). In this book it appears at the C
boundary and almost nowhere else: Chapter 22 binds C functions, and that is the chapter that leans on it.

The rules you need before then:

- **Length.** `len` on a `cstring` scans for the first zero byte with a loop that Nimony defines itself
  (`lib/std/system/stringimpl.nim:368-377`), so it counts until that byte. Unlike `len` on a `string`, its cost
  depends on the content.
- **To a string.** `fromCString` copies the bytes into a new `string`
  (`lib/std/system/stringimpl.nim:1119-1121`). There is also `$`. It is defined in `system`
  (`lib/std/system/dollars.nim:8`), so `$c` works without `import std/strutils`.
- **Printing.** `echo` takes a `cstring`. Its `write` overload for `cstring` is in `lib/std/syncio.nim:419`, so
  `echo c` prints the text. `echo $c` prints the same text.
- **`case`.** A `cstring` works in a `case` the way a string does (`doc/language.md:369`).
- **Indexing.** The guide states no bounds checking is performed on a `cstring` index
  (`doc/language.md:327-329`). Treat `c[3]` as an unsafe read: nothing stops you from walking off the end. The
  value it returns depends on the backend. In the probe run, `cstring"hi"` at index 5 returned `72` under `nimony c` and `123` under `nimony n`. The value is
  not defined, and it changes with the backend and the index.
- **Nil.** The type reports as `cstring not nil` in error messages. `let c: cstring = nil` fails with
  `expected non-nil value` at 6.0.0. Nilability is Chapter 13's subject; for now, note only that a `cstring` is
  not nil by default.

The direction that matters most is one-way in practice: you convert at the boundary, call the C function, and
come back with a copy. Do not hold a `cstring` as your working representation of text.

## The module that does the text work

`string` gives you length, indexing, slicing, comparison and `&`. Everything else — splitting, searching,
trimming, case conversion — is `std/strutils`, and all of the following run at the pin:

```
import std/strutils

let parts = "alpha,beta,gamma".split(",")   # three strings
echo parts[1]                               # beta
echo "alpha".find("pha")                    # 2
echo "alpha".find("zzz")                    # -1
echo "alpha".toUpperAscii()                 # ALPHA
echo "  pad  ".strip()                      # pad
echo "a-b-c".replace("-", "+")              # a+b+c
```

`find` returns `-1` when the needle is absent, not an optional. `split` returns a `seq[string]`, so Chapter 10
is where its indexing and unpacking get full treatment.

Note what is **not** here: `insert` and `delete` do not exist for `string` at the pin (`insert` is an
undeclared identifier, and `delete` resolves only to the `seq` overload and fails with a type mismatch), and
`setLen` grows or shrinks the string rather than splicing it. Build the string you want with `&`, `add`, and
slicing. Slice assignment (`s[a..b] = text`) replaces a range in place.

## Nim 2 delta: no null terminator

> **What Nim 2 did.** Every string carried a `'\0'` just past its last character. `cstring(s)` was a cast, and
> `s[s.len]` read that zero when runtime checks were off. With checks on, `s[s.len]` raised `IndexDefect`
> (verified with Nim 2.4.4 on this review's date).
>
> **What Nimony does.** The payload has no terminator (`doc/differences.md:16-18`). `toCString(var string)` writes
> one on demand and may make the buffer unique first (`lib/std/system/stringimpl.nim:1123-1134`). `fromCString`
> copies back (`lib/std/system/stringimpl.nim:1119-1121`).
>
> **What breaks if you keep the habit.** `cstring(s)` on a variable no longer compiles — `Only string literals and
> const strings can be converted to cstring. Use `toCString` for safe conversion.` — and `toCString` refuses a `let`
> with `cannot pass s to var/out T parameter`, because terminating in place needs a mutable string. `s[s.len]` used
> as a sentinel stops the program with `i < len(s) [AssertionDefect]` instead of reading a zero (with runtime
> checks on: `-d:danger` removes the check and you read stray bytes). And code that held a `cstring` across a
> later mutation of the source string is wrong twice over: the pointer may come from a copy, and the zero is
> written only at conversion time.

## Samples

`samples/05-strings/strings.nim`, compiled and run at the pinned commit through both backends:

```
nimony c -r samples/05-strings/strings.nim
nimony n -r samples/05-strings/strings.nim
```

Expected output, in order (the same for both commands):

```
6
N
78
y
Nim
strings and values
true
true
true
strings and values
strings and values!
a	b
a\tb
AB
z
n=42
6
195
Hello
HEllo
Halo
clamped
3
beta
2
-1
7
cstring
cstring
hi
cstring case
```

The line `a` then a tab then `b` is one line with a tab in it. The `195` is the first byte of `é`, and the `7`
is `strlen` stopping at the zero that `toCString` wrote.

## Checks

1. Print `len`, `[0]`, `[^1]` and `[0..2]` of `"Nimony"`. Expected: `6`, `N`, `y`, `Nim`.
2. Write `echo "n=" & 42`. Expected: a type mismatch naming `char` and `int64`. Change it to `$42` and expect
   `n=42`.
3. Declare `let s = "abc"` and call `s.add "d"`. Expected: `cannot pass s to var/out T parameter`. Change
   `let` to `var` and expect it to compile.
4. Declare `let s = "hello"` and print `s[5]`. Expected: it compiles, then stops at runtime with
   `i < len(s) [AssertionDefect]`.
5. Print `"abc"[0..5]` and `"abc"[2..1]`. Expected: `abc`, then an empty line. A slice clamps; an index does
   not.
6. Print `len("héllo")` and `ord("héllo"[1])`. Expected: `6` and `195`.
7. Write `echo cstring"hi"` with `import std/syncio` only. Expected: `hi`. Write `echo $cstring"hi"` with the same
   import. Expected: `hi`. No `strutils` import is needed.
8. Declare `var s = "hello"`, convert with `toCString`, and print `len` of the result. Expected: `5`. Change
   `var` to `let` and expect `cannot pass s to var/out T parameter`.
9. Declare `var buffer = "HEllo"`, then write `buffer[1..1] = "abc"` and print `buffer`. Expected: `Habcllo`.
10. Write `echo "hello"[5]`. Expected: a compile-time error, `contract violated: i < len(s) and 0 <= i`.
