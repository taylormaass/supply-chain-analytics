"""Export gold-layer tables from DuckDB to Parquet files for Power BI."""
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
DB_PATH = ROOT / "supply_chain.duckdb"
OUT_DIR = ROOT / "powerbi" / "data"

TABLES = [
    "fact_order_lines",
    "dim_date",
    "dim_customer",
    "dim_product",
    "dim_geography",
    "dim_shipping_mode",
]


def main():
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(str(DB_PATH), read_only=True)

    for table in TABLES:
        out_path = OUT_DIR / f"{table}.parquet"
        con.sql(f"COPY {table} TO '{out_path.as_posix()}' (FORMAT parquet)")
        rows = con.sql(f"SELECT COUNT(*) FROM {table}").fetchall()[0][0]
        print(f"Exported {table}: {rows:,} rows")

    con.close()


if __name__ == "__main__":
    main()