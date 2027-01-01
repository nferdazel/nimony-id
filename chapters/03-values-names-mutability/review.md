## Re-pin to nimony 6.0.0 (2026-12-31, status drafting, tech_review pending)

Pin: `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` (nimony `6.0.0`, tag `v6.0.0`). Toolchain: `~/.local/opt/nimony/6.0.0`.
Citations resolve against the clone `~/.local/opt/nimony/src-6.0.0`. Probe labels `probes/ch03/...` name scratch probes that were not kept: the scratch area was lost when the session was interrupted, so the exit codes were recorded at run time. The sample runs were repeated in a fresh scratch copy and match. Nothing is committed. The repo verifier was not run; a scratch copy was run on 2026-12-31 (sample block below).

### Claim table

| # | Claim in en.md | Verdict | Evidence |
|---|---|---|---|
| 1 | `const` is restricted to literals, built-in ops, earlier constants, and calls with compile-time arguments | HOLDS | `doc/language.md:25-32` (cite moved from 24-31) |
| 2 | `const Twice = double(4)` is computed while compiling; prints `8` | HOLDS | `samples/03` `values.nim` under c and n, output line 2 |
| 3 | Const section: symbol usable as constant; value part opens its own scope | HOLDS | `doc/language.md:1837-1840` (moved from 1711-1733) |
| 4 | Reassigning a `let`: `Error: invalid reassignment to \`let\` variable`, reported at the assignment | HOLDS | `probes/ch03/p03a_let_reassign` exit 1, `(3, 3)`; `src/nimony/contracts_fir.nim:5532` |
| 5 | A `let` cannot be passed to a `var` parameter | HOLDS | `probes/ch03/p03m_let_varparam` exit 1 ("cannot pass x to var/out T parameter"); `src/nimony/derefs.nim:1192` |
| 6 | A `let` variable's address cannot be taken | BROKEN in the doc; chapter now states the conflict | `probes/ch03/p03n_let_addr` exit 0 (`let p = addr x` compiles; `p[]` prints `1`); `p03n2_let_addr_read` exit 0; `p03n3_let_addr_local` exit 0. `doc/language.md:1760-1761` says no; `doc/language.md:2315-2317` says allowed |
| 7 | A `let` must have an initializer, except `importc`-style | CHANGED; the compiler does not enforce it as written | `probes/ch03/p03l_let_noinit` exit 0 (module-level `let x: int` prints `0`); `p03t_let_chosen_both` exit 0 (local, all paths assign, prints `2`); `p03l2_local_let_noinit` exit 1 ("cannot prove that x has been initialized"); doc conflict `doc/language.md:1765-1768` vs `:2497-2499`. The `importc` exception, probed 2026-12-31 (`/tmp/chapv-a.ePz05f/p/`): a module-level ``let maxPath {.importc: "PATH_MAX", header: "<limits.h>".}: cint`` with no value compiles under c and n (exit 0), but `c` prints `1024` and `n` prints `0` (NEW: the native backend does not take the value from the C header). Inside a proc the same `let` is refused: ``an importc/exportc variable must be global: declare it at module level or as a `let` with `{.global.}` `` (`src/nimony/semdecls.nim:602-603`), exit 1 under c and n |
| 8 | A module-level `var` starts at its type's zero value | HOLDS | `probes/ch03/p03p_module_zero` exit 0 (prints `0`, empty line, `0`) |
| 9 | A local `var` must be proven written; `Error: cannot prove that chosen has been initialized` | HOLDS | `probes/ch03/p03g_chosen_uninit` exit 1 at `(4, 8)`; `src/nimony/contracts_fir.nim:4668` |
| 10 | Writing in both branches satisfies the check; one branch fails | HOLDS | `probes/ch03/p03h_chosen_both` exit 0 (prints `2`); `p03i_chosen_one_branch` exit 1 at `(6, 8)` |
| 11 | The check is about proof, not type (`int` fails too) | HOLDS | `probes/ch03/p03g_chosen_uninit` (int variant) exit 1 |
| 12 | Module-level `var` of a type with no default is refused: `'base' is of type 'ref int64 not nil', which has no default value` | HOLDS | `probes/ch03/p03j_module_ref_notnil` exit 1, exact text; `src/nimony/contracts_fir.nim:6858` |
| 13 | `{.noinit.}` hands raw storage; reads before writes return memory | HOLDS | `probes/ch03/p03k2_noinit_read` exit 0 (prints `72` this run; the value varies and is not deterministic); `doc/language.md:1723` |
| 14 | Names are case-sensitive: `step` and `Step` both live (`2`, `5`) | HOLDS | `values.nim` output lines 4-5 under c and n |
| 15 | Undeclared name: `Error: undeclared identifier: my_value` | HOLDS | `probes/ch03/p03d_undeclared` exit 1 at `(3, 6)`; `src/nimony/semcall.nim:7` |
| 16 | `{.feature: "ignoreStyle".}` makes `myValue`, `my_value`, `myvalue` one symbol | HOLDS | `probes/ch03/p03e_ignorestyle` exit 0 (prints `1`, `1`); `src/nimony/identstyle.nim:9` |
| 17 | Inner `let` shadows; outer comes back (`100`, then `2`) | HOLDS | `probes/ch03/p03c_block_shadow` exit 0 (`100`, `2`); `values.nim` output lines 6-7 |
| 18 | Same-block redeclare: `Error: attempt to redeclare: step` | HOLDS | `probes/ch03/p03b_redeclare` exit 1 at `(3, 5)`; `src/nimony/sembasics.nim:575,676` |
| 19 | `_` never enters scope; `let _ = 123` repeats | HOLDS | `probes/ch03/p03o_underscore` exit 0 (prints `underscore ok`) |
| 20 | Const from a `var`: compile error at the `const` line | CHANGED: the message names the variable | Module-level: `probes/ch03/p03f_const_runtime` exit 1, `(4, 22)` `undeclared identifier: x`; `p03r_const_of_var_module` exit 1 (`undeclared identifier: v`). Inside a proc: `probes/ch03/p03s_const_local_var` exit 1, `(5, 23)` `cannot evaluate expression at compile time: double(x)` (`src/nimony/expreval.nim:292`). Later lines can come from `std/syncio` |
| 21 | Module-level `var` never assigned in a block does not fail | HOLDS | `probes/ch03/p03u_module_var_unused` exit 0 (prints `0`) |
| 22 | Case-sensitivity is "implementation simplicity", may change | HOLDS | `doc/language.md:7` (unchanged) |
| 23 | Module-level global read by a routine needs synchronisation (NEW rule, stated at first use) | HOLDS | `probes/ch03/p03v_global_proc` exit 1: `unsynchronized access to global variable 'g'; pass it to a \`.sync\` routine or use \`{.cast(assumeSync).}\``; `src/nimony/contracts_fir.nim:4588` |
| 24 | A local declared and never read is an error (NEW) | HOLDS | `probes/ch03/p03k_noinit` exit 1: ``'v' is declared but not used; mark it `{.used.}` if that is intended``; `src/nimony/derefs.nim:768`. Module-level variables are not checked this way |
| 25 | Samples: `values.nim` passes under c and n with identical output | HOLDS | Sample block below |

