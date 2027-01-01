# Chapter 22 review note — The C Boundary

## Re-pin to nimony 6.0.0 (2026-12-31, status drafting, tech_review pending)

Pin: nimony 6.0.0, commit `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff`, toolchain `~/.local/opt/nimony/6.0.0`. Every
citation was re-located against the clone `~/.local/opt/nimony/src-6.0.0`. Probe logs and sources:
`/tmp/nimony6-swarm/g6/probes/probes.log` and `/tmp/nimony6-swarm/g6/probes/c22-*/`. Rows marked "phase 1" rest on the
phase-1 runs, whose directories were lost. The closing pass probes are named `c22-*` and `nim2/n22*.nim` (host Nim
2.4.4, Homebrew) and lived in a scratch directory under `/tmp/chapv-c.*`, not in the repository.

### Claim table (verdict at 6.0.0)

| Claim in the chapter | Verdict | Evidence |
|---|---|---|
| `strlen` with `<string.h>` header prints `5` | HOLDS | `c22-strlen-hdr`; sample |
| Without a header the prototype is `strlen_0_<hash>(...) __asm__(NIM_ASM_PREFIX "strlen")`; the program still prints `5` | CHANGED: the 0.6.3 label text was wrong (`cstrlen_0`); the program runs | `c22-strlen-nohdr` (generated C line) |
| `major` with `<sys/types.h>` prints `0` | HOLDS under `c`; under `n` fails at run time with `Symbol not found: _major` (recheck 2026-12-31, `c22-major-hdr` under both) | `c22-major-hdr` |
| `major` without the header: undefined `_major` at link | HOLDS under `c`; under `n` the build succeeds and the program dies at start with `Symbol not found: _major` (recheck 2026-12-31, exit 134 from the binary) | `c22-major-nohdr` |
| `dynlib: "libm.so.6"` fails with `could not load: libm.so.6` | HOLDS under `c`; under `n` the string is ignored: a non-existent name `libdoesnotexist_zz.so` also prints `1.0` (recheck 2026-12-31) | `c22-dynlib-so` (exit 1) |
| `dynlib: "libm.dylib"` gives `1.0` | HOLDS | `c22-dynlib-dylib` |
| `printf` varargs prints `hi 42` with a raw `\n` | HOLDS; output-order caveat ADDED (the `echo` after the call printed first in one probe) | `c22-printf` (`end` then `hi 42`) |
| `sizeof(struct stat)` as importc with header is refused: `called object type 'unsigned long' is not a function` | CHANGED: full clang text is `... is not a function or function pointer` | `c22-sizeof-importc-hdr` |
| `sizeof(struct stat)` as importc without header fails to link on `sizeof(struct stat)` | HOLDS | `c22-sizeof-importc-nohdr` |
| `cint` 4, `cdouble` 8, `pointer` 8, `csize_t` 8 (bytes) | HOLDS (`clong` 8 too) | `c22-sizeof` |
| Alias types come with `system` (no import) | HOLDS | `c22-sizeof` (no ctypes import); `lib/std/system.nim` includes `system/ctypes` |
| `csize_t(sizeof(cint))` is needed; bare `sizeof` is a type mismatch | HOLDS | `c22-csize-mismatch` (`expected: uint64 but got: int64`) |
| `memset` fills `xxx`, `buf[3]` stays zero | HOLDS | sample `cinterop.nim` (c and n) |
| `cdiv` returns `3 1` through `DivT` | HOLDS | sample |
| `stat` with `out Stat` fills the object and returns `0`; generated C calls `stat("<source>.nim", (&st_...))` | HOLDS under `c` (the source name replaces `main.nim`); under `n` a partial object is written past its end, wrong path `-1`, right path exit 138 or 139 depending on the directory (recheck 2026-12-31, `/tmp/c22-verify/stat`) | `c22-stat-out` (generated C) |
| An `importc` struct with one field reports `144` for `sizeof` | HOLDS under `c` only; under `n` `sizeof` gives the declared fields, `8` (recheck 2026-12-31) | `c22-sizeof-struct` |
| `toCString` shares the bytes: `hello` then `Hello` | HOLDS | sample |
| `toCString` on a `let` is `cannot pass s to var/out T parameter` | HOLDS | `c22-tocstring-let` |
| `cstring(var)` is refused: "Only string literals can be converted to cstring" | CHANGED: now "Only string literals and const strings ..." with `toCString` in backticks (`sem.nim:1017`) | `c22-cstring-cast-var` |
| `echo` of a `cstring` (0.6.3: refused, cannot print) | CHANGED: prints the text | `c22-cstring-echo-lit`, `c22-cstring-echo-var` |
| `$c` needs `std/strutils` (0.6.3: type mismatch without it) | CHANGED: `$c` compiles with no import (re-run in the closing pass: `let s = $c` on `cstring"abc"` prints `abc 3`, c and n; source `lib/std/system/dollars.nim:8`) | `c22-dollar-noimp`; `c22-dollar` |
| `borrowCStringUnsafe` | ADDED: `undeclared identifier`; use `fromCString` | `c22-borrow` |
| `"a\0b"`: Nimony length 3, C `strlen` 1 | HOLDS | sample |
| `getenv` returning `nil cstring`: unset name gives `true`, `PATH` gives `false` | HOLDS | `c22-getenv-nil` |
| `getenv` returning plain `cstring` compiles; `isNil` answer is `true` | HOLDS | `c22-getenv-plain` |
| `var p: pointer = nil` and `var c: cstring = nil` give `expected non-nil value` | HOLDS | `c22-nil-pointer-assign`, `c22-nil-cstring-var` |
| `gettimeofday(tv, nil)` with `nil pointer` parameter runs and prints `true` | HOLDS under `c` only; under `n` the one-field object is written past its end, exit 139 in one layout (recheck 2026-12-31) | `c22-gettimeofday` |
| `var slots: array[2, cstring]` has no default value | HOLDS; full message now quoted with `(it contains a not-nil pointer)` | `c22-slot-decl` |
| `slots[0] != nil` in place is `cannot analyze expression is not nil` | BROKEN: compiles and prints `true` (0.6.3 text removed) | `c22-slot-check` |
| `isNil(slots[0])` fails the same way | BROKEN: compiles (`true` for the nil slot) | `c22-slot-check` |
| `cast[cstring](slots[0])` gets past the check | MOOT: removed | none |
| `strlen(let string)` is a type mismatch naming `cstring` and `string` | HOLDS | `c22-letstr` |
| `{.compile: "helper2.c".}` resolved beside the source; `helper_call(41)` prints `42` | HOLDS | `c22-helper2` |
| `{.exportc.}` symbol is `_book_add` under `nm` | HOLDS | `c22-exportc-nm` |
| `{.cdecl.}` emits `N_CDECL(int, book_add)(...)`, macro expands to a plain `rettype name` | CHANGED: the 0.6.3 text said "expands to nothing"; the macro is `src/lengc/cprelude.nim:250` | `c22-cdecl` (`2`) and generated C |
| `qsort` with a `pointer` callback: clang `incompatible function pointer types`, signature `int (void *, void *)` | HOLDS | `c22-qsort-direct` (clang text quotes `int (void *, void *)`) |
| `cast[pointer](cmp)` sorts `3 1 2` into `123` | HOLDS | `c22-qsort-cast` |
| `importc` bodies are not analysed (extern proc skips traversal) | HOLDS | source `src/nimony/contracts_fir.nim:7040-7049`, `:7107` |
| A wrong `cint` where C has `long` compiles on both sides and reads wrong bytes | HOLDS (c backend): `long get_big(void)` returning `0x100000001L`, declared `proc get_big(): cint {.importc.}` with `{.compile: "big.c".}`, builds with no diagnostic and prints `1`; the same symbol declared `clong` prints `4294967297`. The generated C prototype is `int getQ_big_0_<hash>(void) __asm__(NIM_ASM_PREFIX "get_big")`. Under `nimony n -r` the probe does not build (`nifasm: --emit-obj does not yet support thread-local variables`, see open item 5) | `c22-cint-long` |
| A call with three arguments to a two-parameter `importc` is a C error at most | BROKEN: refused by Nimony, `too many arguments` | `c22-toomany` |
| `errno` as an `importc` global reads `7` after write and `2` after a failed `open` | HOLDS under `c` only; under `n` it reads `7` after the failed `open` (recheck 2026-12-31) | `c22-errno` |
| Nim 2 delta: `allocCStringArray` is `undeclared identifier` | HOLDS | `c22-allocarr` |
| Nim 2 delta: `getenv` declared `cstring` compiles while promising more than C keeps | HOLDS | `c22-getenv-plain` |

