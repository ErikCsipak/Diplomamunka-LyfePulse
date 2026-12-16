# Data Normalization

Data normalization is the process of organizing the data in a database to minimize redundancy and dependency. 
It involves structuring the data in such a way that it can be easily accessed and managed.

## Base form

Derived directly from [ER.drawio](ER.drawio).

```text
ROLE(_role_name_, description)
has(_role_name_, _hc_id_)
USER(_hc_id_, first_name, last_name, date_of_birth, gender, email, height, weight)
isa(_medical_license_id_, _hc_id_)
DOCTOR(_medical_license_id_ (UNIQUE))
has(_report_id_, _hc_id_)
has_patient(_hc_id_, _medical_license_id_, status, requested_at, responded_at)
requests(_hc_id_, _medical_license_id_)
DOCTOR_REGISTRATION (_medical_license_id_, status, reviewed_by_hc_id, requested_at, responded_at)
DIAGNOSTIC_REPORT(_report_id_, status, effective_at, uploaded_at, category, conclusion, code (CBC only))
has(_observation_id_, _report_id_)
OBSERVATION_SPEC(_loinc_code_, reference_range_low, reference_range_high, unit)
has(_observation_id_, _loinc_code_)
OBSERVATION (_observation_id_, loinc_code, value)   
```

## 1st Normal Form (1NF)

- Every table has a primary key (PK).
- All attributes are atomic (indivisible) values — meaning there are no repeating groups, lists, or nested records within a single cell.

```text
ROLE(_role_name_, description)
USER(_hc_id_, first_name, last_name, date_of_birth, gender, email, height, weight, ROLE.role_name (FK → ROLE))
DOCTOR(_USER.hc_id_ (PK, FK → USER), _medical_license_id_ (UNIQUE))
DOCTOR_PATIENT(_patient_hc_id_ (PK, FK -> USER), _doctor_medical_license_id_ (PK, FK -> DOCTOR), status, requested_at, responded_at)
DOCTOR_REGISTRATION (_DOCTOR.medical_license_id_ (FK -> DOCTOR), status, reviewed_by_hc_id (FK -> USER), requested_at, responded_at)
DIAGNOSTIC_REPORT(_report_id_, _hc_id_ (FK → USER), status, effective_at, uploaded_at, category, conclusion, code (CBC only))
OBSERVATION_SPEC(_loinc_code_, reference_range_low, reference_range_high, unit)
OBSERVATION (_observation_id_, report_id (FK → DIAGNOSTIC_REPORT), loinc_code (FK → OBSERVATION_SPEC), value)   
```

## 2nd Normal Form (2NF)

- Already in 1NF, and
- No partial key dependencies — meaning that all non-key attributes are fully functionally dependent on the entire primary key, not just part of it.

*Our 1NF structure already satisfies the 2NF requirements.*

## 3rd Normal Form (3NF)

- Already in 2NF, and
- No transitive dependencies — meaning that no non-key attribute depends on another non-key attribute ($PK \rightarrow A \rightarrow B$ chains are not allowed).

*Our 2NF structure already satisfies the 3NF requirements.*

## BCNF

- A relation is in BCNF if for every non-trivial functional dependency ($X \rightarrow Y$), $X$ is a superkey.

*Our 3NF structure already satisfies the BCNF requirements.*

