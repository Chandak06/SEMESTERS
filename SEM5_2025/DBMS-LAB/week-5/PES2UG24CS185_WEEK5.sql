-- DBMS Lab 4
-- Week 5: DML and Join SQL Queries
-- Smart Hostel Management System
-- SRN: PES2UG24CS185

CREATE DATABASE hostel;
USE hostel;

-- =========================================
-- TASK 1: DATABASE PREPARATION
-- =========================================

CREATE TABLE Hostel (
    Hostel_ID INT PRIMARY KEY,
    Hostel_Name VARCHAR(100) NOT NULL,
    Location VARCHAR(100) NOT NULL,
    Capacity INT NOT NULL DEFAULT 0,
    CHECK (Capacity >= 0)
);

DESC Hostel;

CREATE TABLE Staff (
    Staff_ID INT PRIMARY KEY,
    Staff_Name VARCHAR(100) NOT NULL,
    Salary DECIMAL(10,2) NOT NULL,
    Designation VARCHAR(50) NOT NULL DEFAULT 'Support Staff',
    Hostel_ID INT NOT NULL,
    Supervisor_ID INT,
    CHECK (Salary > 0),
    FOREIGN KEY (Hostel_ID)
        REFERENCES Hostel(Hostel_ID),
    FOREIGN KEY (Supervisor_ID)
        REFERENCES Staff(Staff_ID)
        ON DELETE SET NULL
);

DESC Staff;

CREATE TABLE Room (
    Hostel_ID INT,
    Room_Number INT,
    Floor INT NOT NULL DEFAULT 0,
    PRIMARY KEY (Hostel_ID, Room_Number),
    FOREIGN KEY (Hostel_ID)
        REFERENCES Hostel(Hostel_ID)
        ON DELETE CASCADE
);

DESC Room;

CREATE TABLE Bed (
    Hostel_ID INT,
    Room_Number INT,
    Bed_Number INT,
    Status VARCHAR(10) NOT NULL DEFAULT 'Vacant',
    PRIMARY KEY (Hostel_ID, Room_Number, Bed_Number),
    CHECK (Status IN ('Occupied', 'Vacant')),
    FOREIGN KEY (Hostel_ID, Room_Number)
        REFERENCES Room(Hostel_ID, Room_Number)
        ON DELETE CASCADE
);

DESC Bed;

CREATE TABLE Student (
    Student_ID INT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Middle_Name VARCHAR(50),
    Last_Name VARCHAR(50) NOT NULL,
    Gender CHAR(1) NOT NULL,
    DOB DATE NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE
);

DESC Student;

CREATE TABLE Student_Phone (
    Student_ID INT,
    Phone_Number VARCHAR(15),
    PRIMARY KEY (Student_ID, Phone_Number),
    FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID)
        ON DELETE CASCADE
);

DESC Student_Phone;

CREATE TABLE Facility (
    Facility_ID INT PRIMARY KEY,
    Facility_Name VARCHAR(100) NOT NULL,
    Operating_Hours VARCHAR(50) DEFAULT '24x7',
    Hostel_ID INT NOT NULL,
    FOREIGN KEY (Hostel_ID)
        REFERENCES Hostel(Hostel_ID)
        ON DELETE CASCADE
);

DESC Facility;

CREATE TABLE Uses (
    Student_ID INT,
    Facility_ID INT,
    Usage_Date DATE,
    PRIMARY KEY (Student_ID, Facility_ID, Usage_Date),
    FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID)
        ON DELETE CASCADE,
    FOREIGN KEY (Facility_ID)
        REFERENCES Facility(Facility_ID)
        ON DELETE CASCADE
);

DESC Uses;

CREATE TABLE Allocation (
    Allocation_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Hostel_ID INT NOT NULL,
    Room_Number INT NOT NULL,
    Allocation_Date DATE NOT NULL,
    Check_in_Date DATE NOT NULL,
    Check_out_Date DATE,
    FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID)
        ON DELETE CASCADE,
    FOREIGN KEY (Hostel_ID, Room_Number)
        REFERENCES Room(Hostel_ID, Room_Number)
        ON DELETE CASCADE
);

