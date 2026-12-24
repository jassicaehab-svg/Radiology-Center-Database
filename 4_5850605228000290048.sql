/* ==========================================================
   Radiology Center Management System
   SQL Server (T-SQL)
   Tables: Patient, Patient_Phone, Doctor, Machine, Technician,
           Scan_Type, Machine_Scan_Type, Scan
   ========================================================== */

-- ==========================================================
-- PART 1: DDL
-- ==========================================================

-- Drop the database if it already exists, so the script can be executed more than once
USE master;
GO

IF DB_ID('RadiologyCenterDB') IS NOT NULL
BEGIN
    ALTER DATABASE RadiologyCenterDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RadiologyCenterDB;
END
GO

CREATE DATABASE RadiologyCenterDB;
GO

USE RadiologyCenterDB;
GO

-- ---------- Tables without foreign keys (created first) ----------

CREATE TABLE Patient (
    Patient_ID  INT IDENTITY(1,1) PRIMARY KEY,
    Name        NVARCHAR(100) NOT NULL,
    Gender      CHAR(1)       NOT NULL CHECK (Gender IN ('M', 'F')),
    Birth_Date  DATE          NOT NULL
);

CREATE TABLE Doctor (
    Doctor_ID       INT IDENTITY(1,1) PRIMARY KEY,
    Name            NVARCHAR(100) NOT NULL,
    Specialization  NVARCHAR(50)  NOT NULL,
    Phone           VARCHAR(15)   UNIQUE
);

CREATE TABLE Machine (
    Machine_ID    INT IDENTITY(1,1) PRIMARY KEY,
    Machine_Name  NVARCHAR(100) NOT NULL,
    Type          NVARCHAR(30)  NOT NULL CHECK (Type IN ('X-Ray', 'MRI', 'CT', 'Ultrasound')),
    Status        NVARCHAR(30)  NOT NULL DEFAULT 'Available'
                  CHECK (Status IN ('Available', 'Maintenance', 'Out of Service'))
);

CREATE TABLE Technician (
    Technician_ID  INT IDENTITY(1,1) PRIMARY KEY,
    Name           NVARCHAR(100) NOT NULL,
    Phone          VARCHAR(15)   UNIQUE,
    Shift          NVARCHAR(20)  NOT NULL CHECK (Shift IN ('Morning', 'Evening', 'Night'))
);

CREATE TABLE Scan_Type (
    Scan_Type_ID  INT IDENTITY(1,1) PRIMARY KEY,
    Type_Name     NVARCHAR(100) NOT NULL UNIQUE,
    Body_Part     NVARCHAR(50)  NOT NULL
);

-- ---------- Table that resolves the multivalued attribute (Patient phones) ----------

