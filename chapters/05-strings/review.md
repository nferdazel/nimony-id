## Re-pin to nimony 6.0.0 (2026-12-31, status drafting, tech_review pending)

Pin: nimony `6.0.0`, tag `v6.0.0`, commit `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`. Toolchain
`~/.local/opt/nimony/6.0.0`. Citations were re-located against the source clone `~/.local/opt/nimony/src-6.0.0`,
not the binary archive. Old line numbers are in parentheses. Status is drafting. Technical review is pending.
The 0.6.3 record below stays as history.

Probe scratch: `/tmp/nimony6-swarm/g2/` (`p/` chapter probes, `w/` writer probes, `c5/`, `c5b/` last checks).
Each probe has a `.nim` file and its output in a matching `.out` or `_c.out`/`_n.out` file.

### Claim table

| # | Claim at 6.0.0 | Evidence | Probe | Verdict |
| --- | --- | --- | --- | --- |
| 1 | Every string literal is a `string`; `len` is builtin | `doc/language.md:293-295` (was `:280-283`) | `g2/p/p05*` (`len`) | HOLDS |
| 2 | Strings are value types; assignment copies the payload | `doc/language.md:299` (was `:284`) | `g2/p/p05*` (copy) | HOLDS |
| 3 | `&` concatenates; `add` appends in place and needs `var` | `doc/language.md:318` (was `:303`) | `g2/c5b/addlet.nim`: `cannot pass s to var/out T parameter` (c and n, exit 1) | HOLDS (message text changed from `frozen` to `s`) |
| 4 | `&` takes a `char` on either side; no implicit `string` conversion | `lib/std/system/stringimpl.nim:1075-1076` (was `:1062-1063`); error at `:1075` | `g2/w/` and `g2/p/p05*` (`"n=" & 42`) | HOLDS (re-cited) |
| 5 | Lower bound is 0; `s[i]` is a `char`; `s[^1]` is the last | `doc/language.md:301-302`, `:312-315` (was `:287-288`, `:299-300`) | `g2/p/p05*` | HOLDS (re-cited) |
| 6 | A variable index past the end is a runtime `AssertionDefect` at `stringimpl.nim(697, 37)` (was `(686, 37)`); a literal index is a compile error | `lib/std/system/stringimpl.nim:697`; literal error `contract violated: i < len(s) and 0 <= i` | `g2/w/idx_lit.nim` (c and n, exit 1); `g2/p/p05c.nim` and `p05x.nim` for the runtime case (exit 1 under c and n); `p05c.nim` with `-d:release` exit 1, with `-d:danger` exit 0 | CHANGED (literal index now compile-time) |
| 7 | A slice returns a new string, clamps both bounds, and yields `""` for an empty range | `lib/std/system.nim:706-709`; `lib/std/system/stringimpl.nim:717-742` (was `system.nim:649-652`, `stringimpl.nim:706-717`) | `g2/p/p05*` (`"abc"[0..5]`, `"abc"[2..1]`) | HOLDS (re-cited) |
| 8 | Slice assignment works, and the length may change; `s[i] = c` writes one character | `lib/std/system.nim:743-747`; `lib/std/system/stringimpl.nim:701` | `g2/p/p05s.nim`: `[0..1] = "HE"` gives `HEllo`, `[1..2] = "a"` gives `Halo`; `g2/p/p05k.nim`: `"HEllo"` with `[1..1] = "abc"` gives `Habcllo` (c and n) | CHANGED (was "no slice assignment") |
| 9 | Comparison is lexicographic; all operators exist; `"ABC" < "abc"` is `true` | `doc/language.md:301-302` (was `:286-288`) | `g2/p/p05*` | HOLDS (re-cited) |
| 10 | `case` matches string literals directly | `doc/language.md:303-310`; `:1926-1927` (no `else` needed for string case) | `g2/w/cs_string_case` | HOLDS (re-cited) |
| 11 | Strings are UTF-8 by convention; `s[i]` is a byte; `len("héllo")` is 6 and `ord(s[1])` is 195 | `doc/language.md:312-315` (was `:297-300`) | `g2/p/p05*`; sample lines `6`, `195` | HOLDS (re-cited) |
| 12 | A `string` has no null terminator; `toCString` writes one through `ensureTerminatingZero`, so it takes `var string` and refuses a `let` | `doc/differences.md:16-18` (was `:15-18`); `lib/std/system/stringimpl.nim:1123-1134` (was `:1095-1106`) | `g2/c5b/tclet.nim`: `cannot pass s to var/out T parameter` (c and n, exit 1) | HOLDS (re-cited) |
| 13 | `cstring(s)` converts only from a literal; the message names `toCString` | `src/nimony/sem.nim:1017` (was `:880`) | `g2/c5b/csvar.nim` (c and n, exit 1): `Only string literals and const strings can be converted to cstring. Use `toCString` for safe conversion.` | CHANGED (message text) |
| 14 | `fromCString` copies back; `$` for `cstring` is in `system` | `lib/std/system/stringimpl.nim:1119-1121` (was `:1108-1109`); `lib/std/system/dollars.nim:8` (was `strutils.nim:230`) | `g2/w/cs_nosutil` (c and n): `echo $cstring"hi"` with only `import std/syncio` prints `hi` | CHANGED (the `$` documentation gap of 0.6.3 is closed at 6.0.0) |
| 15 | `len` on a `cstring` calls `strlen`; a `cstring` works in `case` | `lib/std/system/stringimpl.nim:368-377` (was `:369-377`); `doc/language.md:369` (was `:341`) | `g2/p/p05*`, `g2/w/cs_nosutil` | HOLDS (re-cited); 2026-12-31 re-check: `strlen` is Nimony's own loop, not C's (the chapter said C's; corrected) |
| 16 | `string` has no `insert` and no `delete`; `setLen` grows or shrinks and zeroes the new tail | `lib/std/system/stringimpl.nim:663-692` (zeroing at `:673`, `:683`, `:692`) | `g2/p/p05*` | CHANGED (slice assignment is no longer in this list) |
| 17 | No bounds check is performed on a `cstring` index | `doc/language.md:323-329` (was `:312-314`) | `g2/p/p05r.nim` (`cstring"hi"`, index 5): `c` prints `72`, `n` prints `123`, same on a second run; `p05y.nim`, `p05z.nim` show other indexes also differ; `p05q.nim` (after `toCString`, index 3) prints `0` under both | HOLDS for the check; the value read is undefined and backend-dependent (NEW) |
| 18 | `$` for `char` is in `system`, so `$c` works without `strutils` | `lib/std/system/dollars.nim:3` (was `strutils.nim:240`) | `g2/c5/charsys.nim`: `import std/syncio` plus `echo $'z'` prints `z` (c and n, exit 0) | CHANGED (no import needed) |
| N1 | `let c: cstring = nil` is refused | `g2/w/nil_cs_c.out`, `nil_cs_n.out` | `g2/w/nil_cs.nim`: `expected non-nil value` (c and n) | NEW |
| N2 | `cstring` literal `case` and `echo cstring"hi"` need no `strutils` | `g2/w/cs_nosutil` | `hi` for both forms (c and n) | NEW |

### Sample verification (6.0.0, both backends)

```
toolchain ~/.local/opt/nimony/6.0.0/bin/nimony  (nimony 6.0.0, commit a02d1c5c)
scratch copy: /tmp/nimony6-swarm/g2/s3/samples
nimony c -r samples/05-strings/strings.nim   exit=0   stdout=31 lines
nimony n -r samples/05-strings/strings.nim   exit=0   stdout=31 lines
stdout of c and n: identical (cmp, no difference)
tools/verify-samples.sh: repo copy not run (writer rule); byte-identical scratch copy, 2026-12-31:
  PASS c samples/05-strings/strings.nim exit=0
  PASS n samples/05-strings/strings.nim exit=0
```

The sample's 31 lines are the list in `en.md` and `id.md` (adds `HEllo`, `Halo`, and `hi`). The old 28-line list
is gone.

### Citations re-located

Citations in `en.md` and `id.md` now point at the 6.0.0 clone. Most cited line numbers moved. The claim table
lists the old and new number for each claim. A citation that did not resolve, or whose wording changed, is
listed in the claim table with its verdict.

### Open items for human tech review

1. The chapter now says a variable index past the end stops with `AssertionDefect`, and a literal index is a
   compile error. Confirm the `-d:danger` description. Re-checked 2026-12-31 against source and a second probe
   (`/tmp/chapv-a.ePz05f/p/sidx.nim`, `s[i]` with `i = five()` on `"hello"`): default and `-d:release` exit 1 with
   `stringimpl.nim(697, 37): i < len(s) [AssertionDefect]` under c and n; `-d:danger` exit 0, prints `before`, `0`,
   `after` under both. Source: `src/nimony/nimony.nim:275-276` (`danger` clears every check mode); `lib/std/system/stringimpl.nim:697`
   (the check is the `requires` contract); `doc/language.md:3421-3423` (an undecided contract keeps a run-time guard that
   `-d:danger` removes). The description holds.
2. A `cstring` read past the end is undefined: for `cstring"hi"` at index 5, `c` gives `72` and `n` gives `123`.
   The chapter now says the value is not defined. Confirm that wording.
3. The 6.0.0 `"removed by -d:danger"` statement. Closed 2026-12-31 by reading the emitted C for `sidx.nim` under `nimony c`:
   the default build's `nimcache/c/sid8zcmgu1/sysvq0asl.c:835` holds the guard's message string
   `stringimpl.nim(697, 37): i < len(s) [AssertionDefect]`; the `-d:danger` build's same file has no such string (`grep -c`
   gives `0`). The guard is gone from the output, not only silent at run time.
