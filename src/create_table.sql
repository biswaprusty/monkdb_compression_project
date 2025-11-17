-- Create schema and table for CSV import. Adjust column types to match your CSV.
CREATE SCHEMA IF NOT EXISTS demo;
DROP TABLE IF EXISTS demo.big_csv;
CREATE TABLE demo.big_csv (
  id BIGINT,
  name TEXT,
  created_at TIMESTAMP,
  payload TEXT
);

-- Optional index for queries by timestamp:
CREATE INDEX IF NOT EXISTS idx_big_csv_created_at ON demo.big_csv(created_at);