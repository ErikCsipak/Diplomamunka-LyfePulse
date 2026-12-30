-- 1. ROLE
CREATE TABLE role (
                      name VARCHAR(12) PRIMARY KEY,
                      description TEXT,
                      CONSTRAINT chk_role_name CHECK (name IN ('ADMIN', 'PRACTITIONER', 'PATIENT'))
);

INSERT INTO role (name, description) VALUES
    ('ADMIN', 'Can grant or revoke roles for other users.'),
    ('PRACTITIONER', 'A healthcare professional using practitioner functionality.'),
    ('PATIENT', 'A person represented as a patient in the system.');

-- 2. USER (Google OAuth + common FHIR profile data)
CREATE TABLE "user" (
                        email VARCHAR(255) PRIMARY KEY,
                        auth_provider VARCHAR(10) NOT NULL,
                        provider_subject VARCHAR(255) NOT NULL,
                        birth_date DATE,
                        gender VARCHAR(10),
                        country VARCHAR(100),
                        district VARCHAR(100),
                        city VARCHAR(100),
                        line VARCHAR(255),
                        postal_code VARCHAR(20),
                        family_name VARCHAR(100),
                        given_name VARCHAR(100),
                        role_name VARCHAR(12) NOT NULL,
                        CONSTRAINT uq_user_auth_provider_subject UNIQUE (auth_provider, provider_subject),
                        CONSTRAINT fk_user_role FOREIGN KEY (role_name)
                            REFERENCES role (name)
                            ON UPDATE CASCADE
                            ON DELETE RESTRICT
);

-- 3. PATIENT (FHIR table)
CREATE TABLE patient (
                         user_email VARCHAR(255) PRIMARY KEY,
                         identifier VARCHAR(100) NOT NULL UNIQUE,
                         CONSTRAINT fk_patient_user FOREIGN KEY (user_email)
                             REFERENCES "user" (email)
                             ON UPDATE CASCADE
                             ON DELETE CASCADE
);

-- 4. PRACTITIONER (FHIR table)
CREATE TABLE practitioner (
                              user_email VARCHAR(255) PRIMARY KEY,
                              qualification_identifier VARCHAR(100) NOT NULL UNIQUE,
                              active BOOLEAN NOT NULL DEFAULT FALSE,
                              CONSTRAINT fk_practitioner_user FOREIGN KEY (user_email)
                                  REFERENCES "user" (email)
                                  ON UPDATE CASCADE
                                  ON DELETE CASCADE
);

-- 5. PRACTITIONER_REGISTRATION (practitioner registrations for approval by admin)
CREATE TABLE practitioner_registration (
                                           request_no SERIAL PRIMARY KEY,
                                           status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
                                               CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED')),
                                           requested_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                           responded_at TIMESTAMPTZ,
                                           reviewed_by_user_email VARCHAR(255),
                                           practitioner_qualification_identifier VARCHAR(100) NOT NULL,
                                           CONSTRAINT fk_prac_reg_reviewer FOREIGN KEY (reviewed_by_user_email)
                                               REFERENCES "user" (email)
                                               ON UPDATE CASCADE
                                               ON DELETE SET NULL,
                                           CONSTRAINT fk_prac_reg_practitioner FOREIGN KEY (practitioner_qualification_identifier)
                                               REFERENCES practitioner (qualification_identifier)
                                               ON UPDATE CASCADE
                                               ON DELETE CASCADE
);

-- 6. PRACTITIONER_TO_PATIENT (n:m relation)
CREATE TABLE practitioner_to_patient (
                                         practitioner_qualification_identifier VARCHAR(100) NOT NULL,
                                         patient_identifier VARCHAR(100) NOT NULL,
                                         status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
                                             CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'REVOKED')),
                                         requested_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                         responded_at TIMESTAMPTZ,
                                         PRIMARY KEY (practitioner_qualification_identifier, patient_identifier),
                                         CONSTRAINT fk_ptp_practitioner FOREIGN KEY (practitioner_qualification_identifier)
                                             REFERENCES practitioner (qualification_identifier)
                                             ON UPDATE CASCADE
                                             ON DELETE CASCADE,
                                         CONSTRAINT fk_ptp_patient FOREIGN KEY (patient_identifier)
                                             REFERENCES patient (identifier)
                                             ON UPDATE CASCADE
                                             ON DELETE CASCADE
);

