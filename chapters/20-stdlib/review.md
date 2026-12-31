# Chapter 20 review note — The Standard Library You Can Rely On

## Re-pin to nimony 6.0.0 (2026-12-31, status drafting, tech_review pending)

Pin: `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` (nimony 6.0.0, tag v6.0.0). Toolchain: `~/.local/opt/nimony/6.0.0`.
Source for every citation: the clone `~/.local/opt/nimony/src-6.0.0`. Probe labels name the probe directories of the
re-pin pass: `probes/g5/p20b/` (module and behaviour probes), `probes/g5/p20c/` (echo, raises, rex, sequences, tables
and check variants), `probes/g5/p20/` (table order, OrderedSet, json), and `probes/g5/s20/` (scratch copy of the sample).
The g5 probe directory of the 0.6.3 pass was not retained in full. Host Nim 2.4.0 is not installed. The closing pass
ran the Nim 2 rows on host Nim 2.4.4 (Homebrew) instead. Closing-pass probes are named `c20-*` and `nim2/n20*.nim`; they
lived in a scratch directory under `/tmp/chapv-c.*` and are not in the repository.

### Claim table

Verdicts: HOLDS, CHANGED (true, new detail or new wording), BROKEN (false at 6.0.0, text rewritten), NEW (added),
UNVERIFIED (gap). Exit is the process exit code of the compile or run. `1` means the compile was refused.