DESC Allocation;

CREATE TABLE Payment (
    Payment_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Payment_Date DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Payment_Type VARCHAR(30) NOT NULL,
    CHECK (Amount > 0),
    FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID)
);

DESC Payment;

CREATE TABLE Receipt (
    Receipt_ID INT PRIMARY KEY,
    Payment_ID INT NOT NULL UNIQUE,
    Receipt_Date DATE NOT NULL,
    FOREIGN KEY (Payment_ID)
        REFERENCES Payment(Payment_ID)
);

DESC Receipt;

SHOW TABLES;

-- Sample Data

INSERT INTO Hostel
(Hostel_ID, Hostel_Name, Location, Capacity)
VALUES
(1, 'Sunrise Hostel', 'North Campus', 120),
(2, 'Blue Ridge Hostel', 'South Campus', 90),
(3, 'Lake View Hostel', 'East Campus', 60);

INSERT INTO Staff
(Staff_ID, Staff_Name, Designation, Salary, Hostel_ID, Supervisor_ID)
VALUES
(1, 'Ramesh Iyer', 'Warden', 45000, 1, NULL),
(2, 'Sunil Kumar', 'Security', 22000, 1, 1),
(3, 'Geeta Rao', 'Cleaner', 18000, 1, 1),
(4, 'Anita Sharma', 'Warden', 46000, 2, NULL),
(5, 'Mohan Das', 'Security', 21000, 2, 4),
(6, 'Priya Menon', 'Maintenance', 25000, 2, 4),
(7, 'Kiran Bose', 'Warden', 44000, 3, NULL),
(8, 'Farhan Sheikh', 'Cleaner', 17500, 3, 7);

INSERT INTO Room
(Hostel_ID, Room_Number, Floor)
VALUES
(1, 101, 1),
(1, 102, 1),
(1, 201, 2),
(2, 101, 1),
(2, 102, 1),
(3, 101, 1);

INSERT INTO Bed
(Hostel_ID, Room_Number, Bed_Number, Status)
VALUES
(1, 101, 1, 'Occupied'),
(1, 101, 2, 'Occupied'),
(1, 102, 1, 'Occupied'),
(1, 102, 2, 'Vacant'),
(1, 201, 1, 'Occupied'),
(1, 201, 2, 'Vacant'),
(2, 101, 1, 'Occupied'),
(2, 101, 2, 'Vacant'),
(2, 102, 1, 'Occupied'),
(2, 102, 2, 'Occupied'),
(3, 101, 1, 'Occupied'),
(3, 101, 2, 'Vacant');

INSERT INTO Student
(Student_ID, First_Name, Middle_Name, Last_Name, Gender, DOB, Email)
VALUES
(1, 'Aditya', NULL, 'Verma', 'M', '2005-03-14', 'aditya.verma@pes.edu'),
(2, 'Neha', 'R', 'Kulkarni', 'F', '2005-07-22', 'neha.kulkarni@pes.edu'),
(3, 'Rohan', NULL, 'Shetty', 'M', '2004-11-05', 'rohan.shetty@pes.edu'),
(4, 'Sanya', 'K', 'Malhotra', 'F', '2005-01-30', 'sanya.malhotra@pes.edu'),
(5, 'Vikram', NULL, 'Nair', 'M', '2004-09-18', 'vikram.nair@pes.edu'),
(6, 'Ishita', 'P', 'Bansal', 'F', '2005-05-09', 'ishita.bansal@pes.edu'),
(7, 'Arjun', NULL, 'Reddy', 'M', '2005-02-27', 'arjun.reddy@pes.edu'),
(8, 'Meera', 'S', 'Pillai', 'F', '2004-12-12', 'meera.pillai@pes.edu');

INSERT INTO Student_Phone
(Student_ID, Phone_Number)
VALUES
(1, '9876500001'),
(1, '9876500011'),
(2, '9876500002'),
(3, '9876500003'),
(4, '9876500004'),
(4, '9876500014'),
(5, '9876500005'),
(6, '9876500006'),
(7, '9876500007'),
(8, '9876500008');

