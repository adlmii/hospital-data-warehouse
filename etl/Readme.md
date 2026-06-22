## ETL Pipeline (Talend Open Studio)

### Tools
- Talend Open Studio for Data Integration v8.x
- Source: CSV files dari Kaggle (Hospital Management Dataset)
- Target: PostgreSQL / MySQL data warehouse

### Job Flow

#### Job 1: Load_Dim_Patient
1. tFileInputDelimited → baca patients.csv
2. tMap → transformasi:
   - Trim whitespace nama
   - Normalize gender (M/F → Male/Female)  
   - Parse tanggal lahir → DATE
3. tDBOutput → insert ke dim_patient (mode: INSERT_OR_UPDATE)

#### Job 2: Load_Dim_Doctor
...

#### Job 3: Load_Fact_Visit
1. tFileInputDelimited → baca appointments.csv
2. tMap → lookup dim_patient, dim_doctor, dim_date
3. tFilterRow → filter record invalid (null patient_id)
4. tDBOutput → insert ke fact_visit

### Cara Jalankan
1. Import talend_job_export.zip ke Talend Studio
2. Set koneksi DB di context variable (db_host, db_port, db_name)
3. Jalankan job secara berurutan: Dim jobs → Fact jobs