| # | Claim | Verdict | Probe | Exit |
|---|---|---|---|---|
| 1 | Two-line test: `initDeque`, `addLast`, `echo q.len` prints `1` | HOLDS | probes/g5/p20c/deq.nim | 0 (c and n) |
| 2 | `std/strformat` refused with `cannot open file: <path>` | CHANGED (0.6.3 said `file not found`) | probes/g5/p20b/strformat_m.nim | 1 |
| 3 | `std/re` refused with `cannot open file: <path>` | HOLDS | probes/g5/p20c/re_m.nim | 1 |
| 4 | `std/seqs` refused | CHANGED (message wording) | probes/g5/p20b/seqs_m.nim | 1 |
| 5 | `std/regex` refused | CHANGED (message wording) | probes/g5/p20b/regex_m.nim | 1 |
| 6 | `std/cookies` imports | CHANGED (0.6.3 said absent) | probes/g5/p20b/cookies_ok.nim | 0 |
| 7 | Host Nim 2 prints `a2` for `fmt"a{1 + 1}"` and `true` for a regex match | HOLDS on Nim 2.4.4 (Homebrew; 2.4.0 itself not installed) | `nim c -r` of nim2/n20a.nim (`std/strformat`, `std/re`): prints `a2`, `true` | 0 |
| 8 | `import std / errorcodes` fails with `cannot open file: std/errorcodes` | HOLDS | probes/g5/p20c/ec_m.nim | 1 |
| 9 | The `echo` overload set has eleven entries (`syncio.nim:378-419`) | CHANGED (0.6.3 listed nine, and `float32` and `cstring` are new) | probes/g5/p20c/eo.nim (error message) | 1 |
| 10 | `echo @[1, 2]` error lists the overloads after `expected:` (`syncio.nim:516`) | HOLDS | probes/g5/p20c/eo.nim | 1 |
| 11 | A `proc write(f: File; p: P)` declared by the user makes `echo p` print | HOLDS | probes/g5/p20c/echo_userwrite.nim | 0 (c and n; prints `P(7)`) |
| 12 | `quit` does not return, and `readLine` returns bool or raises (`:546`, `:551`, `:577`) | HOLDS (run: two piped lines give `2`, `end`, binary exit 3, `unreached` not printed; `readLine(stdin)` outside `try` refused with the `.raises` message; inside `try` on empty stdin prints `eof`) | c20-readline-bool; c20-readline-raises; c20-readline-try; `syncio.nim:577` is `{.noreturn.}` | 1 (driver; binary 3) / 1 / 0 |
| 13 | `split`, `strip`, `join` and `repeat` are total | HOLDS (run in the sample) | probes/g5/s20/ (sample) | 0 |
| 14 | `parseInt`, `%` and `format` refused outside `try` with the `.raises` message | HOLDS | probes/g5/p20c/raises_outside.nim; pct_outside.nim | 1 / 1 |
| 15 | `except ErrorCode:` catches the `parseInt` failure, and `number("4x")` gives `-1` | HOLDS | probes/g5/s20/ (sample) | 0 |
| 16 | `ErrorCode` included from a fragment (`system.nim:269`), and `KeyError` is a member (`errorcodes.nim:18`) | HOLDS (citation) | clone; sample | - |
| 17 | `parseEnum` and `parseFloat` are `{.raises.}`, and `nimIdentNormalize` exists (`strutils.nim:1802, 1770, 658`) | HOLDS (run: both refused outside `try` with the `.raises` message; inside `try` print `green`, `1.5`, and `parseEnum("blue")` is caught; `nimIdentNormalize("Foo_Bar")` is `Foobar`; c and n) | c20-parse-raises; c20-parsefloat-raises; c20-parse-try | 1 / 1 / 0 |
| 18 | `add`, `setLen` and `delete` from `system`, and `pop` (`seqimpl.nim:381`) | HOLDS (`add`, `setLen` and `delete` run in the sample; `pop` on `@[1, 2, 3]` returns `3` and leaves length `2`, no import, c and n) | probes/g5/s20/ (sample); c20-pop | 0 |
| 19 | `insert`, range `delete` and `concat` from `sequtils` | HOLDS (run in the sample) | probes/g5/s20/ (sample) | 0 |
| 20 | `xs & ys` on two sequences builds, and the sequence-and-element forms exist | CHANGED (0.6.3 said type mismatch) | probes/g5/p20c/amp.nim | 0 (prints `3`, `2`) |
| 21 | `"a" & 'b'` builds (`stringimpl.nim:1075`), and `char` with `string` is an overload (`:1076`) | HOLDS (both run: `'a' & "bc"` and `"ab" & 'c'` print `abc`, c and n) | probes/g5/p20c/amp.nim; c20-charamp | 0 |
| 22 | `map` and `filter` on routine values, `doubled[2]` is `6`, and `even.len` is `2` | HOLDS (run in the sample) | probes/g5/s20/ (sample) | 0 |
| 23 | Reading a missing key is refused outside `try` (`.raises`) | HOLDS | probes/g5/p20c/noguard.nim | 1 |
| 24 | `initTable`, `[]=`, `hasKey`, `contains`, `getOrDefault`, `getOrQuit` | HOLDS (`[]=`, `hasKey`, `getOrDefault` run in the sample; `contains` and `in` print `true false`; `getOrQuit` on a present key prints `1`, on a missing key prints `[Assertion Failure] key not found` and the binary exits 1, c and n) | probes/g5/s20/ (sample); c20-contains-getorquit; `tables.nim:158-163` | 0 / 1 |
| 25 | `Table.del` does not keep insertion order, and `OrderedTable.del` does (`tables.nim:309-312`, `:431`, `:492`) | BROKEN (0.6.3 said `del` keeps order by shifting entries, and the text is rewritten) | probes/g5/p20/del_order.nim | 0 (c and n: Table `c`, `b`; OrderedTable `b`, `c`) |
| 26 | `seq[int]` is a legal table key (`t[@[1, 2]] = "pair"`, length `1`) | HOLDS | probes/g5/p20c/keyseq.nim | 0 |
| 27 | `Keyable` (`tables.nim:6-7`) and `Hashable` (`hashes.nim:13`) | HOLDS (citation) | clone | - |
| 28 | `HashSet`: a duplicate `incl` leaves length `1` | HOLDS | probes/g5/p20c/hs.nim | 0 |
| 29 | `containsOrIncl` prints `true`, then `false` and adds, in the sample | HOLDS (run in the sample) | probes/g5/s20/ (sample) | 0 |
| 30 | `OrderedSet` iterates in insertion order (`sets.nim:80-150`) | NEW | probes/g5/p20/ordered_set.nim | 0 (`b`, `a`, `c` under c and n) |
| 31 | Atomics header (`atomics.nim:1-3`), `MemoryOrder` (6-12), default order (49-50), `Trivial` (14), `AtomicFlag` (16) | HOLDS (citation, and `atomicFetchAdd`, `atomicLoad`, `atomicStore` run in the sample) | probes/g5/s20/ (sample); clone | 0 |
| 32 | `atomicLoad` on a `string` refused with `string does not match constraint T` | HOLDS | probes/g5/p20b/atomic_str.nim | 1 |
| 33 | `Atomic[int]` is an undeclared identifier | HOLDS | probes/g5/p20b/atomic_int.nim | 1 |
| 34 | Atomic operations lower to `__atomic_*` builtins (`src/lengc/typenav.nim:87-100`) | HOLDS (citation) | clone | - |
| 35 | `std/rex`: `re"a+b"` with `match` and `find` runs | NEW | probes/g5/p20c/rex_ok.nim | 0 (`true`, `1`) |
| 36 | `re` is a plugin-backed template (`rex.nim:222`, `{.plugin: "deps/regex".}`) | NEW (citation) | clone | - |
| 37 | `node["a"]` refused with `JsonTree does not match constraint T` | HOLDS | probes/g5/p20b/json_index.nim | 1 |
| 38 | `node{"a"}` needs a `var` tree (`json.nim:582`), and `let node` is refused with `cannot pass node to var/out T parameter` | HOLDS | probes/g5/p20/json_read.nim (let); probes/g5/p20/json_read_var.nim (var) | 1 / 0 (var prints `1`) |
| 39 | `getStr` and `getInt` on `JsonNode` (`json.nim:438`, `:443`) | HOLDS (citation) | clone | - |
| 40 | `newStringTable()` refused with `too few arguments` (`strtabs.nim:251`) | HOLDS | probes/g5/p20b/strtab.nim | 1 |
| 41 | `info("started")` prints nothing (`logging.nim:404-409`) | HOLDS | probes/g5/p20b/logging_info.nim | 0 (prints `after` only) |
| 42 | `std/deques` and `std/heapqueue` each pass an import and one action | HOLDS | probes/g5/p20c/deq.nim; probes/g5/p20b/heapq.nim | 0 |
| 43 | `std/intsets`, `algorithm`, `math`, `hashes`, `random`, `times` and `streams` pass an import and one action (0.6.3 claim) | HOLDS at 6.0.0 for all seven, c and n (`intsets` `2 true false`; `sort` `123`; `2 ^ 10` `1024`, `sqrt(16.0)` `4.0`; `hash` equal `true`; `initRand(42).rand(10)` in range `true`; `fromUnix(1000).toUnix` `1000`, `inMilliseconds` `2000`; `newStringStream` `readLine` in `try` `one`, `two`). The book still lists only `std/deques` and `std/heapqueue` as runs, which stays true | c20-intsets, c20-algorithm, c20-math, c20-hashes, c20-random, c20-times, c20-streams | 0 (c and n) |
| 44 | Nim 2 delta: `std/strformat` and `std/re` were ordinary imports, sequences had `&`, and atomics were an `Atomic[T]` wrapper | HOLDS on Nim 2.4.4 (both imports build; `@[1] & @[2]` prints `@[1, 2]`; `var counter: Atomic[int]` with `store(5)` and `load()` prints `5`) | `nim c -r` of nim2/n20a.nim | 0 |
| 45 | Nim 2.4.0 has no `seqs` module | HOLDS on Nim 2.4.4 (`import std/seqs`: `Error: cannot open file: std/seqs`). 2.4.0 itself is not installed; 2.4.4 is the same minor line | `nim c` of nim2/n20b.nim | 1 |
| 46 | The sample prints the 26 lines of its Expected output block, under c and n | HOLDS | probes/g5/s20/ (sample) | 0 / 0 |
| 47 | Check 1: push three integers, pop the minimum | HOLDS | probes/g5/p20b/heapq.nim | 0 (`1`) |
| 48 | Check 2: `echo @[1, 2]` is an error, and one change makes it print both numbers | HOLDS (error; the fix `echo $(@[1, 2])` prints `@[1, 2]` with no import, c and n, through `$` for `seq` at `lib/std/system/dollars.nim:45`; `echo $@[1, 2]` without parentheses is refused, `undeclared identifier: '$@'`) | probes/g5/p20c/eo.nim; c20-echo-dollar-seq; c20-echo-dollar-seq2 | 1 / 0 / 1 |
| 49 | Check 3: `parseInt` without `try` is a compile error naming `.raises` | HOLDS | probes/g5/p20c/raises_outside.nim | 1 |
| 50 | Check 4: `counts["milk"]` with no guard is a compile error, not a crash | HOLDS | probes/g5/p20c/noguard.nim | 1 |
| 51 | Check 5: `try` with an `except ErrorCode:` branch around the `counts["tea"]` line gives the sample output, and a bare `try` is refused | HOLDS | probes/g5/p20c/chk5a.nim (c and n: same output); chk5b.nim | 0 / 1 |
| 52 | Check 6: `std/cookies` exists and imports at 6.0.0 | CHANGED (0.6.3 said absent) | probes/g5/p20b/cookies_ok.nim | 0 |

Rows 7, 43, 44 and 45 were gaps and are now run (rows 7, 44 and 45 on host Nim 2.4.4). Row 25 is the one claim that the 6.0.0 run shows to be false.

### Sample verification

The sample was run in a scratch copy (`probes/g5/s20/`), unchanged from the repository file.