INSERT INTO Facility
(Facility_ID, Facility_Name, Operating_Hours, Hostel_ID)
VALUES
(1, 'WiFi Lounge', '24 Hours', 1),
(2, 'Laundry Room', '06:00-20:00', 1),
(3, 'Gym', '05:00-22:00', 2),
(4, 'Study Room', '24 Hours', 2),
(5, 'Common Room', '08:00-23:00', 3);

INSERT INTO Uses
(Student_ID, Facility_ID, Usage_Date)
VALUES
(1, 1, '2026-01-20'),
(2, 1, '2026-01-20'),
(3, 1, '2026-01-22'),
(1, 2, '2026-01-21'),
(4, 3, '2026-01-20'),
(5, 3, '2026-01-21'),
(4, 4, '2026-01-25'),
(6, 4, '2026-01-22'),
(7, 5, '2026-01-23');

INSERT INTO Allocation
(Allocation_ID, Student_ID, Hostel_ID, Room_Number,
 Allocation_Date, Check_in_Date, Check_out_Date)
VALUES
(1, 1, 1, 101, '2026-01-05', '2026-01-06', NULL),
(2, 2, 1, 101, '2026-01-05', '2026-01-06', NULL),
(3, 3, 1, 102, '2026-01-06', '2026-01-07', NULL),
(4, 4, 2, 101, '2026-01-05', '2026-01-06', NULL),
(5, 5, 2, 102, '2026-01-06', '2026-01-07', NULL),
(6, 6, 2, 102, '2026-01-06', '2026-01-07', NULL),
(7, 7, 3, 101, '2026-01-07', '2026-01-08', NULL),
(8, 3, 1, 201, '2025-06-01', '2025-06-02', '2025-12-20');

INSERT INTO Payment
(Payment_ID, Student_ID, Payment_Date, Amount, Payment_Type)
VALUES
(1, 1, '2026-01-10', 45000, 'Online'),
(2, 2, '2026-01-11', 45000, 'Cash'),
(3, 3, '2026-01-12', 42000, 'Card'),
(4, 4, '2026-01-10', 48000, 'Online'),
(5, 5, '2026-01-13', 48000, 'Cheque'),
(6, 6, '2026-01-14', 48000, 'Online'),
(7, 7, '2026-01-15', 40000, 'Cash'),
(8, 1, '2026-06-01', 45000, 'Online');

INSERT INTO Receipt
(Receipt_ID, Payment_ID, Receipt_Date)
VALUES
(1, 1, '2026-01-10'),
(2, 2, '2026-01-11'),
(3, 3, '2026-01-12'),
(4, 4, '2026-01-10'),
(5, 5, '2026-01-13'),
(6, 6, '2026-01-14'),
(7, 7, '2026-01-15');

SELECT * FROM Hostel;
SELECT * FROM Staff;
SELECT * FROM Room;
SELECT * FROM Bed;
SELECT * FROM Student;
SELECT * FROM Student_Phone;
SELECT * FROM Facility;
SELECT * FROM Uses;
SELECT * FROM Allocation;
SELECT * FROM Payment;
SELECT * FROM Receipt;

-- Final Task 1 Verification
SELECT COUNT(*) AS Hostel_Count FROM Hostel;
SELECT COUNT(*) AS Staff_Count FROM Staff;
SELECT COUNT(*) AS Room_Count FROM Room;
SELECT COUNT(*) AS Bed_Count FROM Bed;
SELECT COUNT(*) AS Student_Count FROM Student;
SELECT COUNT(*) AS Student_Phone_Count FROM Student_Phone;
SELECT COUNT(*) AS Facility_Count FROM Facility;
SELECT COUNT(*) AS Uses_Count FROM Uses;
SELECT COUNT(*) AS Allocation_Count FROM Allocation;
SELECT COUNT(*) AS Payment_Count FROM Payment;
SELECT COUNT(*) AS Receipt_Count FROM Receipt;

-- =========================================
-- TASK 2: PART A - DML AND SET OPERATIONS
-- =========================================

-- Q1
INSERT INTO Student
(Student_ID, First_Name, Middle_Name, Last_Name, Gender, DOB, Email)
VALUES
(9, 'Kabir', 'S', 'Oberoi', 'M', '2005-08-19', 'kabir.oberoi@pes.edu');

