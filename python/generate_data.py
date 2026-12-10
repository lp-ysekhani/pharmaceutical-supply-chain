import pandas as pd
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent

RAW_DIR = BASE_DIR / "data" / "raw"

RAW_DIR.mkdir(parents = True, exist_ok=True)

manufacturers = {
    "manufacturer_id": ["M001", "M002", "M003", "M004", "M005"],
    "manufacturer_name": [
        "MedLife Pharma",
        "HealthCure Labs",
        "GlobalMed Ltd",
        "BioHealth Pharma",
        "MediCare Industries"
    ],
    "country": [
        "India", "India", "Germany", "USA", "India"
    ],
    "contact_email": [
        "contact@medlife.example",
        "info@healthcure.example",
        "support@globalmed.example",
        "contact@biohealth.example",
        "info@medicare.example"
    ],
    "created_at": [
        "2026-01-01 10:00:00",
        "2026-01-02 10:00:00",
        "2026-01-03 10:00:00",
        "2026-01-04 10:00:00",
        "2026-01-05 10:00:00"
    ]
}

df = pd.DataFrame(manufacturers)
df.to_csv(RAW_DIR / "manufacturers.csv", index=False)

print("Manufacturers dataset generated successfully")
print(df)

medicines = {
    "medicine_id": [
        "MED101", "MED102", "MED103",
        "MED104", "MED105", "MED106"
    ],
    "medicine_name": [
        "Paracetamol",
        "Amoxicillin",
        "Ibuprofen",
        "Cetirizine",
        "Metformin",
        "Omeprazole"
    ],
    "manufacturer_id": [
        "M001", "M001", "M002",
        "M003", "M004", "M005"
    ],
    "category": [
        "Analgesic",
        "Antibiotic",
        "Analgesic",
        "Antihistamine",
        "Antidiabetic",
        "Antacid"
    ],
    "unit_price": [
        50, 120, 80, 45, 95, 110
    ],
    "created_at": [
        "2026-01-01 10:00:00",
        "2026-01-02 10:00:00",
        "2026-01-03 10:00:00",
        "2026-01-04 10:00:00",
        "2026-01-05 10:00:00",
        "2026-01-06 10:00:00"
    ]
}

medicines_df = pd.DataFrame(medicines)
medicines_df.to_csv(RAW_DIR / "medicines.csv", index = False)

print("Medicines dataset generated sucessfully")
print(df)

batches = {
    "batch_id": [
        "B101", "B102", "B103", "B104",
        "B105", "B106", "B107"
    ],
    "medicine_id": [
        "MED101", "MED101", "MED102", "MED103",
        "MED104", "MED105", "MED106"
    ],
    "manufacturing_date": [
        "2026-01-10", "2026-02-15", "2026-03-20",
        "2026-04-10", "2026-05-05", "2026-06-12",
        "2026-07-01"
    ],
    "expiry_date": [
        "2028-01-10", "2028-02-15", "2028-03-20",
        "2028-04-10", "2028-05-05", "2028-06-12",
        "2028-07-01"
    ],
    "quantity_manufactured": [
        10000, 15000, 8000, 12000,
        9000, 11000, 7000
    ],
    "created_at": [
        "2026-01-10 10:00:00",
        "2026-02-15 10:00:00",
        "2026-03-20 10:00:00",
        "2026-04-10 10:00:00",
        "2026-05-05 10:00:00",
        "2026-06-12 10:00:00",
        "2026-07-01 10:00:00"
    ]
}

batches_df = pd.DataFrame(batches)
batches_df.to_csv(RAW_DIR / "batches.csv", index = False)

print("Batches Dataset generated sucessfully")
print(df)