| Command (scratch copy) | Exit | Output lines | Identical to the Expected output block |
|---|---|---|---|
| `nimony c -r samples/20-stdlib/stdlib.nim` | 0 | 26 | yes |
| `nimony n -r samples/20-stdlib/stdlib.nim` | 0 | 26 | yes |

The repository verifier `tools/verify-samples.sh` was not run by this pass. It is outside the scope of this worker.

### Citations re-located (old to new, clone `src-6.0.0`)

| Old (0.6.3) | New (6.0.0) | Status |
|---|---|---|
| `lib/std/syncio.nim:465-469` (`echo` template) | `:513-517` | changed |
| `lib/std/syncio.nim:293-331` (overload set) | `:378-419` | changed |
| `lib/std/syncio.nim:468` (`expected:` message) | `:516` | changed |
| `lib/std/syncio.nim:538` (`quit`) | `:577` | changed |
| `lib/std/syncio.nim:506` (`readLine` bool) | `:546` | changed |
| `lib/std/syncio.nim:511` (`readLine` raises) | `:551` | changed |
| `lib/std/strutils.nim:405`, `:409`, `:413` (`split`) | `:386`, `:390`, `:394` | changed |
| `lib/std/strutils.nim:1593` (`strip`) | `:1617` | changed |
| `lib/std/strutils.nim:489` (`join`) | `:470` | changed |
| `lib/std/strutils.nim:1733` (`parseInt`) | `:1757` | changed |
| `lib/std/strutils.nim:1474` (`%`) | `:1498` | changed |
| `lib/std/strutils.nim:1588` (`format`) | `:1612` | changed |
| `lib/std/system.nim:256` (`ErrorCode` fragment) | `:269` | changed |
| `lib/std/system/seqimpl.nim:213` (`add`) | `:219` | changed |
| `lib/std/system/seqimpl.nim:337` (`setLen`) | `:355` | changed |
| `lib/std/system/seqimpl.nim:370` (`delete`) | `:388` | changed |
| `lib/std/system/seqimpl.nim:363` (`pop`) | `:381` | changed |
| `lib/std/system/stringimpl.nim:1034`, `:1062`, `:1063` (`&` for strings) | `:1047`, `:1075`, `:1076` | changed |
| `lib/std/tables.nim:243` (`initTable`) | `:355` | changed |
| `lib/std/tables.nim:158` (`[]=`) | `:218` | changed |
| `lib/std/tables.nim:110-114` (raising read) | `:167-187` | changed |
| `lib/std/tables.nim:78`, `:82` (`hasKey`, `contains`) | `:126`, `:121` | changed |
| `lib/std/tables.nim:93` (`getOrDefault` with fallback), `:86` (one-argument form) | `:149`, `:141` | changed |
| `lib/std/tables.nim:101-107` (`getOrQuit`) | `:158-163` | changed |
| `lib/std/tables.nim:189-209` (iteration) | `:252-270` | changed |
| `lib/std/tables.nim:189-192` (`pairs` walks the data sequence) | `:252-255` | changed |
| `lib/std/tables.nim:211-213` (`del` keeps order: BROKEN) | `:309-312` (`del` does not keep order) | changed, and the claim is rewritten |
| `lib/std/tables.nim:252`, `:258` (ordered table comment, `initOrderedTable`) | `:431` (`OrderedTable`), `:492` (`OrderedTable.del`) | replaced, and the `initOrderedTable` claim is removed |
| `lib/std/atomics.nim:1-4` (header) | `:1-3` | changed |
| `lib/std/atomics.nim:49-52` (default order) | `:49-50` | changed |
| `lib/std/json.nim:551`, `:383`, `:418-424` | `:582`, `:438`, `:443` | changed |
| `doc/stdlib.md:11-687` (guide range) | `:11-784` | changed |
| `doc/stdlib.md:451-475` (logging) | `:503-526` | changed |

Unchanged, confirmed at the same line: `lib/std/tables.nim:6-7`, `lib/std/hashes.nim:13`, `lib/std/sets.nim:5-6`,
`:5-8`, `:8`, `:12`, `:16`, `:20`, `:24`, `:28`, `:34`, `:46`, `:61`, `lib/std/sequtils.nim:27`, `:189`, `:210`,
`lib/std/atomics.nim:6-12`, `:2-3`, `:14`, `:16`, `lib/std/errorcodes/errorcodes.nim:18`, `src/lengc/typenav.nim:87-100`,
`lib/std/strtabs.nim:251`, `lib/std/logging.nim:404-409`.

New citations: `lib/std/system/seqimpl.nim:413`, `:419`, `:425` (`&` for sequences), `lib/std/strutils.nim:1802`, `:1770`,
`:658` (`parseEnum`, `parseFloat`, `nimIdentNormalize`), `lib/std/sets.nim:80-150` (`OrderedSet`), `lib/std/rex.nim:222`
(`re`), `lib/std/tables.nim:431`, `:492`, `:252-270`, `:309-312` (ordered table and deletion order).

Re-located: 42 changed, 24 unchanged (confirmed at the same line), 0 not re-locatable.

### Changed or removed claims

- Frontmatter set to 6.0.0, with `host_compiler` removed, `status: drafting`, and `tech_review` and `editorial_pass` empty. The
  dated "Chapter checklist" heading and line are removed from `en.md` and `id.md`.
- Missing modules: the refusal reads `cannot open file: <path>`, not `file not found`. `std/strformat`, `std/re`,
  `std/seqs` and `std/regex` are refused at 6.0.0. `std/cookies` imports (0.6.3 said it was absent).
- `echo`: the overload set has eleven entries, with `float32` and `cstring` added (0.6.3 listed nine). The claim that a
  user-declared `write` overload is found at the call site stays, and it now has a probe (row 11).
- `&`: defined for sequences. `xs & ys` builds. The 0.6.3 text said `&` was string-only and that `xs & ys` was a type
  mismatch. The `concat` claim from `sequtils` stays.
- Table deletion (BROKEN): the 0.6.3 text said `del` keeps insertion order by shifting entries. At 6.0.0, `Table.del` does
  not keep order, because the last pair takes the place of the removed one (`tables.nim:309-312`). `OrderedTable` keeps
  order. The 0.6.3 claim that `initOrderedTable` is defined as an `initTable` with an inline body is removed. Whether 0.6.3
  behaved the same way was not re-run.
- Atomics: the header citation moves to `:1-3` (the line "Atomics are operations, not type properties"), and the default
  order citation moves to `:49-50`.
- Guide range: `doc/stdlib.md:11-784` (0.6.3: `11-687`). The logging section is `:503-526` (0.6.3: `451-475`). The guide
  still has no `json` section.