### Sample verification

Scratch copy of `samples/` (`probes/ch03/s`), toolchain `~/.local/opt/nimony/6.0.0/bin/nimony`, run from the copy root:

```
nimony c -r samples/03-values-names-mutability/values.nim   -> exit 0, 8 lines
nimony n -r samples/03-values-names-mutability/values.nim   -> exit 0, 8 lines
```

Output under `c` and `n` is byte-identical. It equals the chapter's expected list (banner, `8`, `6`, `2`, `5`, `100`, `2`, `1`),
so the book text is identical to the run. The repo verifier was not run. A byte-identical copy run in scratch on 2026-12-31
(chapter 2 review, row 17) printed `PASS c` and `PASS n` for `samples/03-values-names-mutability/values.nim`, exit 0.
`values.nim` was not edited.

### Citations re-located (old -> new)

Old (0.6.3) -> new, all resolved in the clone:

- `doc/language.md:24-31` -> `doc/language.md:25-32`
- `doc/language.md:1711-1733` -> `doc/language.md:1837-1840`
- `doc/language.md:1640-1655` -> `doc/language.md:1760-1761` (no address) and `:1765-1768` (initializer)
- `doc/language.md:1591-1630` -> `doc/language.md:1737` (control flow analysis); var statement at `:1706-1725`
- `doc/language.md:4752-4765` -> `doc/language.md:5204-5215`
- `doc/differences.md:22` -> `doc/differences.md:23`
- Unchanged: `doc/language.md:7`

