import std/syncio
import std/result

# A Result holds either a value or an ErrorCode. The `?` operator hands the
# error straight back to the enclosing proc, so a chain stops at the first failure.
proc parsePort(s: string): Result[int, ErrorCode] =
  if s == "": result = err(SyntaxError)
  else: result = ok(8080)

proc nextPort(s: string): Result[int, ErrorCode] =
  let p = ?parsePort(s)
  result = ok(p + 1)

let bad = nextPort("")
if bad.isOk: echo "ok ", bad.get(0) else: echo "err ", bad.error(Success)
let good = nextPort("80")
echo good.get(0)