### Sample verification (`samples/22-cinterop/cinterop.nim`)

| Backend | Command | Exit | Output lines |
|---|---|---|---|
| c | `nimony c -r` | 0 | 11 |
| n | `nimony n -r` | 0 | 11 |

Output identical under c and n, and identical to the expected block in `en.md` and `id.md`. One sample change: the
comment at line 52 now says `first` names the value once and the in-place checks compile too. The output is unchanged.

### Citations re-located (old 0.6.3 to new 6.0.0)

Moved: `sempragmas.nim:346` to `:361-378`; `nimlexer.nim:1061-1064` to `:1060-1064`; `sem.nim:880` to `:1017`;
`genexprs.nim:527-533` to `:633-639`; `doc/language.md:2778` to `:3004`; `contracts_fir.nim:6036-6041` to
`:7040-7049` (`isExternProc`); `contracts_fir.nim:5791` to `:6828-6832`.

Unchanged: `contracts.nim:280` (`expected non-nil value`).

Added: `lib/std/system/ctypes.nim:22, :28, :40, :42, :48` (the C-width aliases); `src/lengc/cprelude.nim:250`
(`N_CDECL`); `src/nimony/contracts_fir.nim:7107` (traversal skip); `src/nimony/contracts_fir.nim:6858` (no default value
message).

