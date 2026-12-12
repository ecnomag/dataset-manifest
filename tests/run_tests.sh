#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
# shellcheck source=../lib/hash.sh
. "$REPO_ROOT/lib/hash.sh"
# shellcheck source=../lib/manifest.sh
. "$REPO_ROOT/lib/manifest.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/data"
printf 'alpha\n' > "$tmp/data/a.bin"
printf 'beta\n' > "$tmp/data/b.bin"
printf 'ignore\n' > "$tmp/data/notes.txt"
cat > "$tmp/config.yml" <<'JSON'
{
  "algorithm": "sha256",
  "shard_glob": "*.bin"
}
JSON

"$REPO_ROOT/bin/dsmanifest" --root "$tmp/data" --config "$tmp/config.yml" --out "$tmp/manifest.json" >/dev/null

python3 - "$tmp/manifest.json" <<'PY'
import json
import sys

with open(sys.argv[1], 'r', encoding='utf-8') as handle:
    manifest = json.load(handle)
assert manifest['shard_count'] == 2, manifest
assert [item['path'] for item in manifest['shards']] == ['a.bin', 'b.bin']
assert all(len(item['hash']) == 64 for item in manifest['shards'])
assert manifest['algorithm'] == 'sha256'
PY

first=$(hash_file "$tmp/data/a.bin" sha256)
second=$(hash_file "$tmp/data/a.bin" sha256)
[ "$first" = "$second" ]

echo 'ok'