- `strutils`: `parseEnum`, `parseFloat` and `nimIdentNormalize` are added. The sentence "Three names are not total" still
  refers to `parseInt`, `%` and `format`.
- Module list: the 0.6.3 "runs" list named seven modules that were not run at 6.0.0 in this pass. The list is cut to
  `std/deques` and `std/heapqueue`. `std/cookies` is described as an import. The other seven are gaps (row 43).
  Closing pass: all seven now pass at 6.0.0 (row 43).
- New: `std/sets` `OrderedSet` (row 30), and `std/rex` as the regex route (rows 35, 36).
- Sample: `except ErrorCode:` at line 8. The unused `as e` binding was refused. The Expected output block is unchanged
  (26 lines).
- Check 5 requires an `except ErrorCode:` branch (row 51). Check 6 expects `std/cookies` to be present (row 52).
- Nim 2 delta: the Nim 2 side is a gap (rows 44, 45). The 6.0.0 side is run where a row says so. Closing pass: rows 44
  and 45 hold on host Nim 2.4.4.

### Open items for the human tech review

1. Nim 2 host claims (rows 7, 44, 45): closed on host Nim 2.4.4, not 2.4.0. `a2`, `true`, the seq `&`, the
   `Atomic[int]` wrapper and the missing `std/seqs` all hold there. The prose names 2.4.0; decide whether to keep that
   version name.
2. `std/intsets`, `algorithm`, `math`, `hashes`, `random`, `times` and `streams` (row 43): closed. All seven pass an
   import and one action at 6.0.0 under c and n. The book lists only `std/deques` and `std/heapqueue` as runs; adding the
   seven is now possible but is an editorial choice.
3. Whether `Table.del` kept insertion order at 0.6.3 cannot be run here: no 0.6.3 toolchain is installed, and the
   `src-6.0.0` clone is shallow at `v6.0.0` (no 0.6.3 history). The row 25 verdict is BROKEN at 6.0.0 regardless.
4. Citation-only rows (rows 12, 17, 18 `pop`, 21 `char` with `string`, 24 `contains` and `getOrQuit`): closed, each now
   has a 6.0.0 run (see the rows).
5. `OrderedSet` (row 30) and the `del` order (row 25) rest on probes in the scratch directories. Keep the probe files with
   the chapter if the review asks for them.
6. Cross-chapter, not edited here: the `$` conversion for `cstring` is claimed in ch22 (`22-cinterop/en.md`, the lines
   about `$c` and "`$` for `cstring` needs no import at the pin"). The source is `lib/std/system/dollars.nim:8`. The
   `cstring` overload of `write` is in this chapter's list at `lib/std/syncio.nim:419`. The ch22 worker should check the
   ch22 claim against the clone. Closed: `lib/std/system/dollars.nim:8` is ``func `$`*(x: cstring): string``, and the
   ch22 review records the no-import probe.
7. ERRATA and GLOSSARY rows were not edited by this pass (see the report).

## Edisi 0.6.3 (tag v0.1.29)

Status: `drafting`. Reviewer: **Momo**. This note is the claim table, the open questions and the errata
candidates. Append your verdict at end of file; do not edit the table rows in place.

Pin for every run below: `4ba90a781b0b22d0821efaa153c129c37cef6143` (nimony 0.6.3), install
`~/.local/opt/nimony/4ba90a7`. Probe sources: `ch20-probes/` in the authoring workspace
(`probes/ch20/`), one directory per
probe, each run as `~/.local/opt/nimony/4ba90a7/bin/nimony c -r main.nim` from inside the probe directory.
Host comparisons (`nim2/n2`, `nim2/n3`) were compiled with `~/.local/opt/nim-2.4.0/bin/nim c -r --hints:off`.

Verifier already run by the editor, from the repository root:

```
toolchain ~/.local/opt/nimony/4ba90a7/bin/nimony 0.6.3 pin 4ba90a7
PASS samples/20-stdlib/stdlib.nim exit=0
SUMMARY 19/19 passed, 0 failed
```

Sample output, byte-identical to the block in `en.md` section Samples:

```
42
not a number: 4x
-1
2
tea
2
tea and coffee
---
4
2 2
3 9
2 2
3
2 6
2
9
false
2
missing: milk
0
2
true
true
false
2
10
```

## Claims

