## Re-pin to nimony 6.0.0 (2026-12-31, status drafting, tech_review pending)

Pin: `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` (nimony `6.0.0`, tag `v6.0.0`). Toolchain: `~/.local/opt/nimony/6.0.0`
(official archive, sha256 checked). Citations resolve against the clone `~/.local/opt/nimony/src-6.0.0` (HEAD is the
pin), not the archive. Probe labels `probes/ch01/...` name scratch probes that were not kept: the scratch area was lost when the session was interrupted, so the exit codes below were recorded at run time. Nothing is committed.
Samples: none (`samples: []`), so there is no sample block for this chapter.

### Claim table

| # | Claim in en.md | Verdict | Evidence |
|---|---|---|---|
| 1 | Not Nim 2 with patches; not finished | HOLDS | `README.md:3` ("in heavy development") |
| 2 | Nimony is the work-in-progress implementation for Nim 3 | HOLDS | `doc/differences.md:1-3` |
| 3 | Project site calls Nimony the home of the Nim 3 language | HOLDS (web) | nim-lang.github.io/nimony-website, fetched 2026-12-31; not a repo source |
| 4 | Six README highlights | HOLDS | `README.md:11-16` |
| 5 | NIF is the format between phases; passes stream NIF tokens | HOLDS | `doc/design.md:21,23` |
| 6 | Design page dated 2025-05-03, minor edit 2025-05-10, future tense | HOLDS (web) | nim-lang.org/araq/nimony.html, fetched 2026-12-31; design intent, not a repo fact |
| 7 | `nil ref T` is nil-able; a plain `ref T` is not; deref without a check is a compile error | HOLDS | `probes/ch01/p01s_nil_ref` exit 0; `p01s2_ref_nil` exit 1 ("expected non-nil value"); `p01o_nil_deref` exit 1 ("cannot prove expression is not nil"); `src/nimony/contracts_fir.nim:3713` |
| 8 | Plain `ref T` cannot be nil; module-level `ref T` has no default value | HOLDS | `probes/ch01/p04g5_plain_ref` exit 1; `probes/ch03/p03j_module_ref_notnil` exit 1 (exact text); `doc/differences.md:5` |
| 9 | Alternatives are data; built-in pattern matching | HOLDS, with a doc caveat | `probes/ch01/p01p3_sum` exit 0 prints `42` for `Value.Int(val: 42)` with `case v of Int(val)`. The doc form `Value(val: 42)` does not compile (`p01p4` exit 1; `p01p2` internal AssertionDefect, exit 1). `doc/differences.md:7` |
| 10 | `proc f[T: Concept](x: T)`; the constraint is checked at declaration | HOLDS | `p01n2_concept` exit 0; `p01n3_concept_bad` exit 0; `p01r_generic_decl_check` exit 1 ("undeclared field: 'bogusField' for type T"); `doc/differences.md:6` |
| 11 | `async` becomes `passive`; `await` disappears | HOLDS | `probes/ch01/p01g_passive` exit 0 ("passive ran"); `doc/passive_procs.md:226`; `doc/differences.md:8-11` |
| 12 | `func`, `iterator`, `converter` are side-effect free by default; `proc` is not; no inference | HOLDS | `p01c_func_echo` exit 1 ("cannot call a routine with side effects from a `.noSideEffect` context"); `p01c2_proc_echo` exit 0; `doc/differences.md:31-35`; `src/nimony/derefs.nim:801` |
| 13 | Accessors are polymorphic: one `func []` returning `var Element`, with writes tracked by the type system | CHANGED: VERIFIED 2026-12-31 for writes; the en.md "design intent, not shipped" paragraph is now out of date | Re-probe in `/tmp/chapv-a.ePz05f/p/`, c and n. ``func `[]`(x: Container; i: int): var int = x.items[i]`` with `Container = object items: seq[int]`: `acc_paren` (`(c[1]) = 5`, `inc c[2]` on a `var`, then `echo d[0]` on a `let`) exit 0, prints `5 4`, `7`; `acc_paren_let` (`(d[0]) = 9` on a `let`) exit 1, `cannot mutate expression d[0]`; `acc_bracket_call` (`` `[]`(c, 1) = 5 ``) exit 0, `5`; `acc_get_let` (`get(d, 0) = 9`) exit 1, `cannot mutate expression get(d, 0)`. Caveat: the bare form `c[1] = 5` fails (`acc_func` exit 1, `Type mismatch at [position]`): it resolves to `[]=`, which `lib/std/system.nim:34-45` defines only for built-in containers. A plain-value container (no `seq`/`ptr`/`ref`) cannot return `var`: `tests/nimony/mut/tvarresult_plain_param.nim:1-3`. The earlier `p01m*` failures used such forms. `doc/differences.md:36-51` |
| 14 | `string` lost its terminating zero; a `string` in `var`/`let` does not convert to `cstring` | HOLDS | `p01b_string_cstring` exit 1 ("type mismatch: got: string but wanted: cstring not nil"); `doc/language.md:367`; `doc/differences.md:16-19` |
| 15 | Identifiers are case-sensitive by default | HOLDS | `p03d_undeclared` exit 1; `p03c_block_shadow` exit 0; `doc/language.md:7`; `doc/differences.md:23` |
| 16 | An unlabelled `break` leaves a loop, never a block | HOLDS | `p01a2_anonblock_plain` exit 1 (message at `src/nimony/sem.nim:1629`); `doc/differences.md:25` |
| 17 | Signed overflow wraps instead of raising `OverflowDefect` | HOLDS | `numbers.nim` under c exit 0 (`-128`, `true`); `p04q_wrap_int` exit 0; `doc/language.md:77-89` |
| 18 | `{.feature: "ignoreStyle".}` and `{.feature: "anonBlockBreaks".}` restore Nim 2 behaviour per module | HOLDS | `p03e_ignorestyle` exit 0 (prints `1`, `1`); `p01a3_anonblock_feature` exit 0; `src/nimony/identstyle.nim:9`; `src/nimony/sem.nim:1584` |
| 19 | `{.feature: "v2".}` enables all Nim 2 switches | HOLDS (probed 2026-12-31) | `/tmp/chapv-a.ePz05f/p/v2feat.nim`, c and n, exit 0: `{.feature: "v2".}` lets `myValue` read `my_value` (`1`), makes an unlabelled `break` leave the `block` (`23`), and accepts `x: SomeInteger` (`6`). Without the pragma `v2nofeat.nim` exit 1, `undeclared identifier: myValue`. `src/nimony/features.nim:121-125`; `doc/differences.md:53` |
| 20 | `{.keepOverflowFlag.}` detects a wrap; it does not restore Nim 2 | HOLDS | `doc/differences.md:26`; `numbers.nim` output lines 25-26 |
| 21 | Exceptions are `ErrorCode` values or one `ref` type; `IOError` is a value, not a type | HOLDS | `probes/ch01/p01k_raise_errorcode` exit 1 (the error is only "cannot call a routine marked as .raises outside of a try..except"); `doc/differences.md:64-66` |
| 22 | Effect system: `tags` and `gcsafe` ignored; `raises: []` accepted; a `raises` list rejected | CHANGED (0.6.3 text said a list maps to `{.raises.}`) | `p01j_tags_gcsafe` exit 0; `p01i2_raises_empty` exit 0; `p01i_raises_list` exit 1 ("not a type"); `doc/differences.md:65-68` |
| 23 | Closure iterators are missing at this pin | BROKEN; removed from the list | `probes/ch01/p01d_closure_iter` exit 0, yields `0 1 2`; `src/nimony/sem.nim:2095`; absent from `doc/differences.md:62-69` |
| 24 | Implicit generics are missing unless a feature is enabled | CHANGED (the feature exists) | `p01e_implicit_nofeature` exit 1 ("type class 'SomeInteger' cannot be used as a parameter type"); `p01e2_implicit_feature` exit 0 (prints `6`); `src/nimony/features.nim:120`; `doc/differences.md:69` |
| 25 | `macro` and `method` still compile for Nim 2 compatibility | HOLDS | `p01f2_macro_only` exit 0; `p01f3_method_only` exit 0 (prints "derived"); cross-module macro probe exit 0; `p01q2_macro_same_module` exit 0. Caveat: a macro using `newLit` fails at plugin compile (`p01q` exit 1). `doc/differences.md:20-21` |
| 26 | A plugin with a `typed` parameter receives the block as typed, checked NIF | HOLDS for `typed` (doc); `untyped` not described in the cited passage and not tested | `doc/plugins.md:217-227` |
| 27 | Newest tag is `v6.0.0`; `nimony --version` prints `6.0.0 [macosx; arm64]` | HOLDS; the 0.6.3 claim "newest tag v0.6.2" is BROKEN | `gh api repos/nim-lang/nimony/tags`: v6.0.0 (annotated, commit a02d1c5c), v0.6.4, v0.6.2, v0.2.0; `src/lib/nimversion.nim:29`; `nimony --version` run, exit 0 |
| 28 | Every sample runs through `nimony c`; `nimony n` does not exist at this pin | CHANGED: `nimony n` works at 6.0.0 on macOS arm64 | Hello under `n` exit 0; values under `n` identical to `c`; numbers under `n` is exempt (exit 1). See chapter 2 and 4 review blocks |

