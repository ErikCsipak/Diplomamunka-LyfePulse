# Data Structure

This document describes the application's relational data model and the
meaning of the data it stores. Intended as a companion to
the [initialization SQL](database_initialization.sql), the
[entity-relationship diagram](ER.drawio), and the
[normalization notes](Data_Normalization.md).

The database is PostgreSQL. The model stores user profiles, patient/practitioner relationships,
  practitioner registration requests, and CBC diagnostic reports with
  laboratory observations.

## 1. Static and coded data

### Roles

Roles are stored as rows in the `role` lookup table. The documented role names are:

| Role | Intended meaning |
|---|---|
| `ADMIN` | Can grant or revoke roles for other users. |
| `PRACTITIONER` | A healthcare professional using practitioner functionality. |
| `PATIENT` | A person represented as a patient in the system. |

The SQL schema restricts `role.name` to these three values with a `CHECK`
constraint and seeds one row for each role, including its description.

### Observation specifications

`observation_spec` is a catalog keyed by a LOINC code. Each row contains a
unit and optional lower and upper reference-range values. Individual
observations refer to a catalog entry rather than repeating the code and unit.

**To confirm:** Are reference ranges global defaults, or do they vary by
patient characteristics, laboratory, or specimen? How are units and reference
ranges reviewed and updated?

## 2. Tables

The descriptions below follow `database_initialization.sql`.

| Table | Purpose and key fields |
|---|---|
| `role` | Role lookup. `name` is the PK; `description` is nullable. |
| `user` | Account and common profile data. `email` is the PK; `(auth_provider, provider_subject)` is unique. `role_name` is a required FK to `role.name`. |
| `patient` | Patient profile linked to a user. `user_email` is both PK and FK to `user.email`; `identifier` is required and unique. |
| `practitioner` | Practitioner profile linked to a user. `user_email` is both PK and FK to `user.email`; `qualification_identifier` is required and unique; `active` defaults to `FALSE`. |
| `practitioner_registration` | Registration/approval request for a practitioner. `request_no` is a generated PK; the status defaults to `PENDING`; a reviewer user and response time are optional. |
| `practitioner_to_patient` | Association/request between one practitioner and one patient. The practitioner and patient identifiers form a composite PK; status defaults to `PENDING`. |
| `diagnostic_report` | A patient's diagnostic report. `id` is a generated PK; the patient identifier is required; `code` defaults to `CBC`. |
| `observation_spec` | Catalog of observation codes, units, and optional reference bounds. `loinc_code` is the PK. |
| `observation` | A numeric result belonging to one report and one observation specification. `id` is a generated PK; `value`, report ID, and LOINC code are required. |

### User profile fields

The `user` table contains:

- Authentication identity: `auth_provider`, `provider_subject`
- Demographic fields: `birth_date`, `gender`
- Address fields: `country`, `district`, `city`, `line`, `postal_code`
- Name fields: `family_name`, `given_name`
- Required role reference: `role_name`

Only `email`, `auth_provider`, `provider_subject`, and `role_name` are
`NOT NULL` in the SQL definition. The profile fields listed above are nullable.
The email is the primary key, and the provider/subject pair is separately
unique.

**To confirm:** The SQL comment mentions Google OAuth, but `auth_provider` is
stored as data and is not constrained to Google. Document the supported
providers and whether email can change without changing account identity.

### Report and result fields

- `diagnostic_report.status` is required, but its allowed values are not
  constrained in SQL.
- `category`, `effective_at`, and `conclusion` are nullable.
- `uploaded_at` is required and defaults to the current timestamp.
- `observation.value` is a required `NUMERIC(12, 4)`.
- `observation_spec.unit` is required. Its reference-range values are nullable
  `NUMERIC(12, 4)` columns.

**To confirm:** Record the supported report status values, the meaning of each
report field, and whether `effective_at` represents collection time,
measurement time, or another clinically relevant time.

## 4. Relationships and cardinality

Cardinality here describes what the current keys and foreign keys allow.

| Relationship | Cardinality and implementation |
|---|---|
| `role` to `user` | One role can be assigned to many users; each user has exactly one role through required `user.role_name`. |
| `user` to `patient` | A user can have zero or one patient profile; each patient profile belongs to exactly one user. |
| `user` to `practitioner` | A user can have zero or one practitioner profile; each practitioner profile belongs to exactly one user. |
| `practitioner` to `patient` | Many-to-many over time/records, represented by `practitioner_to_patient`; each practitioner/patient pair can appear only once because the pair is the PK. |
| `practitioner` to registration requests | A practitioner can have multiple registration rows; each row refers to one practitioner. |
| `patient` to diagnostic reports | A patient can have many reports; each report refers to one patient. |
| `diagnostic_report` to `observation` | A report can have many observations; each observation belongs to one report. |
| `observation_spec` to `observation` | One specification can be referenced by many observations; each observation refers to one specification. |

The database permits one user to have both a patient and a practitioner
profile, because those are separate tables. It does not enforce that the
profile type matches `user.role_name`.

**To confirm:** Should users be able to have multiple roles or multiple
profiles? Should a practitioner/patient pair be reusable after a request is
rejected or revoked? The composite PK currently requires updating the existing
row rather than inserting another row for the same pair.