Added: `doc/language.md:1723, 2315-2317, 2497-2499`; `src/nimony/derefs.nim:768, 1192`; `src/nimony/contracts_fir.nim:4588, 4668, 6858`;
`src/nimony/sembasics.nim:575,676`; `src/nimony/identstyle.nim:9`; `src/nimony/semcall.nim:7`; `src/nimony/expreval.nim:292`.

Re-located: 6 of 7 old cites moved. Not re-locatable: 0.

### Open items for the human tech review

1. `let` address (row 6). The language guide contradicts itself: `doc/language.md:1760-1761` forbids it, and `:2315-2317` allows
   it. The compiler allows it. The doc needs an owner decision and possibly an errata entry.
2. `let` initializer (row 7). `doc/language.md:1765-1768` requires a value, and `:2497-2499` allows none. The compiler accepts
   both forms as described. The `importc` exception was re-tested on 2026-12-31: it holds at module level only, and the
   native backend reads `0` where the C backend reads the header's `1024`. en.md still says the exception "is not re-tested
   in this edition"; that sentence is now out of date. en.md was not edited.
3. Global rule (row 23). The rule is stated at first use in this chapter. The `.sync` and `{.cast(assumeSync).}` routes are not
   taught here. Chapter 24 must cover them. The `{.global.}` pragma was probed on 2026-12-31 (`/tmp/chapv-a.ePz05f/p/glob.nim`):
   the guide's own example (`doc/language.md:5513-5526`, expected `12`) fails under c and n with exit 1 and
   `unsynchronized access to global variable 'calls'` at `(4, 7)` and `(5, 12)`. Wrapping the two lines in
   `{.cast(assumeSync).}:` (`glob2.nim`) builds and prints `12` under both. The chapter does not teach `{.global.}`; the guide
   example is a doc gap for ERRATA.
4. `noinit` (row 13). The read returns an uninitialised value. The value varies between runs, so the book text does not print it.
5. Glossary. `glossary_added` lists `let variable`, `case-sensitive identifier`, `scope (of a name)`, `zero value`. A new term
   `global variable` may be needed for row 23. GLOSSARY.md was not edited.
6. The verifier does not compare stdout. Row 25 is verified by the scratch run only; the verifier run is the reader's check.

## Edisi 0.6.3 (tag v0.1.29)

# Chapter 3 — review record

Draft: 2026-11-12, Aksara. Pin: `4ba90a781b0b22d0821efaa153c129c37cef6143` (nimony `0.6.3`).
Technical review: **Momo, 2026-11-12** — eight of eleven claims held, #9 was staged at the wrong scope, #10 had the
right message but the wrong trigger, #11 stood. All three corrections are applied in `en.md` and `id.md`.

## Sample verification

Momo ran the verifier at the pin on 2026-11-12:

```
toolchain ~/.local/opt/nimony/4ba90a7/bin/nimony 0.6.3 pin 4ba90a7
PASS samples/02-pinned-toolchain/hello.nim exit=0
PASS samples/03-values-names-mutability/values.nim exit=0
SUMMARY 2/2 passed, 0 failed
```