### Sample verification

None. `samples: []`.

### Citations re-located (old -> new)

The 0.6.3 working copy of this chapter was replaced by the rewrite, so the old list comes from the G1 findings file:

- `doc/differences.md:22` (case sensitivity) -> `doc/differences.md:23`
- `doc/differences.md:24` (overflow) -> `doc/differences.md:26`
- `doc/differences.md:60` ("in heavy development") -> `README.md:3`
- ignoreStyle restore, `src/nimony/sempragmas.nim:170` -> `src/nimony/identstyle.nim:9`
- Unchanged: `doc/differences.md:1,3`, `doc/design.md:21,23`, `doc/language.md:7`, `doc/language.md:367`, `doc/passive_procs.md:226`, `README.md:11-16`, `src/nimony/sem.nim:1584`

New citations in this chapter (all resolved in the clone): `doc/differences.md:5-8, 16-19, 20-21, 25, 31-35, 36-51, 53, 62-69`;
`doc/language.md:77-89`; `src/nimony/contracts_fir.nim:3713`; `src/nimony/derefs.nim:801`; `src/nimony/sem.nim:1629, 2095`;
`src/nimony/features.nim:120, 121`; `src/nimony/identstyle.nim:9`; `src/lib/nimversion.nim:29`; `doc/plugins.md:217-227`.

