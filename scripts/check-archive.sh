#!/usr/bin/env bash
# Build from committed files and exercise the extracted CLI outside the checkout.
set -euo pipefail

if [[ $# != 1 || ! -d $1 ]]; then
    echo "Usage: bash scripts/check-archive.sh EMPTY_OUTPUT_DIRECTORY" >&2
    exit 2
fi
output=$(cd -- "$1" && pwd)
contents=$(ls -A "$output")
if [[ -n $contents ]]; then
    echo "Output directory must be empty" >&2
    exit 2
fi

cd "$(dirname "${BASH_SOURCE[0]}")/.."
archive=mysql-schema-diff.tar.gz
git archive --format=tar.gz --prefix=mysql-schema-diff/ --output="$output/$archive" HEAD -- \
    SqlCompare.sh LICENSE README.md CHANGELOG.md SECURITY.md docs demo tests scripts

cd "$output"
if command -v sha256sum >/dev/null 2>&1; then
    checksum=(sha256sum)
else
    checksum=(shasum -a 256)
fi
"${checksum[@]}" "$archive" > "$archive.sha256"
"${checksum[@]}" -c "$archive.sha256"

scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
tar -xzf "$archive" -C "$scratch"
cd "$scratch/mysql-schema-diff"
./SqlCompare.sh --help > /dev/null
bash tests/test-sql-compare.sh