Exit code `0`, and he ran `values.nim` directly: it prints exactly the chapter's list — `nimony / names and
values`, `8`, `6`, `2`, `5`, `100`, `2`, `1`, exit 0.

Aksara re-ran the same verifier from the book folder after the editorial pass, following the only change to the
sample (one comment line):

```
toolchain ~/.local/opt/nimony/4ba90a7/bin/nimony 0.6.3 pin 4ba90a7
PASS samples/02-pinned-toolchain/hello.nim exit=0
PASS samples/03-values-names-mutability/values.nim exit=0
SUMMARY 2/2 passed, 0 failed
```

Exit code `0`; `nimony c -r values.nim` still prints the same eight lines in the same order.

## Claims in the draft

| # | Statement in the draft | Evidence | Verdict |
| --- | --- | --- | --- |
| 1 | Nimony is case-sensitive; `step` and `Step` are two live names | `doc/language.md:7`, `doc/differences.md:22`; sample prints `2` then `5` | **PASS** |
| 2 | `{.feature: "ignoreStyle".}` restores Nim 2 style-insensitive lookup per module | `doc/language.md:4997` lists `"ignoreStyle"` as a compatibility feature; Aksara's probe, not re-run by Momo | **PASS** (probe from draft, not re-run) |
| 3 | Writing to a `let` fails with `Error: invalid reassignment to \`let\` variable` | exact string at `src/nimony/contracts_fir.nim:4811` | **PASS** |
| 4 | A `let` is not an l-value: cannot go to a `var` parameter, address cannot be taken | `doc/language.md:1646-1655`, read at the pin: not l-values, no `var` parameter, no address; `importc` is the stated initializer exception | **PASS as documented** |
| 5 | `const` accepts a routine call whose arguments are compile-time; `const Twice = double(4)` is `8` | `doc/language.md:24-31`; sample prints `8` | **PASS** |
| 6 | The value part of each `const` opens its own scope | `doc/language.md:1711-1733` states it with its own example (`const foo = (var a = 1; a)`, then `const bar = a # error`) | **PASS as documented** |
| 7 | Redeclaration in the same block fails with `Error: attempt to redeclare: step`; a nested `block:` may reuse the name and the outer value returns afterwards | exact `attempt to redeclare: ` at `src/nimony/semdecls.nim:507` and `:743`; sample prints `100` then `2` | **PASS** |
| 8 | `_` is never added to scope, so it can be declared repeatedly | `doc/language.md:1656-1670`: any definition named `_` is not added to scope | **PASS as documented** |
| 9 | A local `var` of a plain type starts at its zero value: `var chosen: int` with no write prints `0` | The draft's probe ran at **module level**, so it declared a global. Proved instead at the pin (Momo): module-level `var chosen: int` reads `0`; the same lines inside a proc are rejected with `cannot prove that x has been initialized`; one branch writing still rejected; both branches writing compiles | **NOT PROVEN AT PIN as written** — rewritten |
| 10 | A local `var` of a type with no zero value is rejected before a write: `Error: cannot prove that base has been initialized`, and `{.noinit.}` suppresses the check | message real at `src/nimony/contracts.nim:352-358` and `tests/nimony/errmsgs/tinitnotprovenlocal.msgs:1`; but the check has no type filter — a plain `int` local hits it too. Module-level `var base: ref int` is refused earlier, at the declaration, with the no-default-value message | **CORRECT — wording** |
| 11 | A `const` whose value depends on a `var` is a compile error, reported at the `const` line | reproduced: `b.nim(2, 15) Error: undeclared identifier: runtime`, at the identifier on the `const` line | **PASS** |

## The two open questions, answered

**A — var initialization.** The draft's split was not the rule; it was the rule for globals only. At the pin, the
analysis at `contracts.nim:352-358` has no type filter and `doc/language.md:1591-1630` is accurate as written.
What changed in the chapter: the zero-value paragraph is now explicitly about **module level**, and the local rule
is stated as proof-before-read, with `int` named as a type that fails it too. The sentence "what it does *not* do
at the pin is reject a plain `int` that nobody assigned" is gone.

**B — const from a var.** Intended enough to teach. Constant expressions see literals, built-in operators,
previously declared constants and compile-time calls (`doc/language.md:24-31`); a `var` is not visible there at
all, so the failure is a plain scope error, not a constant-expression diagnostic. The chapter keeps saying "a
compile error at the `const` line" and does not quote the message as a constant-expression one.

## Changes applied in the editorial pass

1. `var` section rewritten to Momo's #9 replacement: module-level zero value, local proof rule, both-branches vs
   one-branch. The module-level `var chosen: int` example block in the prose is gone.
2. #10 replacement applied verbatim: the check is about proof, not the type; module-level no-default-value case
   with its exact message; `{.noinit.}` hands you raw storage, not `0`.
3. #11 prose left as it was, per the verdict.
4. One line in `values.nim` changed (a comment only): the module-level `var chosen` is labelled as zeroed, not as
   "proved by control flow". The sample's output is unchanged and re-verified.
5. A fifth check added, runnable and matching the corrected rule: local `var` with no write is rejected, module
   level is not.
6. `GLOSSARY.md` `zero value` rewritten to the corrected split; `ERRATA.md` Chapter 3 watch rows updated to the
   verdict (neither is an erratum — no frozen text was ever wrong).

## Definition-of-done state

| Gate | State |
| --- | --- |
| One job | yes — declarations, scope, spelling; no second job |
| Samples run | `values.nim` PASS, `SUMMARY 2/2 passed, 0 failed`, exit 0 |
| Technical review | **done** — Momo 2026-11-12, 6 PASS, 2 PASS-as-documented, 2 corrected, 1 rewritten |
| Editorial pass | **done** — 2026-11-12 |
| Both languages | `en.md` and `id.md`, frontmatter identical |
| Frozen | **yes** — 2026-11-12 |

## Glossary

Added in this handoff: `let variable`, `case-sensitive identifier`, `scope (of a name)`, `zero value`.