Not re-locatable: 0.

### Open items for the human tech review

1. Accessors (row 13). Closed 2026-12-31: a write through one `var`-returning `func []` compiles for a `var` container and
   is refused for a `let` (`cannot mutate expression d[0]`), under c and n. The bare `c[i] = v` form still fails, because it
   looks for `[]=`; `(c[i]) = v` and `inc c[i]` work. The en.md paragraph ("did not show a write ... design intent") is now
   out of date. The prose owner decides the new wording; en.md was not edited. Chapter 9 should show the working form.
2. Sum types (row 9). `doc/differences.md:7` shows `Value(val: 42)`, which does not compile at 6.0.0. The working form is
   `Value.Int(val: 42)`. Chapter 12 must use the working form, and the doc gap goes to errata.
3. Plugins (row 26). The `untyped` form is not tested, and the cited passage does not describe it.
4. Backends. `nimony --help` lists `c`, `l`, `n`, `w` and `j`. This chapter names only `c` and `n`. Probed 2026-12-31 with a
   hello program (`/tmp/chapv-a.ePz05f/p/hello.nim`): `nimony l -r`, `nimony w -r` and `nimony j -r` each exit 0 and print
   `hello, world` (`l` also prints a clang `-Woverride-module` warning). The chapter makes no claim about them.
5. Macros (row 25). `macro` compiles, but a macro using `newLit` fails at plugin compile. Chapter 19 needs to know.
6. Web sources (rows 3 and 6). The design page and the site are not repo sources. The FAQ page could not be located, so no
   claim relies on it.
7. Release state. The site calls 6.0.0 its first stable version, and a pre-release `nightly-6.0.1-ddcbc2964` (2026-12-30)
   exists. Whether the pin stays at 6.0.0 is the owner's decision.
8. Glossary. The terms in `glossary_added` (NIF, plugin, passive proc, polymorphic accessor, ErrorCode) need entries checked
   by the glossary owner. GLOSSARY.md was not edited.

## Edisi 0.6.3 (tag v0.1.29)

# Chapter 1 — review record

Pin: `4ba90a781b0b22d0821efaa153c129c37cef6143` (`0.6.3`).
Samples: none. Chapter 1 is claims-only, so gate 2 (samples run) is satisfied by an empty list, not by a build.

