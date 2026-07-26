-- ============================================================
-- Smart Clinic Database System
-- CS350 – Introduction to Database
-- ============================================================

-- ─────────────────────────────────────────
-- 0. Create & select database
-- ─────────────────────────────────────────
DROP DATABASE IF EXISTS SmartClinicDB;
CREATE DATABASE SmartClinicDB;
USE SmartClinicDB;

-- ─────────────────────────────────────────
-- 1. TABLES
-- ─────────────────────────────────────────

-- Person supertype (EER Generalization/Specialization)
CREATE TABLE Person (
    PersonID     INT          NOT NULL AUTO_INCREMENT,
    FirstName    VARCHAR(50)  NOT NULL,
    LastName     VARCHAR(50)  NOT NULL,
    DateOfBirth  DATE         NOT NULL,
    Gender       ENUM('Male','Female','Other') NOT NULL,
    Phone        VARCHAR(20)  NOT NULL UNIQUE,
    Email        VARCHAR(100) UNIQUE,
    PersonType   ENUM('Patient','Doctor','Staff') NOT NULL,
    PRIMARY KEY (PersonID)
);

-- Patient subtype
CREATE TABLE Patient (
    PatientID       INT          NOT NULL,
    BloodType       ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-'),
    InsuranceNumber VARCHAR(30)  UNIQUE,
    EmergencyContact VARCHAR(100),
    PRIMARY KEY (PatientID),
    FOREIGN KEY (PatientID) REFERENCES Person(PersonID) ON DELETE CASCADE
);

-- Doctor subtype
CREATE TABLE Doctor (
    DoctorID        INT         NOT NULL,
    Specialty       VARCHAR(80) NOT NULL,
    LicenseNumber   VARCHAR(30) NOT NULL UNIQUE,
    YearsExperience INT         DEFAULT 0,
    ConsultationFee DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (DoctorID),
    FOREIGN KEY (DoctorID) REFERENCES Person(PersonID) ON DELETE CASCADE
);

-- Staff subtype
CREATE TABLE Staff (
    StaffID    INT         NOT NULL,
    Role       VARCHAR(50) NOT NULL,
    Department VARCHAR(50) NOT NULL,
    Salary     DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (StaffID),
    FOREIGN KEY (StaffID) REFERENCES Person(PersonID) ON DELETE CASCADE
);

-- Appointment
CREATE TABLE Appointment (
    AppointmentID   INT      NOT NULL AUTO_INCREMENT,
    PatientID       INT      NOT NULL,
    DoctorID        INT      NOT NULL,
    AppointmentDate DATE     NOT NULL,
    AppointmentTime TIME     NOT NULL,
    Status          ENUM('Scheduled','Completed','Cancelled','No-Show') NOT NULL DEFAULT 'Scheduled',
    Notes           TEXT,
    PRIMARY KEY (AppointmentID),
    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
    FOREIGN KEY (DoctorID)  REFERENCES Doctor(DoctorID)
);

-- Medicine
CREATE TABLE Medicine (
    MedicineID   INT           NOT NULL AUTO_INCREMENT,
    Name         VARCHAR(100)  NOT NULL UNIQUE,
    Category     VARCHAR(50)   NOT NULL,
    UnitPrice    DECIMAL(8,2)  NOT NULL,
    StockQty     INT           NOT NULL DEFAULT 0,
    ExpiryDate   DATE,
    PRIMARY KEY (MedicineID)
);

-- Treatment
CREATE TABLE Treatment (
    TreatmentID     INT          NOT NULL AUTO_INCREMENT,
    AppointmentID   INT          NOT NULL,
    Diagnosis       TEXT         NOT NULL,
    TreatmentPlan   TEXT,
    StartDate       DATE         NOT NULL,
    EndDate         DATE,
    PRIMARY KEY (TreatmentID),
    FOREIGN KEY (AppointmentID) REFERENCES Appointment(AppointmentID)
);

