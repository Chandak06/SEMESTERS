/*
NAME : HARSHIT CHANDAK
SRN : PES2UG24CS185
DBMS LAB 6
*/

USE hostel;

-- Task 1.1
SELECT Hostel_ID, Hostel_Name, Capacity
FROM Hostel
WHERE Capacity > (
    SELECT AVG(Capacity)
    FROM Hostel
);

-- Task 1.2
SELECT s.Student_ID, s.First_Name, s.Last_Name
FROM Student s
WHERE s.Student_ID IN (
    SELECT p.Student_ID
    FROM Payment p
    WHERE p.Amount = (
        SELECT MAX(Amount)
        FROM Payment
    )
);

-- Task 1.3
SELECT DISTINCT s.Student_ID, s.First_Name, s.Last_Name
FROM Student s
JOIN Payment p
    ON s.Student_ID = p.Student_ID
WHERE p.Amount > (
    SELECT AVG(Amount)
    FROM Payment
);

-- Task 1.4
SELECT Staff_ID, Staff_Name, Designation, Salary
FROM Staff
WHERE Salary > (
    SELECT AVG(Salary)
    FROM Staff
);

-- Task 1.5
SELECT DISTINCT s.Student_ID, s.First_Name, s.Last_Name
FROM Student s
WHERE s.Student_ID IN (
    SELECT a.Student_ID
    FROM Allocation a
    WHERE a.Hostel_ID IN (
        SELECT h.Hostel_ID
        FROM Hostel h
        WHERE h.Capacity = (
            SELECT MAX(Capacity)
            FROM Hostel
        )
    )
);

-- Task 1.6
SELECT Student_ID, First_Name, Last_Name
FROM Student
WHERE Student_ID NOT IN (
    SELECT Student_ID
    FROM Payment
);

-- Task 1.7
SELECT Staff_ID, Staff_Name, Salary, Hostel_ID
FROM Staff
WHERE Salary > ALL (
    SELECT Salary
    FROM Staff
    WHERE Hostel_ID = 3
);

-- Task 1.8
-- Note: The provided Lab 06 question refers to H004, but the existing
-- hostel database contains Hostel_ID 3 as the available third hostel.
SELECT Staff_ID, Staff_Name, Salary, Hostel_ID
FROM Staff
WHERE Salary > ANY (
    SELECT Salary
    FROM Staff
    WHERE Hostel_ID = 3
);

-- Task 1.9
SELECT DISTINCT s.Student_ID, s.First_Name, s.Last_Name
FROM Student s
WHERE s.Student_ID IN (
    SELECT p.Student_ID
    FROM Payment p
    WHERE p.Amount = (
        SELECT MIN(Amount)
        FROM Payment
    )
);

-- Task 1.10
SELECT s.Student_ID,
       s.First_Name,
       s.Last_Name,
       SUM(p.Amount) AS Total_Paid
FROM Student s
JOIN Payment p
    ON s.Student_ID = p.Student_ID
GROUP BY s.Student_ID, s.First_Name, s.Last_Name
HAVING SUM(p.Amount) > (
    SELECT AVG(Total_Paid)
    FROM (
        SELECT Student_ID,
               SUM(Amount) AS Total_Paid
        FROM Payment
        GROUP BY Student_ID
    ) AS StudentTotals
);

-- Task 1.11
SELECT DISTINCT s.Student_ID, s.First_Name, s.Last_Name
FROM Student s
JOIN Payment p
    ON s.Student_ID = p.Student_ID
WHERE p.Amount > (
    SELECT AVG(p2.Amount)
    FROM Payment p2
    WHERE p2.Student_ID IN (
        SELECT a.Student_ID
        FROM Allocation a
        WHERE a.Hostel_ID = 2
    )
);

-- Task 2.1
SELECT s1.Staff_ID,
       s1.Staff_Name,
       s1.Salary,
       s1.Hostel_ID
