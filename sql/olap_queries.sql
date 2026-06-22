-- Ranking Dokter Berdasarkan Total Appointment
WITH total_dokter AS (
SELECT
    d.full_name AS nama_dokter,
    d.specialization AS spesialisasi,
    SUM(f.appointment_count) AS total_janji_temu
FROM fact_appointment f
JOIN dim_dokter d ON f.doctor_key = d.doctor_key
GROUP BY d.doctor_key, d.full_name, d.specialization
) SELECT nama_dokter, spesialisasi, total_janji_temu,
ROW_NUMBER() OVER (ORDER BY total_janji_temu DESC) AS nomor_baris
FROM total_dokter;

-- Bonus Tahunan untuk Dokter
WITH total_dokter AS (
SELECT 
    d.full_name AS nama_dokter, 
    d.specialization AS spesialisasi,
    SUM(f.appointment_count) AS total_janji_temu 
FROM fact_appointment f 
JOIN dim_dokter d ON f.doctor_key = d.doctor_key 
GROUP BY d.doctor_key, d.full_name, d.specialization
) SELECT nama_dokter, spesialisasi, total_janji_temu,
RANK() OVER (ORDER BY total_janji_temu DESC) AS peringkat_rank
FROM total_dokter;

-- Performa Dokter Secara Padat
WITH total_dokter AS (
SELECT
    d.full_name AS nama_dokter,
    d.specialization AS spesialisasi,
    SUM(f.appointment_count) AS total_janji_temu
FROM fact_appointment f
JOIN dim_dokter d ON f.doctor_key = d.doctor_key
GROUP BY d.doctor_key, d.full_name, d.specialization
) SELECT nama_dokter, spesialisasi, total_janji_temu,
DENSE_RANK() OVER (ORDER BY total_janji_temu DESC) AS peringkat_dense_rank
FROM total_dokter;

-- Tren Status Appointment Hierarkis
SELECT
    t.year AS 'Tahun',
    t.month_name AS 'Bulan',
    SUM(f.appointment_count) AS 'Total Janji Temu'
FROM fact_appointment f
JOIN dim_tanggal t ON f.date_key = t.date_key
GROUP BY t.year, t.month_name WITH ROLLUP;

-- Kombinasi Spesialisasi & Alasan Kunjungan
SELECT
    d.specialization AS 'Spesialisasi',
    a.reason_category AS 'Kategori Alasan',
    SUM(f.appointment_count) AS 'Total Janji Temu'
FROM fact_appointment f
JOIN dim_dokter d ON f.doctor_key = d.doctor_key
JOIN dim_alasan_kunjungan a ON f.visit_reason_key = a.visit_reason_key
GROUP BY d.specialization, a.reason_category WITH ROLLUP

UNION ALL

SELECT
    NULL AS 'Spesialisasi',
    a.reason_category AS 'Kategori Alasan',
    SUM(f.appointment_count) AS 'Total Janji Temu'
FROM fact_appointment f
JOIN dim_alasan_kunjungan a ON f.visit_reason_key = a.visit_reason_key
GROUP BY a.reason_category WITH ROLLUP
HAVING a.reason_category IS NOT NULL;

-- Multi-perspektif Analysis
SELECT
    'Cabang RS' AS tipe_analisis,
    d.hospital_branch AS nilai_dimensi,
    SUM(f.appointment_count) AS total_janji_temu
FROM fact_appointment f
JOIN dim_dokter d ON f.doctor_key = d.doctor_key
GROUP BY d.hospital_branch

UNION ALL

SELECT
    'Asuransi Pasien' AS tipe_analisis,
    p.insurance_provider AS nilai_dimensi,
    SUM(f.appointment_count) AS total_janji_temu
FROM fact_appointment f
JOIN dim_pasien p ON f.patient_key = p.patient_key
GROUP BY p.insurance_provider

UNION ALL

SELECT
    'Gender Pasien' AS tipe_analisis,
    p.gender AS nilai_dimensi,
    SUM(f.appointment_count) AS total_janji_temu