-- Prescription (Treatment ↔ Medicine)
CREATE TABLE Prescription (
    PrescriptionID  INT     NOT NULL AUTO_INCREMENT,
    TreatmentID     INT     NOT NULL,
    MedicineID      INT     NOT NULL,
    Dosage          VARCHAR(80) NOT NULL,
    DurationDays    INT     NOT NULL,
    PRIMARY KEY (PrescriptionID),
    FOREIGN KEY (TreatmentID) REFERENCES Treatment(TreatmentID),
    FOREIGN KEY (MedicineID)  REFERENCES Medicine(MedicineID)
);

-- Payment
CREATE TABLE Payment (
    PaymentID       INT           NOT NULL AUTO_INCREMENT,
    AppointmentID   INT           NOT NULL,
    Amount          DECIMAL(10,2) NOT NULL,
    PaymentDate     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Method          ENUM('Cash','Credit Card','Insurance','Bank Transfer') NOT NULL,
    Status          ENUM('Paid','Pending','Refunded') NOT NULL DEFAULT 'Pending',
    PRIMARY KEY (PaymentID),
    FOREIGN KEY (AppointmentID) REFERENCES Appointment(AppointmentID)
);

-- Audit log table (used by TRIGGER)
CREATE TABLE PaymentAuditLog (
    LogID       INT          NOT NULL AUTO_INCREMENT,
    PaymentID   INT          NOT NULL,
    OldStatus   VARCHAR(20),
    NewStatus   VARCHAR(20),
    ChangedAt   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (LogID)
);

-- ─────────────────────────────────────────
-- 2. DATA INSERTION
-- ─────────────────────────────────────────

-- Person rows
INSERT INTO Person (FirstName, LastName, DateOfBirth, Gender, Phone, Email, PersonType) VALUES
('Ahmed',   'Al-Rashid',  '1985-03-12', 'Male',   '0501112222', 'ahmed.rashid@email.com',   'Doctor'),
('Sara',    'Johnson',    '1990-07-24', 'Female', '0502223333', 'sara.johnson@email.com',    'Doctor'),
('Omar',    'Al-Farsi',   '1978-11-05', 'Male',   '0503334444', 'omar.alfarsi@email.com',    'Doctor'),
('Layla',   'Hassan',     '1992-01-30', 'Female', '0504445555', 'layla.hassan@email.com',    'Doctor'),
('Khalid',  'Nasser',     '1969-06-18', 'Male',   '0505556666', 'khalid.nasser@email.com',   'Doctor'),
('Fatima',  'Al-Zahra',   '1995-09-14', 'Female', '0511112222', 'fatima.z@email.com',        'Patient'),
('Yusuf',   'Malik',      '1988-04-22', 'Male',   '0512223333', 'yusuf.malik@email.com',     'Patient'),
('Nour',    'Ibrahim',    '2001-12-03', 'Female', '0513334444', 'nour.ibrahim@email.com',     'Patient'),
('Tariq',   'Salem',      '1975-08-09', 'Male',   '0514445555', 'tariq.salem@email.com',     'Patient'),
('Hana',    'Qasim',      '1999-02-17', 'Female', '0515556666', 'hana.qasim@email.com',      'Patient'),
('Rami',    'Othman',     '1983-05-25', 'Male',   '0516667777', 'rami.othman@email.com',     'Patient'),
('Zainab',  'Youssef',    '1970-10-11', 'Female', '0517778888', 'zainab.y@email.com',        'Patient'),
('Ali',     'Karimi',     '1980-03-07', 'Male',   '0521112222', 'ali.karimi@email.com',      'Staff'),
('Mona',    'Saad',       '1993-07-19', 'Female', '0522223333', 'mona.saad@email.com',       'Staff'),
('Hassan',  'Badr',       '1987-11-28', 'Male',   '0523334444', 'hassan.badr@email.com',     'Staff');

-- Doctor rows
INSERT INTO Doctor (DoctorID, Specialty, LicenseNumber, YearsExperience, ConsultationFee) VALUES
(1, 'Cardiology',       'LIC-CAR-001', 15, 350.00),
(2, 'Dermatology',      'LIC-DER-002', 10, 250.00),
(3, 'Orthopedics',      'LIC-ORT-003', 18, 400.00),
(4, 'Pediatrics',       'LIC-PED-004',  8, 200.00),
(5, 'General Practice', 'LIC-GEN-005', 22, 150.00);

