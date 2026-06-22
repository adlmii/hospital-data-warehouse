# 🏥 Hospital Data Warehouse

Data warehouse berbasis **Star Schema** untuk menganalisis data manajemen rumah sakit — mencakup data pasien, dokter, kunjungan, dan billing — menggunakan pendekatan OLAP (ROLLUP, CUBE, Grouping Sets).

---

## 📦 Dataset

Data bersumber dari Kaggle:

> **[Hospital Management Dataset](https://www.kaggle.com/datasets/kanakbaghel/hospital-management-dataset)** — Kanak Baghel  
> Berisi: Patient, Doctor, Appointment & Billing Records (CSV)

Dataset **tidak disertakan** di repository ini. Unduh langsung dari link di atas, lalu gunakan sebagai input ETL pipeline.

---

## 🗂️ Struktur Repository

```
hospital-data-warehouse/
├── README.md                   ← Dokumentasi utama (file ini)
├── schema/
│   └── erd.png                 ← Diagram ERD Star Schema
├── sql/
│   ├── create_tables.sql       ← DDL tabel dimensi & fakta (data warehouse)
│   ├── create_database.sql     ← DDL database
│   └── olap_queries.sql        ← Query analitik: ROLLUP, CUBE, Grouping Sets
└── etl/
    ├── README.md               ← Dokumentasi flow ETL job di Talend
    └── talend_job_export.zip   ← Export job dari Talend Open Studio
```

---

## 🧩 Desain Schema

Proyek ini menggunakan Galaxy Schema (Fact Constellation) dengan 2 tabel fakta dan 7 tabel dimensi:
```
dim_tanggal
                       /           \
dim_treatment ── fact_billing    fact_appointment ── dim_dokter
dim_metode_pembayaran /    \    /        \        ── dim_alasan_kunjungan
dim_status_pembayaran    dim_pasien    dim_status_appointment
```

| Tabel | Tipe | Deskripsi |
|---|---|---|
| `fact_billing` | Fakta | Data tagihan per kunjungan (bill_amount, treatment_cost, net_amount) |
| `fact_billing` | Fakta | Data appointment (completed, noshow, cancelled) |
| `dim_tanggal` | Dimensi | Kalender (hari, bulan, kuartal, tahun) |
| `dim_pasien` | Dimensi | Informasi demografis pasien |
| `dim_dokter` | Dimensi | Data dokter dan spesialisasi |
| `dim_treatment` | Dimensi | Jenis & deskripsi tindakan medis |
| `dim_metode_pembayaran` | Dimensi | Jenis & deskripsi tindakan medis |
| `dim_billing` | Dimensi | Status pelunasan tagihan |
| `dim_alasan_kunjungan` | Dimensi | Kategori alasan kunjungan pasien |
| `dim_status_appointment` | Dimensi | Status appointment (completed, noshow) |

Lihat ERD lengkap di [`schema/erd.png`](schema/erd.png).

---

## ⚙️ ETL Pipeline

ETL dibangun menggunakan **Talend Open Studio for Data Integration**.

### Flow Singkat

```
CSV (Kaggle)
    │
    ▼
[Staging Tables]          ← staging_ddl.sql
    │
    ▼
[Talend Jobs]             ← etl/talend_job_export.zip
    │  • Transform & cleanse
    │  • Lookup foreign key
    │  • Load dimensi dulu, baru fakta
    ▼
[Data Warehouse Tables]   ← create_tables.sql
```

Detail setiap job Talend (tMap, tFileInputDelimited, tDBOutput, dsb.) didokumentasikan di [`etl/README.md`](etl/README.md).

---

## 🚀 Cara Setup

### Prasyarat

- Database: **PostgreSQL** (atau MySQL, sesuaikan DDL)
- ETL Tool: **Talend Open Studio for Data Integration**
- Dataset: unduh dari [Kaggle](https://www.kaggle.com/datasets/kanakbaghel/hospital-management-dataset)

### Langkah-langkah

**1. Siapkan database**

```sql
CREATE DATABASE hospital_dw;
```

**2. Buat tabel staging**

```bash
psql -d hospital_dw -f sql/staging_ddl.sql
```

**3. Buat tabel data warehouse**

```bash
psql -d hospital_dw -f sql/create_tables.sql
```

**4. Jalankan ETL**

- Import `etl/talend_job_export.zip` ke Talend Open Studio  
  (`File → Import Items → pilih .zip`)
- Set context variable koneksi DB: `db_host`, `db_port`, `db_name`, `db_user`, `db_pass`
- Arahkan input CSV ke file hasil unduhan Kaggle
- Jalankan job secara berurutan:
  1. `Job_Load_Dim_Date`
  2. `Job_Load_Dim_Patient`
  3. `Job_Load_Dim_Doctor`
  4. `Job_Load_Dim_Billing`
  5. `Job_Load_Fact_Visit`

**5. Jalankan query OLAP**

```bash
psql -d hospital_dw -f sql/olap_queries.sql
```

---

## 📊 Contoh Analisis (OLAP)

Query di `sql/olap_queries.sql` mencakup:

| Query | Teknik | Insight |
|---|---|---|
| Revenue per tahun → kuartal → bulan | `ROLLUP` | Tren pendapatan hierarkis |
| Kunjungan per gender × spesialisasi × tahun | `CUBE` | Analisis multidimensi penuh |
| Laporan fleksibel per departemen & payment type | `GROUPING SETS` | Subtotal kustom |

---

## 📄 Lisensi

Dataset milik Kanak Baghel di Kaggle — lihat lisensi di halaman dataset.  
Kode SQL dan dokumentasi di repository ini: [MIT License](LICENSE).