Removed: `src/nimony/contracts.nim:293` ("cannot analyze expression is not nil"). The claim it supported is broken; the
message no longer occurs for `slots[0] != nil`.

Count: 7 citations moved, 1 unchanged, 1 removed, 8 added. None of the old citations could not be re-located.

### Claims changed or removed

- `cstring` literal `echo` and `$` on `cstring`: 0.6.3 said they fail; 6.0.0 accepts both. The Nim 2 delta box is updated.
- `isNil(slots[0])` and `slots[0] != nil` in place: 0.6.3 said they are refused; both compile at 6.0.0.
- Three-argument `importc` call: now refused by Nimony, not by the C compiler.
- `borrowCStringUnsafe` and `allocCStringArray`: stated as `undeclared identifier`. The `alloc0`/`cast` recipe for the
  array was removed because it was not checked.
- `N_CDECL` expansion: "expands to nothing" replaced by the plain `rettype name` form.
- Generalized-literal paragraph: the Nim 2.4.0 comparison was removed; it was not re-checked in this pass.

### Open items for the human tech review

1. Closed: HOLDS under the c backend (row on a wrong `cint`). `1` instead of `4294967297`, with no diagnostic.
2. Closed on host Nim 2.4.4 (2.4.0 is not installed): HOLDS. `nim2/n22a.nim`: `cstring(s)` on a `var string` builds and
   prints `hello`; `var p: pointer = nil`, `var q: ptr int = nil` and `var cs: cstring = nil` build and compare `true`
   with `nil`; `allocCStringArray(["a", "b"])` exists and `arr[1]` prints `b`.
3. Not closable here: only macOS arm64 is available. Source read: `lib/std/system/ctypes.nim:22` (`clong` is `int32` on
   Windows), `:28` (`int` elsewhere), `:42` (`csize_t` is `uint`). Widths on other platforms were not run.
4. Closed, with a CHANGED detail. Probe `c22-printf` (`echo "start"`, `printf`, `echo "end"`), binary run 5 times
   through a pipe under the c backend: always `start|end|hi 42\n|`. The `printf` line comes last every time, because C
   stdio buffers a pipe until exit. So through a pipe the order is fixed, not random. Under `nimony n -r`, the
   `printf` line never appears through a pipe or a file (3 of 3 runs print only `start` and `end`; `od -c` of the
   file shows 10 bytes), and the exit code is 0. A pty run was not possible (`script` fails in this sandbox). The
   prose ("in one probe, an `echo` after the call printed before the `printf` line") is true but understates the
   case: under the native backend the line can be lost. The sample does not use `printf`, so the sample is safe.
   2027-01-01 re-check. Linux x86_64 (official linux_amd64 6.0.0 archive, disposable Debian container): `nimony c -r`
   prints `end` then `hi 42\n` without `quit`, and with `quit` the `hi` line is missing under `c` and under `n -d:useLibc`.
   `nimony n -r` without `-d:useLibc` does not build (`printf` is an external symbol). On macOS arm64 the `quit` case is
   also lost under both backends, and `n` loses the line without `quit`. Reported upstream as nim-lang/nimony#3803.
5. Closed: HOLDS under c. With `sub/main.nim`, `sub/helper2.c` and `sub/helper2.h`, `nimony c -r sub/main.nim` run from
   the parent directory prints `42`, so `{.compile.}` resolves next to the source, not next to the working directory
   (probe `c22-subdir`). New finding: `nimony n -r sub/main.nim` fails with
   `nifasm: --emit-obj does not yet support thread-local variables` (exit 1). The same happens for every
   `{.compile.}` probe in this pass. A `{.compile.}` program does not build under the native backend at 6.0.0. The
   chapter does not claim that it does, but the reviewer should know before such a sample is added.

---


## Edisi 0.6.3 (tag v0.1.29)

Status: `drafting`. Reviewer: **Momo**. This note is the claim table, the open questions and the errata
candidates. Append your verdict at end of file; do not edit the table rows in place.

Pin for every run below: `4ba90a781b0b22d0821efaa153c129c37cef6143` (nimony 0.6.3), install
`~/.local/opt/nimony/4ba90a7`. Probe sources: `ch22-probes/` in the authoring workspace
(`probes/ch22/`), one directory per
probe, each run as `~/.local/opt/nimony/4ba90a7/bin/nimony c -r main.nim` from inside the probe directory. Host
comparison (`nim2/n1`) was compiled with `~/.local/opt/nim-2.4.0/bin/nim c -r --hints:off`. The machine is macOS
arm64; anything that depends on the platform says so in the row.

Verifier already run by the editor, from the authoring folder:

```
toolchain ~/.local/opt/nimony/4ba90a7/bin/nimony 0.6.3 pin 4ba90a7
PASS samples/22-cinterop/cinterop.nim exit=0
SUMMARY 21/21 passed, 0 failed
```

