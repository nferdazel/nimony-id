---
chapter: 24
title: Passive Procs and Concurrency
job: Suspend and resume work with passive procs, the single mechanism standing in for both async and threaded procedures, and state the scheduling limit instead of implying parallelism.
nimony_version: 6.0.0
nimony_commit: a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff
toolchain: ~/.local/opt/nimony/6.0.0
status: drafting
tech_review: "Claude Opus, AI review (not human), 2027-01-01"
editorial_pass:
samples: [samples/24-passive-procs/passive.nim]
glossary_added: [passive proc, continuation, park, scheduler, state function, trampoline]
---

# Passive Procs and Concurrency

## What this chapter is for

Nimony has one mechanism for work that pauses: the `.passive` pragma. A passive proc compiles into a state
machine that can stop at a chosen point, hand a value back to whoever runs it, and continue later from the same
line with its locals intact. There is no `async` and no `await`: the differences page says it plainly, "instead
of `async` write `passive`" (`doc/differences.md:8-11`), and the design page puts the passive proc where Nim 2 had
both async and thread procedures (`doc/design.md:93-101`).

Two things this chapter will not let you assume, because neither is true at the pin. A passive proc is not
automatically concurrent: with the default scheduler, a call from regular code runs one chain of states to its
end (`advance` moves one state), so two passive procs take turns only if the code driving them takes turns.
And a parked proc does not resume itself:
something has to hold its continuation and run it again. The chapter teaches suspension, resumption and the
scheduler boundary, and says where the limit is instead of implying work runs in parallel.

## A procedure that can pause

The pragma goes on an ordinary `proc`. Nothing else about the body changes:

```nim
import std/syncio

proc double(x: int): int {.passive.} =
  result = x * 2

echo double(21)
```

That prints `42`. Called from regular code, a passive proc that never suspends behaves like a plain call: the
caller gets the value and carries on. The compiler turns a call from a non-passive routine into a `complete` call (`src/hexer/coro_transform.nim:487-491`), and `complete` runs the coroutine on the caller's thread until it is done — or, if the coroutine parks, until whoever holds its continuation resumes it (`lib/std/system.nim:388-398`).

A passive proc calling another passive proc is the normal path too, and the order is the order you wrote:

```nim
proc inner(n: int): int {.passive.} =
  echo "inner ", n
  result = n + 1

proc outer() {.passive.} =
  echo "outer start"
  let a = inner(1)
  echo "outer got ", a
  echo "outer end"

outer()
```

```
outer start
inner 1
outer got 2
outer end
```

But the call is also a suspension point. When the callee parks, the caller parks with it, and the caller's frame waits on the heap instead of on the hardware stack (`src/hexer/coro_transform.nim:392-401`). That is the mechanism
behind the next two sections.

## delay builds a continuation, complete runs one

`delay(call)` builds the coroutine without running it, and `complete(c)` runs it:

```nim
let c = delay(solo("a"))
echo "built, not run"
complete(c)
```

`solo("a")` prints nothing before the `complete`; the whole body runs inside `complete`. `delay` has the signature `func delay*(x: typed): Continuation` (`lib/std/system.nim:290`), and the doc calls the result "a
continuation representation of this call" (`:291`). Two coroutines completed in sequence interleave
nothing:

```
start a
end a
start b
end b
```

That is the default, and it is worth reading as a rule rather than an accident. `complete` makes its own `Join`
the coroutine's caller, then trampolines the coroutine on this thread until it finishes *or parks*, and if it
parked it waits for the resumer (`lib/std/system.nim:388-398`). A parked coroutine that nothing ever resumes
turns `complete` into an infinite wait: the program prints everything up to the park and then does nothing.
That is not a deadlock the compiler can see, and it is the most common way a first passive program hangs.

So: `complete` is for coroutines that cannot park. When the callee can park, you drive it yourself, which is
the next section.

## Parking at a point you choose

`delay()` with no argument captures the rest of the current proc, from the point of the call to the next
suspension point, as a continuation (`lib/std/system.nim:285-288`). `suspend()` parks the coroutine
(`lib/std/system.nim:294`). The pair is a handshake: capture where to come back, then park.

```nim
var resumeCont: Continuation

proc worker(name: string) {.passive.} =
  echo "start ", name
  resumeCont = delay()
  suspend()
  echo "resumed ", name
```

The compiler lowers `delay()` to a continuation pointing at the next state function, and `suspend()` to a
return of `Continuation(fn: nil, env: this)` (`src/hexer/coro_transform.nim:662-680`). The `env` is what makes the parked
continuation distinct from a finished one:

| Continuation | `parked` | `finished` | `stopping` |
| --- | --- | --- | --- |
| nil (`fn` nil, `env` nil) | `false` | `true` | `true` |
| parked (`fn` nil, `env` set) | `true` | `false` | `true` |
| runnable (`fn` set) | `false` | `false` | `false` |

The three predicates are defined in `lib/std/system.nim:488-500`.

Both halves must be in the same body, and the pin enforces the pairing asymmetrically. A bare `suspend()` with
no preceding `delay()` is not a park at all: the compiler treats it as a synchronous transition to the next
state, so the code after it runs on the same pass (`src/hexer/coro_transform.nim:662-680`; probe `c24-bare-suspend` prints `before`, `after`, `end` and returns
normally). A `delay()` with no following suspension
point is a compile error with a clean message, not a crash:

```
[Error] `delay()` with no arguments must be followed by a suspension point in the same state; add `suspend()` or a call to a `.passive` routine after it: (delay0)
```

(`src/hexer/coro_transform.nim:659`; probe `c24-delay-nosuspend`). The position prefix is elided here, as elsewhere in
the book. Write the two halves together: the diagnostic names the missing half, and a bare `suspend()` alone is not a
park.

## Driving a parked coroutine

Once `worker` parks, the continuation saved in `resumeCont` is a runnable continuation: `fn` points at the
state after `suspend()`, `env` at the coroutine frame. Running it continues the proc at the line after
`suspend()`, with every local still holding its value. A driver is a loop over `advance`, which asks the
scheduler for exactly one state transition (`lib/std/system.nim:313-316`):

```nim
proc drive(c: Continuation) =
  var c = c
  while not stopping(c):
    c = advance(c)

drive(delay(worker("a")))
echo "parked"
drive(resumeCont)
echo "done"
```

```
start a
parked
resumed a
done
```

Locals survive the park because they are lifted into the coroutine frame: a counter that is `1` before
`suspend()` and gets `41` added after it prints `42` (probe `c24-locals`), not `1` and not a crash. That is the difference between a
continuation and a saved callback: the stack frame, the variables and the position all come back together.

## Two coroutines, one thread

Nothing in the language chooses an interleaving. `advance` calls the active scheduler, and the default is
`trivialTick`, which runs exactly the continuation it is given (`lib/std/system.nim:298-299`). Replace it with
`setScheduler` (`lib/std/system.nim:309`) and you can count or redirect every step; a counting scheduler around a
proc that echoes, suspends and echoes again sees one tick at the park and two after the resume (probe `c24-counting`). What a scheduler cannot do by itself is make a parked
coroutine runnable again, because the resume point lives in the coroutine, not in the scheduler.

Interleaving is therefore a property of the driver, not of the pragma. Park two workers, then run their saved
continuations in the order you choose. These five lines are in the middle of the chapter's sample,
`samples/24-passive-procs/passive.nim` (lines 30 to 34), after its `double` and `solo` lines: `worker` and `drive` are defined
earlier in that file, and `resumeA` and `resumeB` hold the two parks.

```nim
drive(delay(worker("b", 0)))
drive(delay(worker("c", 1)))
echo "both parked"
drive(resumeA)
drive(resumeB)
```

```
worker b start
worker c start
both parked
worker b end
worker c end
```

Both were started, both parked, and the second half of each ran after the first half of both. Swap those last two
`drive` calls and `worker c end` arrives before `worker b end` instead. The scheduler decides, and here
the scheduler is you.

The pin also carries a thread pool, `std/threadpool`, with `initPool` (`lib/std/threadpool.nim:442`), `submit` for a task and for a continuation (`:114`, `:198`) and `shutdownPool` (`:484`). `spawn` takes a routine that must be `.passive`: `spawn plain()` for a plain proc is refused with ``Error: `delay` requires a `.passive` routine, but `plain` is not `.passive` ``, reported at `lib/std/threadpool.nim:227`. That is a different message from the `delay()` one above, and it comes out the same under `c` and `n`. A pool is a scheduler, not a promise that work runs in parallel.

## Overlap, shown with a verdict

Two `.passive` tasks on a two-worker pool can be live at once, and the sample shows it with one deterministic line. The
rendezvous in `samples/24-passive-procs/passive.nim` starts both tasks with `spawn`. Each task sets its own flag, then
waits, for at most 2000 polls of `sleep(1)`, until the other flag is set. The main thread prints `both tasks met: true`
when each task saw the other. The tasks print nothing themselves, so the main thread is the only writer.

