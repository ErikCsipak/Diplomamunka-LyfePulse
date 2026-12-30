import pandas as pd

df = pd.read_csv("Loinc.csv", low_memory=False)

cbc_codes = [
    # Alap CBC
    "718-7",   # Hemoglobin
    "789-8",   # RBC
    "4544-3",  # Hematocrit
    "6690-2",  # WBC
    "777-3",   # Platelets
    "787-2",   # MCV
    "785-6",   # MCH
    "786-4",   # MCHC
    "788-0",   # RDW (%)
    "32623-1", # MPV
    # Differenciál-vérkép (%)
    "770-8",   # Neutrophils %
    "736-9",   # Lymphocytes %
    "5905-5",  # Monocytes %
    "713-8",   # Eosinophils %
    "706-2",   # Basophils %
    "17788-1", # LUC % (Large unstained cells/Leukocytes Auto)
    # Differenciál-vérkép abszolút (#/volume)
    "751-8",   # Neutrophils abs
    "731-0",   # Lymphocytes abs
    "742-7",   # Monocytes abs
    "711-2",   # Eosinophils abs
    "704-7",   # Basophils abs
    "17789-9", # LUC abs (Large unstained cells Auto)
    # Szorosan kapcsolódó hematológiai paraméterek
    "17849-1", # Reticulocytes/Erythrocytes Auto (%)
    "14196-0", # Reticulocytes abs
]

sub = df[(df["STATUS"] == "ACTIVE") & (df["LOINC_NUM"].isin(cbc_codes))].copy()
sub = sub.set_index("LOINC_NUM").reindex(cbc_codes).reset_index()

sub["display_name"] = sub["DisplayName"].fillna(sub["LONG_COMMON_NAME"])
sub["unit"] = sub["EXAMPLE_UCUM_UNITS"].fillna(sub["EXAMPLE_UNITS"])

out = sub.rename(columns={"LOINC_NUM": "loinc_code"})[
    ["loinc_code", "unit", "display_name"]
]

if out["display_name"].isna().any() or out["unit"].isna().any():
    missing = out[out["display_name"].isna() | out["unit"].isna()]["loinc_code"].tolist()
    raise ValueError(f"Hiányzó display_name vagy unit a következő kódoknál: {missing}")

out.to_csv("CBC_specs.csv", index=False)
print(f"Exportálva: {len(out)} sor -> CBC_specs.csv")