Sample output, byte-identical to the block in `en.md` section Samples (11 lines):

```
5
hello
4 3
3 1
xxx true
4 8
true
Hello
3 1
3
true
```

## Claims

| # | Section | Claim as written | Probe | Raw output | Source |
| --- | --- | --- | --- | --- | --- |
| 1 | chapter frame | An `importc` declaration is a promise, not a check: the compiler analyses no body for an extern proc | source read | — | `src/nimony/contracts_fir.nim:6036-6041` ("Extern (importc/importcpp) procs satisfy their contract at the C level and have no meaningful Nim body") |
| 2 | Declaring | `{.importc, header.}` compiles; `strlen(cstring"hello")` is `5` | `a01` | `5` | `src/nimony/sempragmas.nim:346` |
| 3 | Declaring | The header is what makes the C compiler see the prototype | `a01` vs `p02` | `p02` printed `4` with no header | `src/nimony/sempragmas.nim:346`, `:365-368` |
| 4 | Declaring | Without `header` the call still linked, on a symbol libc already declares | `p02` | `4` | `src/nimony/sempragmas.nim:353-356` (a bare `importc` takes the Nimony name) |
| 5 | Declaring | The C name defaults to the Nimony identifier unless the pragma carries a string | `p02` | declared `cstrlen`, symbol is `strlen`, printed `4` | `src/nimony/sempragmas.nim:350-356` |
| 6 | Declaring | `dynlib` takes the platform's library name, not a portable one | `p03`, `p08` | `p03`: `could not load: libm.so.6` then `FAILURE`; `p08` (`libm.dylib`): `1.0` | `src/nimony/sempragmas.nim:346` (`DynlibP`) |
| 7 | Declaring | `{.varargs.}` passes the trailing arguments through | `p04` | `hi 42\n` on one line | `src/nimony/semcompat.nim:36-78` |
| 8 | Declaring | A generalized string literal after `cstring` is raw: `\n` is two characters | `p17` | `strlen(cstring"a\nb")` → `4`; `"a\nb".len` → `3` | `src/nifler2/nimlexer.nim:1061-1064` (identifier before the quote ⇒ `smGeneralized`), `:829` (escapes only when `smNormal`); `src/nifler2/nimgrammar.nim:271` (`callstrlit cstring … "R"`) |
| 9 | Declaring | A function-like C macro can be declared as a routine when its header is included | `p13` | `isdigit(51)` → `1` | probe; no symbol is emitted, the C compiler expands the macro |
| 10 | Declaring | A non-callable C expression in `importc` is emitted as a call and refused | `p30` | `sizeof(struct stat)()` → `expression cannot be followed by a postfix '(' operator` | generated C in `p30/nimcache` |
| 11 | Types | The C-width aliases arrive with `system`; `cint` is `int32` and `csize_t` is `uint` | source read, `p15` | `sizeof(cint)` → `4` | `lib/std/system/ctypes.nim:34-45`, included at `lib/std/system.nim:160` |
| 12 | Types | `sizeof` is `4` for `cint`, `8` for `cdouble`, `8` for `pointer`, `8` for `csize_t` (macOS arm64) | `p15` | `4 8 8 8` | probe; platform-dependent for `pointer` |
| 13 | Types | A literal converts to `csize_t` on its own; a computed `int` needs the conversion written | `p22`, `p11` | `p22` passes `3`; `p11` needs `csize_t(sizeof(cint))` | probe |
| 14 | Types | `array[4, char]` plus `addr buf[0]` is a C buffer; `memset` fills three bytes and the fourth stays zero | `p22` | `xxx true` | probe |
| 15 | Types | A small C struct comes back by value and is read field by field | `p14` | `3 1` | probe; generated C calls `div(...)` |
| 16 | Types | An output parameter maps to a pointer: `stat` filled `Stat` through `ptr Stat` | `p18` | `0` then `true` | probe; generated C has `struct stat` and `stat("main.nim", (&st))` |
| 17 | Types | `out Stat` is the same pointer; the manual's `stat` example works at the pin | `p41` | `0` then `true`; C: `stat("main.nim", (&st_0…))` | `doc/language.md:2771-2778` |
| 18 | Types | `sizeof` of an importc object asks C, so a partial field list still reports the C size | `p34` | `144 144` (Nimony and a C helper agree) | `src/lengc/genexprs.nim:527-533` writes `sizeof(type)`; generated C: `sizeof(struct stat)` |
| 19 | Types | `sizeof(DivT)` is `8` | `p38` | `8` | probe; same lowering |
| 20 | String | `toCString(var string)` is a writable view, not a copy | `p25` | `Hello Hello` after `c[0] = 'H'` | probe |
| 21 | String | `toCString` on a `let` is refused | `p32` | `cannot pass s to var/out T parameter` | probe |
| 22 | String | `cstring(x)` on anything but a literal is refused with the `toCString` message | `p10` | `Only string literals can be converted to cstring. Use` |
| 23 | String | `$` for `cstring` comes from `std/strutils`, not `system` | `p09` vs `p16` | `p09` (no import): `$` fails against every candidate; `p16` (with `strutils`): `hello` and `5` | `lib/std/strutils.nim:230` |
| 24 | String | `echo cstringValue` is refused by the nine `write` overloads | `p07` | type mismatch listing nine candidates, `cstring not nil does not match constraint T` | `lib/std/syncio.nim:293-331`, echo at `:465-469` |
| 25 | String | The two string models disagree at the first zero byte, silently | `p24` | `3 1` | probe |
| 26 | String | `cstring` indexing reads bytes and the terminator | `p23` | `hitrue` (`c[0]`,`c[1]`,`c[2] == '\0'` → `true`) | `lib/std/system.nim:29` |
| 27 | String | `cast[cstring](addr buf[0])` gives a `cstring` from a stack buffer | `p29` | `3` | probe |
| 28 | Null | `ptr`, `pointer` and `cstring` are non-null unless the type is written `nil T` | source read | `p06` first attempt: `expected non-nil value` | `doc/language.md:785`, `:851`; `src/nimony/contracts.nim:280` |
| 29 | Null | `getenv` declared `nil cstring` answers `isNil` for an unset name | `p20` | `true` | probe |
| 30 | Null | A set name gives `isNil` false and a value | `p21` | `false true` | probe |
| 31 | Null | Declaring the same return as plain `cstring` compiles, and `isNil` is still true — no runtime check | `p33` | `true` | probe; `contracts.nim:280` is a compile-time check only |
| 32 | Null | A bare `nil` for a `pointer` parameter is `expected non-nil value` | `p06` (first run) | `main.nim(8, 31) Error: expected non-nil value` | `src/nimony/contracts.nim:280` |
| 33 | Null | A `nil pointer` parameter accepts `nil` | `p06` (rerun) | `true` | probe |
| 34 | Null | `array[2, cstring]` refuses a `nil` element | `p31` (first run) | `expected non-nil value` | probe |
| 35 | Null | With `nil cstring` elements, an in-place `slots[0] != nil` check is refused | `p31` (second run) | `cannot analyze expression is not nil: argv[0]` (same for `slots[0]`) | `src/nimony/contracts.nim:293` |
| 36 | Null | Copying the element into a local `nil cstring` makes the check work | `p35` | `3` then `true` | probe |
| 37 | Null | `cast[cstring](slots[0])` bypasses the check | `p36` | `3` | probe |
| 38 | Calling back | `{.exportc.}` puts the C name on the routine and the symbol is in the binary | `p26` | `5`; `nm … \| grep book_add` → `_book_add` | probe; underscore is the platform's C prefix |
| 39 | Calling back | `{.cdecl.}` lands as `N_CDECL(...)` and expands to nothing on this platform | `p26` generated C | `N_CDECL(int, book_add)(int a_0, int b_0)`; `# define N_CDECL(rettype, name) rettype name` | `p26/nimcache/c/…/comwsgwbr1.c:249` |
| 40 | Calling back | `{.compile.}` adds a C file resolved relative to the source, from any working directory | `p27` run twice | `42` from the probe directory and from the authoring workspace root | probe |
| 41 | Calling back | C can call an exported Nimony proc | `p28` | `42` | probe |
| 42 | Calling back | A `{.cdecl.}` callback with `pointer` parameters is emitted without `const`, and clang refuses it for `qsort` | `p05` | `incompatible function pointer types passing 'int (void *, void *)' to parameter of type 'int (* _Nonnull)(const void *, const void *)'` | generated C in `p05/nimcache` |
| 43 | Calling back | Declaring the parameter as `pointer` and casting the proc gives a working `qsort` | `p11` | `123` | probe |
| 44 | Calling back | An unknown pragma is an undeclared identifier, not free text | `p39` | `undeclared identifier: 'boguspragma'`, then `undeclared identifier: 'f'` | probe |
| 45 | Unchecked | Effect tags on an `importc` proc are not verified against the C body | source read | — | `src/nimony/contracts_fir.nim:6036-6041` |
| 46 | Unchecked | A C global is a binding to C storage, not a copy | `p12` | write `7`, read `7` | `src/nimony/contracts_fir.nim:5791-5795` |
| 47 | Unchecked | After a failing `open`, the declared `errno` reads `2` — the real one | `p37` | `-1 2` | probe |
| 48 | Nim 2 delta | Nim 2.4.0 converts a `var string` with `cstring(s)` and `$` works without `strutils` | `nim2/n1` | `hello` | host run |