| # | Claim (as written in `en.md`) | Probe | Raw output | Source line |
| --- | --- | --- | --- | --- |
| 1 | A module's file existing is not permission to use it; only a run is. | policy, exercised by every probe below | — | `CHAPTER_TEMPLATE.md` "Claim provenance" |
| 2 | The two-line `deques` probe prints `1`. | `q16` | `1`, exit 0 | probe |
| 3 | `std/strformat` is refused at the import with `file not found`. | `i07-strformat` | `main.nim(2, 1) Error: file not found: …/src/lib/std/strformat.nim`, exit 1 | probe |
| 4 | `std/re` is refused the same way. | `i16-re` | `main.nim(2, 1) Error: file not found: …/src/lib/std/re.nim`, exit 1 | probe |
| 5 | `std/seqs` is refused the same way at the pin. | `i06-seqs` | `main.nim(2, 1) Error: file not found: …/src/lib/std/seqs.nim`, exit 1 | probe |
| 6 | `std/cookies` is refused the same way. | `i32` | `main.nim(1, 1) Error: file not found: …/src/lib/std/cookies.nim`, exit 1 | probe |
| 7 | Nim 2.4.0 also has no `std/seqs`: `cannot open file: std/seqs`. | `nim2/n1` | `n1.nim(1, 11) Error: cannot open file: std/seqs`, exit 1 | host compiler |
| 8 | Nim 2.4.0 does have `std/strformat` and `std/re`: `fmt"a{1 + 1}"` prints `a2`, a regex match prints `true`. | `nim2/n2` | `a2` / `true` / `5`, exit 0 | host compiler |
| 9 | `echo` is a `varargs` template that forwards each argument to `write` and then writes a newline. | doc read | `for x in unpack(): write stdout, x` then `write stdout, '\n'` | `lib/std/syncio.nim:465-469` |
| 10 | The `write` overload set is `string`, `bool`, `int64`, `int32`, `uint64`, `uint32`, `T: enum`, `char`, `float`. | doc read | nine overloads, no generic one | `lib/std/syncio.nim:293-331` |
| 11 | `echo @[1, 2]` is an error listing the whole overload set. | `e01` | `expected: string but got: seq[int64]`, `expected: bool but got: seq[int64]`, … at `syncio.nim(468, 5)` | `lib/std/syncio.nim:468` |
| 12 | `echo` of an object of your own fails the same way. | `e02` | `expected: string but got: Point`, … `Point does not match constraint T` | `lib/std/syncio.nim:468` |
| 13 | `write` writes without a newline; `writeLine(f, s)` writes the string and a newline. | doc read | `proc writeLine*(f: File; s: string)` body writes `s` then `'\n'` | `lib/std/syncio.nim:471-475` |
| 14 | `quit` does not return. | doc read | `proc quit*(value: int) {.noreturn.}` | `lib/std/syncio.nim:538` |
| 15 | `readLine(f, s: var string): bool` returns whether a line was read; `readLine(f): string` is `{.raises.}`. | doc read | two declarations | `lib/std/syncio.nim:506`, `:511` |
| 16 | `strutils` is ASCII-focused by its own description. | doc read | module header | `lib/std/strutils.nim:1-5` |
| 17 | `split` defaults to splitting on any whitespace character and takes `maxsplit`. | `q15` | `"a b c".split.len` → `3`; `split(" ")` → `3` | `lib/std/strutils.nim:405` |
| 18 | `split` has `set[char]`, `char` and `string` separator overloads. | doc read | three declarations | `lib/std/strutils.nim:405`, `:409`, `:413` |
| 19 | `strip` trims whitespace unless characters are named. | `s01` | `"  pad  ".strip` → `pad` | `lib/std/strutils.nim:1593` |
| 20 | `join` takes any `openArray[string]` and defaults to an empty separator. | `sample` | `["tea", "coffee"].join(" and ")` → `tea and coffee` | `lib/std/strutils.nim:489` |
| 21 | `parseInt` is `{.raises.}` and is refused outside `try`. | `s02`, `s03` | `main.nim(3, 17) Error: cannot call a routine marked as `.raises` outside of a `try`..`except` block` | `lib/std/strutils.nim:1733` |
| 22 | `%` is `{.raises.}` and is refused outside `try`. | `s05` (first run) | `main.nim(3, 18) Error: cannot call a routine marked as `.raises` …` | `lib/std/strutils.nim:1474` |
| 23 | `format` is `{.raises.}` too. | doc read | `func format*(formatstr: string; a: openArray[string]): string {.raises.}` | `lib/std/strutils.nim:1588` |
| 24 | Inside `try`, `parseInt("42")` returns `42` and `parseInt("abc")` is caught as `ErrorCode`. | `s04` | `42` / `bad input: abc` / `0` | `lib/std/strutils.nim:1733` |
| 25 | Inside `try`, `"$1 and $2" % [a, b]` produces `tea and tea` for two identical arguments. | `s05` | `tea and tea` / `tea and tea` | probe |
| 26 | `ErrorCode` needs no import: it is included into `system` from a fragment. | `s01`, `t01`, `h01` compile with no error-codes import | — | `lib/std/system.nim:256` |
| 27 | `KeyError` is a member of `ErrorCode`. | `t01`, `s04` catch a table read with `except ErrorCode` | `missing: coffee` / `-1` | `lib/std/errorcodes/errorcodes.nim:18` |
| 28 | There is no `std/errorcodes` module; importing it fails. | `i31` | `main.nim(1, 1) Error: file not found: …/src/lib/std/errorcodes.nim` | probe |
| 29 | `add(s, elem)` appends. | `y02` | `@[1, 2, 3]` + `add(4)` → `4` | `lib/std/system/seqimpl.nim:213` |
| 30 | `setLen` resizes and requires an element type with a default. | `y02` | `setLen(2)` → `2` | `lib/std/system/seqimpl.nim:337` |
| 31 | `delete(s, idx)` removes one element and is in `system`. | `y02` | `delete(0)` → len `1`, `xs[0]` is `2` | `lib/std/system/seqimpl.nim:370` |
| 32 | `sequtils` carries `map`, `filter`, `keepIf`, `apply`, `all`, `any`, `count`, `deduplicate`, `minIndex`, `maxIndex`, `cycle`, `zip`, `unzip`, `minmax`. | doc read + `q01`, `q02`, `y04` | `map` → `28` and `2`; `cycle(2).len` → `4`; `zip(...).len` → `2`; `deduplicate.len` → `2` | `lib/std/sequtils.nim:80`, `:89`, `:98`, `:131`, `:111`, `:121`, `:35`, `:46`, `:64`, `:72`, `:142`, `:151`, `:161`, `:174` |
| 33 | The range form `delete(s, first, last)` is in `sequtils`, not `system`. | `y03` | `delete(0, 0)` → `1 3` | `lib/std/sequtils.nim:189` |
| 34 | `insert(dest, src, pos = 0)` is in `sequtils`, and `insert` is undeclared without it. | `y03`, `y01` | `y03`: `insert(@[0], 0)` → `0 4`; `y01`: `Error: undeclared identifier: 'insert'` | `lib/std/sequtils.nim:210` |
| 35 | `&` exists for `string` and `string`/`char` combinations only; `xs & ys` is a type mismatch. | `y01` | `expected: string but got: seq[int64]` (three candidates) | `lib/std/system/stringimpl.nim:1034`, `:1062`, `:1063` |
| 36 | The sequence equivalent of `&` is `concat(a, b)`. | `y03` | `concat(@[1], @[2, 3]).len` → `3` | `lib/std/sequtils.nim:27` |
| 37 | `map` and `filter` take a routine value; `doubled[2]` is `6` and `even.len` is `2`. | `q01` | `28` / `2` (sample form: `2 6` / `2`) | `lib/std/sequtils.nim:80`, `:89` |
| 38 | `mapIt`/`it` exist as well. | `q02` | `xs.mapIt(it * 3).len` → `3` | `lib/std/sequtils.nim` template section |
| 39 | `initTable[K, V]()` creates an empty table. | `t02`, `z01` | `tea=2`, `coffee=7`, `water=1` | `lib/std/tables.nim:243` |
| 40 | `t[k] = v` stores and overwrites and is not `{.raises.}`. | `t01` | stores then sums without a `try` | `lib/std/tables.nim:158` |
| 41 | Reading `t[k]` is `{.raises.}` and raises `KeyError`; outside `try` it is a compile error. | `t01` (first run) | `main.nim(5, 17) Error: cannot call a routine marked as `.raises` outside of a `try`..`except` block` | `lib/std/tables.nim:110-114` |
| 42 | `hasKey` and `contains` answer without raising. | `t01` | `counts.hasKey("coffee")` → `false` | `lib/std/tables.nim:82`, `:78` |
| 43 | `getOrDefault(t, k, fallback)` answers with the fallback; the one-argument form needs `HasDefault`. | `t01` | `getOrDefault("milk", 0)` → `0` | `lib/std/tables.nim:93`, `:86` |
| 44 | `getOrQuit` ends the program after an `assert`. | doc read | `raiseAssert "key not found"` | `lib/std/tables.nim:101-107` |
| 45 | Iteration is `pairs`/`keys`/`values`/`mpairs`/`mvalues`. | `t02` | `tea=2`, `coffee=7`, `water=1` | `lib/std/tables.nim:189-209` |
| 46 | Iteration order is not part of the contract, and `initOrderedTable` is `initTable` inline. | doc read + `t02` | `t02` printed insertion order for three keys; the ordered variant is `{.inline.} = initTable[K, V]()` | `lib/std/tables.nim:258` |
| 47 | `Keyable` is declared `concept of Hashable`, and `Hashable` lives in `std/hashes`. | doc read | `Keyable* = concept of Hashable` | `lib/std/tables.nim:6`; `lib/std/hashes.nim:13` |
| 48 | A `seq[int]` is a legal table key. | `z01` | `t[@[1, 2]] = "pair"` → `t.len` is `1` | `lib/std/tables.nim:6` |
| 49 | `HashSet[T]` is a `Table[T, bool]`, so the same key rules apply. | doc read | `HashSet*[T: Keyable] = object ## … (implemented as Table[T, bool])` | `lib/std/sets.nim:5` |
| 50 | The set surface is `initHashSet`, `incl`, `excl`, `contains`, `len`, `clear`, `intersection`, `containsOrIncl`, `missingOrExcl`. | `h01` | `2` / `true` / `false` / `1` | `lib/std/sets.nim:8`, `:12`, `:16`, `:24`, `:46`, `:20`, `:61`, `:28`, `:34` |
| 51 | `containsOrIncl` returns true if the element was already present, inserting otherwise; `missingOrExcl` returns true if it was missing, removing otherwise. | sample + doc read | sample prints `true` for `milk` (present) and `false` for `sugar` (added) | `lib/std/sets.nim:28-39` |
| 52 | A duplicate `incl` changes nothing. | `h01` | `incl("a")` twice with `incl("b")` → len `2` | `lib/std/sets.nim:12` |
| 53 | `set[char]` is a bitset over the character range in `system`; `strutils` takes `set[char]` for `split`/`strip`. | doc read | `split(s; seps: set[char] = Whitespace; …)` | `lib/std/strutils.nim:405`, `:1593` |
| 54 | Nimony has no `Atomic[T]` wrapper; atomics are operations on an ordinary `var`. | doc read + `a01` | module header: "Atomics are operations, not type properties" | `lib/std/atomics.nim:1-4` |
| 55 | `atomicFetchAdd`/`atomicLoad`/`atomicStore`/`atomicExchange`/`atomicCompareExchange` take a `var T` and a memory order defaulting to `moSequentiallyConsistent`. | `a01` | `0`, `1`, `2`, `10`, `true`, `11` | `lib/std/atomics.nim:49-52`, `:83` |
| 56 | The six memory orders are the C ones. | doc read | `moRelaxed` … `moSequentiallyConsistent` | `lib/std/atomics.nim:6-12` |
| 57 | The constraint is `Trivial`; a `string` is refused at the call. | `z02` | `string does not match constraint T (declared in …/atomics.nim(49, 1))` | `lib/std/atomics.nim:12` |
| 58 | `AtomicFlag` exists as a distinct `bool`. | doc read | `AtomicFlag* = distinct bool` | `lib/std/atomics.nim:14` |
| 59 | Nimony has no `Atomic[int]`: the wrapper type is an undeclared identifier. | `a02` | `main.nim(3, 14) Error: undeclared identifier: Atomic`; then `undeclared identifier: 'store'` | `lib/std/atomics.nim:1-4` |
| 60 | `std/json` imports and `parseJson` accepts a string, but indexing the result does not resolve. | `j01` | `node["a"]` → `JsonTree does not match constraint T` plus candidate list | `lib/std/json.nim` |
| 61 | `std/deques`, `heapqueue`, `intsets`, `algorithm`, `math`, `hashes`, `random`, `times`, `streams` each pass an import and at least one action. | `d01`, `q11`, `q12`, `m01`, `x01`, `r01`, `i20-streams`+`q13` | `d01`: `2`/`0`/`1`; `q11`: `1`/`2`; `q12`: `2`/`true`; `m01`: `13`/`4.0`; `x01`: `true`/`true`; `r01`: `true` | probes |
| 62 | `std/strtabs` refuses `newStringTable()` with `too few arguments`, because the zero-pair constructor takes a mode. | `q14` | `[1] too few arguments (declared in …/strtabs.nim(251, 1))` | `lib/std/strtabs.nim:251` |
| 63 | `std/logging`'s `info("started")` compiles, runs and prints nothing, because `info` logs to registered handlers and import registers none. | `g01` | empty stdout, exit 0 | `lib/std/logging.nim:404-409`; `doc/stdlib.md:451-475` |
| 64 | `std/rex` imports at the pin. | `i30-rex` | `ok`, exit 0 | probe |
| 65 | The pin's own guide lists the modules it documents. | doc read | headings `system` … `crypto` | `doc/stdlib.md:11-687` |

