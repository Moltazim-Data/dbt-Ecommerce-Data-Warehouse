"""Generates raw exports of a fictional Vienna online shop ("Donaumarkt", home & living, Shopify).
The exports are messy on purpose, like real ones: duplicate order rows, decimal commas, mixed status
spelling, countries written in different ways, UTC timestamps, opt-in as yes/1/true.
Output: seeds/raw_*.csv  (loaded by `dbt seed`)
"""
import pathlib

import numpy as np
import pandas as pd

ROOT = pathlib.Path(__file__).resolve().parents[1]
rng = np.random.default_rng(7)
OUT = ROOT / "seeds"

# products
cats = {"Kitchen": (8, 60), "Textiles": (12, 90), "Decor": (6, 70), "Lighting": (25, 180), "Storage": (10, 80)}
prods = []
for i in range(60):
    c = list(cats)[i % 5]
    price = round(float(rng.uniform(*cats[c])), 2)
    prods.append({"sku": f"DM-{1000 + i}", "product_name": f"{c} item {i + 1}", "category": c,
                  "list_price": str(price).replace(".", ","), "unit_cost": round(price * float(rng.uniform(.35, .6)), 2)})
products = pd.DataFrame(prods)

# customers
n_c = 3000
created = pd.Timestamp("2025-01-01") + pd.to_timedelta(rng.integers(0, 668, n_c), unit="D")
country = rng.choice(["AT", "Austria", "Österreich", "DE", "Germany", "CH"], n_c, p=[.4, .15, .1, .2, .1, .05])
customers = pd.DataFrame({
    "customer_id": np.arange(1, n_c + 1),
    "email": [f"{'Kunde' if i % 3 == 0 else 'kunde'}{i}@mail.example " if i % 7 == 0 else f"kunde{i}@mail.example" for i in range(1, n_c + 1)],
    "first_name": rng.choice(["Anna", "Lukas", "Sarah", "David", "Laura", "Felix", "Lena", "Jonas", "Ali", "Mia"], n_c),
    "city": rng.choice(["Wien", "Graz", "Linz", "Salzburg", "München", "Berlin", "Zürich"], n_c),
    "country": country,
    "created_at": created.strftime("%Y-%m-%d"),
    "marketing_opt_in": rng.choice(["yes", "1", "true", "no", "0", ""], n_c, p=[.25, .15, .15, .2, .15, .1]),
})

# orders
orders, items = [], []
oid = 50000
channels = ["meta", "google", "tiktok", "organic", "email", ""]
for _, cu in customers.iterrows():
    n_orders = rng.choice([1, 1, 1, 2, 2, 3, 4, 6])
    t = pd.Timestamp(cu.created_at) + pd.Timedelta(hours=int(rng.integers(1, 72)))
    for k in range(n_orders):
        if t > pd.Timestamp("2026-10-31 23:00"):
            break
        oid += 1
        status = rng.choice(["paid", "PAID", "Paid", "refunded", "cancelled"], p=[.6, .15, .1, .1, .05])
        src = rng.choice(channels, p=[.3, .25, .12, .18, .1, .05]) if k == 0 else rng.choice(channels, p=[.1, .15, .05, .3, .35, .05])
        orders.append({"order_id": oid, "customer_id": cu.customer_id, "created_at": t.strftime("%Y-%m-%dT%H:%M:%SZ"),
                       "status": status, "utm_source": src, "shipping_fee": "4,90" if rng.random() < .6 else "0,00",
                       "discount_code": rng.choice(["", "", "", "WELCOME10", "BLACKFRIDAY"])})
        for _ in range(int(rng.integers(1, 5))):
            p = products.iloc[int(rng.integers(0, len(products)))]
            items.append({"order_id": oid, "sku": p.sku, "quantity": int(rng.choice([1, 1, 1, 2, 3])),
                          "unit_price": p.list_price})
        t += pd.Timedelta(days=int(rng.gamma(2, 45)) + 1)
orders = pd.DataFrame(orders)
dups = orders.sample(frac=0.02, random_state=1)             # export issue: duplicated rows
orders = pd.concat([orders, dups]).sort_values("order_id")

# ad spend
days = pd.date_range("2025-01-01", "2026-10-31")
spend = []
for d in days:
    season = 1.8 if d.month in (11, 12) else 1.0
    for ch, base in [("Meta", 120), ("Google", 90), ("TikTok", 45)]:
        s = round(base * season * float(rng.uniform(.7, 1.3)), 2)
        imp = int(s * rng.uniform(80, 140))
        spend.append({"date": d.strftime("%d.%m.%Y"), "channel": ch, "spend_eur": str(s).replace(".", ","),
                      "impressions": imp, "clicks": int(imp * rng.uniform(.008, .025))})

OUT.mkdir(exist_ok=True)
products.to_csv(OUT / "raw_products.csv", index=False)
customers.to_csv(OUT / "raw_customers.csv", index=False)
orders.to_csv(OUT / "raw_orders.csv", index=False)
pd.DataFrame(items).to_csv(OUT / "raw_order_items.csv", index=False)
pd.DataFrame(spend).to_csv(OUT / "raw_ad_spend.csv", index=False)
print(f"customers {len(customers)}, orders {len(orders)} (incl. {len(dups)} duplicates), items {len(items)}, ad rows {len(spend)}")