## Questions

**A. Raw `cstring` literals.** `cstring"a\nb"` is lexed as a generalized string literal and never sees the escape
pass (`nimlexer.nim:1061-1064`, `:829`), so it is four bytes where `"a\nb"` is three (`p17`). Is that intended
for all `cstring` literals, or a consequence of the `callstrlit` path that nobody has decided? The chapter states
it as a rule and shows the two lengths side by side. Doc section `doc/language.md:306-341` never mentions it.

**B. The nil check on an array element.** With `array[2, nil cstring]`, `slots[0] != nil` is
`cannot analyze expression is not nil: slots[0]` (`contracts.nim:293`), while copying to a local `nil cstring`
makes it work (`p35`). Is the in-place form meant to be supported, or is the copy the intended idiom? The chapter
teaches the copy and mentions the cast as the escape hatch (`p36`).

**C. The callback's missing `const`.** A `{.cdecl.}` proc with `pointer` parameters is emitted as
`int (void *, void *)`; `qsort` wants `int (*)(const void *, const void *)`, and clang refuses the direct pass
(`p05`). Casting through `pointer` works (`p11`). Is `const` mapping on the roadmap, or is the cast the documented
route? Note the platform split: the refusal was measured with clang on macOS; the book's verifier runs gcc on
Linux, where the direct form was not measured. The sample avoids a callback for that reason.

