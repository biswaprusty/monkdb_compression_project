#!/usr/bin/env bash
set -euo pipefail

# Usage: ./scripts/compress.sh [csv_path]
CSV_PATH=${1:-"../data/test_big.csv"}

if [ ! -f "$CSV_PATH" ]; then
  echo "CSV not found: $CSV_PATH"
  exit 1
fi

echo "Compressing $CSV_PATH -> ${CSV_PATH}.gz and ${CSV_PATH}.zst"
gzip -kf "$CSV_PATH"         # keep original, create .gz
zstd -q -k "$CSV_PATH"       # keep original, create .zst

ls -lh "${CSV_PATH}"* | sed -n '1,3p'