#!/usr/bin/env bash
set -euo pipefail

# Usage: ./src/load_with_copy.sh <file>
FILE=${1:-../data/test_big.csv.zst}

# Ensure environment variables are set (source .env first)
PSQL_CONN=${PSQL_CONN:-"host=$MONKDB_HOST port=$MONKDB_PORT dbname=$MONKDB_DB user=$MONKDB_USER password=$MONKDB_PASS"}

echo "Loading $FILE into MonkDB via streaming decompression..."
START=$(date +%s)

case "$FILE" in
  *.gz)
    gunzip -c "$FILE" | pv | psql "$PSQL_CONN" -c "COPY demo.big_csv FROM STDIN WITH (FORMAT csv, HEADER true)";;
  *.zst)
    zstd -d -c "$FILE" | pv | psql "$PSQL_CONN" -c "COPY demo.big_csv FROM STDIN WITH (FORMAT csv, HEADER true)";;
  *)
    pv "$FILE" | psql "$PSQL_CONN" -c "COPY demo.big_csv FROM STDIN WITH (FORMAT csv, HEADER true)";;
esac

END=$(date +%s)
echo "Elapsed seconds: $((END-START))"

# Report DB sizes (Postgres-compatible functions)
psql "$PSQL_CONN" -c "SELECT pg_database_size('$MONKDB_DB') AS db_bytes;"
psql "$PSQL_CONN" -c "SELECT pg_total_relation_size('demo.big_csv') AS table_bytes;"