The same program with `initPool(1)` prints `both tasks met: false`. The first task waits out its bound before the
second one starts, so the verdict tests overlap rather than timing. Under `nimony c -r` and `nimony n -r`, the two-worker
run printed `true` in the verifier runs and in ten repeated runs of the binary, and the one-worker run printed `false`
(probes `c24-rendezvous` and `c24-rendezvous-1`).

The verdict proves overlap for this program only. The book does not promise overlap from `spawn` or from the pragma
alone; it teaches where the decision lives.

## A chain of passive procs

When a passive proc calls another, the inner park propagates outward. The inner continuation has to survive the
call, so it is saved into a module-level `var` — the same shape the sample uses, and the reason for `assumeSync`
is the module-level rule further down:

```nim
var innerCont: Continuation

proc inner() {.passive.} =
  echo "inner 1"
  innerCont = delay()
  suspend()
  echo "inner 2"

proc outer() {.passive.} =
  echo "outer 1"
  inner()
  echo "outer 2"

drive(delay(outer()))
echo "outer parked"
drive(innerCont)
```

```
outer 1
inner 1
outer parked
inner 2
outer 2
```

Resuming the inner continuation finishes the inner proc *and* continues the outer one, because each state
returns its caller's continuation when it has no next step (`src/hexer/coro_transform.nim:1028`). One
`drive` finishes the whole chain: the chain is not a set of independent tasks, it is one coroutine stack that
lives on the heap.

## What the compiler writes

The state machine is visible in the generated C. Compiling a file with one passive proc named `worker` produces
a `workerX60Qcoro` struct holding a `CoroutineBase`, and state functions named `workerX60Qs0` and, when the
proc suspends, `workerX60Qs1`:

```
typedef struct workerX60Qcoro_0_mai3r4ykk{
CoroutineBase_0_sysvq0asl Q;
...
Continuation_0_sysvq0asl workerX60Qs0_0_mai3r4ykk(workerX60Qcoro_0_mai3r4ykk*...
Continuation_0_sysvq0asl workerX60Qs1_0_mai3r4ykk(workerX60Qcoro_0_mai3r4ykk*...
```

The frame is heap-allocated when a passive proc calls another (`emitAllocFrame`,
`src/hexer/coro_transform.nim:392-401`), and stack-allocated when regular code calls one, because that caller waits for
the result and its own frame is alive for the whole call (`src/hexer/coro_transform.nim:455-462`). The heap wrapper marks its
frame by pointing `callee` at the frame itself; the stack path leaves that field nil. The marker is the whole
test: `deallocFrame` frees a frame when `callee` is not nil and does nothing otherwise
(`lib/std/system.nim:808-811`). The stack shape is safe exactly because the caller stays put for the whole call,
and it is the wrong shape for a coroutine you mean to park and resume later, where the frame would outlive the
caller.

The trampoline is what keeps deep chains from exhausting the stack: each state returns to the loop instead of
calling the next state (`doc/passive_procs.md:95-115`). A loop of one hundred thousand ordinary passive calls
runs to completion in the probe, which a recursive call chain of that length would not.

## What the pin refuses, and why

Three refusals catch Nim 2 habits before they become crashes.

A `delay` may not take a callee whose parameters alias the caller's frame. `var`, `out` and `lent` parameters
are stored as bare pointers in the coroutine frame, and the frame can outlive the call site:

```
Error: `delay` hands `bump` to a scheduler, so its continuation can outlive this frame;
parameter `x: var int64` would alias a location that is already gone. Take it as `sink` instead
```

(`src/nimony/sem.nim:4606-4608`). The same proc called normally rather than through `delay` is
fine, because the caller's frame stays alive for the whole call. Take the parameter by `sink` when the coroutine
must own it.

A `delay` may not take a callee that returns a value or raises, because the value or the error has nowhere to
go once the building expression is gone:

```
Error: `delay` hands `calc` to a scheduler, which runs it after this expression is gone;
`calc` returns `int64`, but nothing can receive the value there. Handle it inside the task instead
```

(`src/nimony/sem.nim:4581`, `:4600`). A value-returning passive proc is fine when called from regular code, as the
first example showed; it is `delay` that cannot carry a result. Write the result into a heap object the driver
owns, or keep it inside the task: a `sink` parameter cannot hand a value back to the caller. Or call the proc
directly and let `complete` wait.