FROM Staff s1
WHERE s1.Salary > (
    SELECT AVG(s2.Salary)
    FROM Staff s2
    WHERE s2.Hostel_ID = s1.Hostel_ID
);

-- Task 2.2
SELECT DISTINCT s.Student_ID,
       s.First_Name,
       s.Last_Name
FROM Student s
WHERE EXISTS (
    SELECT 1
    FROM Payment p
    WHERE p.Student_ID = s.Student_ID
      AND p.Amount > (
          SELECT AVG(p2.Amount)
          FROM Payment p2
          WHERE p2.Student_ID = s.Student_ID
      )
);

-- Task 2.3
SELECT s.Student_ID,
       s.First_Name,
       s.Last_Name
FROM Student s
WHERE EXISTS (
    SELECT 1
    FROM Payment p
    WHERE p.Student_ID = s.Student_ID
      AND p.Amount > 30000
);

-- Task 2.4
SELECT s.Student_ID,
       s.First_Name,
       s.Last_Name
FROM Student s
WHERE NOT EXISTS (
    SELECT 1
    FROM Payment p
    WHERE p.Student_ID = s.Student_ID
);

-- Task 2.5
SELECT s.Student_ID,
       s.First_Name,
       s.Last_Name
FROM Student s
WHERE EXISTS (
    SELECT 1
    FROM Uses u
    WHERE u.Student_ID = s.Student_ID
);

-- Task 2.6
SELECT s1.Staff_ID,
       s1.Staff_Name,
       s1.Salary,
       s1.Hostel_ID
FROM Staff s1
WHERE s1.Salary = (
    SELECT MAX(s2.Salary)
    FROM Staff s2
    WHERE s2.Hostel_ID = s1.Hostel_ID
);

-- Task 2.7
SELECT a1.Hostel_ID,
       a1.Room_Number,
       a1.Student_ID
FROM Allocation a1
WHERE (
    SELECT COUNT(*)
    FROM Allocation a2
    WHERE a2.Hostel_ID = a1.Hostel_ID
      AND a2.Room_Number = a1.Room_Number
) > 1;

-- Task 2.8
SELECT s.Student_ID,
       s.First_Name,
       s.Last_Name,
       (
           SELECT COUNT(*)
           FROM Payment p
           WHERE p.Student_ID = s.Student_ID
       ) AS Payment_Count
FROM Student s
WHERE (
    SELECT COUNT(*)
    FROM Payment p
    WHERE p.Student_ID = s.Student_ID
) > (
    SELECT AVG(Payment_Count)
    FROM (
        SELECT Student_ID,
               COUNT(*) AS Payment_Count
        FROM Payment
        GROUP BY Student_ID
    ) AS PaymentTotals
);

-- Task 2.9
SELECT s1.Staff_ID,
       s1.Staff_Name,
       s1.Salary
FROM Staff s1
WHERE (
    SELECT COUNT(*)
    FROM Staff s2
    WHERE s2.Salary = s1.Salary
) = 1
ORDER BY s1.Salary DESC;

-- Task 2.10
SELECT s.Student_ID,
       s.First_Name,
       s.Last_Name
FROM Student s
WHERE NOT EXISTS (
    SELECT 1
    FROM Uses u1
    WHERE u1.Student_ID = 1
      AND NOT EXISTS (
          SELECT 1
          FROM Uses u2
          WHERE u2.Student_ID = s.Student_ID
            AND u2.Facility_ID = u1.Facility_ID
      )
);

-- Task 2.11
SELECT s.Student_ID,
       s.First_Name,
       s.Last_Name,
       (
           SELECT COUNT(*)
           FROM Receipt r
           JOIN Payment p
               ON r.Payment_ID = p.Payment_ID
           WHERE p.Student_ID = s.Student_ID
       ) AS Receipt_Count
FROM Student s
WHERE (
    SELECT COUNT(*)
    FROM Receipt r
    JOIN Payment p
        ON r.Payment_ID = p.Payment_ID
    WHERE p.Student_ID = s.Student_ID
) > 1;
