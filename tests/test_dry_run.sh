#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf -- "$WORK"' EXIT

mkdir -p "$WORK/models/gamma" "$WORK/cache"
cat > "$WORK/models.toml" <<EOF
cache_root = "$WORK/cache"

[[models]]
name = "gamma"
source = "$WORK/models/gamma"
EOF

"$ROOT/bin/model-link" --config "$WORK/models.toml" --dry-run link >/dev/null 2>&1

if [ -e "$WORK/cache/gamma" ] || [ -L "$WORK/cache/gamma" ]; then
  printf 'FAIL dry run created a link\n'
  exit 1
fi

"$ROOT/bin/model-link" --config "$WORK/models.toml" link >/dev/null 2>&1

if [ ! -L "$WORK/cache/gamma" ]; then
  printf 'FAIL real run did not create a link\n'
  exit 1
fi

printf 'ok   dry run left the cache untouched\n'
