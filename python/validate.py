import pandas as pd
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
RAW_DIR = BASE_DIR / "data" / "raw"

datasets = [
    "manufacturers",
    "medicines",
    "batches",
    "locations",
    "shipments",
    "inventory",
    "recalls"
]

dataframes = {}

for dataset in datasets:
    file_path = RAW_DIR / f"{dataset}.csv"
    df = pd.read_csv(file_path)

    dataframes[dataset] = df
    print(f"{dataset} : {len(df)} records loaded")

#dataframes["medicines"].loc[0, "manufacturer_id"] = None

for dataset_name, df in dataframes.items():
    missing_values = df.isnull().sum()
    missing_columns = missing_values[missing_values > 0]

    if not missing_columns.empty:
        print(f"\nMissing values found in {dataset_name}:")
        print(missing_columns)
    else:
        print(f"{dataset_name}: No missing values found")

for dataset_name, df in dataframes.items():
    duplicate_rows = df[df.duplicated()]

    if not duplicate_rows.empty:
        print(f"\n Duplicate rows found in {dataset_name}:")
        print(duplicate_rows)
    else:
        print(f"{dataset_name}: No dupliacte rows found")


primary_keys = {
    "manufacturers" : "manufacturer_id",
    "medicines" : "medicine_id",
    "batches" : "batch_id",
    "locations" : "location_id",
    "shipments" : "shipment_id",
    "inventory" : "inventory_id",
    "recalls" : "recall_id"
}

# dataframes["manufacturers"] = pd.concat(
#     [
#         dataframes["manufacturers"],
#         dataframes["manufacturers"].iloc[[0]]
#     ],
#     ignore_index=True
# )

for dataset_name, df in dataframes.items():
    primary_key = primary_keys[dataset_name]

    duplicate_keys = df[df.duplicated(subset = [primary_key], keep = False)]

    if not duplicate_keys.empty:
        print(f"\n Duplicate primary keys in {dataset_name}")
        print(duplicate_keys)

    else:
        print(f"{dataset_name} : No duplicate primary keys")


foreign_keys = {
    "medicines": [
        ("manufacturer_id", "manufacturers", "manufacturer_id")
    ],

    "batches": [
        ("medicine_id", "medicines", "medicine_id")
    ],

    "shipments": [
        ("batch_id", "batches", "batch_id"),
        ("source_location_id", "locations", "location_id"),
        ("destination_location_id", "locations", "location_id")
    ],

    "inventory": [
        ("batch_id", "batches", "batch_id"),
        ("location_id", "locations", "location_id")
    ],

    "recalls": [
        ("batch_id", "batches", "batch_id")
    ]
}

#dataframes["medicines"].loc[0, "manufacturer_id"] = "M999"

for dataset_name, relationships in foreign_keys.items():
    df = dataframes[dataset_name]

    for foreign_key, parent_dataset, parent_key in relationships:
        parent_df = dataframes[parent_dataset]

        invalid_records = df[~df[foreign_key].isin(parent_df[parent_key])]

        if not invalid_records.empty:
            print(f"\n Invalid foreign keys found in:" f"{dataset_name}.{foreign_key}")
            print(invalid_records)
        else:
            print(f"{dataset_name}.{foreign_key}" f"All foreign keys are valid")


# dataframes["batches"].loc[0, "quantity_manufactured"] = -500
# dataframes["inventory"].loc[0, "quantity_available"] = -100
# dataframes["recalls"].loc[0, "recall_severity"] = "Unknown"

batches_df = dataframes["batches"]
invalid_quantities = batches_df[batches_df["quantity_manufactured"] <= 0]

if not invalid_quantities.empty:
    print("Invalid batch quantities:")
    print(invalid_quantities)
else:
    print("Batch quantities are valid")


batches_df["manufacturing_date"] = pd.to_datetime(batches_df["manufacturing_date"], errors="coerce")
batches_df["expiry_date"] = pd.to_datetime(batches_df["expiry_date"], errors="coerce")

invalid_dates = batches_df[batches_df["manufacturing_date"].isna() | batches_df["expiry_date"].isna() | (batches_df["expiry_date"] <= batches_df["manufacturing_date"])]

if not invalid_dates.empty:
    print("\n Invalid manufacturing or expiry dates:")
    print(invalid_dates)
else:
    ("Batch dates are valid")


medicines_df = dataframes["medicines"]
invalid_prices = medicines_df[medicines_df["unit_price"] <= 0]

if not invalid_prices.empty:
    print("\n Invalid medicine prices:")
    print(invalid_prices)
else:
    print("Prices are valid")


shipments_df = dataframes["shipments"]
invalid_shipments = shipments_df[(shipments_df["quantity_shipped"] <= 0) | (shipments_df["source_location_id"] == shipments_df["destination_location_id"])]

if not invalid_shipments.empty:
    print("\n Invalid shipmets:")
    print(invalid_shipments)
else:
    print("Shipments are valid")


inventory_df = dataframes["inventory"]
invalid_inventory = inventory_df[inventory_df["quantity_available"] < 0]

if not invalid_inventory.empty:
    print("\nInvalid inventory")
    print(invalid_inventory)
else:
    print("Inventory are valid")


recalls_df = dataframes["recalls"]
valid_severity = ["Critical", "High", "Medium", "Low"]
valid_status = ["Active", "Completed", "Cancelled"]

invalid_recalls = recalls_df[~recalls_df["recall_severity"].isin(valid_severity)|~recalls_df["recall_status"].isin(valid_status)]

if not invalid_recalls.empty:
    print("\n Invalid Recalls")
    print(invalid_recalls)
else:
    print("Recalls are valid")




