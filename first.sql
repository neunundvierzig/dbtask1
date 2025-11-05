DROP TABLE IF EXISTS procedure_performed CASCADE;
DROP TABLE IF EXISTS patient_doctor CASCADE;
DROP TABLE IF EXISTS prescription CASCADE;
DROP TABLE IF EXISTS doctor_department CASCADE;
DROP TABLE IF EXISTS medical_procedure CASCADE;
DROP TABLE IF EXISTS medicine CASCADE;
DROP TABLE IF EXISTS hospitalization CASCADE;
DROP TABLE IF EXISTS ward CASCADE;
DROP TABLE IF EXISTS department CASCADE;
DROP TABLE IF EXISTS patient CASCADE;
DROP TABLE IF EXISTS staff CASCADE;

-- Table: department
CREATE TABLE department (
    department_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    floor SMALLINT,
    phone VARCHAR(30)
);

-- Table: ward
CREATE TABLE ward (
    ward_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ward_number VARCHAR(20) NOT NULL,
    department_id INTEGER NOT NULL,
    capacity INTEGER NOT NULL CHECK (capacity > 0),
    type VARCHAR(50),
    CONSTRAINT uq_ward_department_wardnum UNIQUE (department_id, ward_number),
    FOREIGN KEY (department_id) REFERENCES department(department_id)
);

-- Table: staff
CREATE TABLE staff (
    staff_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    role VARCHAR(30) NOT NULL CHECK (role IN ('Doctor','Nurse','Technician','Admin','Other')),
    email VARCHAR(200) UNIQUE,
    phone VARCHAR(30),
    hire_date DATE NOT NULL DEFAULT CURRENT_DATE,
    manager_id INTEGER,
    FOREIGN KEY (manager_id) REFERENCES staff(staff_id)
);

-- Table: patient
CREATE TABLE patient (
    patient_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    birth_date DATE NOT NULL,
    gender VARCHAR(10) CHECK (gender IN ('M','F','Other')),
    national_id VARCHAR(50) UNIQUE,
    phone VARCHAR(30),
    address TEXT
);

-- Table: hospitalization
CREATE TABLE hospitalization (
    hospitalization_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    ward_id INTEGER NOT NULL,
    admission_date DATE NOT NULL DEFAULT CURRENT_DATE,
    discharge_date DATE,
    diagnosis TEXT,
    attending_consultation_notes TEXT,
    FOREIGN KEY (patient_id) REFERENCES patient(patient_id),
    FOREIGN KEY (ward_id) REFERENCES ward(ward_id),
    CHECK (discharge_date IS NULL OR discharge_date >= admission_date)
);

-- Table: doctor_department (M:N between staff (doctors) and department)
CREATE TABLE doctor_department (
    doctor_department_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    staff_id INTEGER NOT NULL,
    department_id INTEGER NOT NULL,
    start_date DATE NOT NULL DEFAULT CURRENT_DATE,
    end_date DATE,
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id),
    FOREIGN KEY (department_id) REFERENCES department(department_id)
    -- NOTE: Removed invalid CHECK with subquery.
    -- Role constraint ('Doctor') should be enforced via trigger or application logic.
);

-- Table: patient_doctor 
CREATE TABLE patient_doctor (
    patient_doctor_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    hospitalization_id INTEGER NOT NULL,
    staff_id INTEGER NOT NULL,
    role_in_care VARCHAR(50), -- 'Primary', 'Consulting', etc.
    assigned_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (hospitalization_id) REFERENCES hospitalization(hospitalization_id),
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
);

-- Table: medicine
CREATE TABLE medicine (
    medicine_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    manufacturer VARCHAR(200),
    unit VARCHAR(50),
    strength VARCHAR(100),
    CONSTRAINT uq_medicine_name_strength UNIQUE (name, strength)
);

-- Table: prescription
CREATE TABLE prescription (
    prescription_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    hospitalization_id INTEGER NOT NULL,
    medicine_id INTEGER NOT NULL,
    prescribed_by INTEGER NOT NULL,
    prescribed_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    dosage_instructions TEXT,
    duration_days INTEGER CHECK (duration_days IS NULL OR duration_days >= 1),
    quantity INTEGER DEFAULT 1 CHECK (quantity >= 0),
    FOREIGN KEY (hospitalization_id) REFERENCES hospitalization(hospitalization_id),
    FOREIGN KEY (medicine_id) REFERENCES medicine(medicine_id),
    FOREIGN KEY (prescribed_by) REFERENCES staff(staff_id)
);

-- Table: medical_procedure
CREATE TABLE medical_procedure (
    procedure_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    base_cost NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (base_cost >= 0)
);

-- Table: procedure_performed
CREATE TABLE procedure_performed (
    procedure_performed_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    procedure_id INTEGER NOT NULL,
    hospitalization_id INTEGER NOT NULL,
    performed_by INTEGER NOT NULL,
    performed_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    actual_cost NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (actual_cost >= 0),
    notes TEXT,
    FOREIGN KEY (procedure_id) REFERENCES medical_procedure(procedure_id),
    FOREIGN KEY (hospitalization_id) REFERENCES hospitalization(hospitalization_id),
    FOREIGN KEY (performed_by) REFERENCES staff(staff_id)
);

CREATE INDEX IF NOT EXISTS idx_hospitalization_patient ON hospitalization(patient_id);
CREATE INDEX IF NOT EXISTS idx_prescription_hosp ON prescription(hospitalization_id);
CREATE INDEX IF NOT EXISTS idx_procperf_hosp ON procedure_performed(hospitalization_id);


