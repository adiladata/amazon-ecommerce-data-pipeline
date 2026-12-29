"""Load the cleaned data into the database."""
import pandas as pd
from sqlalchemy import create_engine, inspect, text
from sqlalchemy.types import Date

TABLE = "amazon_sales"


def load(df: pd.DataFrame, database_url: str) -> int:
    engine = create_engine(database_url)
    # One transaction: if the insert fails, the old data stays
    with engine.begin() as conn:
        # Empty the table instead of replacing it, so views on it survive reruns
        if inspect(conn).has_table(TABLE):
            conn.execute(text(f"DELETE FROM {TABLE}"))
        df.to_sql(
            TABLE, conn, if_exists="append", index=False,
            dtype={"date": Date()}, chunksize=5000,
        )
        return conn.execute(text(f"SELECT COUNT(*) FROM {TABLE}")).scalar_one()
