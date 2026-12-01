-- Hospital Management System - MySQL Schema (converted from Supabase Postgres)
-- Database: hospital_db

CREATE TABLE IF NOT EXISTS departments (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  code VARCHAR(50) UNIQUE NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staff (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  role VARCHAR(100) NOT NULL DEFAULT 'Doctor',
  department VARCHAR(255),
  specialization VARCHAR(255),
  phone VARCHAR(50),
  email VARCHAR(255),
  qualification VARCHAR(255),
  shift VARCHAR(50) DEFAULT 'General',
  status VARCHAR(50) DEFAULT 'Active',
  consultation_fee DECIMAL(10,2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS wards (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  type VARCHAR(100) NOT NULL DEFAULT 'General',
  floor INT DEFAULT 1,
  total_beds INT DEFAULT 0,
  charge_per_day DECIMAL(10,2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS patients (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  mrn VARCHAR(50) UNIQUE NOT NULL,
  name VARCHAR(255) NOT NULL,
  age INT,
  gender VARCHAR(20),
  phone VARCHAR(50),
  email VARCHAR(255),
  address TEXT,
  blood_group VARCHAR(10),
  emergency_contact VARCHAR(255),
  patient_type VARCHAR(20) DEFAULT 'OPD',
  department VARCHAR(255),
  assigned_doctor VARCHAR(255),
  status VARCHAR(50) DEFAULT 'Active',
  allergies TEXT,
  chronic_conditions TEXT,
  insurance_provider VARCHAR(255),
  insurance_id VARCHAR(100),
  photo_url TEXT,
  opd_number VARCHAR(20) NULL,
  ipd_number VARCHAR(20) NULL,
  current_bed_id CHAR(36) NULL,
  current_ward_name VARCHAR(255),
  patient_id_number VARCHAR(20) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_patients_status (status),
  INDEX idx_patients_mrn (mrn),
  UNIQUE INDEX idx_patients_opd_number (opd_number),
  UNIQUE INDEX idx_patients_ipd_number (ipd_number),
  UNIQUE INDEX idx_patients_patient_id_number (patient_id_number)
);

CREATE TABLE IF NOT EXISTS beds (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  bed_number VARCHAR(50) UNIQUE NOT NULL,
  ward_id CHAR(36),
  ward_name VARCHAR(255),
  type VARCHAR(100) DEFAULT 'General',
  status VARCHAR(50) DEFAULT 'Available',
  patient_id CHAR(36),
  patient_name VARCHAR(255),
  daily_charge DECIMAL(10,2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (ward_id) REFERENCES wards(id) ON DELETE SET NULL,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE SET NULL,
  INDEX idx_beds_status (status)
);

CREATE TABLE IF NOT EXISTS appointments (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  patient_id CHAR(36),
  patient_name VARCHAR(255),
  doctor_id CHAR(36),
  doctor_name VARCHAR(255),
  department VARCHAR(255),
  appointment_date DATE NOT NULL,
  appointment_time TIME NOT NULL,
  token_number INT,
  status VARCHAR(50) DEFAULT 'Scheduled',
  reason TEXT,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  FOREIGN KEY (doctor_id) REFERENCES staff(id) ON DELETE SET NULL,
  INDEX idx_appointments_date (appointment_date)
);

CREATE TABLE IF NOT EXISTS admissions (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  patient_id CHAR(36),
  patient_name VARCHAR(255),
  mrn VARCHAR(50),
  bed_id CHAR(36),
  bed_number VARCHAR(50),
  ward_name VARCHAR(255),
  doctor_id CHAR(36),
  doctor_name VARCHAR(255),
  department VARCHAR(255),
  admission_date DATE NOT NULL,
  admission_time TIME,
  discharge_date DATE,
  discharge_time TIME,
  reason TEXT,
  status VARCHAR(50) DEFAULT 'Admitted',
  advance_amount DECIMAL(10,2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  FOREIGN KEY (bed_id) REFERENCES beds(id) ON DELETE SET NULL,
  FOREIGN KEY (doctor_id) REFERENCES staff(id) ON DELETE SET NULL,
  INDEX idx_admissions_status (status)
);

CREATE TABLE IF NOT EXISTS vitals (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  patient_id CHAR(36),
  patient_name VARCHAR(255),
  recorded_by VARCHAR(255),
  temperature DECIMAL(5,2),
  blood_pressure_systolic INT,
  blood_pressure_diastolic INT,
  pulse INT,
  respiratory_rate INT,
  oxygen_saturation INT,
  weight DECIMAL(6,2),
  height DECIMAL(6,2),
  notes TEXT,
  recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  INDEX idx_vitals_patient (patient_id)
);

CREATE TABLE IF NOT EXISTS nursing_notes (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  patient_id CHAR(36),
  patient_name VARCHAR(255),
  nurse_id CHAR(36),
  nurse_name VARCHAR(255),
  shift VARCHAR(50),
  note TEXT,
  care_plan TEXT,
  medication_administered TEXT,
  recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  FOREIGN KEY (nurse_id) REFERENCES staff(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS prescriptions (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  patient_id CHAR(36),
  patient_name VARCHAR(255),
  doctor_id CHAR(36),
  doctor_name VARCHAR(255),
  diagnosis TEXT,
  medicines JSON,
  instructions TEXT,
  follow_up_date DATE,
  status VARCHAR(50) DEFAULT 'Active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  FOREIGN KEY (doctor_id) REFERENCES staff(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS prescription_items (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  prescription_id CHAR(36),
  medicine_name VARCHAR(255) NOT NULL,
  dosage VARCHAR(100),
  frequency VARCHAR(100),
  duration VARCHAR(100),
  instructions TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (prescription_id) REFERENCES prescriptions(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS medicines (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  generic_name VARCHAR(255),
  brand VARCHAR(255),
  category VARCHAR(100),
  form VARCHAR(100) DEFAULT 'Tablet',
  strength VARCHAR(100),
  unit VARCHAR(50),
  hsn_code VARCHAR(50),
  gst_rate DECIMAL(5,2) DEFAULT 12,
  selling_price DECIMAL(10,2) DEFAULT 0,
  purchase_price DECIMAL(10,2) DEFAULT 0,
  reorder_level INT DEFAULT 50,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS medicine_stocks (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  medicine_id CHAR(36),
  batch_number VARCHAR(100),
  quantity INT DEFAULT 0,
  expiry_date DATE,
  supplier VARCHAR(255),
  purchase_price DECIMAL(10,2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS lab_tests (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  test_name VARCHAR(255) NOT NULL,
  category VARCHAR(100),
  sample_type VARCHAR(100),
  normal_range VARCHAR(255),
  price DECIMAL(10,2) DEFAULT 0,
  department VARCHAR(100) DEFAULT 'Pathology',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS lab_orders (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  patient_id CHAR(36),
  patient_name VARCHAR(255),
  doctor_name VARCHAR(255),
  test_name VARCHAR(255),
  test_category VARCHAR(100),
  status VARCHAR(50) DEFAULT 'Ordered',
  result TEXT,
  result_units VARCHAR(100),
  normal_range VARCHAR(255),
  is_abnormal TINYINT(1) DEFAULT 0,
  ordered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  reported_at TIMESTAMP NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  INDEX idx_lab_orders_status (status)
);

CREATE TABLE IF NOT EXISTS bills (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  bill_number VARCHAR(50) UNIQUE NOT NULL,
  patient_id CHAR(36),
  patient_name VARCHAR(255),
  bill_type VARCHAR(50) DEFAULT 'OPD',
  items JSON,
  subtotal DECIMAL(12,2) DEFAULT 0,
  discount DECIMAL(12,2) DEFAULT 0,
  tax DECIMAL(12,2) DEFAULT 0,
  total DECIMAL(12,2) DEFAULT 0,
  paid_amount DECIMAL(12,2) DEFAULT 0,
  payment_method VARCHAR(50) DEFAULT 'Cash',
  payment_status VARCHAR(50) DEFAULT 'Pending',
  insurance_provider VARCHAR(255),
  insurance_claim_amount DECIMAL(12,2) DEFAULT 0,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  INDEX idx_bills_created (created_at)
);

CREATE TABLE IF NOT EXISTS ot_schedules (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  patient_id CHAR(36),
  patient_name VARCHAR(255),
  surgery_name VARCHAR(255),
  surgeon_name VARCHAR(255),
  anesthetist_name VARCHAR(255),
  department VARCHAR(255),
  ot_room VARCHAR(50) DEFAULT 'OT-1',
  scheduled_date DATE NOT NULL,
  scheduled_time TIME,
  duration_minutes INT DEFAULT 60,
  status VARCHAR(50) DEFAULT 'Scheduled',
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
  INDEX idx_ot_schedule_date (scheduled_date)
);

-- Ambulance fleet
CREATE TABLE IF NOT EXISTS ambulances (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  vehicle_id VARCHAR(50) UNIQUE NOT NULL,
  driver_name VARCHAR(255) NOT NULL,
  driver_phone VARCHAR(50),
  status VARCHAR(50) DEFAULT 'Available',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Public inquiries (from website contact form, no login needed)
CREATE TABLE IF NOT EXISTS inquiries (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(50),
  category VARCHAR(100) NOT NULL DEFAULT 'General',
  subject VARCHAR(500) NOT NULL,
  message TEXT NOT NULL,
  status VARCHAR(50) DEFAULT 'New',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Patient reviews (public submit, staff moderate)
CREATE TABLE IF NOT EXISTS reviews (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  patient_name VARCHAR(255) NOT NULL,
  rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
  review_text TEXT NOT NULL,
  department VARCHAR(255),
  is_approved TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_reviews_approved (is_approved),
  INDEX idx_reviews_created_at (created_at DESC)
);