A passive proc is not a plain proc value. `let f = worker` keeps the type `proc ... {.passive.}`, and passing
that where `proc (x: int): int {.nimcall.}` is expected is refused. As an argument, the mismatch line is
``[1] `.passive` mismatch`` (the kind is `src/nimony/sigmatch.nim:286`). As an assignment to a variable of that type,
it is `type mismatch: got: proc (x: int64): int64 {.passive.} but wanted: proc (x: int64): int64`, which names the
pragma on one side only. The calling conventions differ, and the compiler does not coerce one to the other. The route is a small non-passive wrapper that calls the passive proc, which is also where the `complete`
wait becomes visible.

One more rule comes from Chapter 16's single-threaded promise and applies unchanged: a passive proc that
touches a module-level mutable variable hits the unsynchronized-global check, because the coroutine may run on
another thread. The probe for
this chapter hit it while saving `delay()` into a module-level `Continuation`:

```
Error: unsynchronized access to global variable 'resumeCont'; pass it to a `.sync` routine or use
`{.cast(assumeSync).}`
```

(`src/nimony/contracts_fir.nim:4588`). The sample uses `{.feature: "assumeSync".}` at module level, which
is the promise the compiler's own pool makes for itself (`lib/std/threadpool.nim:12`). In real code, hold the
continuation in a `ref object` the driver owns — a heap cell belongs to nobody else, so it needs no promise — or
keep it inside the driver. `assumeSync` is for globals that have to stay globals.

## Nim 2 delta

*What Nim 2 did:* `async` procs, `await`, futures from `std/asyncdispatch`, and `thread`/`spawn` for parallel
work. A callback or a future was the handle to work that had not finished.

*What Nimony does:* `.passive` replaces `async` (`doc/differences.md:8-9`); a `Continuation` replaces the
future; `delay` and `complete` replace the task spawn; and the same pragma covers the work a thread procedure
did, because the same continuation can be handed to a pool. `std/asyncdispatch` does not exist at the pin, and
`await` is an undeclared identifier.

*What breaks if you keep the habit:* `import std / [asyncdispatch]` is `cannot open file`; `await` fails at the
first use; `sleepAsync` without `import std / [ioring]` is `undeclared identifier` (`lib/std/ioring.nim:195`); and the mental model is the real casualty, because `complete` blocks. Nim 2 code awaited and moved
on, while a passive call from regular code waits for the whole chain, parks included. Code written as if the
call returned early will hang instead.

## Samples

`samples/24-passive-procs/passive.nim`, run at the 6.0.0 pin. `nimony n -r` prints the same output:

```
nimony c -r samples/24-passive-procs/passive.nim
```

Expected output, which the sample verifier prints in full:

```
double 21 = 42
built, not run
solo a start
solo a end
worker b start
worker c start
both parked
worker b end
worker c end
done
both tasks met: true
```

Line by line: a passive proc called from regular code returns its value; `delay` builds without running;
`complete` runs a coroutine that never parks; two workers start and park; the driver resumes them in the order
it chooses; the rendezvous verdict says the two pool tasks saw each other, so they overlapped; and the program exits
`0`, which is what the verifier reads. The sample uses
`{.feature: "assumeSync".}` because the resume continuations are module-level variables, as the rule above
requires.

## Checks

1. Write a `.passive` proc that returns `x + 1` and call it from regular code. Expected: the value, no park.
2. Build the same call with `delay`, print a line, then `complete` it. Expected: the printed line comes first.
3. Put `discard delay()` and then `suspend()` in the callee, and `complete` it. Expected: the program prints up to
the park and hangs; the reason is the missing resumer (flush stdout before the park, or nothing shows when the run is killed). A bare `suspend()` alone does not hang (Check 6).
4. Add `let c = delay()` before the park, save it to a module-level `var`, and drive it with `advance`.
Expected: the line after `suspend()` runs.
5. Call `delay()` with no `suspend()` anywhere after it. Expected: a compile error, `` `delay()` with no arguments
must be followed by a suspension point``, with `(delay0)` at the end.
6. Call `suspend()` with no `delay()` before it. Expected: no park; the next line runs.
7. Pass a passive proc where a `proc (x: int): int {.nimcall.}` is expected. Expected: as an argument,
``[1] `.passive` mismatch``; as an assignment to a variable of that type, a `type mismatch` that names `{.passive.}`.
8. Run a passive proc whose loop makes 100000 passive calls. Expected: it finishes; the trampoline keeps the
stack flat.
9. In the sample's rendezvous, change `initPool(2)` to `initPool(1)`. Expected: `both tasks met: false`.