**D. `importc` on an expression.** `{.importc: "sizeof(struct stat)".}` produced `sizeof(struct stat)()`
(`p30`). Is only a symbol name supported by design, so that the chapter should say "a name, never an expression"?

**E. A non-null declaration over a null C return.** Declaring `getenv` as returning plain `cstring` compiles,
and `isNil` on the result is `true` (`p33`): the type system's promise is false and nothing checks it. Intended —
nilability is a promise at the FFI — or a hole worth a diagnostic when an `importc` return is used as non-null?

**F. `{.compile.}` plus `{.exportc.}` round trip.** A C file added with `{.compile.}` resolved relative to the
source and called back into an exported Nimony proc (`p27`, `p28`). Is that supported surface at the pin, or
incidental? The chapter uses it as prose evidence and keeps the sample free of external C files so the verifier
stays a single-file run.

**G. `dynlib` naming.** `libm.so.6` failed with `could not load` on this machine while `libm.dylib` worked
(`p03`, `p08`). Confirm the chapter's rule: the `dynlib` string is the platform's, and a portable program links
instead.

**H. C globals.** `var errno {.importc, header: "<errno.h>".}: cint` read `7` after a write (`p12`) and `2` after
a failing `open` (`p37`). Is the `importc var` binding supported surface, and is `errno` a reasonable example to
teach with, given it is a macro on some systems?

## ERRATA candidates

1. **`doc/language.md:306-341` does not say `cstring"…"` literals are raw.** The section shows `cstring"hello"`
   and warns about modifying literals, but a reader coming from `"…"` will expect `\n` to be a newline; it is two
   bytes (`p17`). Documentation gap, low priority; the chapter states the rule.
2. **`doc/language.md:316-317` says a `$` proc is defined for `cstrings` without naming the module.** Already
   recorded against Chapter 5 (see `ERRATA.md`), so not filed twice here. At the pin `$c` needs
   `import std/strutils` (`p09` vs `p16`).
3. **`doc/language.md:2778`'s `stat` example is correct at the pin, and `out Stat` emits `&st`** (`p41`). No
   errata; recorded because the chapter leans on it.

## Watch rows

- **The callback `const` split.** clang on macOS refuses the direct `qsort` pass; gcc on Linux was not measured.
  The chapter gives the cast as the portable form and keeps the sample free of callbacks. Re-check when the
  sample verifier's platform changes.
- **`sizeof` on importc types asks C.** `144` for a partial `struct stat` (`p34`) is the C answer, so the Nimony
  field list is not a size declaration. Worth saying out loud; if the lowering ever computes the size in Nimony
  instead, this row goes.
- **Macro-as-routine.** `isdigit` declared with `header: "<ctype.h>"` worked (`p13`); a macro that is not a call
  does not (`p30`). The boundary is real but not documented anywhere at the pin.

## Notes for the editor

- Claim 8 is the one that changes a reader's habits; it appears twice in the text on purpose (declaration section
  and Samples line-by-line).
- Claim 31 and claim 35 are the two places where the chapter says "the compiler cannot help you"; keep both, they
  are the chapter's argument.
- `samples/22-cinterop/cinterop.nim` has no callback and no `{.compile.}` on purpose; the verifier must stay a
  single-file run at both platforms.
- No other chapter was opened.

---

## Verdict — 2026-11-13

Reviewer: **Momo**. I re-ran every probe in `ch22-probes/` myself at pin `4ba90a7`, plus twenty-three of my own for
the shapes the table left implicit: `probes/ch22/v/`
(`v01`-`v23`, one directory each, same `nimony c -r main.nim` invocation). Verifier re-run by me from the authoring
folder: `SUMMARY 21/21 passed, 0 failed`; the sample's eleven lines are byte-identical to the block in `en.md`.

**Verdict: 42 of 48 claims stand as written, three are wrong and change the text (3, 4, 10), three need only a
citation or probe fix (5, 9, 34), zero open.**