locations = {
    "location_id": [
        "L001", "L002", "L003", "L004",
        "L005", "L006", "L007", "L008"
    ],
    "location_name": [
        "Central Warehouse",
        "Regional Warehouse",
        "City Hospital",
        "HealthPlus Pharmacy",
        "Apollo Hospital",
        "MedCare Pharmacy",
        "North Warehouse",
        "Sunrise Hospital"
    ],
    "location_type": [
        "Warehouse",
        "Warehouse",
        "Hospital",
        "Pharmacy",
        "Hospital",
        "Pharmacy",
        "Warehouse",
        "Hospital"
    ],
    "city": [
        "Mumbai", "Pune", "Mumbai", "Pune",
        "Delhi", "Ahmedabad", "Delhi", "Bengaluru"
    ],
    "state": [
        "Maharashtra", "Maharashtra",
        "Maharashtra", "Maharashtra",
        "Delhi", "Gujarat",
        "Delhi", "Karnataka"
    ],
    "country": ["India"] * 8,
    "created_at": ["2026-01-01 10:00:00"] * 8
}

locations_df = pd.DataFrame(locations)
locations_df.to_csv(RAW_DIR / "locations.csv", index = False)

print("Location Dataset generated sucessfully")
print(df)

shipments = {
    "shipment_id": [
        "S101", "S102", "S103", "S104",
        "S105", "S106", "S107", "S108"
    ],
    "batch_id": [
        "B101", "B101", "B102", "B103",
        "B104", "B105", "B106", "B107"
    ],
    "source_location_id": [
        "L001", "L001", "L002", "L007",
        "L001", "L002", "L007", "L001"
    ],
    "destination_location_id": [
        "L003", "L004", "L005", "L006",
        "L002", "L008", "L005", "L004"
    ],
    "quantity_shipped": [
        2000, 1500, 3000, 1000,
        2500, 1200, 1800, 900
    ],
    "shipment_date": [
        "2026-08-01", "2026-08-02",
        "2026-08-03", "2026-08-04",
        "2026-08-05", "2026-08-06",
        "2026-08-07", "2026-08-08"
    ],
    "shipment_status": [
        "Delivered", "Delivered",
        "Delivered", "Shipped",
        "Delivered", "Delivered",
        "Shipped", "Delivered"
    ],
    "created_at": [
        "2026-08-01 10:00:00",
        "2026-08-02 10:00:00",
        "2026-08-03 10:00:00",
        "2026-08-04 10:00:00",
        "2026-08-05 10:00:00",
        "2026-08-06 10:00:00",
        "2026-08-07 10:00:00",
        "2026-08-08 10:00:00"
    ]
}

shipments_df = pd.DataFrame(shipments)
shipments_df.to_csv(RAW_DIR / "shipments.csv" , index=False)

print("Shipments dataset generated sucessfully")
print(df)

inventory = {
    "inventory_id": [
        "I101", "I102", "I103", "I104", "I105",
        "I106", "I107", "I108", "I109", "I110"
    ],
    "batch_id": [
        "B101", "B101", "B101", "B102", "B102",
        "B103", "B104", "B105", "B106", "B107"
    ],
    "location_id": [
        "L001", "L003", "L004", "L002", "L005",
        "L007", "L001", "L002", "L007", "L001"
    ],
    "quantity_available": [
        4000, 2000, 1500, 5000, 3000,
        4000, 6000, 3000, 5000, 3500
    ],
    "last_updated": [
        "2026-08-10 10:00:00"
    ] * 10
}

inventory_df = pd.DataFrame(inventory)
inventory_df.to_csv(RAW_DIR / "inventory.csv", index=False)

print("Inventory dataset generated sucessfully")
print(df)

recalls = {
    "recall_id": [
        "R101", "R102", "R103"
    ],
    "batch_id": [
        "B101", "B103", "B105"
    ],
    "recall_date": [
        "2026-09-01",
        "2026-09-05",
        "2026-09-10"
    ],
    "recall_reason": [
        "Contamination detected",
        "Incorrect labeling",
        "Packaging defect"
    ],
    "recall_severity": [
        "Critical", "Medium", "Low"
    ],
    "recall_status": [
        "Active", "Completed", "Active"
    ],
    "created_at": [
        "2026-09-01 10:00:00",
        "2026-09-05 10:00:00",
        "2026-09-10 10:00:00"
    ]
}

recalls_df = pd.DataFrame(recalls)
recalls_df.to_csv(RAW_DIR / "recalls.csv", index=False)

print("Recalls dataset generated sucessfully")
print(df)