SELECT *
FROM Student
WHERE Student_ID = 9;

-- Q2
INSERT INTO Student_Phone
(Student_ID, Phone_Number)
VALUES
(9, '9876500009'),
(9, '9876500019');

SELECT *
FROM Student_Phone
WHERE Student_ID = 9;

-- Q3
INSERT INTO Uses
(Student_ID, Facility_ID, Usage_Date)
VALUES
(9, 1, '2026-08-22'),
(9, 5, '2026-08-23'),
(5, 3, '2026-08-22');

SELECT *
FROM Uses
WHERE (Student_ID = 9)
   OR (Student_ID = 5 AND Facility_ID = 3 AND Usage_Date = '2026-08-22');

-- Q4
UPDATE Staff
SET Salary = Salary * 1.10
WHERE Designation = 'Warden';

SELECT Staff_ID, Staff_Name, Designation, Salary
FROM Staff
WHERE Designation = 'Warden';

-- Q5
UPDATE Allocation
SET Check_out_Date = '2026-08-20'
WHERE Student_ID = 3
  AND Hostel_ID = 1
  AND Room_Number = 102
  AND Check_out_Date IS NULL;

UPDATE Bed
SET Status = 'Vacant'
WHERE Hostel_ID = 1
  AND Room_Number = 102
  AND Bed_Number = 1;

SELECT Allocation_ID, Student_ID, Hostel_ID, Room_Number, Check_out_Date
FROM Allocation
WHERE Student_ID = 3
  AND Hostel_ID = 1
  AND Room_Number = 102;

SELECT Hostel_ID, Room_Number, Bed_Number, Status
FROM Bed
WHERE Hostel_ID = 1
  AND Room_Number = 102
  AND Bed_Number = 1;

-- Q6
INSERT INTO Payment
(Payment_ID, Student_ID, Payment_Date, Amount, Payment_Type)
VALUES
(9, 9, '2026-08-22', 45000, 'Online');

INSERT INTO Receipt
(Receipt_ID, Payment_ID, Receipt_Date)
VALUES
(8, 9, '2026-08-22');

SELECT
    P.Payment_ID,
    P.Student_ID,
    P.Payment_Date,
    P.Amount,
    P.Payment_Type,
    R.Receipt_ID,
    R.Receipt_Date
FROM Payment P
JOIN Receipt R
    ON P.Payment_ID = R.Payment_ID
WHERE P.Payment_ID = 9;

-- Q7
DELETE FROM Payment
WHERE Payment_ID NOT IN (
    SELECT Payment_ID
    FROM Receipt
);

SELECT *
FROM Payment
WHERE Payment_ID NOT IN (
    SELECT Payment_ID
    FROM Receipt
);

SELECT * FROM Payment;

-- Q8
SELECT Staff_Name AS Name, 'Staff' AS Role
FROM Staff
WHERE Hostel_ID = 1

UNION ALL

SELECT CONCAT(S.First_Name, ' ', S.Last_Name) AS Name,
       'Student' AS Role
FROM Student S
JOIN Allocation A
    ON S.Student_ID = A.Student_ID
WHERE A.Hostel_ID = 1
  AND A.Check_out_Date IS NULL;

-- Q9
SELECT Student_ID
FROM Payment

INTERSECT

SELECT Student_ID
FROM Uses
ORDER BY Student_ID;

-- Q10
SELECT Student_ID
FROM Student

EXCEPT

SELECT Student_ID
FROM Payment
ORDER BY Student_ID;

-- =========================================
-- TASK 3: PART B - JOIN QUERIES
-- =========================================

-- Q1
SELECT
    S.Student_ID,
    S.First_Name,
    S.Middle_Name,
    S.Last_Name,
    H.Hostel_Name,
    A.Room_Number
FROM Student S
JOIN Allocation A
    ON S.Student_ID = A.Student_ID
JOIN Hostel H
    ON A.Hostel_ID = H.Hostel_ID
WHERE A.Check_out_Date IS NULL
ORDER BY S.Student_ID;