The one that changes a paragraph: **`header` is not what makes the C compiler see a prototype — Nimony writes the
prototype itself.** With `header`, the generated C contains `#include <string.h>` and the call is `strlen("hello")`;
without it, Nimony emits its own declaration and calls through it:
`NI64 cstrlen_0_mai3r4ykk(NC8* s_0) __asm__("strlen");` (`v13`, `a01`/`nimcache/.../mai3r4ykk.c:474`). So the C
compiler always checks the call against a prototype; `header` decides *whose* prototype it is. That is a better fit
for the chapter's thesis than the sentence now in the text, and it has a clean proof: a macro with no symbol,
`major`, prints `0` with `<sys/types.h>` (`v20`) and fails to link on `_major` without it (`v21`).

### Answers A-H

**A. Intended, and not a Nimony delta.** Nim 2.4.0 gives the same `4`/`3` (my probe), and the lexer comment
(`nimlexer.nim:1058-1063`) makes any quoted string after an identifier a generalized literal, which by construction
never runs the escape pass. Keep the rule; reframe ERRATA 1 as a doc gap inherited from Nim, not a Nimony change.

**B. The copy is the idiom.** `wantNotNil` needs a symbol root (`analysableRoot`, `contracts.nim:283-295`), and an index
expression has none: `slots[0] != nil` and `isNil(slots[0])` both fail (`v06`, `v15`). The copy gives the fact a symbol
to attach to; the cast is the unguarded escape. The in-place form is not coming — same rule as any other not-nil fact.

**C. Not a Nimony gap.** Nim 2.4.0 on this toolchain fails the same `qsort` pass with the same clang error (`v16`). A
Nimony proc type has no `const` to write, so the cast is the route on both compilers. Drop "the pin emits"; say "a C
`const` parameter has no Nimony spelling". gcc-on-Linux stays unmeasured and the watch row stays.

**D. No Nimony-level refusal.** With `header` the C compiler rejects `sizeof(struct stat)()` — "called object type
'unsigned long' is not a function" (`p30`); without it the link fails on the undefined symbol (`v08`). Grep over `src/`
finds no such message as "expression cannot be followed by a postfix '(' operator". Say "a name, never an expression,
because it is emitted as a call".

**E. By construction, not a hole to diagnose.** `contracts.nim:280` runs on Nimony expressions only and the compiler
never parses the header, so a C return cannot be checked. State it as the chapter's point; do not file a diagnostic.

**F. Supported.** `{.compile.}` is documented, relative-path rule included, at `doc/language.md:5160-5198`, and the
round trip works (`p27` from two working directories, `p28` prints `42`). Keeping it prose-only in the sample is right.

**G. Confirmed.** `libm.so.6` is a Linux name and fails here with `could not load` (`p03`); `libm.dylib` loads and
`cos(0.0)` prints `1.0` (`p08`). The rule stands and the sample is right to link instead.

**H. Supported, but `errno` is the wrong example to teach with.** `importc var` is deliberate
(`contracts_fir.nim:5790-5795`), and `errno` works only because the header is included and C expands the macro at the
use site. Teach a real global (`optind`); give `errno` one clause as the macro case, and never take its `sizeof`.

### Claim verdicts

