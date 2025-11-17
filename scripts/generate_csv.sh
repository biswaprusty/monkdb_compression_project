#!/usr/bin/env bash
set -euo pipefail

# Usage: ./scripts/generate_csv.sh [target_data_dir]
OUT_DIR=${1:-../data}
OUT_FILE="$OUT_DIR/test_big.csv"
HEADER="id,name,created_at,payload"

mkdir -p "$OUT_DIR"
echo "$HEADER" > "$OUT_FILE"

# Target ~250 MB by default
TARGET_BYTES=$((250 * 1024 * 1024))
COUNT=0

echo "Generating CSV to reach approximately $TARGET_BYTES bytes..."
while [ $(stat -c%s "$OUT_FILE") -lt $TARGET_BYTES ]; do
  COUNT=$((COUNT+1))
  PAYLOAD="Lorem ipsum dolor sit amet. Row $COUNT. Repeated text to increase size."
  printf "%d,John Doe,2025-11-17 %02d:00:00,%s\n" "$COUNT" $((COUNT%24)) "$PAYLOAD" >> "$OUT_FILE"
  if (( COUNT % 10000 == 0 )); then
    echo "Generated $COUNT rows; current size: $(stat -c%s "$OUT_FILE") bytes"
  fi
done

ls -lh "$OUT_FILE"
echo "Done. Generated $OUT_FILE"
