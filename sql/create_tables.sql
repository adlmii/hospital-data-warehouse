-- ============================================================
-- DIMENSI
-- ============================================================
CREATE TABLE dim_tanggal (
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL,
    day TINYINT NOT NULL,
    month TINYINT NOT NULL,
    month_name VARCHAR(20) NOT NULL,
    quarter TINYINT NOT NULL,
    year SMALLINT NOT NULL,
    day_of_week TINYINT NOT NULL, -- 1=Senin, 7=Minggu
    day_name VARCHAR(20) NOT NULL,
    is_weekday BOOLEAN NOT NULL,
    week_of_year TINYINT NOT NULL
);

CREATE TABLE dim_pasien (
    patient_key INT AUTO_INCREMENT PRIMARY KEY,
    patient_id VARCHAR(10) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    date_of_birth DATE,
    city VARCHAR(100),
    insurance_provider VARCHAR(100),
    registration_year SMALLINT
);

CREATE TABLE dim_dokter (
    doctor_key INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id VARCHAR(10) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    hospital_branch VARCHAR(100) NOT NULL,
    years_experience TINYINT NOT NULL

);

CREATE TABLE dim_treatment (
    treatment_key INT AUTO_INCREMENT PRIMARY KEY,
    treatment_id VARCHAR(10) NOT NULL,
    treatment_type VARCHAR(100) NOT NULL,
    description VARCHAR(255)
);

CREATE TABLE dim_alasan_kunjungan (
    visit_reason_key INT AUTO_INCREMENT PRIMARY KEY,
    reason_code VARCHAR(50) NOT NULL,
    reason_category VARCHAR(100) NOT NULL
);

CREATE TABLE dim_status_appointment (
    status_key INT AUTO_INCREMENT PRIMARY KEY,
    status_code VARCHAR(20) NOT NULL,
    status_description VARCHAR(100) NOT NULL,
    is_completed BOOLEAN NOT NULL DEFAULT FALSE,
    is_noshow BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE dim_metode_pembayaran (
    payment_method_key INT AUTO_INCREMENT PRIMARY KEY,
    method_name VARCHAR(50) NOT NULL,
    method_category VARCHAR(50) NOT NULL -- Cash, Insurance, Credit
);

CREATE TABLE dim_status_pembayaran (
    payment_status_key INT AUTO_INCREMENT PRIMARY KEY,
    status_code VARCHAR(20) NOT NULL,
    status_description VARCHAR(100) NOT NULL,
    is_settled BOOLEAN NOT NULL DEFAULT FALSE
);

-- ============================================================
-- FACT TABLE 1: FACT_APPOINTMENT
-- Granularity: 1 baris per appointment
-- ============================================================
CREATE TABLE fact_appointment (
    appointment_key BIGINT AUTO_INCREMENT PRIMARY KEY,
    
    -- Foreign Keys
    date_key INT NOT NULL,
    patient_key INT NOT NULL,
    doctor_key INT NOT NULL,
    visit_reason_key INT NOT NULL,
    status_key INT NOT NULL,
    
    -- Degenerate Dimension
    appointment_id VARCHAR(10) NOT NULL,
    
    -- Measures
    appointment_count TINYINT NOT NULL DEFAULT 1,
    is_completed TINYINT NOT NULL DEFAULT 0,
    is_noshow TINYINT NOT NULL DEFAULT 0,
    is_cancelled TINYINT NOT NULL DEFAULT 0,
    CONSTRAINT fk_fa_date
    FOREIGN KEY (date_key) REFERENCES dim_tanggal(date_key),
    CONSTRAINT fk_fa_patient
    FOREIGN KEY (patient_key) REFERENCES dim_pasien(patient_key),
    CONSTRAINT fk_fa_doctor
    FOREIGN KEY (doctor_key) REFERENCES dim_dokter(doctor_key),
    CONSTRAINT fk_fa_reason
    FOREIGN KEY (visit_reason_key) REFERENCES
    dim_alasan_kunjungan(visit_reason_key),
    CONSTRAINT fk_fa_status
    FOREIGN KEY (status_key) REFERENCES
    dim_status_appointment(status_key)
);

-- ============================================================
-- FACT TABLE 2: FACT_BILLING
-- Granularity: 1 baris per transaksi billing
-- ============================================================
CREATE TABLE fact_billing (
    billing_key BIGINT AUTO_INCREMENT PRIMARY KEY,
    -- Foreign Keys
    date_key INT NOT NULL,
    patient_key INT NOT NULL,
    treatment_key INT NOT NULL,
    payment_method_key INT NOT NULL,
    payment_status_key INT NOT NULL,
    
    -- Degenerate Dimension
    bill_id VARCHAR(10) NOT NULL,
    treatment_id VARCHAR(10) NOT NULL,
    
    -- Measures
    bill_amount DECIMAL(12,2) NOT NULL,
    treatment_cost DECIMAL(12,2) NOT NULL,
    net_amount DECIMAL(12,2) NOT NULL,
    bill_count TINYINT NOT NULL DEFAULT 1,
    is_paid TINYINT NOT NULL DEFAULT 0,
    CONSTRAINT fk_fb_date
    FOREIGN KEY (date_key) REFERENCES dim_tanggal(date_key),
    CONSTRAINT fk_fb_patient
    FOREIGN KEY (patient_key) REFERENCES dim_pasien(patient_key),
    CONSTRAINT fk_fb_treatment
    FOREIGN KEY (treatment_key) REFERENCES
    dim_treatment(treatment_key),
    CONSTRAINT fk_fb_payment_method
    FOREIGN KEY (payment_method_key) REFERENCES
    dim_metode_pembayaran(payment_method_key),
    CONSTRAINT fk_fb_payment_status
    FOREIGN KEY (payment_status_key) REFERENCES
    dim_status_pembayaran(payment_status_key)
);