4. The Nim 2 box cites Nim 2.4.4 (Homebrew). The 0.6.3 frontmatter named Nim 2.4.0, which is not installed here.
   Confirm the host version to record.
5. The 0.6.3 "Ruled 2026-11-12" notes below are historical. They do not apply to 6.0.0 without a new ruling.

### ERRATA rows (not edited here)

- The 0.6.3 `$` for `cstring` documentation gap row: resolved at 6.0.0 (`dollars.nim:8`). Mark it fixed.
- New row: `cstring` index value past the end is undefined and backend-dependent (`cstring"hi"` at index 5: `c` = `72`, `n` = `123`).
- New row: slice assignment works at 6.0.0. Mark any "no slice assignment" statement as changed.
- New row: literal index out of range is a compile error at 6.0.0.

## Edisi 0.6.3 (tag v0.1.29)

# Chapter 5 — review record

Draft: 2026-11-12, Aksara. Pin: `4ba90a781b0b22d0821efaa153c129c37cef6143` (nimony `0.6.3`).
Technical review: **complete** — Momo, 2026-11-12. All 18 claims hold at the pin; four needed a citation or
quote fix, one needed a clause added because the pin ships a rune iterator, and none was wrong about behaviour.
Corrections applied in the same handoff that wrote `id.md`: citations on #5, #9, #10, #11; the source excerpt
on #12 restored verbatim; the rune sentence added to "Characters are bytes"; one `ERRATA.md` row for the `$` on
`cstring` documentation gap. The draft header's "thirteen claims probed, four documented only" was Momo's catch
and is fixed by removing that count: seventeen claims were probed by the editor and one (#17) is documented only.

## Sample verification

Aksara ran the verifier at the pin after writing `strings.nim`:

```
toolchain ~/.local/opt/nimony/4ba90a7/bin/nimony 0.6.3 pin 4ba90a7
PASS samples/02-pinned-toolchain/hello.nim exit=0
PASS samples/03-values-names-mutability/values.nim exit=0
PASS samples/04-numbers-types-conversion/numbers.nim exit=0
PASS samples/05-strings/strings.nim exit=0
SUMMARY 4/4 passed, 0 failed
```

Exit code `0`. `nimony c -r samples/05-strings/strings.nim` prints exactly the 28 lines the chapter states, exit
`0`:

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
clamped
3
beta
2
-1
7
cstring
cstring
cstring case
```

Line 12 is `a`, a tab, `b`. Line 25 (`7`) is `strlen` stopping at the zero `toCString` wrote; line 18 (`195`)
is the first byte of `é` in a six-byte string. The verifier does not compare stdout, so these are worth
confirming independently.

## Probes behind the draft

Small throwaway programs, run with `nimony c -r` at `4ba90a7`, macOS arm64. Each message quoted in the chapter
appears below exactly as the pin printed it.

| Probe | What it does | Output |
| --- | --- | --- |
| `p1.nim` | `len`, `[0]`, `ord([0])`, `[^1]`, `[0..2]`, `[0..<3]`, `[1..^2]` on `"hello"` | `5`, `h`, `104`, `o`, `hel`, `hel`, `ell` |
| `p2.nim` | `let s = "hello"`, `echo s[5]` (constant index) | compiles, then `lib/std/system/stringimpl.nim(686, 37): i < len(s) [AssertionDefect]`, exit 1 |
| `p2b.nim` | same with `var i = 5; echo s[i]` | same AssertionDefect, exit 1 |
| `p3.nim` | `&`, `add`, `==`, `<`, `>`, string `case` | `leftright`, `xy`, `true`, `true`, `false`, `matched left` |
| `p4.nim` | `$cstring"hello"` **without** `strutils` | type mismatch listing every `$` overload; not applicable to `cstring not nil`, exit 1 |
| `p4b.nim` | `var s = "hello"; var c: cstring = cstring(s)` | `Error: Only string literals can be converted to cstring. Use `toCString` for safe conversion.` |
| `p4c.nim` | `toCString(s)`, `c[0]`, `c[4]`, `len(c)` | `h`, `o`, `5` |
| `p6.nim` | `toCString`, `ord(c[s.len])`, `fromCString`, `len(cstring"world")` | `5`, `0`, `hello`, `5`, `world` |
| `p5.nim` | escapes `\t \n \\ \"`, `\x41\x42`, raw `r"a\tb"`, triple-quoted | `a<TAB>b` newline `c\d"e`; `AB`; `a\tb`; the triple-quoted block, first newline dropped |
| `p7.nim` | `"a"` copied then `add`; `m[0] = 'H'`; `$'z'` **without** `strutils` | copy does not touch the original; `Hello`; `$('z')` type mismatch, exit 1 |
| `p9.nim` | `"" & 'q'`, `len("héllo")`, `hi[1]`, `ord(hi[1])`, `$` on a string | `q`, `6`, a broken byte, `195`, `hello`, `z!` |
| `p10.nim` | `split`, `find` (hit and miss), `startsWith`, `endsWith`, `toUpperAscii`, `toLowerAscii`, `strip`, `replace`, `repeat`, `contains` | `3`, `alpha`, `gamma`, `6`, `-1`, `true`, `true`, `ALPHA,BETA,GAMMA`, `alpha,beta,gamma`, `pad`, `a+b+c`, `ababab`, `true` |
| `p11.nim` | `t[0..1] = "HE"`, `t.insert(...)`, `t.delete(0,1)` | `t[0 .. 1] = "HE"` → type mismatch (`string` against array/seq/ptr candidates); `insert` → `undeclared identifier: 'insert'`; `delete` → only the `seq` overload, type mismatch |
| `q1.nim` | `for ch in s`, `s.len`, `len(s)`, `setLen(3)` | `a`, `b`, `c`, `5`, `5`, `hel`, `3` |
| `q2.nim` | `case cstring"hi"` | `yes` |
| `q3/q6.nim` | `$cstring"hello"` **with** `strutils` | `hello`, `5`, `hello` (`fromCString`) |
| `q4.nim` | `echo cstring"hello"` **with** `strutils` | no matching overload in `syncio.nim`, exit 1 |
| `q5.nim` | string passed by value and by `var`; `const greeting`; `<=`, `>=` | `nimon!` then unchanged `nimon`; `hey?` mutated; `hi there`, `8`, `true`, `true` |
| `q7.nim` | `"abc"[0..^1]`, `"abc"[2..1]`, `"abc"[0..<0]` | `abc`, empty, empty |
| `q8.nim` | `"n=" & 42` | `expected: char but got: int64` (`stringimpl.nim:1062`), exit 1 |
| `q9.nim` | `join`, `add 'c'`, `add "de"`, `let` then `add` | `a-b-c`, `abcde`, then `cannot pass frozen to var/out T parameter` |
| `q10.nim` | `"abc"[0..5]` | `abc` (clamped) |
| `q11.nim` | `var i = 5; s[0..i]` | `abc` (clamped) |
| `q12.nim` | `join`, `add`, `w[0] = 'H'`, module-level `var zero: string`, `"abc"[3..5]`, `"abc"[1..1]` | `a-b-c`, `abcde`, `Hello`, `0`, `true`, empty, `b` |
| `q13/q14.nim` | `cstring(varString)` and `toCString(letString)` | `Only string literals…`; `cannot pass s to var/out T parameter` |
| `q15/q16.nim` | `$42`, `"ABC" < "abc"`, `$'z'` with `strutils` | `42`, `true`, `z` |
| `q17.nim` | `"clamped"[0..20]` on a literal | `clamped` |
| `q20.nim` | `setLen(6)` on a 3-char string; `let parts: seq[string] = …split` | `6`, `0`, `2` |
| `q21.nim` | `let s = "hello"; echo s[5]` under default, `-d:release`, `-d:danger` | default and `-d:release`: `i < len(s) [AssertionDefect]`, exit 1; `-d:danger`: a stray byte, then `survived`, exit 0 |

## Claims in the draft

| # | Statement in the draft | Evidence | Verdict |
| --- | --- | --- | --- |
| 1 | Every string literal is a `string`, and `len` is builtin | `doc/language.md:280-283`; probes `p1`, `q1` | PASS |
| 2 | Strings are value types; assignment copies the payload | `doc/language.md:284`; probes `p7`, `q5` (a copy grows, the original does not) | PASS |
| 3 | `&` concatenates; `add` appends in place and needs a `var` | `doc/language.md:303`; probes `p3`, `q9` (`let` → `cannot pass frozen to var/out T parameter`) | PASS |
| 4 | `&` takes a `char` on either side, so `"" & c` makes a one-character string; there is no implicit string conversion | `lib/std/system/stringimpl.nim:1062-1063`; probes `p9`, `q8`, `q15` | PASS |
| 5 | Lower bound is 0, `s[i]` yields a `char`, `s[^1]` is the last character | `doc/language.md:292-296`; probe `p1` | CORRECT — cite: use `doc/language.md:287-288` (indexing, lower bound 0) and `:299-300` (`s[i]` is the i-th char); `:292-296` is the `case` example |
| 6 | Indexing is checked by the contract `i < len(s) and i >= 0`, so `s[len]` is a **runtime** `AssertionDefect` (`stringimpl.nim(686, 37)`), never a compile error and never a read of a zero. The check survives `-d:release` and is removed by `-d:danger` | `lib/std/system/stringimpl.nim:686`; probes `p2`, `p2b`, `q21` (three flag sets); `nimony --help` on `-d:danger` | PASS |
| 7 | A slice returns a **new** string, clamps both bounds, and yields `""` for an empty range | `lib/std/system.nim:649-652` → `substr`; `lib/std/system/stringimpl.nim:706-717`; probes `p1`, `q7`, `q10`, `q11`, `q17` | PASS |
| 8 | There is no slice assignment; a single character may be written through `[]=` on a `var` | probe `p11` (slice assignment fails against every candidate), `q12` (`w[0] = 'H'` → `Hello`) | PASS |
| 9 | Comparison is lexicographic over bytes and every comparison operator is available; `"ABC" < "abc"` is `true` | `doc/language.md:286-288`; probes `p3`, `q15` | PASS — cite tightened to `doc/language.md:286-287` |
| 10 | A `case` may match string literals directly | `doc/language.md:289-296`; probe `p3` | CORRECT — cite: the block is `doc/language.md:288` (intro) plus `:290-295` |
| 11 | Strings are UTF-8 by convention, not enforcement; `s[i]` is a byte, so `len("héllo")` is 6 and `ord(s[1])` is 195 | `doc/language.md:297-301`; probe `p9` (and the sample's `6`, `195`) | CORRECT — cite: `doc/language.md:297-300` (301 is blank) |
| 12 | A `string` carries no null terminator; `toCString` writes one via `ensureTerminatingZero`, which is why it takes `var string` and why a `let` is refused | `doc/differences.md:15-18`; `lib/std/system/stringimpl.nim:1095-1106`; probes `q13`, `q14` | CORRECT — quote: behaviour confirmed (`doc/differences.md:15`, `stringimpl.nim:1095-1106`), but the excerpt dropped the comment's last two lines and `toCString`'s own doc comment; both restored verbatim |
| 13 | `cstring(s)` converts only from a literal, with the exact message naming `toCString` | `src/nimony/sem.nim:880`; probe `p4b` | PASS |
| 14 | `fromCString` copies back; `$` for `cstring` lives in `strutils` (`:230`), and `echo` has no `cstring` overload, so printing needs `echo $c` | `lib/std/system/stringimpl.nim:1108-1109`; `lib/std/strutils.nim:230`; probes `p4` (fails without the import), `q3`/`q6` (works with it), `q4` (`echo c` still fails) | PASS |
| 15 | `len` on a `cstring` calls `strlen`, so its cost depends on content; a `cstring` works in a `case` | `lib/std/system/stringimpl.nim:377`, `:369-375`; `doc/language.md:341`; probes `p4c`, `q2` | PASS |
| 16 | `string` has no `insert`, no `delete` and no slice assignment at the pin; `setLen` grows with zero bytes rather than splicing | probes `p11`, `q20` | PASS |
| 17 | No bounds checking is performed on a `cstring` index (**documented only, not probed**) | `doc/language.md:312-314` | PASS as documented — the guide's statement, no probe |
| 18 | `$` for `char` also lives in `strutils` (`:240`), so `$c` fails without the import | `lib/std/strutils.nim:240`; probes `p7` (fails), `q16` (works with the import) | PASS |

## Questions the wording depends on

**A. Is the "no terminator" claim true of the conversion path, or only of the literal path?** My evidence is
`toCString` calling `ensureTerminatingZero` before casting `rawData`
(`lib/std/system/stringimpl.nim:1103-1106`), plus `cstring(s)` being refused for anything but a literal
(`src/nimony/sem.nim:880`). I read that as: the buffer past `len` is not guaranteed to hold a zero, and the zero
exists only after someone writes it. Confirm from source, or tell me the sentence to cut.

> **Ruled 2026-11-12 (Momo):** confirmed on both paths, nothing cut. `doc/differences.md:15` states it, and the
> literal case has a different reason than a hidden zero in `string`: `cstring"hi"` compiles to the C literal
> `((NC8*)"hi")`, which the C compiler terminates. The sentence stands.

**B. Index checks under release flags — answered by my own run, not by a verdict.** I probed `s[5]` three ways
at the pin: default and `-d:release` both stop with `i < len(s) [AssertionDefect]`; `-d:danger` prints a stray
byte and continues, which matches `nimony --help` ("`-d:danger` … turns every runtime check off"). The chapter
now says exactly that. If Engineering reads the flag semantics differently, the sentence changes.

> **Ruled 2026-11-12 (Momo):** re-run and identical — default and `-d:release` exit 1 with
> `i < len(s) [AssertionDefect]`, `-d:danger` prints a stray byte and exits 0. No change.

**C. `doc/language.md:316-317` says "A `$` proc is defined for cstrings that returns a string".** At the pin that
`$` is in `lib/std/strutils.nim:230`, not in `system`, so it is real but import-dependent. Is that a doc gap worth
an `ERRATA.md` row (Chapter 5), or is "defined somewhere in the stdlib" a fair reading of the sentence?

> **Ruled 2026-11-12 (Momo):** real and import-dependent — a genuine documentation gap. `ERRATA.md` row added
> for Chapter 5; the chapter names `std/strutils` explicitly, including for `$` on `char` (`:240`).

**D. Byte indexing is not enforced anywhere.** I teach "indexing is bytes, not characters" from
`doc/language.md:297-301` plus a probe. Is there any rune/unicode iterator at the pin that a reader would be
expected to use instead? I found none and teach none.

> **Ruled 2026-11-12 (Momo):** wrong about absence — the pin ships them. `lib/std/unicode.nim:1467`
> `iterator runes*(s: string): Rune`, plus `utf8*` at `:1472`; over `"héllo"` the iterator prints
> `104, 233, 108, 108, 111` and `runeLen` returns `5`. The chapter now names `std/unicode`, `runes` and
> `runeLen` at `:1467` instead of leaving decoding unnamed.

**E. `setLen` growth.** `setLen(6)` on `"hel"` gives length 6 with a zero byte at index 5 (probe `q20`). I read
that as raw storage, not a terminator, and teach it only as "grow or shrink, not splice". Confirm that reading.

> **Ruled 2026-11-12 (Momo):** confirmed — growth zeroes the new tail with `zeroMem`
> (`lib/std/system/stringimpl.nim:661-662`), `len` reports the length, and nothing guarantees a zero past the
> payload. "Grow or shrink, not splice" is the correct teaching.

Also confirm the sample's 28-line stdout above; the verifier checks exit code only.

> **Confirmed 2026-11-12 (Momo):** the pin prints the 28 lines in order, `diff` against the chapter block empty,
> exit 0.

## Definition-of-done state

| Gate | State |
| --- | --- |
| 1. One job | done — the chapter does the outline's job and hands `seq[string]` detail to Chapter 10, nilability to Chapter 13, C binding to Chapter 22 |
| 2. Samples run | done — `SUMMARY 4/4 passed, 0 failed`, exit 0 |
| 3. Technical review | **done** — Momo, 2026-11-12: 18/18 hold, four citation/quote fixes applied, one rune clause added, no behaviour change |
| 4. Editorial pass | **done** — glossary updated in this handoff (`string`, `null terminator`, `cstring`, `slice`, `escape sequence`, `raw string`, `concatenation`); delta box present |
| 5. Both languages | **done** — `id.md` written in the same pass as the corrections, same frontmatter, same section order |
| 6. Frozen means frozen | **frozen 2026-11-12** — later breaks go to `ERRATA.md` |

## Glossary

Added in this handoff: `string`, `null terminator`, `cstring`, `slice`, `escape sequence`, `raw string`,
`concatenation` — all seven carry a pin-level source in `GLOSSARY.md`.
