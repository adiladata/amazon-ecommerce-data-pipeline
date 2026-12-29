"""Clean the raw data (same rules as notebook 02)."""
import pandas as pd


def transform(raw: pd.DataFrame) -> pd.DataFrame:
    df = raw.copy()
    df.columns = (
        df.columns.str.strip().str.lower().str.replace(" ", "_").str.replace("-", "_")
    )
    df = df.drop(columns=["unnamed:_22", "index"], errors="ignore")

    df["date"] = pd.to_datetime(df["date"], format="%m-%d-%y")
    df["ship_postal_code"] = df["ship_postal_code"].astype("Int64").astype("string")

    for col in ["ship_state", "ship_city"]:
        df[col] = df[col].str.strip().str.title()

    # fix inconsistent state names
    df["ship_state"] = df["ship_state"].replace(
        {
            "Apo": "Unknown",
            "Ar": "Arunachal Pradesh",
            "New Delhi": "Delhi",
            "Nl": "Nagaland",
            "Orissa": "Odisha",
            "Pb": "Punjab",
            "Pondicherry": "Puducherry",
            "Punjab/Mohali/Zirakpur": "Punjab",
            "Rajshthan": "Rajasthan",
            "Rajsthan": "Rajasthan",
            "Rj": "Rajasthan",
        }
    )

    df = df.fillna(
        {
            "promotion_ids": "No Promotion",
            "fulfilled_by": "Merchant",
            "currency": "INR",
            "ship_country": "IN",
            "ship_state": "Unknown",
            "ship_city": "Unknown",
            "ship_postal_code": "Unknown",
            "courier_status": "No Courier Status",
        }
    )

    # Missing amounts stay empty on purpose; the flag records why
    df["amount_status"] = "Available"
    df.loc[df["amount"].isna(), "amount_status"] = "Missing"
    df.loc[df["amount"] == 0, "amount_status"] = "Zero Amount"
    return df