## 5. Statuses, defaults, and timestamps

| Data | Values/defaults enforced by SQL |
|---|---|
| `practitioner.active` | Required boolean, defaults to `FALSE`. |
| `practitioner_registration.status` | Required; defaults to `PENDING`; allowed values: `PENDING`, `APPROVED`, `REJECTED`. |
| `practitioner_to_patient.status` | Required; defaults to `PENDING`; allowed values: `PENDING`, `APPROVED`, `REJECTED`, `REVOKED`. |
| Registration `requested_at` | Required `TIMESTAMPTZ`, defaults to current timestamp. |
| Relationship `requested_at` | Required `TIMESTAMPTZ`, defaults to current timestamp. |
| Registration/relationship `responded_at` | Nullable `TIMESTAMPTZ`; no automatic value is defined. |
| Report `uploaded_at` | Required `TIMESTAMPTZ`, defaults to current timestamp. |
| Report `effective_at` | Nullable `TIMESTAMPTZ`; no default is defined. |
| Report `code` | Required, defaults to `CBC`; SQL does not restrict it to `CBC`. |

The SQL does not constrain `diagnostic_report.status`, `user.gender`, or
`diagnostic_report.code` to enumerated values. Application-level validation
may impose additional rules; document those rules here when confirmed.

**To confirm:** Define the allowed status transitions, who may perform them,
and when `responded_at` should be populated. For example, clarify whether
registration approval also changes `practitioner.active`.

## 6. Referential integrity and deletion behavior

The SQL defines `ON UPDATE CASCADE` for its foreign keys. Delete behavior is:

| Parent row deleted | Effect on dependent rows |
|---|---|
| `role` referenced by a user | Deletion is restricted. |
| `user` referenced by a patient or practitioner profile | The profile is deleted. |
| `user` referenced as a registration reviewer | `reviewed_by_user_email` is set to `NULL`. |
| `practitioner` referenced by registration or patient relationship | Related rows are deleted. |
| `patient` referenced by a practitioner relationship or diagnostic report | Related rows are deleted; report deletion also deletes its observations. |
| `diagnostic_report` referenced by an observation | The observation is deleted. |
| `observation_spec` referenced by an observation | Deletion is restricted. |

These cascade rules can remove health-related records when an account or
patient is deleted. **To confirm:** Document the intended account deletion,
data retention, and recovery policies before relying on these rules in
production.

## 7. Indexes and data integrity

In addition to primary-key and unique constraints, the SQL creates indexes on:

- `diagnostic_report.patient_identifier`
- `observation.diagnostic_report_id`
- `observation.observation_spec_loinc_code`
- `practitioner_registration.practitioner_qualification_identifier`
- `practitioner_to_patient.patient_identifier`

The schema also uses foreign keys, `NOT NULL`, unique constraints, and status
`CHECK` constraints as described above. It does not currently define checks
for reference-range ordering, valid gender values, valid report statuses, or
report-code values.

**To confirm:** Note any business rules validated by the application but not
enforced in the database, especially those needed to prevent inconsistent
clinical or approval data.

## 8. FHIR and terminology

The SQL comments identify `patient`, `practitioner`, and `diagnostic_report`
as FHIR-related tables. The ER diagram also links to the FHIR specification.
`observation_spec.loinc_code` is intended to identify laboratory observation
types using LOINC codes.

This does not by itself establish a complete or version-specific FHIR mapping.
Document the FHIR release, resource/field mappings, terminology sources, and
any transformations performed when importing or exporting data.

**To confirm:** The project overview mentions FHIR R5 (5.0.0); verify whether
the database mapping targets that release and whether reports are currently
limited to CBC in both the database and application.

## 9. Privacy, access, and data lifecycle

The schema contains personal profile information and health-related data.
Database structure alone does not specify authorization, encryption, audit
logging, backups, retention, or consent.

**To document when known:**

- Which roles may read or modify each table's data
- Whether a practitioner must have an approved patient relationship to access
  that patient's reports
- How consent, account deletion, retention, and export are handled
- Whether sensitive data is encrypted at rest or in transit
- What audit events are recorded and how long they are retained

Do not treat a database relationship as proof that application authorization
is enforced.

## 10. Known documentation mismatches and refinement checklist

The current SQL and the existing conceptual documents are not fully aligned:

- `Data_Normalization.md` describes `user_has_role` as a many-to-many relation;
  the SQL instead stores one required `role_name` directly on `user`.
- The normalization notes describe `patient.identifier` and
  `practitioner.qualification_identifier` as keys; in SQL, `patient.user_email`
  and `practitioner.user_email` are the primary keys, while those identifiers
  are unique alternate keys.
- The ER diagram should be checked against the SQL for these key choices,
  profile cardinalities, and relationship names.
- The SQL file is an initialization script, not necessarily the full history
  of schema changes. Confirm whether migrations or application-level
  constraints add behavior not shown here.

Before treating this document as authoritative, refine the **To confirm**
items, align the ER diagram and normalization notes with the intended model,
and distinguish database-enforced rules from application behavior.
