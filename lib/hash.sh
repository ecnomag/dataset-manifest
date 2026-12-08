# shellcheck shell=bash

hash_file() {
    local file="$1"
    local algorithm="${2:-sha256}"
    case "$algorithm" in
        sha256)
            sha256sum "$file" | awk '{print $1}'
            ;;
        sha1)
            sha1sum "$file" | awk '{print $1}'
            ;;
        *)
            echo "unsupported algorithm: $algorithm" >&2
            return 2
            ;;
    esac
}

file_size_bytes() {
    local file="$1"
    wc -c < "$file" | tr -d '[:space:]'
}