## Questions for the reviewer

**A. The job line and citable fact.** The outline's job named `std/seqs` as one of the proven modules. There is
no such module at the pin (`i06-seqs`) and none in Nim 2.4.0 (`nim2/n1`), so I changed the job line to
"sequence helpers from `system` and `sequtils`" and split the tour accordingly (`add`/`setLen`/`delete(idx)` in
`system`, `insert`/`delete(first,last)`/`concat` in `sequtils`). Is that split complete at the pin, or does a
third place own part of it?

**B. `echo`'s redirection.** I claim the whole reason a `seq` or an object cannot be echoed is the fixed
`write` overload set (`e01`, `e02`), not a missing `$` conversion. Is there any path through `echo` at the pin
that would pick up a user-defined `$` (a `$`-based `write` overload, or `repr`) that the error message would not
show me?

**C. `ErrorCode` reachability.** The enum arrives through `include "errorcodes/errorcodes"` in `system`
(`lib/std/system.nim:256`), so `import std / errorcodes` is refused although the file exists
(`lib/std/errorcodes/errorcodes.nim`, `i31`). Is the fragment intended to be unreachable as a module, and may
the chapter point at the file path as a source while saying the import does not work?

**D. Table order.** `t02` printed `tea`, `coffee`, `water` in insertion order for three keys, and
`initOrderedTable` is defined as `initTable` inline (`lib/std/tables.nim:258`). I wrote "order is not part of the
contract" and made the sample sum instead of printing pairs. Does anything at the pin guarantee insertion order
for small tables, or was `t02` luck?

**E. `HashSet` identity.** I state `HashSet[T]` is a `Table[T, bool]` (`lib/std/sets.nim:5`) and that therefore
the `Keyable`/`Hashable` rules apply unchanged, including a `seq[int]` element. Confirm that is the pin's
implementation and not a comment that has drifted.

**F. `std/json`.** `parseJson` accepts a string and `node["a"]` is refused with a constraint error and a full
candidate list (`j01`); the module has no section in `doc/stdlib.md`. Is this a documentation defect worth an
ERRATA row, or an unfinished module the book should simply not advertise?

