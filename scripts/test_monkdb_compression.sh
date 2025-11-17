#!/usr/bin/env bash
set -euo pipefail

# Source .env if present
if [ -f .env ]; then
  set -o allexport
  source .env
  set +o allexport
fi

HOST=${MONKDB_HOST:-127.0.0.1}
PORT=${MONKDB_PORT:-5432}
DB=${MONKDB_DB:-monkdb}
USER=${MONKDB_USER:-admin}
PASS=${MONKDB_PASS:-changeme}

export PSQL_CONN="host=$HOST port=$PORT dbname=$DB user=$USER password=$PASS"

mkdir -p results

echo "1) Show original and compressed sizes"
ls -lh data/test_big.csv* || true

echo "2) Create table"
psql "$PSQL_CONN" -f src/create_table.sql

echo "3) Load via streaming decompression (zstd)"
START=$(date +%s)
./src/load_with_copy.sh data/test_big.csv.zst
END=$(date +%s)
echo "Total elapsed: $((END-START))s"

# Save DB size results
psql "$PSQL_CONN" -c "SELECT pg_database_size('$DB') AS db_bytes;" > results/db_size.txt
psql "$PSQL_CONN" -c "SELECT pg_total_relation_size('demo.big_csv') AS table_bytes;" >> results/db_size.txt

echo "DB size results:"
cat results/db_size.txt