FROM fact_appointment f
JOIN dim_pasien p ON f.patient_key = p.patient_key
GROUP BY p.gender;

-- Pasien Billing Tertinggi per Kota
SELECT
    city,
    patient_id,
    full_name,
    total_billing,
    row_num
FROM (
    SELECT
        dp.city,
        dp.patient_id,
        dp.full_name,
        SUM(fb.bill_amount) AS total_billing,
        ROW_NUMBER() OVER (
        PARTITION BY dp.city
        ORDER BY SUM(fb.bill_amount) DESC
        ) AS row_num
    FROM fact_billing fb
    JOIN dim_pasien dp
        ON dp.patient_key = fb.patient_key
    GROUP BY
        dp.city,
        dp.patient_id,
        dp.full_name
) ranked_patient
WHERE row_num = 1
ORDER BY city;

-- Treatment dengan Revenue Tertinggi
SELECT
    RANK() OVER (
    ORDER BY SUM(fb.bill_amount) DESC
    ) AS revenue_rank,
    tr.treatment_type,
    COUNT(fb.billing_key) AS total_transaction,
    SUM(fb.bill_amount) AS total_revenue
FROM fact_billing fb
JOIN dim_treatment tr
    ON tr.treatment_key = fb.treatment_key
GROUP BY
    tr.treatment_type
ORDER BY
    revenue_rank;

-- Treatment Terbaik Setiap Tahun
SELECT
    dt.year,
    tr.treatment_type,
    COUNT(fb.billing_key) AS total_transaction,
    SUM(fb.bill_amount) AS total_revenue,
    DENSE_RANK() OVER (
    PARTITION BY dt.year
    ORDER BY SUM(fb.bill_amount) DESC
    ) AS rank_per_year
FROM fact_billing fb
JOIN dim_tanggal dt ON dt.date_key = fb.date_key
JOIN dim_treatment tr ON tr.treatment_key = fb.treatment_key
GROUP BY
    dt.year,
    tr.treatment_type
ORDER BY
    dt.year,
    rank_per_year;

-- Revenue Hierarki Waktu (Tahun → Kuartal → Bulan)
SELECT
    dt.year,
    dt.quarter,
    dt.month,
    CASE
        WHEN GROUPING(dt.month) = 0 THEN MIN(dt.month_name)
        ELSE NULL
    END AS month_name,
    SUM(fb.bill_amount) AS total_revenue,
    COUNT(fb.billing_key) AS total_transaction
FROM fact_billing fb
JOIN dim_tanggal dt
    ON dt.date_key = fb.date_key
GROUP BY ROLLUP (
    dt.year,
    dt.quarter,
    dt.month
)
ORDER BY
    dt.year,
    dt.quarter,
    dt.month;

-- Metode & Status Pembayaran
SELECT
    pm.method_name,
    ps.status_code,
    COUNT(fb.billing_key) AS total_transaction,
    SUM(fb.bill_amount) AS total_amount
FROM fact_billing fb
JOIN dim_metode_pembayaran pm ON pm.payment_method_key = fb.payment_method_key
JOIN dim_status_pembayaran ps ON ps.payment_status_key = fb.payment_status_key
GROUP BY CUBE (
    pm.method_name,
    ps.status_code
)
ORDER BY total_amount DESC;

-- Rekap Treatment-Status & Metode-Status
SELECT
    tr.treatment_type,
    pm.method_name,
    ps.status_code,
    COUNT(fb.billing_key) AS total_transaction,
    SUM(fb.bill_amount) AS total_revenue
FROM fact_billing fb
JOIN dim_treatment tr ON tr.treatment_key = fb.treatment_key
JOIN dim_metode_pembayaran pm ON pm.payment_method_key = fb.payment_method_key
JOIN dim_status_pembayaran ps ON ps.payment_status_key = fb.payment_status_key
GROUP BY GROUPING SETS (
    (tr.treatment_type, ps.status_code),
    (pm.method_name, ps.status_code)

)
ORDER BY
    ps.status_code,
    total_revenue DESC;