-- Patient rows
INSERT INTO Patient (PatientID, BloodType, InsuranceNumber, EmergencyContact) VALUES
(6,  'O+',  'INS-2024-001', 'Spouse: 0599001111'),
(7,  'A-',  'INS-2024-002', 'Parent: 0599002222'),
(8,  'B+',  'INS-2024-003', 'Sibling: 0599003333'),
(9,  'AB+', 'INS-2024-004', 'Spouse: 0599004444'),
(10, 'O-',  'INS-2024-005', 'Parent: 0599005555'),
(11, 'A+',  'INS-2024-006', 'Spouse: 0599006666'),
(12, 'B-',  NULL,           'Son: 0599007777');

-- Staff rows
INSERT INTO Staff (StaffID, Role, Department, Salary) VALUES
(13, 'Receptionist', 'Front Desk',  4500.00),
(14, 'Nurse',        'Cardiology',  6000.00),
(15, 'Lab Technician','Laboratory', 5500.00);

-- Medicine rows
INSERT INTO Medicine (Name, Category, UnitPrice, StockQty, ExpiryDate) VALUES
('Amoxicillin 500mg',  'Antibiotic',    12.50,  200, '2026-06-30'),
('Metformin 850mg',    'Antidiabetic',   8.00,  300, '2026-09-15'),
('Atorvastatin 20mg',  'Statin',        15.00,  150, '2026-12-31'),
('Ibuprofen 400mg',    'NSAID',          5.00,  500, '2027-03-20'),
('Omeprazole 20mg',    'PPI',            9.50,  250, '2026-08-10'),
('Paracetamol 500mg',  'Analgesic',      3.00,  600, '2027-01-15'),
('Amlodipine 5mg',     'Antihypertensive',18.00,120, '2026-11-25');

-- Appointment rows
INSERT INTO Appointment (PatientID, DoctorID, AppointmentDate, AppointmentTime, Status, Notes) VALUES
(6,  1, '2024-01-10', '09:00:00', 'Completed', 'Routine cardiac checkup'),
(7,  2, '2024-01-11', '10:30:00', 'Completed', 'Skin rash evaluation'),
(8,  4, '2024-01-12', '11:00:00', 'Completed', 'Child fever and cough'),
(9,  3, '2024-01-13', '14:00:00', 'Completed', 'Knee pain assessment'),
(10, 5, '2024-01-14', '15:30:00', 'Completed', 'General checkup'),
(11, 1, '2024-01-15', '09:30:00', 'Completed', 'Hypertension follow-up'),
(12, 5, '2024-01-16', '11:30:00', 'Completed', 'Diabetes management'),
(6,  1, '2024-02-01', '09:00:00', 'Scheduled', 'Follow-up cardiac test'),
(7,  3, '2024-02-05', '13:00:00', 'Cancelled', 'Patient rescheduled'),
(8,  4, '2024-02-10', '10:00:00', 'Scheduled', 'Vaccination appointment');

-- Treatment rows
INSERT INTO Treatment (AppointmentID, Diagnosis, TreatmentPlan, StartDate, EndDate) VALUES
(1, 'Mild hypertension',         'Lifestyle changes + medication',   '2024-01-10', '2024-04-10'),
(2, 'Contact dermatitis',        'Topical corticosteroids + rest',   '2024-01-11', '2024-01-25'),
(3, 'Upper respiratory infection','Antibiotics + rest',              '2024-01-12', '2024-01-19'),
(4, 'Meniscus tear (left knee)', 'Physiotherapy + NSAIDs',          '2024-01-13', '2024-04-13'),
(5, 'Type 2 Diabetes',           'Metformin + diet control',        '2024-01-14', '2024-07-14'),
(6, 'Hypertension Stage 1',      'Amlodipine + low-sodium diet',    '2024-01-15', '2024-07-15'),
(7, 'Type 2 Diabetes (follow-up)','Adjusted Metformin dosage',      '2024-01-16', '2024-07-16');

