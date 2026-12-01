-- Seed data matching the demo dataset of the app

INSERT INTO departments (name, code, description) VALUES
('General Medicine', 'GEN', 'Primary care and internal medicine'),
('Cardiology', 'CARD', 'Heart and vascular care'),
('Orthopedics', 'ORTH', 'Bone and joint care'),
('Pediatrics', 'PED', 'Child healthcare')
ON DUPLICATE KEY UPDATE name = VALUES(name);

INSERT INTO wards (name, type, floor, total_beds, charge_per_day) VALUES
('General Ward A', 'General', 1, 20, 800),
('General Ward B', 'General', 1, 20, 800),
('ICU', 'ICU', 2, 10, 5000),
('Private Rooms', 'Private', 3, 15, 2500);

INSERT INTO staff (name, role, department, specialization, phone, email, qualification, shift, status, consultation_fee) VALUES
('Dr. Ayesha Rahman', 'Doctor', 'Cardiology', 'Interventional Cardiologist', '+8801711000001', 'ayesha@hospital.com', 'MBBS, FCPS', 'Morning', 'Active', 800),
('Dr. Mahmud Hasan', 'Doctor', 'Orthopedics', 'Orthopedic Surgeon', '+8801711000002', 'mahmud@hospital.com', 'MBBS, MS (Ortho)', 'Evening', 'Active', 700),
('Dr. Farhana Islam', 'Doctor', 'General Medicine', 'Internal Medicine', '+8801711000003', 'farhana@hospital.com', 'MBBS, FCPS', 'Morning', 'Active', 500),
('Nurse Karim Uddin', 'Nurse', 'ICU', 'Critical Care', '+8801711000004', 'karim@hospital.com', 'BNP', 'Night', 'Active', 0),
('Nurse Salma Begum', 'Nurse', 'General Ward A', 'General', '+8801711000005', 'salma@hospital.com', 'Diploma in Nursing', 'Morning', 'Active', 0);

INSERT INTO lab_tests (test_name, category, sample_type, normal_range, price) VALUES
('Complete Blood Count (CBC)', 'Pathology', 'Blood', 'See report', 300),
('Fasting Blood Sugar', 'Pathology', 'Blood', '70-100 mg/dL', 150),
('Lipid Profile', 'Pathology', 'Blood', 'See report', 500),
('Urine Routine', 'Pathology', 'Urine', 'See report', 200),
('Chest X-Ray', 'Radiology', 'N/A', 'Normal', 400);

INSERT INTO medicines (name, generic_name, brand, category, form, strength, unit, gst_rate, selling_price, purchase_price, reorder_level) VALUES
('Paracetamol 500mg', 'Paracetamol', 'Napa', 'Analgesic', 'Tablet', '500mg', 'Strip', 0, 1.5, 1, 200),
('Amoxicillin 250mg', 'Amoxicillin', 'Moxacil', 'Antibiotic', 'Capsule', '250mg', 'Strip', 0, 4, 3, 150),
('Amlodipine 5mg', 'Amlodipine', 'Amlovas', 'Antihypertensive', 'Tablet', '5mg', 'Strip', 0, 3, 2, 100),
('Metformin 500mg', 'Metformin', 'Comet', 'Antidiabetic', 'Tablet', '500mg', 'Strip', 0, 2.5, 1.8, 150),
('Omeprazole 20mg', 'Omeprazole', 'Losectil', 'PPI', 'Capsule', '20mg', 'Strip', 0, 3.5, 2.5, 100);
