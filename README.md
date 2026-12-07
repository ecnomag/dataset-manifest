# dataset-manifest

Dataset Manifest hashes dataset shards and writes a JSON manifest for reproducibility. The default config hashes `*.bin` files with SHA-256 and records each path, byte size, and digest.

```sh
bin/dsmanifest --root ./data --out ./manifest.json
```

The config file at `config/dsmanifest.yml` is YAML that is also valid JSON, so it can be checked with Python's standard library. Requires bash, `sha256sum`, `find`, and Python 3.
