# Data Normalization

Data normalization is the process of organizing the data in a database to minimize redundancy and dependency. 
It involves structuring the data in such a way that it can be easily accessed and managed.

## Base form

Derived directly from [ER.drawio](ER.drawio).

>**diagnostic_report**(<ins>id</ins>, status, category, code (CBC), effective_at, uploaded_at, conclusion)
>
>***diagnostic_report_has_observation***(<ins>diagnostic_report.id</ins>, <ins>observation.id</ins>)
> 
>**observation**(<ins>id</ins>, value, reference_range_low, reference_range_high)
>
>***observation_has_observation_spec***(<ins>observation.id</ins>, <ins>observation_spec.loinc_code</ins>)
>
>**observation_spec**(<ins>loinc_code</ins>, display_name, unit)
>
>**user**(<ins>email</ins>, UNIQUE (auth_provider, provider_subject), birth_date, gender, country, district, city, line, postal_code, family_name, given_name)
>
>***user_has_role***(<ins>user.email</ins>, <ins>role.name</ins>)
>
>***user_isa_patient***(<ins>user.email</ins>, <ins>patient.identifier</ins>)
>
>***user_isa_practitioner***(<ins>user.email</ins>, <ins>practitioner.qualification_identifier</ins>)
>
>**role**(<ins>name</ins>, description)
>
>**patient**(<ins>identifier</ins>)
>
>***patient_has_diagnostic_report***(<ins>patient.identifier</ins>, <ins>diagnostic_report.id</ins>)
>
>***practitioner_has_patient_patient***(<ins>practitioner.qualification_identifier</ins>, <ins>patient.identifier</ins>, status, requested_at, responded_at)
>
>**practitioner**(<ins>qualification_identifier</ins>, active)
>
>***practitioner_requests_practitioner_registration***(<ins>qualification_identifier</ins>, <ins>request_no</ins>)
>
>**practitioner_registration**(<ins>request_no</ins>, status, requested_at, responded_at, (FK, nullable) reviewed_by_user_email)

## 1st Normal Form (1NF)

- Every table has a primary key (PK).
- All attributes are atomic (indivisible) values — meaning there are no repeating groups, lists, or nested records within a single cell.

>**diagnostic_report**(<ins>id</ins>, status, category, code (CBC), effective_at, uploaded_at, conclusion, (FK, not null) patient_identifier)
>
>**observation**(<ins>id</ins>, reference_range_low, reference_range_high, value, (FK) diagnostic_report_id, (FK) observation_spec_loinc_code)
>
>**observation_spec**(<ins>loinc_code</ins>, display_name, unit)
>
>**user**(<ins>email</ins>, UNIQUE (auth_provider, provider_subject), birth_date, gender, country, district, city, line, postal_code, family_name, given_name, (FK) role_name)
>
>**role**(<ins>name</ins>, description)
>
>**patient**((FK) <ins>user.email</ins>, UNIQUE identifier)
>
>**practitioner_to_patient**((FK) <ins>practitioner.qualification_identifier</ins>, (FK) <ins>patient.identifier</ins>, status, requested_at, responded_at)
>
>**practitioner**((FK) <ins>user.email</ins>, UNIQUE qualification_identifier, active)
>
>**practitioner_registration**(<ins>request_no</ins>, status, requested_at, responded_at, (FK, nullable) reviewed_by_user_email, (FK) practitioner_qualification_identifier)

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

