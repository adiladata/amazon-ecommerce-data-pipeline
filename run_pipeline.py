"""Run extract, transform and load: python run_pipeline.py"""
import logging
import os
from pathlib import Path

from dotenv import load_dotenv

from etl.extract import extract
from etl.load import load
from etl.transform import transform

ROOT = Path(__file__).parent
RAW_FILE = ROOT / "data" / "raw" / "Amazon Sale Report.csv"

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("pipeline")


def main() -> None:
    load_dotenv(ROOT / ".env")
    database_url = os.environ.get("DATABASE_URL")
    if not database_url:
        raise SystemExit("DATABASE_URL is not set. Copy .env.example to .env and edit it.")

    raw = extract(RAW_FILE)
    log.info("Extracted %d rows", len(raw))
    clean = transform(raw)
    if len(clean) != len(raw):
        raise ValueError("Row count changed during transform")
    log.info("Transformed %d rows", len(clean))
    log.info("Loaded. Table now has %d rows", load(clean, database_url))


if __name__ == "__main__":
    main()
