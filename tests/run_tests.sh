#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf -- "$WORK"' EXIT

PASS=0
FAIL=0

ok() {
  PASS=$((PASS + 1))
  printf 'ok   %s\n' "$1"
}

not_ok() {
  FAIL=$((FAIL + 1))
  printf 'FAIL %s\n' "$1"
}

check() {
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    ok "$label"
  else
    not_ok "$label"
  fi
}

setup() {
  mkdir -p "$WORK/models/alpha" "$WORK/models/beta" "$WORK/cache"
  printf 'weights\n' > "$WORK/models/alpha/weights.bin"
  cat > "$WORK/models.toml" <<EOF
cache_root = "$WORK/cache"

[[models]]
name = "alpha"
source = "$WORK/models/alpha"

[[models]]
name = "beta"
source = "$WORK/models/beta"
EOF
}

model_link() {
  "$ROOT/bin/model-link" --config "$WORK/models.toml" "$@"
}

setup

model_link link >/dev/null 2>&1
check "alpha link created" test -L "$WORK/cache/alpha"
check "beta link created" test -L "$WORK/cache/beta"

status_out=$(model_link status)
case "$status_out" in
  *alpha*linked*) ok "status shows alpha as linked" ;;
  *) not_ok "status shows alpha as linked" ;;
esac

model_link link >/dev/null 2>&1
check "second link run keeps alpha" test -L "$WORK/cache/alpha"

model_link --root "$WORK/dry" --dry-run link >/dev/null 2>&1
check "dry run writes nothing" test ! -e "$WORK/dry/alpha"

mkdir -p "$WORK/conflict"
: > "$WORK/conflict/alpha"
if model_link --root "$WORK/conflict" link >/dev/null 2>&1; then
  not_ok "refuses to replace a real file"
else
  ok "refuses to replace a real file"
fi
check "conflicting file untouched" test -f "$WORK/conflict/alpha"
check "conflicting file still a file" test ! -L "$WORK/conflict/alpha"

model_link unlink >/dev/null 2>&1
check "alpha link removed" test ! -e "$WORK/cache/alpha"
check "source directory intact" test -f "$WORK/models/alpha/weights.bin"

printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
