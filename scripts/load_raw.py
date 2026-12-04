"""Bronze layer: load the raw DataCo CSV into DuckDB as-is."""
from pathlib import Path

import duckdb
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
CSV_PATH = ROOT / "data" / "DataCoSupplyChainDataset.csv"
DB_PATH = ROOT / "supply_chain.duckdb"


def main():
    # The file is latin-1 encoded. pandas reads it reliably; DuckDB's CSV reader rejects some characters.
    df = pd.read_csv(CSV_PATH, encoding="latin-1")

    con = duckdb.connect(str(DB_PATH))
    con.register("raw_df", df)
    con.sql("CREATE OR REPLACE TABLE raw_orders AS SELECT * FROM raw_df")
    rows = con.sql("SELECT COUNT(*) FROM raw_orders").fetchall()[0][0]
    con.close()

    print(f"Loaded {rows:,} rows into raw_orders")


if __name__ == "__main__":
    main()