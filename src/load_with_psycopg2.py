#!/usr/bin/env python3
"""
Streaming loader using psycopg2 COPY FROM STDIN.
Usage:
  export MONKDB_HOST=...
  python3 src/load_with_psycopg2.py path/to/test_big.csv.zst
"""
import os
import sys
import time
import subprocess
import psycopg2

MONKDB_HOST = os.getenv('MONKDB_HOST', '127.0.0.1')
MONKDB_PORT = os.getenv('MONKDB_PORT', '5432')
MONKDB_DB = os.getenv('MONKDB_DB', 'monkdb')
MONKDB_USER = os.getenv('MONKDB_USER', 'admin')
MONKDB_PASS = os.getenv('MONKDB_PASS', 'changeme')

FILE = sys.argv[1] if len(sys.argv) > 1 else '../data/test_big.csv.zst'

conn = psycopg2.connect(host=MONKDB_HOST, port=MONKDB_PORT, dbname=MONKDB_DB,
                        user=MONKDB_USER, password=MONKDB_PASS)
cur = conn.cursor()
start = time.time()

# Decompress stream if needed
if FILE.endswith('.zst'):
    p = subprocess.Popen(['zstd', '-d', '-c', FILE], stdout=subprocess.PIPE)
elif FILE.endswith('.gz'):
    p = subprocess.Popen(['gunzip', '-c', FILE], stdout=subprocess.PIPE)
else:
    p = open(FILE, 'rb')

try:
    cur.copy_expert("COPY demo.big_csv FROM STDIN WITH (FORMAT csv, HEADER true)", p.stdout)
    conn.commit()
finally:
    if hasattr(p, 'stdout'):
        p.stdout.close()
    if hasattr(p, 'wait'):
        p.wait()
    cur.close()
    conn.close()

end = time.time()
print(f"Elapsed: {end-start:.2f}s")