CREATE TABLE Patient_Phone (
    Patient_ID  INT         NOT NULL,
    Phone       VARCHAR(15) NOT NULL UNIQUE,
    CONSTRAINT PK_Patient_Phone PRIMARY KEY (Patient_ID, Phone),
    CONSTRAINT FK_PatientPhone_Patient FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

-- ---------- Junction table that resolves the M:N relationship (Machine - Scan_Type) ----------

CREATE TABLE Machine_Scan_Type (
    Machine_ID    INT NOT NULL,
    Scan_Type_ID  INT NOT NULL,
    CONSTRAINT PK_Machine_Scan_Type PRIMARY KEY (Machine_ID, Scan_Type_ID),
    CONSTRAINT FK_MST_Machine  FOREIGN KEY (Machine_ID)   REFERENCES Machine(Machine_ID),
    CONSTRAINT FK_MST_ScanType FOREIGN KEY (Scan_Type_ID) REFERENCES Scan_Type(Scan_Type_ID)
);

-- ---------- Main child table (has 5 foreign keys, created last) ----------

CREATE TABLE Scan (
    Scan_ID        INT IDENTITY(1,1) PRIMARY KEY,
    Scan_Date      DATE           NOT NULL DEFAULT GETDATE(),
    Price          DECIMAL(8,2)   NOT NULL CHECK (Price > 0),
    Result         NVARCHAR(255)  NULL,
    Patient_ID     INT NOT NULL,
    Doctor_ID      INT NOT NULL,
    Machine_ID     INT NOT NULL,
    Technician_ID  INT NOT NULL,
    Scan_Type_ID   INT NOT NULL,
    CONSTRAINT FK_Scan_Patient    FOREIGN KEY (Patient_ID)    REFERENCES Patient(Patient_ID),
    CONSTRAINT FK_Scan_Doctor     FOREIGN KEY (Doctor_ID)     REFERENCES Doctor(Doctor_ID),
    CONSTRAINT FK_Scan_Machine    FOREIGN KEY (Machine_ID)    REFERENCES Machine(Machine_ID),
    CONSTRAINT FK_Scan_Technician FOREIGN KEY (Technician_ID) REFERENCES Technician(Technician_ID),
    CONSTRAINT FK_Scan_ScanType   FOREIGN KEY (Scan_Type_ID)  REFERENCES Scan_Type(Scan_Type_ID)
);
GO

-- ALTER TABLE: add an Email column to Doctor
ALTER TABLE Doctor ADD Email VARCHAR(100) NULL;
GO

-- ==========================================================
-- PART 2: DML - INSERT
-- (order matters: parent tables first, then the child tables)
-- ==========================================================

INSERT INTO Doctor (Name, Specialization, Phone) VALUES
(N'Dr. Ahmed Hassan',  N'Radiology',   '01011111111'),
(N'Dr. Mona Ali',      N'Neurology',   '01022222222'),
(N'Dr. Khaled Samir',  N'Orthopedics', '01033333333'),
(N'Dr. Sara Mahmoud',  N'Cardiology',  '01044444444'),
(N'Dr. Omar Nabil',    N'Radiology',   '01055555555'),
(N'Dr. Laila Fathy',   N'Pediatrics',  '01066666666'),
(N'Dr. Hany Zaki',     N'Dermatology', '01077777777');

INSERT INTO Patient (Name, Gender, Birth_Date) VALUES
(N'Youssef Adel',   'M', '1990-05-14'),
(N'Mariam Samy',    'F', '1985-11-02'),
(N'Hassan Ibrahim', 'M', '1972-03-21'),
(N'Nour Khaled',    'F', '2001-07-30'),
(N'Ali Mostafa',    'M', '1998-01-09'),
(N'Salma Tarek',    'F', '2010-09-18'),
(N'Mahmoud Reda',   'M', '1965-12-25'),
(N'Hana Ashraf',    'F', '1993-04-04');

-- A patient can have more than one phone number (multivalued attribute)
INSERT INTO Patient_Phone (Patient_ID, Phone) VALUES
(1, '01111111111'),
(1, '01299999991'),
(2, '01122222222'),
(3, '01133333333'),
(3, '01299999993'),
(4, '01144444444'),
(5, '01155555555'),
(6, '01166666666'),
(7, '01177777777'),
(8, '01188888888');

INSERT INTO Machine (Machine_Name, Type, Status) VALUES
(N'X-Ray Machine 1', 'X-Ray',      'Available'),
(N'MRI Scanner 1',   'MRI',        'Available'),
(N'CT Scanner 1',    'CT',         'Maintenance'),
(N'Ultrasound 1',    'Ultrasound', 'Available'),
(N'X-Ray Machine 2', 'X-Ray',      'Available');

INSERT INTO Technician (Name, Phone, Shift) VALUES
(N'Mohamed Gamal', '01200000001', 'Morning'),
(N'Rania Salah',   '01200000002', 'Evening'),
(N'Tamer Ezzat',   '01200000003', 'Night'),
(N'Dina Fouad',    '01200000004', 'Morning'),
(N'Amr Wael',      '01200000005', 'Evening');

INSERT INTO Scan_Type (Type_Name, Body_Part) VALUES
(N'Chest X-Ray',          N'Chest'),
(N'Brain MRI',            N'Head'),
(N'Abdomen CT',           N'Abdomen'),
(N'Knee X-Ray',           N'Knee'),
(N'Pelvic Ultrasound',    N'Pelvis'),
(N'Spine MRI',            N'Spine'),
(N'Echo Ultrasound',      N'Heart'),
(N'Hand X-Ray',           N'Hand'),
(N'Head CT',              N'Head'),
(N'Abdominal Ultrasound', N'Abdomen'),
(N'Shoulder MRI',         N'Shoulder');

-- Which scan types each machine supports (M:N)
INSERT INTO Machine_Scan_Type (Machine_ID, Scan_Type_ID) VALUES
(1, 1), (1, 4), (1, 8),
(5, 1), (5, 4), (5, 8),
(2, 2), (2, 6), (2, 11),
(3, 3), (3, 9),
(4, 5), (4, 7), (4, 10);

-- Scan columns: Scan_Date, Price, Result, Patient_ID, Doctor_ID, Machine_ID, Technician_ID, Scan_Type_ID
INSERT INTO Scan (Scan_Date, Price, Result, Patient_ID, Doctor_ID, Machine_ID, Technician_ID, Scan_Type_ID) VALUES
('2026-11-02',  250.00, N'Normal',              1, 1, 1, 1, 1),
('2026-11-05', 1800.00, N'Small cyst detected', 2, 2, 2, 2, 2),
('2026-11-08', 1500.00, N'Normal',              3, 3, 3, 3, 3),
('2026-11-10',  300.00, N'Minor fracture',      4, 3, 1, 1, 4),
('2026-11-12',  400.00, N'Normal',              2, 1, 4, 4, 5),
('2026-11-15', 2000.00, N'Disc herniation',     7, 2, 2, 2, 6),
('2026-11-18',  250.00, N'Pneumonia signs',     5, 5, 5, 5, 1),
('2026-11-20',  700.00, N'Normal',              8, 4, 4, 4, 7),
('2026-11-22',  200.00, N'Normal',              6, 6, 1, 1, 8),
('2026-11-25', 1400.00, NULL,                   1, 2, 3, 3, 9),
('2026-12-01',  450.00, N'Gallstones',          3, 5, 4, 4, 10),
('2026-12-05', 1900.00, NULL,                   4, 3, 2, 2, 11);
GO

-- ==========================================================
-- PART 3: UPDATE and DELETE (both with WHERE)
-- ==========================================================

-- Update 1: the CT machine is back in service
UPDATE Machine
SET Status = 'Available'
WHERE Machine_ID = 3;

-- Update 2: add an email for one doctor
UPDATE Doctor
SET Email = 'ahmed.hassan@radiology.com'
WHERE Doctor_ID = 1;

-- Update 3: write the pending result of the head CT
UPDATE Scan
SET Result = N'Normal'
WHERE Scan_ID = 10;

-- Delete: remove a cancelled scan
DELETE FROM Scan
WHERE Scan_ID = 12;
GO

-- ==========================================================
-- PART 4: QUERIES
-- ==========================================================

-- Query 1: scans that cost more than 500 and are MRI or CT scans (WHERE + AND/OR)
SELECT S.Scan_ID, ST.Type_Name, S.Scan_Date, S.Price
FROM Scan S
INNER JOIN Scan_Type ST ON S.Scan_Type_ID = ST.Scan_Type_ID
WHERE S.Price > 500 AND (ST.Type_Name LIKE '%MRI%' OR ST.Type_Name LIKE '%CT%');

-- Query 2: scans done during November 2026 (BETWEEN)
SELECT Scan_ID, Scan_Date, Price
FROM Scan
WHERE Scan_Date BETWEEN '2026-11-01' AND '2026-11-30';

-- Query 3: machines of type MRI or CT (IN)
SELECT Machine_ID, Machine_Name, Type, Status
FROM Machine
WHERE Type IN ('MRI', 'CT');

-- Query 4: patients whose name starts with M (LIKE)
SELECT Patient_ID, Name, Birth_Date
FROM Patient
WHERE Name LIKE 'M%';

-- Query 5: the 3 most expensive scans (ORDER BY + TOP)
SELECT TOP 3 ST.Type_Name, S.Price
FROM Scan S
INNER JOIN Scan_Type ST ON S.Scan_Type_ID = ST.Scan_Type_ID
ORDER BY S.Price DESC;

-- Query 6: the distinct body parts that can be scanned (DISTINCT)
SELECT DISTINCT Body_Part
FROM Scan_Type
ORDER BY Body_Part;

-- Query 7: patient age calculated from Birth_Date (derived attribute)
SELECT Name, Birth_Date, DATEDIFF(YEAR, Birth_Date, GETDATE()) AS Age
FROM Patient
ORDER BY Age DESC;

-- Query 8: scans count, average, highest and lowest price for each machine type (INNER JOIN + GROUP BY)
SELECT M.Type, COUNT(S.Scan_ID) AS Total_Scans, AVG(S.Price) AS Avg_Price,
       MAX(S.Price) AS Max_Price, MIN(S.Price) AS Min_Price
FROM Scan S
INNER JOIN Machine M ON S.Machine_ID = M.Machine_ID
GROUP BY M.Type;

-- Query 9: doctors whose requested scans total more than 1000 (GROUP BY + HAVING)
SELECT D.Name, COUNT(S.Scan_ID) AS Total_Scans, SUM(S.Price) AS Total_Price
FROM Scan S
INNER JOIN Doctor D ON S.Doctor_ID = D.Doctor_ID
GROUP BY D.Name
HAVING SUM(S.Price) > 1000;

-- Query 10: full scan details from six tables (INNER JOIN)
SELECT S.Scan_ID, ST.Type_Name, S.Scan_Date, S.Price,
       P.Name AS Patient, D.Name AS Doctor,
       M.Machine_Name AS Machine, T.Name AS Technician
FROM Scan S
INNER JOIN Scan_Type  ST ON S.Scan_Type_ID  = ST.Scan_Type_ID
INNER JOIN Patient    P  ON S.Patient_ID    = P.Patient_ID
INNER JOIN Doctor     D  ON S.Doctor_ID     = D.Doctor_ID
INNER JOIN Machine    M  ON S.Machine_ID    = M.Machine_ID
INNER JOIN Technician T  ON S.Technician_ID = T.Technician_ID
ORDER BY S.Scan_Date;

-- Query 11: all doctors with their scan count, including doctors with no scans (LEFT JOIN)
SELECT D.Name, D.Specialization, COUNT(S.Scan_ID) AS Total_Scans
FROM Doctor D
LEFT JOIN Scan S ON D.Doctor_ID = S.Doctor_ID
GROUP BY D.Name, D.Specialization
ORDER BY Total_Scans DESC;

-- Query 12: scans whose price is above the average price (Subquery)
SELECT S.Scan_ID, ST.Type_Name, S.Price
FROM Scan S
INNER JOIN Scan_Type ST ON S.Scan_Type_ID = ST.Scan_Type_ID
WHERE S.Price > (SELECT AVG(Price) FROM Scan);

-- Query 13: scan types supported by each machine, through the junction table (M:N)
SELECT M.Machine_Name, ST.Type_Name
FROM Machine M
INNER JOIN Machine_Scan_Type MST ON M.Machine_ID = MST.Machine_ID
INNER JOIN Scan_Type ST          ON MST.Scan_Type_ID = ST.Scan_Type_ID
ORDER BY M.Machine_Name, ST.Type_Name;

-- Query 14: number of phone numbers for each patient (multivalued attribute, LEFT JOIN)
SELECT P.Name, COUNT(PP.Phone) AS Phone_Count
FROM Patient P
LEFT JOIN Patient_Phone PP ON P.Patient_ID = PP.Patient_ID
GROUP BY P.Name
ORDER BY Phone_Count DESC;
GO

-- ==========================================================
-- PART 5: BACKUP (.bak file)
-- Change the path to a folder that exists on your computer.
-- ==========================================================
-- BACKUP DATABASE RadiologyCenterDB
-- TO DISK = 'C:\Backup\RadiologyCenterDB.bak';