-- Prescription rows
INSERT INTO Prescription (TreatmentID, MedicineID, Dosage, DurationDays) VALUES
(1, 3, 'Once daily at night',       90),
(1, 7, 'Once daily in the morning', 90),
(2, 4, 'Twice daily after meals',   14),
(3, 1, 'Three times daily',          7),
(3, 6, 'Every 6 hours as needed',    7),
(4, 4, 'Three times daily',         30),
(5, 2, 'Twice daily with meals',   180),
(6, 7, 'Once daily',               180),
(7, 2, 'Once daily (increased)',   180);

-- Payment rows
INSERT INTO Payment (AppointmentID, Amount, PaymentDate, Method, Status) VALUES
(1, 350.00, '2024-01-10 09:45:00', 'Insurance',     'Paid'),
(2, 250.00, '2024-01-11 11:00:00', 'Credit Card',   'Paid'),
(3, 200.00, '2024-01-12 11:30:00', 'Cash',          'Paid'),
(4, 400.00, '2024-01-13 14:30:00', 'Bank Transfer', 'Paid'),
(5, 150.00, '2024-01-14 16:00:00', 'Cash',          'Paid'),
(6, 350.00, '2024-01-15 10:00:00', 'Insurance',     'Paid'),
(7, 150.00, '2024-01-16 12:00:00', 'Credit Card',   'Paid'),
(8, 350.00, '2024-02-01 08:00:00', 'Insurance',     'Pending');

-- ─────────────────────────────────────────
-- 3. SQL OPERATIONS (Task 3)
-- ─────────────────────────────────────────

-- ── 3.1 SELECT statements ──────────────────────────────────
-- List all patients with their blood type and insurance number
SELECT
    p.PersonID,
    CONCAT(p.FirstName, ' ', p.LastName) AS FullName,
    p.Gender,
    p.DateOfBirth,
    pa.BloodType,
    pa.InsuranceNumber
FROM Person p
JOIN Patient pa ON p.PersonID = pa.PatientID
ORDER BY p.LastName;

-- List all doctors with their specialty and consultation fee
SELECT
    CONCAT(p.FirstName, ' ', p.LastName) AS DoctorName,
    d.Specialty,
    d.LicenseNumber,
    d.YearsExperience,
    d.ConsultationFee
FROM Person p
JOIN Doctor d ON p.PersonID = d.DoctorID
ORDER BY d.Specialty;

-- ── 3.2 JOIN queries ───────────────────────────────────────
-- Full appointment details: patient name, doctor name, date, time, status
SELECT
    a.AppointmentID,
    CONCAT(pt.FirstName, ' ', pt.LastName) AS PatientName,
    CONCAT(dr.FirstName, ' ', dr.LastName) AS DoctorName,
    d.Specialty,
    a.AppointmentDate,
    a.AppointmentTime,
    a.Status,
    a.Notes
FROM Appointment a
JOIN Person pt ON a.PatientID  = pt.PersonID
JOIN Person dr ON a.DoctorID   = dr.PersonID
JOIN Doctor d  ON a.DoctorID   = d.DoctorID
ORDER BY a.AppointmentDate, a.AppointmentTime;

-- Treatment with medicine prescribed (multi-table JOIN)
SELECT
    CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
    t.Diagnosis,
    m.Name   AS Medicine,
    pr.Dosage,
    pr.DurationDays
FROM Treatment t
JOIN Appointment a    ON t.AppointmentID  = a.AppointmentID
JOIN Person p         ON a.PatientID      = p.PersonID
JOIN Prescription pr  ON t.TreatmentID    = pr.TreatmentID
JOIN Medicine m       ON pr.MedicineID    = m.MedicineID
ORDER BY PatientName;

-- ── 3.3 Nested queries ─────────────────────────────────────
-- Find patients who have had more than one appointment
SELECT
    CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
    p.Phone
FROM Person p
WHERE p.PersonID IN (
    SELECT PatientID
    FROM Appointment
    GROUP BY PatientID
    HAVING COUNT(*) > 1
);

-- Find medicines that have never been prescribed
SELECT Name, Category, StockQty
FROM Medicine
WHERE MedicineID NOT IN (
    SELECT DISTINCT MedicineID FROM Prescription
);

