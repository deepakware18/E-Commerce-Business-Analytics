from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
orders = pd.read_csv(ROOT / "data/raw/orders_raw.csv", parse_dates=["order_date"])
orders["payment_method"] = orders["payment_method"].fillna("Unknown")
orders["shipping_days"] = orders.groupby("shipping_mode")["shipping_days"].transform(
    lambda s: s.fillna(s.median())
).astype(int)
orders = orders.drop_duplicates(subset=["order_id"])
orders["order_month"] = orders["order_date"].dt.to_period("M").astype(str)
out = ROOT / "data/processed"
out.mkdir(parents=True, exist_ok=True)
orders.to_csv(out / "orders_clean.csv", index=False)
print(f"Saved {len(orders):,} cleaned orders to {out}")