-- Q2
SELECT
    S.Staff_ID,
    S.Staff_Name,
    Sup.Staff_Name AS Supervisor_Name
FROM Staff S
LEFT JOIN Staff Sup
    ON S.Supervisor_ID = Sup.Staff_ID
ORDER BY S.Staff_ID;

-- Q3
SELECT
    P.Payment_ID,
    CONCAT_WS(' ', S.First_Name, S.Middle_Name, S.Last_Name) AS Student_Name,
    P.Payment_Date,
    P.Amount,
    P.Payment_Type,
    R.Receipt_ID
FROM Payment P
JOIN Student S
    ON P.Student_ID = S.Student_ID
LEFT JOIN Receipt R
    ON P.Payment_ID = R.Payment_ID
ORDER BY P.Payment_ID;

-- Q4
SELECT
    S.Student_ID,
    S.First_Name,
    S.Middle_Name,
    S.Last_Name
FROM Student S
LEFT JOIN Uses U
    ON S.Student_ID = U.Student_ID
WHERE U.Student_ID IS NULL
ORDER BY S.Student_ID;

-- Q5
SELECT
    H.Hostel_ID,
    H.Hostel_Name,
    COUNT(A.Student_ID) AS Current_Residents
FROM Hostel H
LEFT JOIN Allocation A
    ON H.Hostel_ID = A.Hostel_ID
    AND A.Check_out_Date IS NULL
GROUP BY H.Hostel_ID, H.Hostel_Name
ORDER BY H.Hostel_ID;

-- Q6
SELECT
    F.Facility_Name,
    CONCAT_WS(' ', S.First_Name, S.Middle_Name, S.Last_Name) AS Student_Name,
    U.Usage_Date
FROM Uses U
JOIN Facility F
    ON U.Facility_ID = F.Facility_ID
JOIN Student S
    ON U.Student_ID = S.Student_ID
ORDER BY F.Facility_Name, U.Usage_Date;

-- Q7
SELECT
    R.Hostel_ID,
    R.Room_Number,
    SUM(CASE
            WHEN B.Status = 'Vacant' THEN 1
            ELSE 0
        END) AS Vacant_Beds
FROM Room R
LEFT JOIN Bed B
    ON R.Hostel_ID = B.Hostel_ID
    AND R.Room_Number = B.Room_Number
GROUP BY R.Hostel_ID, R.Room_Number
ORDER BY R.Hostel_ID, R.Room_Number;

-- Q8
SELECT
    S.Staff_ID,
    S.Staff_Name,
    H.Hostel_Name,
    H.Location
FROM Staff S
JOIN Hostel H
    ON S.Hostel_ID = H.Hostel_ID
ORDER BY S.Staff_ID;

-- Q9
SELECT
    H.Hostel_ID,
    H.Hostel_Name,
    SUM(P.Amount) AS Total_Revenue
FROM Hostel H
JOIN Allocation A
    ON H.Hostel_ID = A.Hostel_ID
JOIN Payment P
    ON A.Student_ID = P.Student_ID
WHERE A.Check_out_Date IS NULL
GROUP BY H.Hostel_ID, H.Hostel_Name
ORDER BY H.Hostel_ID;

-- Q10
SELECT
    F.Facility_ID,
    F.Facility_Name,
    COUNT(U.Student_ID) AS Usage_Count
FROM Facility F
LEFT JOIN Uses U
    ON F.Facility_ID = U.Facility_ID
GROUP BY F.Facility_ID, F.Facility_Name
ORDER BY F.Facility_ID;

-- Q11
SELECT
    F.Facility_ID,
    F.Facility_Name,
    H.Hostel_Name
FROM Hostel H
RIGHT JOIN Facility F
    ON H.Hostel_ID = F.Hostel_ID
ORDER BY F.Facility_ID;

-- Q12
SELECT
    S.First_Name,
    S.Last_Name,
    S.Email AS Email_Address,
    A.Room_Number
FROM Student S
LEFT JOIN Allocation A
    ON S.Student_ID = A.Student_ID
    AND A.Check_out_Date IS NULL
ORDER BY S.Student_ID;
