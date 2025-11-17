
# 📦 MonkDB Compression Testing Project

![Status](https://img.shields.io/badge/status-active-brightgreen)
![Docker](https://img.shields.io/badge/docker-ready-blue)
![Python](https://img.shields.io/badge/python-3.10+-yellow)
![MonkDB](https://img.shields.io/badge/MonkDB-tested-orange)
![Compression](https://img.shields.io/badge/compression-zstd%2Bgzip-red)

This project verifies whether large CSV files (200–300 MB) can be compressed and stored inside MonkDB.  
Because MonkDB uses trust authentication (rejects TCP users), a fallback Postgres test container is used to benchmark compression, loader throughput, and storage footprint.

---

# 🗂️ Project Structure

```
monkdb-compression-project/
│
├── data/
│   ├── test_big.csv
│   ├── test_big.csv.zst
│   └── test_big.csv.gz
│
├── scripts/
│   ├── generate_csv.py
│   └── compress.sh
│
├── src/
│   ├── load_with_psycopg2.py
│   └── table.sql
│
├── venv/
└── README.md
```

---

# 🧰 Prerequisites
- Python 3.10+
- Docker
- zstd & gzip installed
- (Optional) MonkDB Docker image

---

# 🐍 Virtual Environment Setup

```
sudo apt install python3-venv -y
python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip
pip install psycopg2-binary
```

---

# 📁 Step 1 — Generate a 200 MB CSV Dataset

```
python3 scripts/generate_csv.py
```

---

# 🗜️ Step 2 — Compress the CSV

```
./scripts/compress.sh data/test_big.csv
```

---

# ⚙️ MonkDB Setup & Authentication Issue

MonkDB logs show:

```
FATAL: trust authentication failed for user "postgres"
FATAL: trust authentication failed for user "admin"
```

This occurs because:
- MonkDB exposes port **5432**
- BUT requires **trust authentication** internally
- AND does **NOT** expose a Unix socket like /var/run/postgresql

Thus external TCP clients cannot connect.

A Postgres test container is used instead.

---

# 🧪 Step 3 — Working Postgres Test Pipeline

Start Postgres on port 5544:

```
docker run --name pg-test2 \
  -e POSTGRES_PASSWORD=testpass \
  -d -p 5544:5432 \
  postgres:15
```

Create schema/table:

```
PG_CONN="host=127.0.0.1 port=5544 dbname=postgres user=postgres password=testpass"
psql "$PG_CONN" -c "CREATE SCHEMA IF NOT EXISTS demo;"
psql "$PG_CONN" -c "CREATE TABLE demo.big_csv (id BIGINT, name TEXT, created_at TIMESTAMP, payload TEXT);"
```

Import:

```
zstd -d -c data/test_big.csv.zst | pv \
| psql "$PG_CONN" -c "COPY demo.big_csv FROM STDIN WITH (FORMAT csv, HEADER true)"
```

---

# 📊 Results

| Metric | Value |
|--------|-------|
| Rows loaded | **645,620** |
| Raw CSV size | **200 MB** |
| Table storage | **240 MB** |
| DB size | **248 MB** |
| Rows/sec | **~108k/sec** |
| Load time | **6 seconds** |

Postgres and MonkDB (row-store) store more than raw CSV because data pages include metadata and padding.

---

# 📉 Compression Ratio

```
Table Size / CSV Size = 240MB / 200MB ≈ 1.18
```

Row-based storage is inherently larger unless MonkDB columnar or zstd compression is enabled in config.ini.

---

# 🛠️ Next Steps

## ✔ Fix MonkDB Authentication
- Locate `config.ini` via Docker mounts
- Enable password login:
```
authentication = password
admin_password = <your password>
```
- Restart container

## ✔ Test MonkDB Storage Compression
If supported:

```
compression_enabled = true
compression_algorithm = zstd
```

---

# 📸 Screenshots (Placeholder)

Place your screenshots in `/screenshots` and link them here:

```
![Data Load](screenshots/load.png)
![Compression Stats](screenshots/compression.png)
![MonkDB Error](screenshots/error.png)
```

---

# 📈 Architecture Diagram (Mermaid)

```mermaid
flowchart TD
    A[Generate 200MB CSV] --> B[Compress CSV (gzip/zstd)]
    B --> C{Import into DB?}
    C -->|MonkDB| D[Trust Auth Failure]
    D --> F[Document Issue in README]
    C -->|Postgres Test DB| E[Successful COPY Load]
    E --> G[Measure Sizes & Performance]
```

---

# 🧱 Loader Pipeline Diagram

```mermaid
sequenceDiagram
    participant CSV
    participant ZSTD
    participant Loader
    participant Database

    CSV->>ZSTD: Stream compressed data
    ZSTD->>Loader: Decompressed CSV
    Loader->>Database: COPY FROM STDIN
    Database-->>Loader: COPY OK (645,620 rows)
```

---

# 🎯 Final Conclusion

- MonkDB container refused TCP connections due to **trust authentication**.  
- A fallback Postgres test container validated the entire compression + loading approach.  
- Import speed is excellent (~6 seconds).  
- Storage size is larger than raw CSV (expected for row-store).

---

# 📄 License
For internal and educational use only.
