#!/usr/bin/env bash
# Verify every book sample compiles and runs on the pinned Nimony toolchain,
# through both backends the book teaches: `nimony c` (C) and `nimony n` (native).
#
# Toolchain install (fixed path, outside the system temp directory):
#   $HOME/.local/opt/nimony/6.0.0
# Pinned release: tag v6.0.0, commit a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff (nimony 6.0.0)
# Install: the official archive, checked against tools/nimony-6.0.0.sha256, extracted so that
#   $NIMONY_HOME/bin/nimony exists. The archive has no .git directory, so the commit is read from
#   $NIMONY_HOME/NIGHTLY.txt (`nimony-commit:`).
#
# Samples exempt from `nimony n` (listed with the reason; the reason is also in ERRATA.md):
NATIVE_EXEMPT=(
  # The native backend stops with an arkham assertion on the overflow expression
  # (emitValue(fused) expr ovf). The C backend runs it and the book's claim holds there.
  "samples/04-numbers-types-conversion/numbers.nim"
)
#
# Usage: tools/verify-samples.sh
# Exit: 0 every run passes (or none exist), 1 a sample failed, 2 toolchain problem.

set -u
shopt -s nullglob

PIN="a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff"
PIN_VERSION="6.0.0"
NIMONY_HOME="${NIMONY_HOME:-$HOME/.local/opt/nimony/6.0.0}"
NIMONY="$NIMONY_HOME/bin/nimony"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOG="$ROOT/tools/verify-samples.log"

if [ ! -x "$NIMONY" ]; then
  echo "FAIL toolchain missing: $NIMONY"
  echo "     install: unpack the official archive for your platform into $NIMONY_HOME"
  echo "     (archive checksums: tools/nimony-6.0.0.sha256)"
  exit 2
fi

version="$("$NIMONY" --version 2>&1 | head -n 1)"
case "$version" in
  "$PIN_VERSION "*|"$PIN_VERSION") ;;
  *)
    echo "FAIL toolchain version: expected $PIN_VERSION, got: $version"
    exit 2
    ;;
esac

if [ ! -f "$NIMONY_HOME/NIGHTLY.txt" ]; then
  echo "FAIL toolchain has no NIGHTLY.txt: $NIMONY_HOME"
  exit 2
fi

commit="$(sed -n 's/^nimony-commit: *//p' "$NIMONY_HOME/NIGHTLY.txt" | head -n 1)"
if [ "$commit" != "$PIN" ]; then
  echo "FAIL toolchain commit: expected $PIN, got: ${commit:-unknown}"
  exit 2
fi

echo "toolchain $NIMONY $PIN_VERSION pin ${PIN:0:7} (tag v6.0.0)"

files=("$ROOT"/samples/*/*.nim)
if [ ${#files[@]} -eq 0 ]; then
  echo "SKIP no sample files under samples/*/*.nim"
  exit 0
fi

is_native_exempt() {
  local rel="$1" e
  for e in "${NATIVE_EXEMPT[@]}"; do
    [ "$e" = "$rel" ] && return 0
  done
  return 1
}

# On Linux the native backend cannot bind libc symbols (printf, strlen) unless the program
# is linked with libc; nifasm refuses the link otherwise. macOS always links libSystem, so the
# flag is only passed on Linux. Chapter 22 states this requirement.
native_flags=""
if [ "$(uname -s)" = "Linux" ]; then
  native_flags="-d:useLibc"
fi

# run_one BACKEND REL -> sets RUN_CODE and RUN_OUTPUT; appends a transcript block to LOG.
run_one() {
  local backend="$1" rel="$2" output code flags=""
  if [ "$backend" = n ]; then
    flags="$native_flags"
  fi
  # shellcheck disable=SC2086 # $flags is one optional word; empty means no argument
  output="$(cd "$ROOT" && "$NIMONY" "$backend" $flags -r "$rel" 2>&1)"
  code=$?
  {
    echo "===== $rel ($backend${flags:+ $flags}, exit $code) ====="
    printf '%s\n' "$output"
    echo
  } >> "$LOG"
  RUN_CODE=$code
  RUN_OUTPUT="$output"
}

: > "$LOG"
c_pass=0; c_fail=0
n_pass=0; n_fail=0; n_exempt=0

for file in "${files[@]}"; do
  rel="${file#"$ROOT"/}"

  run_one c "$rel"
  if [ "$RUN_CODE" -eq 0 ]; then
    echo "PASS c $rel exit=0"
    c_pass=$((c_pass + 1))
  else
    echo "FAIL c $rel exit=$RUN_CODE"
    printf '%s\n' "$RUN_OUTPUT" | tail -n 40 | sed 's/^/     /'
    echo "     full transcript: ${LOG#"$ROOT"/}"
    c_fail=$((c_fail + 1))
  fi

  if is_native_exempt "$rel"; then
    echo "SKIP n $rel (exempt, see NATIVE_EXEMPT)"
    n_exempt=$((n_exempt + 1))
    continue
  fi

  run_one n "$rel"
  if [ "$RUN_CODE" -eq 0 ]; then
    echo "PASS n $rel exit=0"
    n_pass=$((n_pass + 1))
  else
    echo "FAIL n $rel exit=$RUN_CODE"
    printf '%s\n' "$RUN_OUTPUT" | tail -n 40 | sed 's/^/     /'
    echo "     full transcript: ${LOG#"$ROOT"/}"
    n_fail=$((n_fail + 1))
  fi
done

total=${#files[@]}
echo "SUMMARY c $c_pass/$total passed, $c_fail failed"
echo "SUMMARY n $n_pass/$((total - n_exempt)) passed, $n_fail failed, $n_exempt exempt"
[ $c_fail -eq 0 ] && [ $n_fail -eq 0 ]