**G. `std/logging` silence.** `info("started")` compiles, runs and prints nothing (`g01`), and the module's
guide says entries are NIF lines written by a handler (`doc/stdlib.md:451-475`). I explained it as "no registered
handler, so the call is a no-op" (`lib/std/logging.nim:404-409`). Is that the actual mechanism at the pin, or is
there a default handler whose output I failed to find?

**H. Atomic fallback.** `a01` shows the arithmetic working in a single-threaded program. I claim only the
observable arithmetic and the `Trivial` constraint, not lock-freedom. If the reviewer wants one sentence about
what the emitted C does, I will add it only with a source line.

## ERRATA candidates

1. **`doc/stdlib.md` has no `tables` example that reads a key.** The section documents `Table` and its
   operations (`doc/stdlib.md:325-348`) without saying that `[]` is `{.raises.}`, so a reader writing the
   obvious line gets a compile error at the pin that the section does not predict. Documentation gap, candidate.
2. **`std/strtabs`' zero-pair constructor requires a mode** (`lib/std/strtabs.nim:251`) while its own
   cross-reference advertises a `newStringTable(keyValuePairs)` form (`lib/std/strtabs.nim:255-256`) and the
   Nim 2 habit is `newStringTable()` with no argument. Documentation gap, candidate.
3. **`std/json` is importable and unreadable.** `parseJson` works and the indexing operator does not resolve
   (`j01`). Either a documentation defect (the module is not in `doc/stdlib.md` at all) or an unfinished
   module. Candidate, low priority; the chapter does not teach it.
4. **The outline's own module list named `std/seqs`.** This one is the book's error, not the pin's: the name is
   not in the pin and not in Nim 2.4.0. Fixed in `OUTLINE.md` and in the chapter's job line in this handoff, no
   ERRATA row needed.

## Watch rows

- **`std/streams`' `readLine`** is `{.raises.}` like `syncio`'s, so the module passes "one action runs" only for
  the constructor (`q13`, `main.nim(4, 8)`). Whether the stream module is worth a chapter section waits on a
  use that is not a file read, which is Chapter 21's ground.
- **`std/rex`** imports (`i30-rex`) and no call was probed. It stays mentioned, not taught, until a run exists.

---

# Verdict — 2026-11-13 (Momo)

Re-run from the sources, not from the pasted rows: `./tools/verify-samples.sh` at pin `4ba90a7` gave
`SUMMARY 19/19 passed, 0 failed`, and the chapter sample's 26 output lines diff byte-identical against
the block in `en.md` section Samples. All 66 probe directories were re-run, plus nine reviewer probes
of my own (`j2`, `dollar`, `writeov`, `repr`, `raises`, `goq`, `setseq`, `tableorder`, `pct`).
`en.md`, `id.md` and `samples/` were not touched.

**59 rows stand as written; 2 stand with only a source-line fix (57, 58); 2 are narrowed (47, 49);
2 need their paragraph rewritten while the row survives (46, 60). Zero open.**

## Answers

**A.** No third place owns the sequence helpers; `system` also carries `pop`, so say "most of the rest".
`add`/`setLen`/`delete(idx)` are in `system/seqimpl.nim` and `pop` is at `:363`; `sequtils` carries the
rest; `std/seqs` exists in neither compiler (`i06-seqs`, `nim2/n1`). The three named are not the whole
`system` surface, only the three a first program needs.

**B.** No `$` path, but a user-declared `write` overload is picked up, so the set is the module default,
not a closed list. My `dollar` probe still dies at `write stdout, p` (`syncio.nim:468`) with the nine
overloads; my `writeov` probe defines `proc write(f: File; p: P)` and `echo p` prints `custom:7`.
`echo repr(x)` works when the string is passed explicitly. Rewrite "Fixed means fixed" to "nine
is the default set; no `$` is consulted, and a `write` overload you declare is found at the call site".

**C.** Yes, the fragment is not a module and the import cannot work. `errorcodes/errorcodes.nim` is
generated ("Generated by tools/gen_errorcodes.nim. DO NOT EDIT!") and included from `system.nim:256`;
`import std/errorcodes` looks for `src/lib/std/errorcodes.nim`, which does not exist (`i31`). Cite the
path as a source, say the import fails, and this is intended, not a defect.

**D.** Not luck. `Table` keeps its pairs in a `seq`, `pairs` walks it in order (`tables.nim:189-192`), and
`del` "Preserves insertion order" by shifting entries down (`:211-213`); the source comment says
"Nimony's `Table` is already insertion-ordered" (`:252`). My `tableorder` probe printed `a`, `c`, `d`
after deleting `b`. The guide does not promise the order, so the sample's sum is still the portable
habit, but "it is a name, not a guarantee" is false at the pin.

**E.** It is an object wrapping `t: Table[T, bool]` (`sets.nim:5-6`), not a type alias, with
`T: Keyable`. The rules carry over — my `HashSet[seq[int]]` probe printed `2` and `true` — but
`HashSet[int]` is not a `Table[int, bool]`. Write "wraps", not "is".

**F.** Not an unfinished module. `parseJson` returns a `JsonTree`; the read path is `tree{"a"}` →
`JsonNode` (`json.nim:551`) and `getInt`/`getStr`/`kind` on that (`:383`, `:418-424`). My `j2` probe
printed `1`. Drop "parser without a reader"; the gap is that `doc/stdlib.md` has no `json` section and
`[]` is not the accessor, so this is documentation, not a dead module.

**G.** No default handler. `handlers` is a thread-local `seq[Logger]` (`logging.nim:131`), `logLoop` only
walks it (`:375-379`), and nothing registers one at import. Your mechanism sentence is exact.

**H.** One sentence is possible with a source: each operation lowers to the GCC/Clang `__atomic_*` builtin
of the same name (`src/lengc/typenav.nim:87-100`), and the generated C contains no `_Atomic` types
(`lib/std/atomics.nim:2-3`). Keep lock-freedom out; the flag pair has no native back end (`:31-36`),
which says nothing about the C path.

## Claim verdicts

