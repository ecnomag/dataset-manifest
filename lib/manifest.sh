# shellcheck shell=bash

manifest_config_value() {
    local config="$1"
    local key="$2"
    local fallback="$3"
    python3 - "$config" "$key" "$fallback" <<'PY'
import json
import sys

path, key, fallback = sys.argv[1:4]
try:
    with open(path, 'r', encoding='utf-8') as handle:
        data = json.load(handle)
except (OSError, json.JSONDecodeError):
    print(fallback)
else:
    value = data.get(key, fallback)
    if isinstance(value, bool):
        print('true' if value else 'false')
    else:
        print(value)
PY
}

manifest_shards() {
    local root="$1"
    local pattern="$2"
    find "$root" -type f -name "$pattern" -print | LC_ALL=C sort
}

manifest_write() {
    local root="$1"
    local out="$2"
    local config="$3"
    local algorithm pattern generated rows file rel hash size
    algorithm=$(manifest_config_value "$config" "algorithm" "sha256")
    pattern=$(manifest_config_value "$config" "shard_glob" "*.bin")
    generated=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    rows="${out}.rows.$$"
    : > "$rows"
    while IFS= read -r file; do
        rel=${file#"$root"/}
        hash=$(hash_file "$file" "$algorithm")
        size=$(file_size_bytes "$file")
        printf '%s\t%s\t%s\n' "$rel" "$size" "$hash" >> "$rows"
    done < <(manifest_shards "$root" "$pattern")
    python3 - "$rows" "$out" "$generated" "$algorithm" "$root" <<'PY'
import json
import sys

rows_path, out_path, generated, algorithm, root = sys.argv[1:6]
shards = []
with open(rows_path, 'r', encoding='utf-8') as handle:
    for line in handle:
        path, size, digest = line.rstrip('\n').split('\t')
        shards.append({'path': path, 'size': int(size), 'hash': digest})
payload = {
    'generated_at': generated,
    'algorithm': algorithm,
    'root': root,
    'shards': shards,
    'shard_count': len(shards),
}
with open(out_path, 'w', encoding='utf-8') as handle:
    json.dump(payload, handle, indent=2, sort_keys=False)
    handle.write('\n')
PY
    rm -f "$rows"
}
