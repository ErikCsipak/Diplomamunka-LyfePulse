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
    "32207-3", # Platelet distribution width [Entitic volume]
    "32623-1" # Platelet [Entitic mean volume]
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