| # | Verdict | Evidence |
| --- | --- | --- |
| 1 | stands | exercised by every probe below |
| 2 | stands | `q16` prints `1` |
| 3 | stands | `i07` file not found |
| 4 | stands | `i16` file not found |
| 5 | stands | `i06` file not found |
| 6 | stands | `i32` file not found |
| 7 | stands | `nim2/n1` cannot open file: std/seqs |
| 8 | stands | `nim2/n2` prints `a2`, `true`, `5` |
| 9 | stands | `syncio.nim:465-469` |
| 10 | stands | nine overloads at `:293`, `:299`, `:303`, `:309`, `:312`, `:318`, `:321`, `:324`, `:331`; none unconstrained |
| 11 | stands | `e01` lists all nine |
| 12 | stands | `e02` lists all nine |
| 13 | stands | `syncio.nim:471-475` |
| 14 | stands | `:538` `{.noreturn.}` |
| 15 | stands | `:506`, `:511` |
| 16 | stands | `strutils.nim:1` |
| 17 | stands | `:405`; `q15` prints `3`, `3` |
| 18 | stands | `:405`, `:409`, `:413` |
| 19 | stands | `:1593`; `s01` prints `pad` |
| 20 | stands | `:489` |
| 21 | stands | `:1733`; `s02`, `s03` refused |
| 22 | stands | `:1474`; my `pct` probe refused |
| 23 | stands | `:1588` |
| 24 | stands | `s04` prints `42`, `bad input: abc`, `0` |
| 25 | stands | `s05` prints `tea and tea` twice |
| 26 | stands | `system.nim:256`; `s01`, `t01`, `h01` compile without the import |
| 27 | stands | `errorcodes.nim:18`; `t01`, `s04` catch it |
| 28 | stands | `i31` file not found |
| 29 | stands | `seqimpl.nim:213`; `y02` |
| 30 | stands | `:337` `[T: HasDefault]`; `y02` |
| 31 | stands | `:370`; `y02` |
| 32 | stands | all fourteen at `sequtils.nim:80`, `:89`, `:98`, `:131`, `:111`, `:121`, `:35`, `:46`, `:64`, `:72`, `:142`, `:151`, `:161`, `:174` |
| 33 | stands | `:189`; `y03` prints `1 3` |
| 34 | stands | `:210`; `y03` prints `0 4`; `y01` refuses `insert` |
| 35 | stands | `stringimpl.nim:1034`, `:1062`, `:1063`; `y01` names the three |
| 36 | stands | `sequtils.nim:27`; `y03` prints `3` |
| 37 | stands | `:80`, `:89`; `q01` prints `28`, `2` |
| 38 | stands | `q02` prints `3` |
| 39 | stands | `tables.nim:243`; `t02`, `z01` |
| 40 | stands | `:158`, no `{.raises.}`; `t01` sums outside try |
| 41 | stands | `:110-114`; my `raises` probe refused |
| 42 | stands | `:78`, `:82`; `t01` prints `false` |
| 43 | stands | `:86`, `:93`; `t01` prints `0` |
| 44 | stands | `:101-107`; my `goq` probe printed `1` then `[Assertion Failure] key not found` |
| 45 | stands | `:189-209`; `t02` prints three pairs |
| 46 | **rewrite** | order is insertion order at the pin: `pairs` walks `data` (`:189-192`), `del` preserves it (`:211-213`), comment at `:252`; my probe printed `a c d` after deleting `b`. Keep "the guide does not promise it", drop "it is a name, not a guarantee" |
| 47 | **narrow** | `Keyable = concept of Hashable` **plus** `func ==(a, b: Self): bool` (`tables.nim:6-7`); add the `==` half |
| 48 | stands | `z01` prints `1`; `hash(seq)` at `hashes.nim:61` plus `==` |
| 49 | **narrow** | object wrapping `t: Table[T, bool]` (`sets.nim:5-6`), not an alias; my `setseq` probe printed `2`, `true`. Say "wraps" |
| 50 | stands | `h01` prints `2`, `true`, `false`, `1`; `:8`, `:12`, `:16`, `:24`, `:46`, `:20`, `:61`, `:28`, `:34` |
| 51 | stands | `:28-39`; sample prints `true`, `false` |
| 52 | stands | `h01` len `2` |
| 53 | stands | `set` is the magic type at `system/basic_types.nim:105`, included into `system`; `strutils.nim:405`, `:1593` |
| 54 | stands | header `atomics.nim:1-3`; `a02` |
| 55 | stands | `:49`, `:53`, `:57`, `:61`, `:83`; `a01` prints `0`, `1`, `2`, `10`, `true`, `11` |
| 56 | stands | `:6-12` |
| 57 | stands, cite | `Trivial` is `:14`, not `:12`; the message names `atomics.nim(49, 1)` because that is `atomicLoad` |
| 58 | stands, cite | `AtomicFlag` is `:16`, not `:14` |
| 59 | stands | `a02` |
| 60 | **rewrite** | the row is true (`node["a"]` refused, `j01`), the paragraph is false: `t{"a"}.getInt` prints `1` (see F) |
| 61 | stands | `d01`, `q11`, `q12`, `m01`, `x01`, `r01`; streams only the constructor, as the watch row says (`q13` refuses `readLine`) |
| 62 | stands | `q14` first line `too few arguments (strtabs.nim(251, 1))`; the cell quotes only the first line of a longer dump |
| 63 | stands | `g01` empty stdout; `:131`, `:375-379`, no import-time registration |
| 64 | stands | `i30-rex` prints `ok` |
| 65 | stands | headings `:11` through `crypto` at `:687`; every named section present |

## ERRATA rulings

1. **Struck.** `doc/stdlib.md:341` already says "`[]` raises `KeyError` on missing keys". The guide
   predicts the compile error; there is no gap to record.
2. **Keep.** The `See also` block at `lib/std/strtabs.nim:253-256` advertises
   `newStringTable(keyValuePairs)`, but that proc is commented out (`:263` onward), and Nim 2.4.0 takes
   `newStringTable()` with no argument (my host run printed `1`). Documentation defect in the module.
3. **Reframe.** Not an unfinished module: `t{"a"}` then `getInt` works (`json.nim:551`, `:423`; my probe
   printed `1`). The real gap is that `doc/stdlib.md` has no `json` section at all. Keep as a
   documentation gap, low priority; the chapter must not present `[]` as the expected accessor.
4. **No row**, correct: the book's own outline error, already fixed in `OUTLINE.md` and the job line.
5. **New, low priority.** `doc/stdlib.md:345-346` says `getOrQuit` "calls `quit`, not an exception"; the
   source is `raiseAssert "key not found"` (`lib/std/tables.nim:101-107`), and my `goq` probe printed
   `[Assertion Failure] key not found` before failing. The chapter's "after an assert" matches the source.

## Watch rows

Both stay. `q13` confirms `streams.readLine` is `{.raises.}`, so streams passes only on the constructor;
`i30-rex` is import-only.

## Notes for the editor

- `samples/20-stdlib/stdlib.nim` carries the same "iteration order is not part of the contract" comment
  that the chapter must rewrite. I did not touch it.
- Claim 62's raw-output cell is a truncation, not a wrong claim; the dump continues with the `auto`
  cascade.
- Two chapter citations move: `Trivial` `:12` → `:14`, `AtomicFlag` `:14` → `:16`.
- No other chapter was opened.