-- ── 3.4 Aggregate functions with GROUP BY ──────────────────
-- Total revenue collected per doctor
SELECT
    CONCAT(p.FirstName, ' ', p.LastName) AS DoctorName,
    d.Specialty,
    COUNT(a.AppointmentID)       AS TotalAppointments,
    SUM(pay.Amount)              AS TotalRevenue,
    AVG(pay.Amount)              AS AvgPayment
FROM Doctor d
JOIN Person p      ON d.DoctorID       = p.PersonID
JOIN Appointment a ON d.DoctorID       = a.DoctorID
JOIN Payment pay   ON a.AppointmentID  = pay.AppointmentID
WHERE pay.Status = 'Paid'
GROUP BY d.DoctorID, p.FirstName, p.LastName, d.Specialty
ORDER BY TotalRevenue DESC;

-- Count appointments per status
SELECT
    Status,
    COUNT(*) AS Total
FROM Appointment
GROUP BY Status
ORDER BY Total DESC;

-- Number of prescriptions per medicine
SELECT
    m.Name,
    m.Category,
    COUNT(pr.PrescriptionID) AS TimesPrescribed
FROM Medicine m
LEFT JOIN Prescription pr ON m.MedicineID = pr.MedicineID
GROUP BY m.MedicineID, m.Name, m.Category
ORDER BY TimesPrescribed DESC;

-- ── 3.5 UPDATE and DELETE statements ───────────────────────
-- UPDATE: Mark cancelled appointment as No-Show
UPDATE Appointment
SET Status = 'No-Show'
WHERE AppointmentID = 9;

-- UPDATE: Increase stock of Paracetamol by 100 units
UPDATE Medicine
SET StockQty = StockQty + 100
WHERE Name = 'Paracetamol 500mg';

-- UPDATE: Apply 10% discount on pending payments
UPDATE Payment
SET Amount = Amount * 0.90
WHERE Status = 'Pending';

-- DELETE: Remove prescriptions for treatments that have ended (older than 6 months)
DELETE FROM Prescription
WHERE TreatmentID IN (
    SELECT TreatmentID FROM Treatment
    WHERE EndDate < DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
);

-- ── 3.6 VIEW ───────────────────────────────────────────────
-- View: Completed appointments with payment summary
CREATE VIEW vw_CompletedAppointmentSummary AS
SELECT
    a.AppointmentID,
    CONCAT(pt.FirstName, ' ', pt.LastName) AS PatientName,
    CONCAT(dr.FirstName, ' ', dr.LastName) AS DoctorName,
    doc.Specialty,
    a.AppointmentDate,
    t.Diagnosis,
    pay.Amount,
    pay.Method   AS PaymentMethod,
    pay.Status   AS PaymentStatus
FROM Appointment a
JOIN Person pt    ON a.PatientID    = pt.PersonID
JOIN Person dr    ON a.DoctorID     = dr.PersonID
JOIN Doctor doc   ON a.DoctorID     = doc.DoctorID
LEFT JOIN Treatment t  ON a.AppointmentID = t.AppointmentID
LEFT JOIN Payment pay  ON a.AppointmentID = pay.AppointmentID
WHERE a.Status = 'Completed';

-- Query the view
SELECT * FROM vw_CompletedAppointmentSummary;

-- ── 3.7 TRIGGER ────────────────────────────────────────────
-- Trigger: Log every payment status change to PaymentAuditLog
DELIMITER $$

CREATE TRIGGER trg_PaymentStatusChange
AFTER UPDATE ON Payment
FOR EACH ROW
BEGIN
    IF OLD.Status <> NEW.Status THEN
        INSERT INTO PaymentAuditLog (PaymentID, OldStatus, NewStatus, ChangedAt)
        VALUES (NEW.PaymentID, OLD.Status, NEW.Status, NOW());
    END IF;
END$$

DELIMITER ;

-- Test the trigger
UPDATE Payment SET Status = 'Paid' WHERE PaymentID = 8;
SELECT * FROM PaymentAuditLog;
