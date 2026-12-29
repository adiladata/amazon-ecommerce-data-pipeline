"""Read the raw Amazon sales CSV."""
from pathlib import Path

import pandas as pd


def extract(path: Path) -> pd.DataFrame:
    return pd.read_csv(path, low_memory=False)