| # | Verdict |
| --- | --- |
| 1 | Stands — the comment and the skip are at `contracts_fir.nim:6036-6041`. |
| 2 | Stands — `a01` prints `5`. |
| 3 | **Correct.** Header is not what puts a prototype in front of C; Nimony writes one (`v13`), and with a header it includes the file and calls the C name (`a01` C: `#include <string.h>`, `strlen("hello")`). Proof that it matters: `major` prints `0` with `<sys/types.h>` (`v20`) and fails to link without it (`v21`, undefined `_major`). |
| 4 | **Narrow.** Run is right, reason is not: it linked because Nimony emitted `cstrlen_0(...) __asm__("strlen")`, not because libc already declares `strlen`. Fold into 3. |
| 5 | Citation — the probe shows the override (`cstrlen` → `"strlen"`), not the default. `a01` is the default case (declared `strlen`, no string). |
| 6 | Stands — `p03` fails, `p08` prints `1.0`. |
| 7 | Stands — `p04` prints `hi 42\n` with no newline. |
| 8 | Stands — `p17` gives `4` and `3`; the generated C shows `"a\\nb"` against `"a\012b"`. |
| 9 | Citation — `p13` does not prove the macro path: macOS libc also exports `isdigit`, and the same probe without `header` printed `1` (`v19`). Use `major`: `v20` `0`, `v21` undefined `_major`. |
| 10 | **Correct.** No Nimony refusal exists; with `header` the C compiler rejects the call ("called object type 'unsigned long' is not a function", `p30`), without it the link fails (`v08`). Delete the quoted postfix message. |
| 11 | Stands — `ctypes.nim:41-44`, `system.nim:160`; `p15` prints `4`. |
| 12 | Stands — `p15` prints `4 8 8 8`; the pointer size is the platform-dependent one, as noted. |
| 13 | Stands — `p22` passes the literal `3`; `v03` fails as "Type mismatch" for `sizeof(cint)`. |
| 14 | Stands — `p22` prints `xxx true`. |
| 15 | Stands — `p14` prints `3 1`. |
| 16 | Stands — `p18` prints `0` then `true`; generated C has `struct stat` and `stat(...)`. |
| 17 | Stands — `p41` prints `0` then `true`; matches `doc/language.md:2778`. |
| 18 | Stands — `p34` prints `144 144`. |
| 19 | Stands — `p38` prints `8`. |
| 20 | Stands — `p25` prints `Hello Hello`. |
| 21 | Stands — `p32` gives `cannot pass s to var/out T parameter`. |
| 22 | Stands — `v01` gives the exact message; `p10` also emits the `$` errors because it has no `strutils`. |
| 23 | Stands — `p09` fails, `p16` prints `hello` and `5`; `strutils.nim:230`. |
| 24 | Stands — `p07` lists nine candidates; `syncio.nim:293-331`, echo at `:465-469`. |
| 25 | Stands — `p24` prints `3 1`. |
| 26 | Stands — `p23` prints `hitrue`. |
| 27 | Stands — `p29` prints `3`. |
| 28 | Stands — `doc/language.md:785` and `:851`. |
| 29 | Stands — `p20` prints `true`. |
| 30 | Stands — `p21` prints `false true`. |
| 31 | Stands — `p33` prints `true`. |
| 32 | Stands — `v04` reproduces `main.nim(8, 31) Error: expected non-nil value` exactly. |
| 33 | Stands — `p06` prints `true`. |
| 34 | Citation — the declaration is refused as well: `'slots' is of type 'array[0..1, cstring not nil]', which has no default value`, before the `nil` assignment gives `expected non-nil value` (`v05`). Say both. |
| 35 | Stands — `v06` reproduces `... slots[0]`; `isNil(slots[0])` fails the same way (`v15`), worth one clause. |
| 36 | Stands — `p35` prints `3` then `true`. |
| 37 | Stands — `p36` prints `3`. |
| 38 | Stands — `p26` prints `5`; `nm` shows `_book_add`. |
| 39 | Stands — generated C has `N_CDECL(int, book_add)(...)`; on the `__GNUC__` branch the macro is `rettype name`. |
| 40 | Stands — `42` from the probe directory and from the authoring root; matches the documented relative-path rule. |
| 41 | Stands — `p28` prints `42`; `helper2.c` really calls `book_cb`. |
| 42 | Stands — `p05` clang refusal; Nim 2 fails the same way (`v16`). |
| 43 | Stands — `p11` prints `123`. |
| 44 | Stands — `p39`, both messages. |
| 45 | Stands — same source region as 1. |
| 46 | Stands — `p12` prints `7`; the binding rule is `contracts_fir.nim:5790-5795`. |
| 47 | Stands — `p37` prints `-1 2`. |
| 48 | Stands — `nim2/n1` prints `hello`. Add that Nim 2 also reads `cstring"a\nb"` as four bytes (my probe), so the delta is the conversion and `$`, not the literal. |

### ERRATA

1. **Keep, reframed.** `doc/language.md:306-341` never says `cstring"…"` is raw. Measurement stands (`p17`), but Nim
   2.4.0 behaves identically (`nim2` probe: `4`/`3`), so this is a gap inherited from Nim's own doc, not a Nimony
   divergence. Low priority, doc gap.
2. **Agree, not refiled.** `doc/language.md:316-317` still names no module for `$`; already recorded against Chapter 5.
3. **Agree, no errata.** `doc/language.md:2778`'s `stat` example is correct at the pin (`p41`).
4. **New — `doc/language.md:332-341` teaches a conversion the pin refuses.** The example does `prepareMutation(x)`
   then `var s: cstring = cstring(x)` on a `var string`; at the pin that is
   `Only string literals can be converted to cstring. Use toCString for safe conversion.` (`v22`). Documentation
   defect: the section's example contradicts the rule Chapter 22 is built on, and the example should go, not the rule.

### Watch rows

- **The callback `const` split** stands, with one correction: Nim 2.4.0 fails identically (`v16`), so this is the C
  type system meeting a proc type that cannot spell `const`, not a Nimony regression. gcc on Linux still unmeasured.
- **`sizeof` on importc types asks C** stands (`p34`).
- **Macro-as-routine** stands, but the evidence is `major` (`v20`/`v21`), not `isdigit` — libc exports `isdigit` on
  macOS, so `p13` passes either way.

### What to change in `en.md`

1. "Declaring a C function": rewrite the `header` sentence and merge claims 3-4 — Nimony writes the prototype from
   your declaration; `header` includes the real one; use `major` as the one-line proof.
2. "Declaring": replace claim 10's quoted error with the two outcomes (C rejects with a header, link fails without).
3. "The types a signature needs" / null section: add the declaration error for `array[2, cstring]` (claim 34) and the
   `isNil(slots[0])` case (claim 35).
4. ERRATA 1: one clause saying Nim 2 reads literals the same way; new row 4 as above.

