-- DBMS Lab 03
-- ER to Relational Schema Mapping and DDL Query Execution
-- Smart Hostel Management System
-- SRN: PES2UG24CS185

-- =========================================================
-- Task 2.1: Create database and tables with constraints
-- =========================================================

CREATE DATABASE SmartHostelDB;
USE SmartHostelDB;

CREATE TABLE Hostel (
    Hostel_ID INT PRIMARY KEY,
    Hostel_Name VARCHAR(50) NOT NULL,
    Location VARCHAR(100),
    Capacity INT,
    CONSTRAINT chk_hostel_capacity CHECK (Capacity > 0)
);

DESC Hostel;

CREATE TABLE Staff (
    Staff_ID INT PRIMARY KEY,
    Name VARCHAR(50) NOT NULL,
    Salary DECIMAL(10,2),
    Job VARCHAR(50),
    Hostel_ID INT NOT NULL,
    Supervisor_ID INT NULL,

    CONSTRAINT chk_staff_salary
        CHECK (Salary >= 0),

    CONSTRAINT fk_staff_hostel
        FOREIGN KEY (Hostel_ID)
        REFERENCES Hostel(Hostel_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_staff_supervisor
        FOREIGN KEY (Supervisor_ID)
        REFERENCES Staff(Staff_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

DESC Staff;

CREATE TABLE Facility (
    Facility_ID INT PRIMARY KEY,
    Facility_Name VARCHAR(50) NOT NULL,
    Operating_Hours VARCHAR(50),
    Hostel_ID INT NOT NULL,

    CONSTRAINT fk_facility_hostel
        FOREIGN KEY (Hostel_ID)
        REFERENCES Hostel(Hostel_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

DESC Facility;

CREATE TABLE Room (
    Hostel_ID INT,
    Room_Number INT,
    Floor INT,

    PRIMARY KEY (Hostel_ID, Room_Number),

    CONSTRAINT fk_room_hostel
        FOREIGN KEY (Hostel_ID)
        REFERENCES Hostel(Hostel_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

DESC Room;

CREATE TABLE Student (
    Student_ID INT PRIMARY KEY,
    First_Name VARCHAR(40) NOT NULL,
    Middle_Name VARCHAR(40),
    Last_Name VARCHAR(40),
    Email_Address VARCHAR(100),
    Date_of_Birth DATE,
    Gender CHAR(1)
);

DESC Student;

CREATE TABLE Student_Phone (
    Student_ID INT,
    Phone_Number VARCHAR(15),

    PRIMARY KEY (Student_ID, Phone_Number),

    CONSTRAINT fk_phone_student
        FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

DESC Student_Phone;

CREATE TABLE Room_Bed (
    Hostel_ID INT,
    Room_Number INT,
    Bed_Number INT,
    Availability VARCHAR(20) NOT NULL DEFAULT 'Available',

    PRIMARY KEY (Hostel_ID, Room_Number, Bed_Number),

    CONSTRAINT fk_bed_room
        FOREIGN KEY (Hostel_ID, Room_Number)
        REFERENCES Room(Hostel_ID, Room_Number)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

DESC Room_Bed;

CREATE TABLE Uses (
    Student_ID INT,
    Facility_ID INT,

    PRIMARY KEY (Student_ID, Facility_ID),

    CONSTRAINT fk_uses_student
        FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_uses_facility
        FOREIGN KEY (Facility_ID)
        REFERENCES Facility(Facility_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

DESC Uses;

CREATE TABLE Allocates (
    Student_ID INT,
    Hostel_ID INT,
    Room_Number INT,
    Allocation_Date DATE,
    Check_In_Date DATE,
    Check_Out_Date DATE,

    PRIMARY KEY (Student_ID, Hostel_ID, Room_Number),

    CONSTRAINT fk_allocates_student
        FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_allocates_room
        FOREIGN KEY (Hostel_ID, Room_Number)
        REFERENCES Room(Hostel_ID, Room_Number)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

DESC Allocates;

CREATE TABLE Payment (
    Payment_ID INT PRIMARY KEY,
    Payment_Date DATE,
    Amount DECIMAL(10,2),
    Payment_Type VARCHAR(30),
    Student_ID INT NOT NULL,

    CONSTRAINT chk_payment_amount
        CHECK (Amount >= 0),

    CONSTRAINT fk_payment_student
        FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

DESC Payment;

CREATE TABLE Receipt (
    Receipt_ID INT PRIMARY KEY,
    Receipt_Date DATE,
    Payment_ID INT NOT NULL UNIQUE,

    CONSTRAINT fk_receipt_payment
        FOREIGN KEY (Payment_ID)
        REFERENCES Payment(Payment_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

DESC Receipt;

SHOW TABLES;

-- =========================================================
-- Task 2.2: Add a new attribute as the first column
-- =========================================================

ALTER TABLE Facility
ADD COLUMN Facility_Type VARCHAR(30) FIRST;

DESC Facility;
SHOW TABLES;

-- =========================================================
-- Task 2.3: Alter table to include a constraint
-- =========================================================

ALTER TABLE Student
ADD CONSTRAINT uq_student_email
UNIQUE (Email_Address);

DESC Student;
SHOW TABLES;

-- =========================================================
-- Task 2.4: Rename Job to Designation
-- =========================================================

ALTER TABLE Staff
RENAME COLUMN Job TO Designation;

DESC Staff;
SHOW TABLES;

-- =========================================================
-- Task 2.5: Modify Gender from CHAR to ENUM
-- =========================================================

ALTER TABLE Student
MODIFY COLUMN Gender ENUM('M','F','O');

DESC Student;
SHOW TABLES;

-- =========================================================
-- Task 2.6: Drop the renamed column
-- =========================================================

ALTER TABLE Staff
DROP COLUMN Designation;

DESC Staff;
SHOW TABLES;

-- =========================================================
-- Task 2.7: Change data size
-- =========================================================

ALTER TABLE Hostel
MODIFY COLUMN Hostel_Name VARCHAR(100) NOT NULL;

DESC Hostel;
SHOW TABLES;

-- =========================================================
-- Task 2.8: Rename a table
-- =========================================================

RENAME TABLE Receipt TO Hostel_Receipt;

SHOW TABLES;
DESC Hostel_Receipt;

-- =========================================================
-- Task 2.9: Drop constraints first, then drop tables
-- =========================================================

ALTER TABLE Staff
DROP FOREIGN KEY fk_staff_supervisor;

ALTER TABLE Staff
DROP FOREIGN KEY fk_staff_hostel;

ALTER TABLE Facility
DROP FOREIGN KEY fk_facility_hostel;

ALTER TABLE Room
DROP FOREIGN KEY fk_room_hostel;

ALTER TABLE Student_Phone
DROP FOREIGN KEY fk_phone_student;

ALTER TABLE Room_Bed
DROP FOREIGN KEY fk_bed_room;

ALTER TABLE Uses
DROP FOREIGN KEY fk_uses_student;

ALTER TABLE Uses
DROP FOREIGN KEY fk_uses_facility;

ALTER TABLE Allocates
DROP FOREIGN KEY fk_allocates_student;

ALTER TABLE Allocates
DROP FOREIGN KEY fk_allocates_room;

ALTER TABLE Payment
DROP FOREIGN KEY fk_payment_student;

ALTER TABLE Hostel_Receipt
DROP FOREIGN KEY fk_receipt_payment;

ALTER TABLE Student
DROP INDEX uq_student_email;

ALTER TABLE Hostel
DROP CHECK chk_hostel_capacity;

ALTER TABLE Staff
DROP CHECK chk_staff_salary;

ALTER TABLE Payment
DROP CHECK chk_payment_amount;

SHOW TABLES;

DROP TABLE Hostel_Receipt;
DROP TABLE Allocates;
DROP TABLE Uses;
DROP TABLE Room_Bed;
DROP TABLE Student_Phone;
DROP TABLE Payment;
DROP TABLE Facility;
DROP TABLE Room;
DROP TABLE Staff;
DROP TABLE Student;
DROP TABLE Hostel;

SHOW TABLES;
