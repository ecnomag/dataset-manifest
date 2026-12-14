# Manifest format

`dsmanifest` writes a JSON object that records the shard set observed at run time. The format is intentionally small: it can be diffed, archived, or checked into a dataset release.

## Top-level fields

- `generated_at`: UTC timestamp in ISO 8601 form.
- `algorithm`: digest name requested by the config.
- `root`: directory passed to `--root`.
- `shards`: ordered array of shard records.
- `shard_count`: number of shard records.

## Shard records

Each record contains `path` relative to the root, `size` in bytes, and `hash` as a lowercase hexadecimal digest.

## Determinism notes

The shard list is sorted by path using the C locale. Hashes and sizes are stable for unchanged files. `generated_at` changes between runs, so compare the `shards` array when checking reproducibility.

## Caveats

The writer assumes newline-free filenames and a config file that is JSON-compatible YAML. Unsupported digest names fail the run instead of silently falling back.