## Technical review — Momo, 2026-11-12

Ten claims submitted, ten answered. Eight PASS, two corrected in `en.md` before this note was written.

| # | Claim | Verdict | Where the evidence lives |
| --- | --- | --- | --- |
| 1 | Nimony is the work-in-progress implementation for Nim 3; Nim 3 = Nimony plus compatibility work not yet done | PASS | `doc/differences.md:3`; website FAQ (read 2026-11-12) |
| 2 | NIF is read and written by every pipeline stage; transformations without recursion; plugins incremental and parallel | CORRECTED (wording) | `doc/design.md`; nim-lang.org/araq/nimony.html, dated 2025-05-10, written as intent |
| 3 | New `case`-inside-`object` syntax enables built-in pattern matching | PASS | `doc/differences.md:7` |
| 4 | `async` → `passive`, `await` → nothing, one model for event loop and threads | PASS | `doc/differences.md:8-11`; `README.md`; `passive` present in `src/hexer/coro_transform.nim` |
| 5 | `func`/`iterator`/`converter` side-effect free by default, `proc` not, no inference | PASS | `doc/differences.md`, side-effect block |
| 6 | One polymorphic accessor replaces the `var`/non-`var` `[]` pair | PASS | `doc/differences.md:41-44` |
| 7 | `{.feature: "ignoreStyle".}`, `{.feature: "anonBlockBreaks".}`, `{.keepOverflowFlag.}` — spelling, scope, effect | CORRECTED (wording) | `features.nim`; `sempragmas.nim:1457`; `doc/language.md:90-98` |
| 8 | `string` lost its terminating zero, no `cstring` conversion without a copy | PASS | `doc/differences.md:15` |
| 9 | Missing at pin: `ErrorCode` instead of exceptions, `tags`/`gcsafe` ignored, `raises: []`, no closure iterators, no implicit generics | PASS | `doc/differences.md:55-71` |
| 10 | Macros and multi-methods "gone permanently" | NOT PROVEN AT PIN | `doc/differences.md:19-20` sits under *The Future*; `doc/language.md:4862`; live `macro` and two-parameter `method` dispatch test |

## What changed in `en.md` because of the review

1. **NIF (claim 2).** "tree format" → "interchange format", with `doc/design.md`'s "format used to communicate
   between compiler phases" and the streams-of-tokens phrasing. The recursion and parallel-plugin sentences are
   now labelled as the design page's argument, with its 2025-05-10 date and future tense named.
2. **Escape hatches (claim 7).** The blanket "each has a documented escape hatch" is gone. The text now says two
   of the four changes have a per-module restore switch, `string` has none, and `{.keepOverflowFlag.}` is a
   detection block for `overflowFlag()`, not a compatibility mode.
3. **Macros and multi-methods (claim 10).** "gone permanently" is gone. The replacement paragraph states that
   the design moves away from both, that `macro` and `method` still compile and run for Nim 2 compatibility, that
   the book teaches plugins and procs, and that only `typed` plugin parameters receive semantically checked NIF.
4. **Section lead-in.** Because six of the seven teaching claims come from the *Future* half of the differences
   document, the lead-in now says each chapter re-proves its claim at the pin, which is what `tech_review` records.

Knock-on edits outside the chapter, so the book does not hold two versions of the same fact:
`GLOSSARY.md` (macro and multi-methods state columns), `OUTLINE.md` (What this book is not; Chapters 18 and 19
delta lines), `ERRATA.md` (two watch-list rows: Future-versus-Present sourcing, and the design page's tense).

## Closed before freeze — 2026-11-12

- Gate 5, both languages: `id.md` written 2026-11-12 with the same frontmatter and the same (empty) sample
  list, mirroring `en.md` including the Nim 2 delta box.
- Gate 4, editorial pass 2026-11-12: the five introduced terms (NIF, plugin, passive proc, polymorphic
  accessor, `ErrorCode`) are all in `GLOSSARY.md`; the delta box is present because `OUTLINE.md` marks this
  chapter `Nim 2 delta: yes`, and it uses the fixed shape; no reference to nim-id anywhere in the chapter; the
  Indonesian address form "kamu" is recorded in `DEVIATIONS.md` #6.
- Chapter frozen 2026-11-12. A break found on a newer pin goes to `ERRATA.md`; the text is not rewritten.
