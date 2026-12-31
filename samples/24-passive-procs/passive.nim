import std / [syncio, threadpool, os]

var resumeA, resumeB: Continuation

proc double(x: int): int {.passive.} =
  result = x * 2

proc solo(name: string) {.passive.} =
  echo "solo ", name, " start"
  echo "solo ", name, " end"

proc worker(name: string; which: int) {.passive.} =
  echo "worker ", name, " start"
  if which == 0: resumeA = delay()
  else: resumeB = delay()
  suspend()
  echo "worker ", name, " end"

proc drive(c: Continuation) =
  var c = c
  while not stopping(c):
    c = advance(c)

echo "double 21 = ", double(21)

let built = delay(solo("a"))
echo "built, not run"
complete(built)

drive(delay(worker("b", 0)))
drive(delay(worker("c", 1)))
echo "both parked"
drive(resumeA)
drive(resumeB)
echo "done"

# Two passive tasks on a two-worker pool. Each sets its flag, then waits (bounded)
# for the other. Only the main thread prints, so the verdict is one clean line.
var entered: array[2, bool]
var met: array[2, bool]
var done: array[2, bool]

proc rendezvous(i: int) {.passive.} =
  entered[i] = true
  var waited = 0
  while not (entered[0] and entered[1]) and waited < 2000:
    sleep(1)
    inc waited
  met[i] = entered[0] and entered[1]
  done[i] = true

initPool(2)
spawn rendezvous(0)
spawn rendezvous(1)
while not (done[0] and done[1]):
  sleep(1)
echo "both tasks met: ", met[0] and met[1]
shutdownPool()

{.feature: "assumeSync".}
