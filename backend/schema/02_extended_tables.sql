-- Extended modules: Inventory, HR/Payroll, Visitors, Users

CREATE TABLE IF NOT EXISTS inventory_items (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  category VARCHAR(100) DEFAULT 'Consumable',
  item_type VARCHAR(100) DEFAULT 'Consumable',
  unit VARCHAR(50),
  quantity INT DEFAULT 0,
  reorder_level INT DEFAULT 20,
  unit_price DECIMAL(10,2) DEFAULT 0,
  vendor VARCHAR(255),
  location VARCHAR(255),
  asset_tag VARCHAR(100),
  status VARCHAR(50) DEFAULT 'In Stock',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_inventory_status (status)
);

CREATE TABLE IF NOT EXISTS purchase_orders (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  po_number VARCHAR(50) UNIQUE NOT NULL,
  vendor_name VARCHAR(255) NOT NULL,
  item_description TEXT,
  quantity INT DEFAULT 1,
  unit_price DECIMAL(10,2) DEFAULT 0,
  total_amount DECIMAL(12,2) DEFAULT 0,
  order_date DATE DEFAULT (CURRENT_DATE),
  expected_date DATE,
  received_date DATE,
  status VARCHAR(50) DEFAULT 'Pending',
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_po_status (status)
);

CREATE TABLE IF NOT EXISTS hr_employees (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  emp_id VARCHAR(50) UNIQUE NOT NULL,
  name VARCHAR(255) NOT NULL,
  role VARCHAR(100) NOT NULL,
  department VARCHAR(255),
  phone VARCHAR(50),
  email VARCHAR(255),
  joining_date DATE DEFAULT (CURRENT_DATE),
  salary DECIMAL(12,2) DEFAULT 0,
  shift VARCHAR(50) DEFAULT 'General',
  status VARCHAR(50) DEFAULT 'Active',
  address TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_hr_emp_status (status)
);

CREATE TABLE IF NOT EXISTS hr_payroll (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  employee_id CHAR(36),
  emp_name VARCHAR(255),
  month VARCHAR(20) NOT NULL,
  year INT NOT NULL,
  basic_salary DECIMAL(12,2) DEFAULT 0,
  allowances DECIMAL(12,2) DEFAULT 0,
  deductions DECIMAL(12,2) DEFAULT 0,
  net_salary DECIMAL(12,2) DEFAULT 0,
  status VARCHAR(50) DEFAULT 'Pending',
  paid_date DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (employee_id) REFERENCES hr_employees(id) ON DELETE CASCADE,
  INDEX idx_payroll_month (month, year)
);

CREATE TABLE IF NOT EXISTS hr_attendance (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  employee_id CHAR(36),
  emp_name VARCHAR(255),
  date DATE NOT NULL,
  check_in TIME,
  check_out TIME,
  status VARCHAR(50) DEFAULT 'Present',
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (employee_id) REFERENCES hr_employees(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS hr_leaves (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  employee_id CHAR(36),
  emp_name VARCHAR(255),
  leave_type VARCHAR(50) DEFAULT 'Casual',
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  days INT DEFAULT 1,
  reason TEXT,
  status VARCHAR(50) DEFAULT 'Pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (employee_id) REFERENCES hr_employees(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS visitors (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  visitor_name VARCHAR(255) NOT NULL,
  patient_name VARCHAR(255),
  patient_id CHAR(36),
  relationship VARCHAR(100),
  phone VARCHAR(50),
  id_proof VARCHAR(255),
  check_in TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  check_out TIMESTAMP NULL,
  purpose TEXT,
  status VARCHAR(50) DEFAULT 'Checked In',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE SET NULL,
  INDEX idx_visitors_status (status)
);

-- Users & roles (replaces Supabase auth.users + user_profiles)
-- password_hash uses bcrypt, managed by the Express backend.
CREATE TABLE IF NOT EXISTS user_profiles (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(255) NOT NULL,
  role VARCHAR(50) NOT NULL DEFAULT 'receptionist',
  department VARCHAR(255),
  phone VARCHAR(50),
  status VARCHAR(50) DEFAULT 'Active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