-- 7. DIAGNOSTIC_REPORT (FHIR CBC report)
CREATE TABLE diagnostic_report (
                                   id BIGSERIAL PRIMARY KEY,
                                   status VARCHAR(30) NOT NULL DEFAULT 'registered'
                                       CHECK (status IN ('registered', 'modified', 'cancelled')),
                                   category VARCHAR(50),
                                   code VARCHAR(10) NOT NULL DEFAULT '58410-2', -- is a LOINC code for CBC
                                   effective_at TIMESTAMPTZ,
                                   uploaded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                   conclusion TEXT,
                                   patient_identifier VARCHAR(100) NOT NULL,
                                   CONSTRAINT fk_report_patient FOREIGN KEY (patient_identifier)
                                       REFERENCES patient (identifier)
                                       ON UPDATE CASCADE
                                       ON DELETE CASCADE
);

-- 8. OBSERVATION_SPEC (LOINC base data)
CREATE TABLE observation_spec (
                                  loinc_code VARCHAR(50) PRIMARY KEY,
                                  display_name VARCHAR(255),
                                  unit VARCHAR(30) NOT NULL
);

-- Seed CBC LOINC definitions into observation_spec
INSERT INTO observation_spec (loinc_code, unit, display_name)
VALUES
    ('718-7', 'g/dL', 'Hemoglobin (Bld) [Mass/Vol]'),
    ('789-8', '10*6/uL', 'RBC Auto (Bld) [#/Vol]'),
    ('4544-3', '%', 'Hematocrit Auto (Bld) [Volume fraction]'),
    ('6690-2', '10*3/uL', 'WBC Auto (Bld) [#/Vol]'),
    ('777-3', '10*3/uL', 'Platelets Auto (Bld) [#/Vol]'),
    ('787-2', 'fL', 'MCV Auto (RBC) [Entitic mean vol]'),
    ('785-6', 'pg', 'MCH Auto (RBC) [Entitic mass]'),
    ('786-4', 'g/dL', 'MCHC Auto (RBC) [Entitic Mass/Vol]'),
    ('788-0', '%', 'Erythrocyte Auto (Bld) [DistWidth]'),
    ('32207-3', 'fL', 'Platelet distribution width Auto (Bld) [Entitic vol]'),
    ('32623-1', 'fL', 'Platelet Auto (Bld) [Entitic mean vol]')
ON CONFLICT (loinc_code) DO UPDATE
    SET
        unit = EXCLUDED.unit,
        display_name = EXCLUDED.display_name;

-- 9. OBSERVATION (Unique laboratory values)
CREATE TABLE observation (
                             id BIGSERIAL PRIMARY KEY,
                             value NUMERIC(12, 4) NOT NULL,
                             reference_range_low NUMERIC(12, 4),
                             reference_range_high NUMERIC(12, 4),
                             diagnostic_report_id BIGINT NOT NULL,
                             observation_spec_loinc_code VARCHAR(50) NOT NULL,
                             CONSTRAINT fk_observation_report FOREIGN KEY (diagnostic_report_id)
                                 REFERENCES diagnostic_report (id)
                                 ON UPDATE CASCADE
                                 ON DELETE CASCADE,
                             CONSTRAINT fk_observation_spec FOREIGN KEY (observation_spec_loinc_code)
                                 REFERENCES observation_spec (loinc_code)
                                 ON UPDATE CASCADE
                                 ON DELETE RESTRICT
);

-- Indexes for performance optimization
CREATE INDEX idx_diagnostic_report_patient ON diagnostic_report (patient_identifier);
CREATE INDEX idx_observation_report ON observation (diagnostic_report_id);
CREATE INDEX idx_observation_loinc ON observation (observation_spec_loinc_code);
CREATE INDEX idx_prac_reg_practitioner ON practitioner_registration (practitioner_qualification_identifier);
CREATE INDEX idx_prac_to_patient_patient ON practitioner_to_patient (patient_identifier);