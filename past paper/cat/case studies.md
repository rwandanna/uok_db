# 35 DATABASE CASE STUDIES — COMPLETE SQL SOLUTIONS

**Database:** MySQL 8.x  
**Environment:** phpMyAdmin  
**Assignment:** Advanced Database Project-II  
**Coverage:** Student 1–35

## General implementation conventions

1. Use InnoDB for foreign-key support.
2. Create parent tables before child tables.
3. Use INT AUTO_INCREMENT for generated identifiers.
4. Use DECIMAL for financial values.
5. Use DATE or DATETIME for dates.
6. Use CHECK constraints for valid numeric ranges.
7. Use UNIQUE on foreign keys implementing one-to-one relationships.
8. Use transactions for operations that must succeed together.

---

# STUDENT 1 — SMART HOSPITAL PATIENT FLOW & PRESCRIPTION SYSTEM

## A. Case study overview

The system manages hospital departments, doctors, patients, appointments, prescriptions and medications.

### Entities

- Department
- Doctor
- Patient
- Appointment
- Prescription
- Medication

### Relationships

| Relationship               | Cardinality |
| -------------------------- | ----------- |
| Department → Doctor        | 1:N         |
| Doctor → Appointment       | 1:N         |
| Patient → Appointment      | 1:N         |
| Appointment → Prescription | 1:1         |
| Prescription → Medication  | 1:N         |

## B. Database creation

```sql
CREATE DATABASE HospitalDB;
USE HospitalDB;

CREATE TABLE Department (
    DeptID INT AUTO_INCREMENT PRIMARY KEY,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Doctor (
    DoctorID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Specialty VARCHAR(100) NOT NULL,
    DeptID INT NOT NULL,
    Phone VARCHAR(20),
    Email VARCHAR(100) UNIQUE,

    FOREIGN KEY (DeptID)
        REFERENCES Department(DeptID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Patient (
    PatientID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Gender VARCHAR(20) NOT NULL,
    DOB DATE NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Address VARCHAR(200),

    CHECK (Gender IN ('Male','Female','Other'))
) ENGINE=InnoDB;

CREATE TABLE Appointment (
    AppointmentID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATETIME NOT NULL,
    Diagnosis TEXT,
    Status VARCHAR(30) DEFAULT 'Scheduled',

    FOREIGN KEY (PatientID)
        REFERENCES Patient(PatientID),

    FOREIGN KEY (DoctorID)
        REFERENCES Doctor(DoctorID),

    CHECK (Status IN
        ('Scheduled','Completed','Cancelled'))
) ENGINE=InnoDB;

CREATE TABLE Prescription (
    PrescriptionID INT AUTO_INCREMENT PRIMARY KEY,
    AppointmentID INT NOT NULL UNIQUE,
    Notes TEXT,
    DateIssued DATE NOT NULL,

    FOREIGN KEY (AppointmentID)
        REFERENCES Appointment(AppointmentID)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Medication (
    MedID INT AUTO_INCREMENT PRIMARY KEY,
    PrescriptionID INT NOT NULL,
    DrugName VARCHAR(100) NOT NULL,
    Dosage VARCHAR(100) NOT NULL,
    Duration VARCHAR(50) NOT NULL,
    Quantity INT NOT NULL,

    FOREIGN KEY (PrescriptionID)
        REFERENCES Prescription(PrescriptionID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CHECK (Quantity > 0)
) ENGINE=InnoDB;
```

## C. SQL solutions

### Task 1. Create the six tables with proper PK/FK, NOT NULL, and CHECK constraints.

Completed in the database creation section.

### Task 2. Define CASCADE DELETE between Appointment → Prescription and Prescription → Medication.

Both cascade relationships are implemented:

```sql
FOREIGN KEY (AppointmentID)
REFERENCES Appointment(AppointmentID)
ON DELETE CASCADE
```

```sql
FOREIGN KEY (PrescriptionID)
REFERENCES Prescription(PrescriptionID)
ON DELETE CASCADE
```

### Task 3. Insert realistic sample data for at least 3 departments, 5 doctors, and 10 patients.

```sql
INSERT INTO Department (DeptName, Location)
VALUES
('Cardiology','Block A'),
('Pediatrics','Block B'),
('General Medicine','Block C');

INSERT INTO Doctor
(FullName, Specialty, DeptID, Phone, Email)
VALUES
('Dr John','Cardiology',1,'0788000001','john@hospital.com'),
('Dr Mary','Cardiology',1,'0788000002','mary@hospital.com'),
('Dr Peter','Pediatrics',2,'0788000003','peter@hospital.com'),
('Dr Alice','General Medicine',3,'0788000004','alice@hospital.com'),
('Dr James','General Medicine',3,'0788000005','james@hospital.com');

INSERT INTO Patient
(FullName, Gender, DOB, Contact, Address)
VALUES
('David','Male','1998-01-10','0788111001','Kigali'),
('Sarah','Female','2000-02-15','0788111002','Musanze'),
('Paul','Male','1995-03-20','0788111003','Huye'),
('Grace','Female','2001-04-25','0788111004','Rubavu'),
('Peter','Male','1999-05-30','0788111005','Kigali'),
('Alice','Female','1997-06-12','0788111006','Musanze'),
('Mark','Male','1996-07-18','0788111007','Kigali'),
('Jane','Female','2002-08-22','0788111008','Huye'),
('Eric','Male','1994-09-05','0788111009','Rubavu'),
('Anne','Female','2003-10-11','0788111010','Kigali');
```

### Task 4. Retrieve all appointments showing doctor name, patient name, and diagnosis.

```sql
SELECT
    a.AppointmentID,
    p.FullName AS PatientName,
    d.FullName AS DoctorName,
    d.Specialty,
    a.VisitDate,
    a.Diagnosis,
    a.Status
FROM Appointment a
INNER JOIN Patient p
    ON a.PatientID = p.PatientID
INNER JOIN Doctor d
    ON a.DoctorID = d.DoctorID
ORDER BY a.VisitDate DESC;
```

**Explanation:** INNER JOIN combines appointment records with their related patient and doctor records.

### Task 5. Update prescription notes after an appointment is marked Completed.

```sql
UPDATE Prescription p
JOIN Appointment a
    ON p.AppointmentID = a.AppointmentID
SET p.Notes = 'Appointment completed. Follow prescribed treatment.'
WHERE a.Status = 'Completed';
```

**Explanation:**

- UPDATE modifies records.
- JOIN connects prescription and appointment.
- WHERE limits changes to completed appointments.

### Task 6. Identify the number of medications issued per department.

```sql
SELECT
    d.DeptName,
    COUNT(m.MedID) AS TotalMedications
FROM Department d
JOIN Doctor doc
    ON d.DeptID = doc.DeptID
JOIN Appointment a
    ON doc.DoctorID = a.DoctorID
JOIN Prescription p
    ON a.AppointmentID = p.AppointmentID
JOIN Medication m
    ON p.PrescriptionID = m.PrescriptionID
GROUP BY d.DeptID, d.DeptName
ORDER BY TotalMedications DESC;
```

**Explanation:** GROUP BY calculates a separate medication count for every department.

### Task 7. Create a view summarizing total visits per doctor per month.

```sql
CREATE OR REPLACE VIEW DoctorMonthlyVisits AS
SELECT
    d.DoctorID,
    d.FullName AS DoctorName,
    DATE_FORMAT(a.VisitDate,'%Y-%m') AS VisitMonth,
    COUNT(a.AppointmentID) AS TotalVisits
FROM Doctor d
LEFT JOIN Appointment a
    ON d.DoctorID = a.DoctorID
GROUP BY
    d.DoctorID,
    d.FullName,
    DATE_FORMAT(a.VisitDate,'%Y-%m');
```

Retrieve:

```sql
SELECT * FROM DoctorMonthlyVisits;
```

### Task 8. Define a trigger to record a log whenever a new prescription is created.

Create the log table:

```sql
CREATE TABLE PrescriptionLog (
    LogID INT AUTO_INCREMENT PRIMARY KEY,
    PrescriptionID INT NOT NULL,
    ActionName VARCHAR(30),
    LogDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

Create trigger:

```sql
DELIMITER //

CREATE TRIGGER trg_prescription_log
AFTER INSERT ON Prescription
FOR EACH ROW
BEGIN
    INSERT INTO PrescriptionLog
    (PrescriptionID, ActionName)
    VALUES
    (NEW.PrescriptionID, 'INSERT');
END //

DELIMITER ;
```

**Explanation:** AFTER INSERT executes after a prescription is inserted. NEW.PrescriptionID identifies the inserted record.

## D. Exam tips

- Appointment → Prescription is 1:1, so AppointmentID must be UNIQUE in Prescription.
- Prescription → Medication is 1:N, so PrescriptionID belongs in Medication.
- Use COUNT() to count issued medications.
- Use DATE_FORMAT() to group visits by month.
- AFTER INSERT is appropriate for recording a new prescription in an audit log.

---

# STUDENT 2 — UNIVERSITY COURSE ENROLLMENT & ASSESSMENT TRACKING SYSTEM

## A. Case study overview

The system manages students, instructors, departments, courses, semester enrolments and assessments.

### Entities

- Department
- Instructor
- Course
- Student
- Enrollment
- Assessment

### Relationships

| Relationship            | Cardinality |
| ----------------------- | ----------- |
| Department → Instructor | 1:N         |
| Department → Course     | 1:N         |
| Instructor → Course     | 1:N         |
| Student → Enrollment    | 1:N         |
| Course → Enrollment     | 1:N         |
| Enrollment → Assessment | 1:N         |

## B. Database creation

```sql
CREATE DATABASE UniversityEnrollmentDB;
USE UniversityEnrollmentDB;

CREATE TABLE Department (
    DeptID INT AUTO_INCREMENT PRIMARY KEY,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    Faculty VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Instructor (
    InstructorID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    DeptID INT NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Phone VARCHAR(20),

    FOREIGN KEY (DeptID)
        REFERENCES Department(DeptID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Course (
    CourseID INT AUTO_INCREMENT PRIMARY KEY,
    Title VARCHAR(150) NOT NULL,
    CreditHours INT NOT NULL,
    DeptID INT NOT NULL,
    InstructorID INT NOT NULL,

    FOREIGN KEY (DeptID)
        REFERENCES Department(DeptID),

    FOREIGN KEY (InstructorID)
        REFERENCES Instructor(InstructorID),

    CHECK (CreditHours > 0)
) ENGINE=InnoDB;

CREATE TABLE Student (
    StudentID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Gender VARCHAR(20),
    Email VARCHAR(100) UNIQUE,
    YearOfStudy INT NOT NULL,

    CHECK (YearOfStudy BETWEEN 1 AND 8)
) ENGINE=InnoDB;

CREATE TABLE Enrollment (
    EnrollID INT AUTO_INCREMENT PRIMARY KEY,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    Semester VARCHAR(30) NOT NULL,
    Status VARCHAR(30) DEFAULT 'Registered',

    UNIQUE (StudentID, CourseID, Semester),

    FOREIGN KEY (StudentID)
        REFERENCES Student(StudentID),

    FOREIGN KEY (CourseID)
        REFERENCES Course(CourseID),

    CHECK (Status IN
        ('Registered','Completed','Dropped'))
) ENGINE=InnoDB;

CREATE TABLE Assessment (
    AssessID INT AUTO_INCREMENT PRIMARY KEY,
    EnrollID INT NOT NULL,
    AssessmentType VARCHAR(50) NOT NULL,
    Score DECIMAL(5,2) NOT NULL,
    Weight DECIMAL(5,2) NOT NULL,

    FOREIGN KEY (EnrollID)
        REFERENCES Enrollment(EnrollID)
        ON DELETE CASCADE,

    CHECK (Score BETWEEN 0 AND 100),
    CHECK (Weight > 0 AND Weight <= 100)
) ENGINE=InnoDB;
```

## C. SQL solutions

### Task 1. Implement all six tables ensuring valid PK/FK, NOT NULL, and CHECK constraints.

Completed above.

### Task 2. Apply CASCADE DELETE for Enrollment–Assessment linkage.

Already implemented:

```sql
FOREIGN KEY (EnrollID)
REFERENCES Enrollment(EnrollID)
ON DELETE CASCADE
```

### Task 3. Insert data for at least 5 courses, 10 students, and 3 instructors.

```sql
INSERT INTO Department (DeptName, Faculty)
VALUES
('Computer Science','ICT'),
('Business IT','Business'),
('Engineering','Engineering');

INSERT INTO Instructor
(FullName, DeptID, Email, Phone)
VALUES
('Dr James',1,'james@uok.ac.rw','0788000001'),
('Dr Peter',2,'peter@uok.ac.rw','0788000002'),
('Dr Alice',3,'alice@uok.ac.rw','0788000003');

INSERT INTO Course
(Title, CreditHours, DeptID, InstructorID)
VALUES
('Database Systems',3,1,1),
('Programming',4,1,1),
('Business Management',3,2,2),
('Computer Networks',3,3,3),
('Software Engineering',4,1,1);

INSERT INTO Student
(FullName, Gender, Email, YearOfStudy)
VALUES
('John','Male','john@student.com',1),
('Mary','Female','mary@student.com',2),
('Peter','Male','peter@student.com',2),
('Alice','Female','alice@student.com',3),
('James','Male','james@student.com',1),
('Grace','Female','grace@student.com',2),
('David','Male','david@student.com',3),
('Sarah','Female','sarah@student.com',1),
('Eric','Male','eric@student.com',2),
('Anne','Female','anne@student.com',3);
```

Example enrolments:

```sql
INSERT INTO Enrollment
(StudentID, CourseID, Semester, Status)
VALUES
(1,1,'2026-S1','Completed'),
(1,2,'2026-S1','Completed'),
(2,1,'2026-S1','Completed'),
(2,3,'2026-S1','Completed'),
(3,1,'2026-S1','Completed'),
(4,2,'2026-S1','Completed'),
(5,3,'2026-S1','Completed'),
(6,4,'2026-S1','Completed'),
(7,5,'2026-S1','Completed'),
(8,1,'2026-S1','Completed');
```

### Task 4. Retrieve each student's grades by course title and semester.

```sql
SELECT
    s.StudentID,
    s.FullName,
    c.Title AS CourseTitle,
    e.Semester,
    a.AssessmentType,
    a.Score,
    a.Weight
FROM Student s
JOIN Enrollment e
    ON s.StudentID = e.StudentID
JOIN Course c
    ON e.CourseID = c.CourseID
LEFT JOIN Assessment a
    ON e.EnrollID = a.EnrollID
ORDER BY s.FullName, c.Title;
```

Calculate weighted course scores:

```sql
SELECT
    s.StudentID,
    s.FullName,
    c.Title,
    e.Semester,
    SUM(a.Score * a.Weight / 100) AS FinalScore
FROM Student s
JOIN Enrollment e
    ON s.StudentID = e.StudentID
JOIN Course c
    ON e.CourseID = c.CourseID
JOIN Assessment a
    ON e.EnrollID = a.EnrollID
GROUP BY
    s.StudentID,
    s.FullName,
    c.CourseID,
    c.Title,
    e.Semester;
```

**Note:** This calculates a weighted score where the assessment weights sum to 100%.

### Task 5. Update course instructor details and observe propagation of relationships.

```sql
UPDATE Course
SET InstructorID = 2
WHERE CourseID = 1;
```

Check the relationship:

```sql
SELECT
    c.Title,
    i.FullName AS InstructorName
FROM Course c
JOIN Instructor i
    ON c.InstructorID = i.InstructorID;
```

**Explanation:** Updating InstructorID changes the instructor associated with that course. Existing enrollment records remain valid because they reference CourseID, not InstructorID.

### Task 6. Generate a list of students failing more than two courses.

```sql
SELECT
    s.StudentID,
    s.FullName,
    COUNT(*) AS FailedCourses
FROM Student s
JOIN Enrollment e
    ON s.StudentID = e.StudentID
JOIN Assessment a
    ON e.EnrollID = a.EnrollID
GROUP BY
    s.StudentID,
    s.FullName,
    e.EnrollID
HAVING SUM(a.Score * a.Weight / 100) < 50;
```

The above produces one row per failed enrolment. To find students failing more than two distinct courses:

```sql
SELECT
    x.StudentID,
    x.FullName,
    COUNT(*) AS FailedCourses
FROM (
    SELECT
        s.StudentID,
        s.FullName,
        e.EnrollID
    FROM Student s
    JOIN Enrollment e
        ON s.StudentID = e.StudentID
    JOIN Assessment a
        ON e.EnrollID = a.EnrollID
    GROUP BY
        s.StudentID,
        s.FullName,
        e.EnrollID
    HAVING SUM(a.Score * a.Weight / 100) < 50
) x
GROUP BY x.StudentID, x.FullName
HAVING COUNT(*) > 2;
```

**Explanation:** The inner query calculates each student's final score per course. The outer query counts failed courses and retains students with more than two failures.

### Task 7. Create a view summarizing average grades per department.

```sql
CREATE OR REPLACE VIEW DepartmentAverageGrades AS
SELECT
    d.DeptID,
    d.DeptName,
    AVG(x.FinalScore) AS AverageGrade
FROM Department d
JOIN Course c
    ON d.DeptID = c.DeptID
JOIN (
    SELECT
        e.CourseID,
        e.EnrollID,
        SUM(a.Score * a.Weight / 100) AS FinalScore
    FROM Enrollment e
    JOIN Assessment a
        ON e.EnrollID = a.EnrollID
    GROUP BY e.EnrollID, e.CourseID
) x
    ON c.CourseID = x.CourseID
GROUP BY d.DeptID, d.DeptName;
```

### Task 8. Define a trigger that recalculates GPA when an assessment is updated.

The assignment does not define a GPA scale or provide a GPA column. Use a weighted-score average as the stored GPA-like measure, or adapt the calculation to the institution's official GPA scale.

Create a GPA summary table:

```sql
CREATE TABLE StudentGPA (
    StudentID INT PRIMARY KEY,
    GPA DECIMAL(5,2) DEFAULT 0,

    FOREIGN KEY (StudentID)
        REFERENCES Student(StudentID)
        ON DELETE CASCADE
);
```

Create procedure to recalculate a student's weighted average:

```sql
DELIMITER //

CREATE PROCEDURE RecalculateStudentGPA(
    IN p_StudentID INT
)
BEGIN
    INSERT INTO StudentGPA (StudentID, GPA)
    SELECT
        p_StudentID,
        COALESCE(AVG(x.FinalScore),0)
    FROM (
        SELECT
            e.EnrollID,
            SUM(a.Score * a.Weight / 100) AS FinalScore
        FROM Enrollment e
        JOIN Assessment a
            ON e.EnrollID = a.EnrollID
        WHERE e.StudentID = p_StudentID
        GROUP BY e.EnrollID
    ) x
    ON DUPLICATE KEY UPDATE GPA = VALUES(GPA);
END //

DELIMITER ;
```

Trigger:

```sql
DELIMITER //

CREATE TRIGGER trg_assessment_update_gpa
AFTER UPDATE ON Assessment
FOR EACH ROW
BEGIN
    DECLARE v_student_id INT;

    SELECT StudentID
    INTO v_student_id
    FROM Enrollment
    WHERE EnrollID = NEW.EnrollID;

    CALL RecalculateStudentGPA(v_student_id);
END //

DELIMITER ;
```

**Explanation:**

- AFTER UPDATE executes after an assessment changes.
- The trigger identifies the affected student.
- The procedure recalculates the student's average score.
- ON DUPLICATE KEY UPDATE updates an existing GPA record.

**Important:** This example uses weighted percentage average, not a formal 4.0 or 5.0 GPA conversion.

## D. Exam tips

- Enrollment is the junction-like entity connecting students and courses.
- Assessment depends on Enrollment.
- Use SUM(Score \* Weight / 100) for weighted grades.
- Use HAVING for aggregate conditions.
- Use a procedure to avoid repeating GPA calculation logic.
- A trigger can call a stored procedure in MySQL.

---

# STUDENT 3 — RETAIL INVENTORY & SALES MANAGEMENT SYSTEM

## A. Case study overview

The system manages suppliers, product categories, products, customers, orders and order details.

### Entities

- Supplier
- Category
- Product
- Customer
- OrderInfo
- OrderDetail

### Relationships

| Relationship            | Cardinality |
| ----------------------- | ----------- |
| Supplier → Product      | 1:N         |
| Category → Product      | 1:N         |
| Customer → OrderInfo    | 1:N         |
| OrderInfo → OrderDetail | 1:N         |
| Product → OrderDetail   | 1:N         |

## B. Database creation

```sql
CREATE DATABASE RetailDB;
USE RetailDB;

CREATE TABLE Supplier (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Contact VARCHAR(30),
    Email VARCHAR(100) UNIQUE,
    City VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE Category (
    CategoryID INT AUTO_INCREMENT PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE,
    Description TEXT
) ENGINE=InnoDB;

CREATE TABLE Product (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    ProductName VARCHAR(150) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    UnitPrice DECIMAL(12,2) NOT NULL,
    StockLevel INT NOT NULL DEFAULT 0,

    FOREIGN KEY (CategoryID)
        REFERENCES Category(CategoryID),

    FOREIGN KEY (SupplierID)
        REFERENCES Supplier(SupplierID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CHECK (UnitPrice >= 0),
    CHECK (StockLevel >= 0)
) ENGINE=InnoDB;

CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Phone VARCHAR(30),
    City VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE OrderInfo (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    TotalAmount DECIMAL(12,2) DEFAULT 0,
    Status VARCHAR(30) DEFAULT 'Pending',

    FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID),

    CHECK (TotalAmount >= 0),
    CHECK (Status IN
        ('Pending','Paid','Completed','Cancelled'))
) ENGINE=InnoDB;

CREATE TABLE OrderDetail (
    DetailID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    SubTotal DECIMAL(12,2) NOT NULL,

    FOREIGN KEY (OrderID)
        REFERENCES OrderInfo(OrderID)
        ON DELETE CASCADE,

    FOREIGN KEY (ProductID)
        REFERENCES Product(ProductID)
        ON DELETE RESTRICT,

    CHECK (Quantity > 0),
    CHECK (SubTotal >= 0)
) ENGINE=InnoDB;
```

## C. SQL solutions

### Task 1. Build all six tables using appropriate constraints.

Completed above.

### Task 2. Implement CASCADE DELETE from Supplier → Product and OrderInfo → OrderDetail.

Supplier → Product:

```sql
FOREIGN KEY (SupplierID)
REFERENCES Supplier(SupplierID)
ON DELETE CASCADE
```

OrderInfo → OrderDetail:

```sql
FOREIGN KEY (OrderID)
REFERENCES OrderInfo(OrderID)
ON DELETE CASCADE
```

### Task 3. Populate the database with 10 products and 3 suppliers.

```sql
INSERT INTO Supplier (Name, Contact, Email, City)
VALUES
('Alpha Supplies','0788111001','alpha@example.com','Kigali'),
('Beta Traders','0788111002','beta@example.com','Musanze'),
('Gamma Wholesale','0788111003','gamma@example.com','Huye');

INSERT INTO Category (CategoryName, Description)
VALUES
('Electronics','Electronic products'),
('Food','Food products'),
('Stationery','Office and school supplies');

INSERT INTO Customer (FullName, Email, Phone, City)
VALUES
('John','john@example.com','0788000001','Kigali'),
('Mary','mary@example.com','0788000002','Musanze'),
('Peter','peter@example.com','0788000003','Huye');

INSERT INTO Product
(ProductName, CategoryID, SupplierID, UnitPrice, StockLevel)
VALUES
('Laptop',1,1,800000,10),
('Mouse',1,1,10000,50),
('Keyboard',1,1,20000,40),
('Rice',2,2,2500,100),
('Sugar',2,2,1800,80),
('Cooking Oil',2,2,5000,60),
('Notebook',3,3,1500,100),
('Pen',3,3,500,200),
('Marker',3,3,1000,100),
('Printer',1,1,250000,5);
```

### Task 4. Retrieve all orders with customer names and total values.

```sql
SELECT
    o.OrderID,
    c.FullName AS CustomerName,
    o.OrderDate,
    o.TotalAmount,
    o.Status
FROM OrderInfo o
JOIN Customer c
    ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate DESC;
```

### Task 5. Identify the most frequently purchased products.

```sql
SELECT
    p.ProductID,
    p.ProductName,
    SUM(od.Quantity) AS TotalQuantityPurchased
FROM Product p
JOIN OrderDetail od
    ON p.ProductID = od.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalQuantityPurchased DESC;
```

**Explanation:** SUM calculates the quantity sold for each product. ORDER BY ranks products from highest to lowest sales volume.

### Task 6. Update stock levels after a product sale.

```sql
UPDATE Product
SET StockLevel = StockLevel - 2
WHERE ProductID = 1
AND StockLevel >= 2;
```

**Important:** In a real sales process, insert the order detail and reduce stock within one transaction. The condition prevents stock from becoming negative.

### Task 7. Create a view showing total sales per supplier.

```sql
CREATE OR REPLACE VIEW SupplierSales AS
SELECT
    s.SupplierID,
    s.Name AS SupplierName,
    COALESCE(SUM(od.SubTotal),0) AS TotalSales
FROM Supplier s
LEFT JOIN Product p
    ON s.SupplierID = p.SupplierID
LEFT JOIN OrderDetail od
    ON p.ProductID = od.ProductID
GROUP BY s.SupplierID, s.Name;
```

Retrieve:

```sql
SELECT * FROM SupplierSales;
```

### Task 8. Define a trigger that prevents selling products with zero stock.

```sql
DELIMITER //

CREATE TRIGGER trg_check_product_stock
BEFORE INSERT ON OrderDetail
FOR EACH ROW
BEGIN
    DECLARE available_stock INT;

    SELECT StockLevel
    INTO available_stock
    FROM Product
    WHERE ProductID = NEW.ProductID;

    IF available_stock < NEW.Quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient product stock';
    END IF;
END //

DELIMITER ;
```

**Explanation:** The trigger executes before inserting an order detail. It checks whether available stock is sufficient for the requested quantity.

**Important implementation note:** This trigger checks stock but does not reduce stock. Stock reduction must be performed separately in the sales transaction. For concurrent sales, use transactional locking to prevent overselling.

## D. Exam tips

- Product contains SupplierID and CategoryID because both are 1:N relationships.
- OrderDetail connects orders and products.
- SUM(Quantity) identifies frequently purchased products.
- A BEFORE INSERT trigger can reject invalid sales.
- Use transactions to keep order insertion and stock updates consistent.

# STUDENT 4 — HOTEL BOOKING, SERVICES & PAYMENT MANAGEMENT SYSTEM

## 1. Database design

**Tables:** RoomType, Room, Guest, Booking, Service, Payment, and the supporting Staff table.

**Relationships:**

- RoomType → Room: one-to-many.
- Guest → Booking: one-to-many.
- Room → Booking: one-to-many.
- Booking → Service: one-to-many.
- Booking → Payment: one-to-one.

## 2. Create the database and tables

```sql
CREATE DATABASE HotelManagement;
USE HotelManagement;

CREATE TABLE RoomType (
    RoomTypeID INT AUTO_INCREMENT PRIMARY KEY,
    TypeName VARCHAR(50) NOT NULL UNIQUE,
    PricePerNight DECIMAL(10,2) NOT NULL CHECK (PricePerNight > 0),
    Capacity INT NOT NULL CHECK (Capacity > 0)
);

CREATE TABLE Room (
    RoomID INT AUTO_INCREMENT PRIMARY KEY,
    RoomTypeID INT NOT NULL,
    Status ENUM('Available', 'Occupied', 'Maintenance')
        NOT NULL DEFAULT 'Available',
    Floor INT NOT NULL,
    Description VARCHAR(255),

    FOREIGN KEY (RoomTypeID)
        REFERENCES RoomType(RoomTypeID)
);

CREATE TABLE Guest (
    GuestID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    NationalID VARCHAR(30) UNIQUE
);

CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Phone VARCHAR(20)
);

CREATE TABLE Booking (
    BookingID INT AUTO_INCREMENT PRIMARY KEY,
    GuestID INT NOT NULL,
    RoomID INT NOT NULL,
    CheckInDate DATE NOT NULL,
    CheckOutDate DATE NOT NULL,
    Status ENUM('Reserved', 'Checked In', 'Completed', 'Cancelled')
        NOT NULL DEFAULT 'Reserved',

    CHECK (CheckOutDate > CheckInDate),

    FOREIGN KEY (GuestID)
        REFERENCES Guest(GuestID),

    FOREIGN KEY (RoomID)
        REFERENCES Room(RoomID)
);

CREATE TABLE Service (
    ServiceID INT AUTO_INCREMENT PRIMARY KEY,
    BookingID INT NOT NULL,
    Description VARCHAR(150) NOT NULL,
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost >= 0),
    StaffID INT,

    FOREIGN KEY (BookingID)
        REFERENCES Booking(BookingID)
        ON DELETE CASCADE,

    FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
);

CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    BookingID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method ENUM('Cash', 'Card', 'Mobile Money', 'Bank Transfer')
        NOT NULL,

    FOREIGN KEY (BookingID)
        REFERENCES Booking(BookingID)
        ON DELETE CASCADE
);
```

**Explanation:** `UNIQUE` on `Payment.BookingID` enforces the one-to-one relationship between a booking and its payment. `ON DELETE CASCADE` ensures that deleting a booking also deletes its associated services and payment.

## 3. Insert sample data

```sql
INSERT INTO RoomType (TypeName, PricePerNight, Capacity)
VALUES
('Standard', 30000, 2),
('Deluxe', 50000, 2),
('Executive', 80000, 3);

INSERT INTO Room (RoomTypeID, Status, Floor, Description)
VALUES
(1, 'Available', 1, 'Standard room'),
(1, 'Available', 1, 'Standard room'),
(1, 'Available', 2, 'Standard room'),
(1, 'Available', 2, 'Standard room'),
(2, 'Available', 2, 'Deluxe room'),
(2, 'Available', 3, 'Deluxe room'),
(2, 'Available', 3, 'Deluxe room'),
(2, 'Available', 3, 'Deluxe room'),
(3, 'Available', 4, 'Executive room'),
(3, 'Available', 4, 'Executive room');

INSERT INTO Guest (FullName, Phone, Email, NationalID)
VALUES
('John Smith', '0781000001', 'john@example.com', 'ID001'),
('Mary Jones', '0781000002', 'mary@example.com', 'ID002'),
('Peter Brown', '0781000003', 'peter@example.com', 'ID003'),
('Alice Green', '0781000004', 'alice@example.com', 'ID004'),
('David White', '0781000005', 'david@example.com', 'ID005');

INSERT INTO Staff (FullName, Role, Phone)
VALUES
('James Carter', 'Receptionist', '0782000001'),
('Sarah Lee', 'Housekeeping', '0782000002'),
('Mark Davis', 'Restaurant Staff', '0782000003');

INSERT INTO Booking
(GuestID, RoomID, CheckInDate, CheckOutDate, Status)
VALUES
(1, 1, '2026-12-01', '2026-12-04', 'Completed'),
(2, 5, '2026-12-02', '2026-12-05', 'Completed'),
(3, 6, '2026-12-06', '2026-12-09', 'Completed'),
(4, 9, '2026-12-10', '2026-12-13', 'Checked In'),
(5, 10, '2026-12-15', '2026-12-18', 'Reserved');

INSERT INTO Service (BookingID, Description, Cost, StaffID)
VALUES
(1, 'Laundry', 5000, 2),
(1, 'Breakfast', 8000, 3),
(2, 'Room Service', 10000, 3),
(3, 'Laundry', 4000, 2),
(4, 'Breakfast', 8000, 3);

INSERT INTO Payment
(BookingID, Amount, PaymentDate, Method)
VALUES
(1, 103000, '2026-12-04', 'Mobile Money'),
(2, 160000, '2026-12-05', 'Card'),
(3, 154000, '2026-12-09', 'Cash');
```

## 4. Retrieve booking details with guest name, room type, and total cost

```sql
SELECT
    b.BookingID,
    g.FullName AS GuestName,
    r.RoomID,
    rt.TypeName AS RoomType,
    b.CheckInDate,
    b.CheckOutDate,
    DATEDIFF(b.CheckOutDate, b.CheckInDate) AS Nights,
    rt.PricePerNight *
        DATEDIFF(b.CheckOutDate, b.CheckInDate) AS RoomCost,
    COALESCE(SUM(s.Cost), 0) AS ServiceCost,
    (
        rt.PricePerNight *
        DATEDIFF(b.CheckOutDate, b.CheckInDate)
    ) + COALESCE(SUM(s.Cost), 0) AS TotalCost
FROM Booking b
JOIN Guest g ON b.GuestID = g.GuestID
JOIN Room r ON b.RoomID = r.RoomID
JOIN RoomType rt ON r.RoomTypeID = rt.RoomTypeID
LEFT JOIN Service s ON b.BookingID = s.BookingID
GROUP BY
    b.BookingID, g.FullName, r.RoomID,
    rt.TypeName, b.CheckInDate, b.CheckOutDate,
    rt.PricePerNight;
```

**Explanation:** `DATEDIFF()` calculates the number of nights. `SUM()` calculates additional service charges. `LEFT JOIN` ensures bookings without extra services are still displayed.

## 5. Update room availability after checkout

```sql
UPDATE Booking
SET Status = 'Completed'
WHERE BookingID = 4;

UPDATE Room
SET Status = 'Available'
WHERE RoomID = 9;
```

This updates the booking and room separately. In a production application, these changes should be performed together in a transaction.

```sql
START TRANSACTION;

UPDATE Booking
SET Status = 'Completed'
WHERE BookingID = 4;

UPDATE Room
SET Status = 'Available'
WHERE RoomID = 9;

COMMIT;
```

## 6. List guests who purchased extra services above a defined cost threshold

Example: guests whose total service charges exceed RWF 10,000.

```sql
SELECT
    g.GuestID,
    g.FullName,
    SUM(s.Cost) AS TotalServiceCost
FROM Guest g
JOIN Booking b ON g.GuestID = b.GuestID
JOIN Service s ON b.BookingID = s.BookingID
GROUP BY g.GuestID, g.FullName
HAVING SUM(s.Cost) > 10000;
```

**Explanation:** `HAVING` filters grouped results. It is used because the condition depends on an aggregate calculation.

### 7. Create a view summarizing hotel revenue per month

```sql
CREATE VIEW MonthlyHotelRevenue AS
SELECT
    DATE_FORMAT(p.PaymentDate, '%Y-%m') AS RevenueMonth,
    COUNT(p.PaymentID) AS NumberOfPayments,
    SUM(p.Amount) AS TotalRevenue
FROM Payment p
GROUP BY DATE_FORMAT(p.PaymentDate, '%Y-%m');
```

Retrieve the view:

```sql
SELECT * FROM MonthlyHotelRevenue;
```

### 8. Implement a trigger that prevents overlapping bookings for the same room

Two bookings overlap when the new check-in date is earlier than an existing check-out date and the new check-out date is later than an existing check-in date.

```sql
DELIMITER //

CREATE TRIGGER prevent_overlapping_booking_insert
BEFORE INSERT ON Booking
FOR EACH ROW
BEGIN
    IF NEW.Status <> 'Cancelled' AND EXISTS (
        SELECT 1
        FROM Booking b
        WHERE b.RoomID = NEW.RoomID
          AND b.Status <> 'Cancelled'
          AND NEW.CheckInDate < b.CheckOutDate
          AND NEW.CheckOutDate > b.CheckInDate
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Room is already booked for the selected dates';
    END IF;
END//

CREATE TRIGGER prevent_overlapping_booking_update
BEFORE UPDATE ON Booking
FOR EACH ROW
BEGIN
    IF NEW.Status <> 'Cancelled' AND EXISTS (
        SELECT 1
        FROM Booking b
        WHERE b.RoomID = NEW.RoomID
          AND b.BookingID <> OLD.BookingID
          AND b.Status <> 'Cancelled'
          AND NEW.CheckInDate < b.CheckOutDate
          AND NEW.CheckOutDate > b.CheckInDate
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Room is already booked for the selected dates';
    END IF;
END//

DELIMITER ;
```

**Important:** A trigger prevents conflicting bookings in ordinary single-session operations. For a high-concurrency hotel system, booking creation should also use transactions and appropriate locking to prevent simultaneous requests from passing the availability check.

### Exam tips — Case 4

- `DATEDIFF(date1, date2)` calculates the difference between dates.
- `SUM()` calculates total service charges or revenue.
- `HAVING` filters aggregated values.
- `CREATE VIEW` saves a reusable query.
- `BEFORE INSERT` executes before a new record is saved.
- `SIGNAL SQLSTATE '45000'` raises a custom SQL error.
- A one-to-one relationship can be enforced using a foreign key with a `UNIQUE` constraint.
- To detect overlapping date ranges, compare the new start date with the existing end date and the new end date with the existing start date.

---

# STUDENT 5 — VEHICLE RENTAL & MAINTENANCE TRACKING SYSTEM

## 1. Database design

**Tables:** Customer, Vehicle, Staff, Rental, Payment, Maintenance.

**Relationships:**

- Customer → Rental: one-to-many.
- Vehicle → Rental: one-to-many.
- Staff → Rental: one-to-many.
- Rental → Payment: one-to-one.
- Vehicle → Maintenance: one-to-many.
- Staff → Maintenance: one-to-many.

## 2. Create the database and tables

```sql
CREATE DATABASE VehicleRental;
USE VehicleRental;

CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    LicenseNo VARCHAR(50) NOT NULL UNIQUE,
    Contact VARCHAR(20) NOT NULL,
    Address VARCHAR(200)
);

CREATE TABLE Vehicle (
    VehicleID INT AUTO_INCREMENT PRIMARY KEY,
    Model VARCHAR(100) NOT NULL,
    Make VARCHAR(100) NOT NULL,
    Type VARCHAR(50) NOT NULL,
    DailyRate DECIMAL(10,2) NOT NULL CHECK (DailyRate > 0),
    Status ENUM('Available', 'Rented', 'Unavailable')
        NOT NULL DEFAULT 'Available'
);

CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Phone VARCHAR(20)
);

CREATE TABLE Rental (
    RentalID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    VehicleID INT NOT NULL,
    StaffID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    TotalCost DECIMAL(12,2) NOT NULL CHECK (TotalCost >= 0),

    CHECK (EndDate >= StartDate),

    FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID),

    FOREIGN KEY (VehicleID)
        REFERENCES Vehicle(VehicleID),

    FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
);

CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    RentalID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method ENUM('Cash', 'Card', 'Mobile Money', 'Bank Transfer')
        NOT NULL,

    FOREIGN KEY (RentalID)
        REFERENCES Rental(RentalID)
        ON DELETE CASCADE
);

CREATE TABLE Maintenance (
    MaintenanceID INT AUTO_INCREMENT PRIMARY KEY,
    VehicleID INT NOT NULL,
    StaffID INT NOT NULL,
    Date DATE NOT NULL,
    Cost DECIMAL(12,2) NOT NULL CHECK (Cost >= 0),
    Description TEXT NOT NULL,

    FOREIGN KEY (VehicleID)
        REFERENCES Vehicle(VehicleID)
        ON DELETE CASCADE,

    FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
);
```

**Explanation:** The `UNIQUE` constraint on `Payment.RentalID` ensures one payment record per rental. The assignment requires cascading deletion between Rental–Payment and Vehicle–Maintenance.

## 3. Insert sample data

```sql
INSERT INTO Customer
(FullName, LicenseNo, Contact, Address)
VALUES
('John Smith', 'LIC001', '0781000001', 'Kigali'),
('Mary Jones', 'LIC002', '0781000002', 'Musanze'),
('Peter Brown', 'LIC003', '0781000003', 'Huye'),
('Alice Green', 'LIC004', '0781000004', 'Rubavu'),
('David White', 'LIC005', '0781000005', 'Kigali');

INSERT INTO Vehicle
(Model, Make, Type, DailyRate, Status)
VALUES
('Corolla', 'Toyota', 'Sedan', 40000, 'Available'),
('RAV4', 'Toyota', 'SUV', 70000, 'Available'),
('Civic', 'Honda', 'Sedan', 45000, 'Available'),
('CR-V', 'Honda', 'SUV', 75000, 'Available'),
('Hilux', 'Toyota', 'Pickup', 90000, 'Available');

INSERT INTO Staff (FullName, Role, Phone)
VALUES
('James Carter', 'Rental Manager', '0782000001'),
('Sarah Lee', 'Maintenance Officer', '0782000002'),
('Mark Davis', 'Rental Officer', '0782000003');

INSERT INTO Rental
(CustomerID, VehicleID, StaffID, StartDate, EndDate, TotalCost)
VALUES
(1, 1, 1, '2026-12-01', '2026-12-03', 120000),
(2, 2, 3, '2026-12-02', '2026-12-04', 210000),
(3, 3, 1, '2026-12-05', '2026-12-07', 135000),
(4, 4, 3, '2026-12-08', '2026-12-10', 225000),
(5, 5, 1, '2026-12-11', '2026-12-13', 270000),
(1, 1, 3, '2026-12-15', '2026-12-16', 80000),
(2, 2, 1, '2026-12-17', '2026-12-18', 140000),
(3, 3, 3, '2026-12-19', '2026-12-20', 90000),
(4, 4, 1, '2026-12-21', '2026-12-22', 150000),
(5, 5, 3, '2026-12-23', '2026-12-24', 180000);

INSERT INTO Payment
(RentalID, Amount, PaymentDate, Method)
VALUES
(1, 120000, '2026-12-03', 'Mobile Money'),
(2, 210000, '2026-12-04', 'Card'),
(3, 135000, '2026-12-07', 'Cash'),
(4, 225000, '2026-12-10', 'Mobile Money'),
(5, 270000, '2026-12-13', 'Bank Transfer');

INSERT INTO Maintenance
(VehicleID, StaffID, Date, Cost, Description)
VALUES
(1, 2, '2026-12-04', 30000, 'Oil change'),
(2, 2, '2026-12-05', 50000, 'Brake inspection'),
(3, 2, '2026-12-08', 25000, 'Tire replacement'),
(4, 2, '2026-12-11', 60000, 'Engine servicing'),
(5, 2, '2026-12-14', 40000, 'General inspection');
```

## 4. Retrieve vehicle utilization rates and total revenue by vehicle type

First, calculate utilization based on rental days recorded in the Rental table.

```sql
SELECT
    v.VehicleID,
    v.Model,
    v.Type,
    SUM(DATEDIFF(r.EndDate, r.StartDate) + 1)
        AS TotalRentalDays,
    SUM(r.TotalCost) AS TotalRentalRevenue
FROM Vehicle v
LEFT JOIN Rental r ON v.VehicleID = r.VehicleID
GROUP BY v.VehicleID, v.Model, v.Type;
```

To calculate utilization percentage for a defined reporting period, use the following example for December 2026:

```sql
SELECT
    v.VehicleID,
    v.Model,
    v.Type,
    SUM(
        GREATEST(
            0,
            DATEDIFF(
                LEAST(r.EndDate, '2026-12-31'),
                GREATEST(r.StartDate, '2026-12-01')
            ) + 1
        )
    ) AS RentalDays,
    ROUND(
        SUM(
            GREATEST(
                0,
                DATEDIFF(
                    LEAST(r.EndDate, '2026-12-31'),
                    GREATEST(r.StartDate, '2026-12-01')
                ) + 1
            )
        ) / 31 * 100,
        2
    ) AS UtilizationPercentage
FROM Vehicle v
LEFT JOIN Rental r
    ON v.VehicleID = r.VehicleID
    AND r.StartDate <= '2026-12-31'
    AND r.EndDate >= '2026-12-01'
GROUP BY v.VehicleID, v.Model, v.Type;
```

Revenue grouped by vehicle type:

```sql
SELECT
    v.Type,
    SUM(r.TotalCost) AS TotalRevenue
FROM Vehicle v
JOIN Rental r ON v.VehicleID = r.VehicleID
GROUP BY v.Type;
```

**Explanation:** `SUM()` calculates total rental days and revenue. `DATEDIFF()` calculates rental duration. `GREATEST()` and `LEAST()` restrict the calculation to the reporting period.

## 5. Update a maintenance record and check its effect on vehicle availability

```sql
UPDATE Maintenance
SET Cost = 35000,
    Description = 'Oil change and engine inspection'
WHERE MaintenanceID = 1;
```

Update the vehicle's availability:

```sql
UPDATE Vehicle
SET Status = 'Available'
WHERE VehicleID = 1;
```

If the maintenance is still in progress:

```sql
UPDATE Vehicle
SET Status = 'Unavailable'
WHERE VehicleID = 1;
```

**Explanation:** The maintenance record stores repair details and costs. The vehicle status indicates whether it can be rented. The assignment does not define a maintenance-completion field, so this example updates availability explicitly.

## 6. Identify staff who managed the highest total maintenance cost

```sql
SELECT
    s.StaffID,
    s.FullName,
    SUM(m.Cost) AS TotalMaintenanceCost
FROM Staff s
JOIN Maintenance m ON s.StaffID = m.StaffID
GROUP BY s.StaffID, s.FullName
ORDER BY TotalMaintenanceCost DESC
LIMIT 1;
```

**Explanation:** `ORDER BY ... DESC` sorts staff from highest to lowest maintenance cost. `LIMIT 1` returns the highest.

## 7. Create a view summarizing revenue and maintenance costs per vehicle

```sql
CREATE VIEW VehicleFinancialSummary AS
SELECT
    v.VehicleID,
    v.Model,
    v.Make,
    v.Type,
    COALESCE(r.TotalRevenue, 0) AS TotalRevenue,
    COALESCE(m.TotalMaintenanceCost, 0) AS TotalMaintenanceCost,
    COALESCE(r.TotalRevenue, 0)
      - COALESCE(m.TotalMaintenanceCost, 0) AS NetBalance
FROM Vehicle v
LEFT JOIN (
    SELECT
        VehicleID,
        SUM(TotalCost) AS TotalRevenue
    FROM Rental
    GROUP BY VehicleID
) r ON v.VehicleID = r.VehicleID
LEFT JOIN (
    SELECT
        VehicleID,
        SUM(Cost) AS TotalMaintenanceCost
    FROM Maintenance
    GROUP BY VehicleID
) m ON v.VehicleID = m.VehicleID;
```

Retrieve the view:

```sql
SELECT * FROM VehicleFinancialSummary;
```

**Why use subqueries?** Joining Rental and Maintenance directly can multiply rows when a vehicle has several rentals and several maintenance records. Aggregating each table first prevents double-counting.

## 8. Implement a trigger that flags vehicles as Unavailable during active rentals

```sql
DELIMITER //

CREATE TRIGGER vehicle_unavailable_after_rental
AFTER INSERT ON Rental
FOR EACH ROW
BEGIN
    UPDATE Vehicle
    SET Status = 'Rented'
    WHERE VehicleID = NEW.VehicleID;
END//

CREATE TRIGGER vehicle_status_after_rental_update
AFTER UPDATE ON Rental
FOR EACH ROW
BEGIN
    IF OLD.VehicleID <> NEW.VehicleID THEN
        UPDATE Vehicle
        SET Status = 'Available'
        WHERE VehicleID = OLD.VehicleID
          AND NOT EXISTS (
              SELECT 1
              FROM Rental r
              WHERE r.VehicleID = OLD.VehicleID
                AND CURDATE() BETWEEN r.StartDate AND r.EndDate
          );
    END IF;

    UPDATE Vehicle
    SET Status =
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM Rental r
                WHERE r.VehicleID = NEW.VehicleID
                  AND CURDATE() BETWEEN r.StartDate AND r.EndDate
            )
            THEN 'Rented'
            ELSE 'Available'
        END
    WHERE VehicleID = NEW.VehicleID;
END//

DELIMITER ;
```

**Important distinction:** The assignment describes vehicles as unavailable during active rentals. The trigger above uses the current date to determine whether a rental is active. It does not automatically handle future reservations or overlapping rental dates. A production rental system should also prevent overlapping rentals and account for maintenance periods.

## Exam tips — Case 5

- `SUM()` calculates total revenue and maintenance cost.
- `GROUP BY` groups results by vehicle or staff member.
- `ORDER BY ... DESC LIMIT 1` identifies the highest value.
- `COALESCE()` replaces `NULL` with a specified value.
- A view can combine aggregated data from multiple tables.
- `AFTER INSERT` triggers execute after a record is inserted.
- A foreign key with `ON DELETE CASCADE` deletes dependent records automatically.
- Utilization rate is generally calculated as:

\[
\text{Utilization Rate} =
\frac{\text{Rental Days}}{\text{Available Days}} \times 100
\]

---

# STUDENT 6 — HOSPITAL EQUIPMENT MAINTENANCE AND PROCUREMENT TRACKING SYSTEM

### 1. Database design

**Tables:** Department, Equipment, Supplier, ServiceContract, Technician, Maintenance.

**Relationships:**

- Department → Equipment: one-to-many.
- Supplier → ServiceContract: one-to-many.
- Equipment → ServiceContract: one-to-many.
- Equipment → Maintenance: one-to-many.
- Technician → Maintenance: one-to-many.

**Schema extension:** The assignment asks for overdue maintenance scheduling, but the listed Equipment attributes do not include a scheduled maintenance date. The solution adds `NextServiceDate` to Equipment.

### 2. Create the database and tables

```sql
CREATE DATABASE HospitalEquipment;
USE HospitalEquipment;

CREATE TABLE Department (
    DeptID INT AUTO_INCREMENT PRIMARY KEY,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100),
    Head VARCHAR(100)
);

CREATE TABLE Equipment (
    EquipID INT AUTO_INCREMENT PRIMARY KEY,
    DeptID INT NOT NULL,
    EquipName VARCHAR(100) NOT NULL,
    Model VARCHAR(100),
    PurchaseDate DATE NOT NULL,
    Status ENUM(
        'Operational',
        'Under Maintenance',
        'Maintenance Due',
        'Out of Service'
    ) NOT NULL DEFAULT 'Operational',
    NextServiceDate DATE,

    FOREIGN KEY (DeptID)
        REFERENCES Department(DeptID)
);

CREATE TABLE Supplier (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Contact VARCHAR(20),
    Email VARCHAR(100) UNIQUE,
    City VARCHAR(100)
);

CREATE TABLE ServiceContract (
    ContractID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierID INT NOT NULL,
    EquipID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Cost DECIMAL(12,2) NOT NULL CHECK (Cost >= 0),

    CHECK (EndDate >= StartDate),

    FOREIGN KEY (SupplierID)
        REFERENCES Supplier(SupplierID),

    FOREIGN KEY (EquipID)
        REFERENCES Equipment(EquipID)
);

CREATE TABLE Technician (
    TechID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Specialty VARCHAR(100),
    Contact VARCHAR(20),
    Shift VARCHAR(50)
);

CREATE TABLE Maintenance (
    MaintID INT AUTO_INCREMENT PRIMARY KEY,
    EquipID INT NOT NULL,
    TechID INT NOT NULL,
    DateServiced DATE NOT NULL,
    Cost DECIMAL(12,2) NOT NULL CHECK (Cost >= 0),
    Remarks TEXT,

    FOREIGN KEY (EquipID)
        REFERENCES Equipment(EquipID)
        ON DELETE CASCADE,

    FOREIGN KEY (TechID)
        REFERENCES Technician(TechID)
);
```

**Explanation:** The `Equipment` table records the department and equipment status. `ServiceContract` connects suppliers to equipment. `Maintenance` connects each service activity to a technician and an equipment item.

### 3. Insert sample data

```sql
INSERT INTO Department (DeptName, Location, Head)
VALUES
('Radiology', 'Block A', 'Dr. James'),
('Surgery', 'Block B', 'Dr. Sarah'),
('Laboratory', 'Block C', 'Dr. Peter'),
('Emergency', 'Block D', 'Dr. Alice'),
('Maternity', 'Block E', 'Dr. David');

INSERT INTO Supplier (Name, Contact, Email, City)
VALUES
('MedTech Supplies', '0783000001', 'medtech@example.com', 'Kigali'),
('HealthCare Systems', '0783000002', 'healthcare@example.com', 'Musanze'),
('Medical Solutions', '0783000003', 'solutions@example.com', 'Huye'),
('Global Medical', '0783000004', 'global@example.com', 'Kigali'),
('Precision Equipment', '0783000005', 'precision@example.com', 'Rubavu');

INSERT INTO Equipment
(DeptID, EquipName, Model, PurchaseDate, Status, NextServiceDate)
VALUES
(1, 'X-Ray Machine', 'XR-100', '2024-01-10', 'Operational', '2027-01-10'),
(1, 'Ultrasound Machine', 'US-200', '2024-03-15', 'Operational', '2027-01-15'),
(2, 'Surgical Table', 'ST-300', '2023-05-20', 'Operational', '2026-12-01'),
(2, 'Anesthesia Machine', 'AM-400', '2023-06-10', 'Operational', '2027-02-10'),
(3, 'Microscope', 'MC-500', '2024-02-01', 'Operational', '2027-02-01'),
(3, 'Blood Analyzer', 'BA-600', '2024-04-12', 'Operational', '2027-04-12'),
(4, 'Defibrillator', 'DF-700', '2023-08-10', 'Operational', '2026-11-10'),
(4, 'Patient Monitor', 'PM-800', '2024-01-05', 'Operational', '2027-01-05'),
(5, 'Incubator', 'IC-900', '2024-05-10', 'Operational', '2027-05-10'),
(5, 'Delivery Bed', 'DB-100', '2023-09-15', 'Operational', '2026-12-15');

INSERT INTO Technician (FullName, Specialty, Contact, Shift)
VALUES
('Robert King', 'Medical Equipment', '0784000001', 'Morning'),
('Linda Brown', 'Electrical Systems', '0784000002', 'Evening'),
('Michael Green', 'Biomedical Engineering', '0784000003', 'Night');

INSERT INTO ServiceContract
(SupplierID, EquipID, StartDate, EndDate, Cost)
VALUES
(1, 1, '2026-01-01', '2027-01-01', 500000),
(1, 2, '2026-01-01', '2027-01-01', 350000),
(2, 3, '2026-02-01', '2027-02-01', 400000),
(2, 4, '2026-02-01', '2027-02-01', 450000),
(3, 5, '2026-03-01', '2027-03-01', 250000),
(3, 6, '2026-03-01', '2027-03-01', 300000),
(4, 7, '2026-04-01', '2027-04-01', 200000),
(4, 8, '2026-04-01', '2027-04-01', 220000),
(5, 9, '2026-05-01', '2027-05-01', 280000),
(5, 10, '2026-05-01', '2027-05-01', 320000);

INSERT INTO Maintenance
(EquipID, TechID, DateServiced, Cost, Remarks)
VALUES
(1, 1, '2026-10-01', 30000, 'Routine service'),
(2, 2, '2026-10-05', 25000, 'Calibration'),
(3, 3, '2026-10-10', 40000, 'Mechanical repair'),
(4, 1, '2026-10-15', 35000, 'Inspection'),
(5, 2, '2026-10-20', 20000, 'Cleaning and calibration'),
(6, 3, '2026-10-25', 30000, 'Routine service');
```

### 4. Retrieve maintenance cost per department

```sql
SELECT
    d.DeptID,
    d.DeptName,
    COALESCE(SUM(m.Cost), 0) AS TotalMaintenanceCost
FROM Department d
LEFT JOIN Equipment e ON d.DeptID = e.DeptID
LEFT JOIN Maintenance m ON e.EquipID = m.EquipID
GROUP BY d.DeptID, d.DeptName
ORDER BY TotalMaintenanceCost DESC;
```

**Explanation:** The query joins Department to Equipment and then Maintenance. `LEFT JOIN` includes departments even when they have no maintenance records. `COALESCE()` displays zero instead of `NULL`.

### 5. Update equipment status after maintenance completion

```sql
UPDATE Equipment
SET Status = 'Operational',
    NextServiceDate = DATE_ADD(CURDATE(), INTERVAL 6 MONTH)
WHERE EquipID = 1;
```

This marks equipment as operational and schedules the next service six months from the current date.

### 6. Identify suppliers providing service for multiple departments

```sql
SELECT
    s.SupplierID,
    s.Name AS SupplierName,
    COUNT(DISTINCT e.DeptID) AS NumberOfDepartments
FROM Supplier s
JOIN ServiceContract sc
    ON s.SupplierID = sc.SupplierID
JOIN Equipment e
    ON sc.EquipID = e.EquipID
GROUP BY s.SupplierID, s.Name
HAVING COUNT(DISTINCT e.DeptID) > 1;
```

**Explanation:** `COUNT(DISTINCT e.DeptID)` counts different departments served by each supplier. `HAVING` filters suppliers serving more than one department.

### 7. Create a view summarizing equipment under warranty contracts

```sql
CREATE VIEW EquipmentWarrantySummary AS
SELECT
    e.EquipID,
    e.EquipName,
    e.Model,
    d.DeptName,
    s.Name AS SupplierName,
    sc.StartDate,
    sc.EndDate,
    sc.Cost,
    CASE
        WHEN CURDATE() BETWEEN sc.StartDate AND sc.EndDate
        THEN 'Active'
        ELSE 'Expired'
    END AS ContractStatus
FROM Equipment e
JOIN Department d ON e.DeptID = d.DeptID
JOIN ServiceContract sc ON e.EquipID = sc.EquipID
JOIN Supplier s ON sc.SupplierID = s.SupplierID;
```

Retrieve the view:

```sql
SELECT * FROM EquipmentWarrantySummary;
```

**Note:** The source calls these service contracts, not explicitly warranties. This view reports equipment covered by service contracts and whether each contract is currently active.

### 8. Implement a trigger to flag overdue maintenance schedules

The `NextServiceDate` column added to Equipment provides the scheduled date.

The trigger below marks equipment as `Maintenance Due` when a maintenance record is inserted after the scheduled service date.

```sql
DELIMITER //

CREATE TRIGGER flag_overdue_equipment_maintenance
BEFORE INSERT ON Maintenance
FOR EACH ROW
BEGIN
    DECLARE scheduled_date DATE;

    SELECT NextServiceDate
    INTO scheduled_date
    FROM Equipment
    WHERE EquipID = NEW.EquipID;

    IF scheduled_date IS NOT NULL
       AND NEW.DateServiced > scheduled_date THEN

        UPDATE Equipment
        SET Status = 'Maintenance Due'
        WHERE EquipID = NEW.EquipID;

    END IF;
END//

DELIMITER ;
```

**Important limitation:** A trigger only executes when its triggering event occurs. It cannot automatically notice that a date has passed while the database is idle. For automatic daily overdue checks, use a scheduled MySQL event:

```sql
SET GLOBAL event_scheduler = ON;

DELIMITER //

CREATE EVENT daily_overdue_maintenance_check
ON SCHEDULE EVERY 1 DAY
DO
BEGIN
    UPDATE Equipment
    SET Status = 'Maintenance Due'
    WHERE NextServiceDate < CURDATE()
      AND Status = 'Operational';
END//

DELIMITER ;
```

The database account needs permission to enable the event scheduler and create events. The event is the more appropriate mechanism for automatically detecting overdue dates as time passes.

### Exam tips — Case 6

- `COUNT(DISTINCT column)` counts unique values.
- `HAVING` filters grouped results.
- `LEFT JOIN` retains records that have no matching child records.
- `DATE_ADD()` adds an interval to a date.
- `CASE` creates conditional output.
- A trigger responds to a database event such as INSERT, UPDATE, or DELETE.
- A scheduled event executes according to a time schedule.
- A foreign key with `ON DELETE CASCADE` removes dependent maintenance records when the referenced equipment is deleted.

---

**Progress:** Case Studies 1–6 are now covered in File 2. The next section should continue with **Case Studies 7–10**: University Hostel Allocation, Agricultural Farm Production, Digital Health Insurance Claims, and Municipal Water Billing.

# STUDENT 7 — UNIVERSITY HOSTEL ALLOCATION AND FEE MANAGEMENT SYSTEM

### 1. Database design

**Tables:** Hostel, Room, Student, Warden, Maintenance, Payment.

**Relationships:**

- Hostel → Room: one-to-many.
- Room → Payment: one-to-many.
- Student → Payment: one-to-many.
- Warden → Maintenance: one-to-many.
- Room → Maintenance: one-to-many.

### 2. Create the database and tables

```sql
CREATE DATABASE HostelManagement;
USE HostelManagement;

CREATE TABLE Hostel (
    HostelID INT AUTO_INCREMENT PRIMARY KEY,
    HostelName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100) NOT NULL,
    Capacity INT NOT NULL CHECK (Capacity > 0),
    GenderType ENUM('Male', 'Female', 'Mixed') NOT NULL
);

CREATE TABLE Room (
    RoomID INT AUTO_INCREMENT PRIMARY KEY,
    HostelID INT NOT NULL,
    RoomNo VARCHAR(20) NOT NULL,
    Type VARCHAR(50) NOT NULL,
    Status ENUM('Available', 'Occupied', 'Maintenance')
        NOT NULL DEFAULT 'Available',
    Rent DECIMAL(10,2) NOT NULL CHECK (Rent > 0),

    UNIQUE (HostelID, RoomNo),

    FOREIGN KEY (HostelID)
        REFERENCES Hostel(HostelID)
);

CREATE TABLE Student (
    StudentID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female') NOT NULL,
    Program VARCHAR(100) NOT NULL,
    Year INT NOT NULL CHECK (Year BETWEEN 1 AND 8),
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Warden (
    WardenID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20),
    HostelID INT NOT NULL,
    Shift VARCHAR(50),

    FOREIGN KEY (HostelID)
        REFERENCES Hostel(HostelID)
);

CREATE TABLE Maintenance (
    MaintID INT AUTO_INCREMENT PRIMARY KEY,
    RoomID INT NOT NULL,
    WardenID INT NOT NULL,
    Issue VARCHAR(255) NOT NULL,
    Cost DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Cost >= 0),
    Status ENUM('Pending', 'In Progress', 'Completed')
        NOT NULL DEFAULT 'Pending',

    FOREIGN KEY (RoomID)
        REFERENCES Room(RoomID)
        ON DELETE CASCADE,

    FOREIGN KEY (WardenID)
        REFERENCES Warden(WardenID)
);

CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    StudentID INT NOT NULL,
    RoomID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method ENUM('Cash', 'Mobile Money', 'Bank Transfer', 'Card')
        NOT NULL,

    FOREIGN KEY (StudentID)
        REFERENCES Student(StudentID),

    FOREIGN KEY (RoomID)
        REFERENCES Room(RoomID)
);
```

**Explanation:** A student can make multiple payments, and a room can have multiple payment records. This allows payments to be tracked over time.

The assignment does not provide a separate allocation table. Therefore, `Room.Status` is used to represent current occupancy.

### 3. Insert sample data for 3 hostels and 10 students

```sql
INSERT INTO Hostel
(HostelName, Location, Capacity, GenderType)
VALUES
('Hillside Hostel', 'Kigali', 100, 'Male'),
('Sunrise Hostel', 'Kigali', 120, 'Female'),
('University Residence', 'Huye', 150, 'Mixed');

INSERT INTO Room
(HostelID, RoomNo, Type, Status, Rent)
VALUES
(1, 'A101', 'Single', 'Available', 100000),
(1, 'A102', 'Double', 'Available', 70000),
(1, 'A103', 'Single', 'Available', 100000),
(2, 'B101', 'Single', 'Available', 100000),
(2, 'B102', 'Double', 'Available', 70000),
(2, 'B103', 'Single', 'Available', 100000),
(3, 'C101', 'Single', 'Available', 100000),
(3, 'C102', 'Double', 'Available', 70000),
(3, 'C103', 'Single', 'Available', 100000),
(3, 'C104', 'Double', 'Available', 70000);

INSERT INTO Student
(FullName, Gender, Program, Year, Contact)
VALUES
('John Smith', 'Male', 'Computer Science', 2, '0781000001'),
('Mary Jones', 'Female', 'Information Technology', 3, '0781000002'),
('Peter Brown', 'Male', 'Software Engineering', 1, '0781000003'),
('Alice Green', 'Female', 'Business Information Technology', 2, '0781000004'),
('David White', 'Male', 'Computer Engineering', 4, '0781000005'),
('Grace Taylor', 'Female', 'Information Technology', 1, '0781000006'),
('Michael Wilson', 'Male', 'Software Engineering', 3, '0781000007'),
('Sarah Martin', 'Female', 'Computer Science', 2, '0781000008'),
('James Anderson', 'Male', 'Computer Engineering', 1, '0781000009'),
('Linda Thomas', 'Female', 'Information Technology', 4, '0781000010');

INSERT INTO Warden (FullName, Contact, HostelID, Shift)
VALUES
('Robert King', '0782000001', 1, 'Morning'),
('Linda Brown', '0782000002', 2, 'Evening'),
('Michael Green', '0782000003', 3, 'Night');

INSERT INTO Payment
(StudentID, RoomID, Amount, PaymentDate, Method)
VALUES
(1, 1, 100000, '2026-12-01', 'Mobile Money'),
(2, 4, 100000, '2026-12-02', 'Bank Transfer'),
(3, 2, 70000, '2026-12-03', 'Cash'),
(4, 5, 70000, '2026-12-04', 'Mobile Money'),
(5, 3, 100000, '2026-12-05', 'Card');

INSERT INTO Maintenance
(RoomID, WardenID, Issue, Cost, Status)
VALUES
(1, 1, 'Broken window', 15000, 'Completed'),
(2, 1, 'Water leakage', 25000, 'Pending'),
(4, 2, 'Electrical fault', 30000, 'In Progress'),
(5, 2, 'Door repair', 10000, 'Completed'),
(7, 3, 'Plumbing issue', 20000, 'Pending');
```

### 4. Retrieve occupied rooms with payment status

The assignment does not define a payment period or an allocation record. This query therefore shows payments associated with rooms currently marked as occupied.

```sql
SELECT
    h.HostelName,
    r.RoomID,
    r.RoomNo,
    r.Type,
    r.Status AS RoomStatus,
    s.StudentID,
    s.FullName AS StudentName,
    COALESCE(SUM(p.Amount), 0) AS TotalPaid,
    CASE
        WHEN COUNT(p.PaymentID) = 0 THEN 'No Payment'
        ELSE 'Payment Recorded'
    END AS PaymentStatus
FROM Room r
JOIN Hostel h ON r.HostelID = h.HostelID
LEFT JOIN Payment p ON r.RoomID = p.RoomID
LEFT JOIN Student s ON p.StudentID = s.StudentID
WHERE r.Status = 'Occupied'
GROUP BY
    h.HostelName,
    r.RoomID,
    r.RoomNo,
    r.Type,
    r.Status,
    s.StudentID,
    s.FullName;
```

**Important:** This is a payment-record status, not proof that a student's full hostel fees have been paid. To determine outstanding balances accurately, a billing period and expected fee amount are required.

### 5. Update room status after student checkout

```sql
UPDATE Room
SET Status = 'Available'
WHERE RoomID = 1;
```

This marks Room 1 as available after checkout.

### 6. Identify rooms with repeated maintenance issues

Example: rooms with more than one maintenance request.

```sql
SELECT
    r.RoomID,
    r.RoomNo,
    h.HostelName,
    COUNT(m.MaintID) AS NumberOfIssues
FROM Room r
JOIN Hostel h ON r.HostelID = h.HostelID
JOIN Maintenance m ON r.RoomID = m.RoomID
GROUP BY r.RoomID, r.RoomNo, h.HostelName
HAVING COUNT(m.MaintID) > 1
ORDER BY NumberOfIssues DESC;
```

### 7. Create a view summarizing hostel revenue per month

```sql
CREATE VIEW MonthlyHostelRevenue AS
SELECT
    h.HostelID,
    h.HostelName,
    DATE_FORMAT(p.PaymentDate, '%Y-%m') AS RevenueMonth,
    SUM(p.Amount) AS TotalRevenue
FROM Hostel h
JOIN Room r ON h.HostelID = r.HostelID
JOIN Payment p ON r.RoomID = p.RoomID
GROUP BY
    h.HostelID,
    h.HostelName,
    DATE_FORMAT(p.PaymentDate, '%Y-%m');
```

Retrieve the view:

```sql
SELECT * FROM MonthlyHostelRevenue;
```

### 8. Implement a trigger to prevent double allocation of the same room

The available schema has no allocation table. The trigger below prevents a payment record from being used to assign a room that is already marked as occupied.

```sql
DELIMITER //

CREATE TRIGGER prevent_double_room_allocation
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE current_status VARCHAR(30);

    SELECT Status
    INTO current_status
    FROM Room
    WHERE RoomID = NEW.RoomID;

    IF current_status = 'Occupied' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Room is already occupied';
    END IF;
END//

CREATE TRIGGER mark_room_occupied_after_payment
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    UPDATE Room
    SET Status = 'Occupied'
    WHERE RoomID = NEW.RoomID;
END//

DELIMITER ;
```

**Limitation:** This is a simplified implementation because the assignment omits a room allocation table. A proper system should create an `Allocation` table containing StudentID, RoomID, CheckInDate, CheckOutDate, and AllocationStatus. That would allow the database to retain allocation history and validate room availability by date.

### Exam tips — Case 7

- `COUNT()` counts records.
- `HAVING COUNT(...) > 1` identifies repeated records.
- `DATE_FORMAT()` groups payments by month.
- `SUM()` calculates total payments.
- `ON DELETE CASCADE` automatically deletes dependent maintenance records.
- A trigger can prevent an insert using `SIGNAL SQLSTATE '45000'`.
- A room status field can represent current occupancy, but it is not a substitute for an allocation history table.

---

# STUDENT 8 — AGRICULTURAL FARM PRODUCTION AND SUPPLY MANAGEMENT SYSTEM

### 1. Database design

**Tables:** Field, Crop, Fertilizer, Worker, Harvest, Sale.

**Relationships:**

- Field → Crop: one-to-many.
- Crop → Fertilizer: one-to-many.
- Crop → Harvest: one-to-many.
- Harvest → Sale: one-to-many.
- Worker → Harvest: one-to-many.

**Schema correction:** The assignment defines Worker → Harvest but omits WorkerID from the Harvest attributes. The solution adds `WorkerID` to Harvest to implement the stated relationship.

### 2. Create the database and tables

```sql
CREATE DATABASE FarmManagement;
USE FarmManagement;

CREATE TABLE Field (
    FieldID INT AUTO_INCREMENT PRIMARY KEY,
    FieldName VARCHAR(100) NOT NULL,
    SizeHectares DECIMAL(10,2) NOT NULL CHECK (SizeHectares > 0),
    Location VARCHAR(100) NOT NULL,
    SoilType VARCHAR(50)
);

CREATE TABLE Crop (
    CropID INT AUTO_INCREMENT PRIMARY KEY,
    FieldID INT NOT NULL,
    CropName VARCHAR(100) NOT NULL,
    PlantingDate DATE NOT NULL,
    HarvestDate DATE,
    Status ENUM('Planted', 'Growing', 'Harvested', 'Sold')
        NOT NULL DEFAULT 'Planted',

    CHECK (HarvestDate IS NULL OR HarvestDate >= PlantingDate),

    FOREIGN KEY (FieldID)
        REFERENCES Field(FieldID)
);

CREATE TABLE Fertilizer (
    FertilizerID INT AUTO_INCREMENT PRIMARY KEY,
    CropID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    QuantityUsed DECIMAL(10,2) NOT NULL CHECK (QuantityUsed > 0),
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost >= 0),
    DateApplied DATE NOT NULL,

    FOREIGN KEY (CropID)
        REFERENCES Crop(CropID)
);

CREATE TABLE Worker (
    WorkerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Contact VARCHAR(20),
    DailyWage DECIMAL(10,2) NOT NULL CHECK (DailyWage >= 0)
);

CREATE TABLE Harvest (
    HarvestID INT AUTO_INCREMENT PRIMARY KEY,
    CropID INT NOT NULL,
    WorkerID INT NOT NULL,
    QuantityKG DECIMAL(12,2) NOT NULL CHECK (QuantityKG > 0),
    DateCollected DATE NOT NULL,
    Grade VARCHAR(30),
    Buyer VARCHAR(100),

    FOREIGN KEY (CropID)
        REFERENCES Crop(CropID)
        ON DELETE CASCADE,

    FOREIGN KEY (WorkerID)
        REFERENCES Worker(WorkerID)
);

CREATE TABLE Sale (
    SaleID INT AUTO_INCREMENT PRIMARY KEY,
    HarvestID INT NOT NULL,
    Buyer VARCHAR(100) NOT NULL,
    QuantitySold DECIMAL(12,2) NOT NULL CHECK (QuantitySold > 0),
    PricePerKG DECIMAL(10,2) NOT NULL CHECK (PricePerKG > 0),
    SaleDate DATE NOT NULL,

    FOREIGN KEY (HarvestID)
        REFERENCES Harvest(HarvestID)
        ON DELETE CASCADE
);
```

**Explanation:** The assignment requires cascading deletion from Crop to Harvest and Harvest to Sale. The foreign keys implement both relationships.

### 3. Insert 3 fields, 5 crops, and 5 workers

```sql
INSERT INTO Field
(FieldName, SizeHectares, Location, SoilType)
VALUES
('North Field', 5.5, 'Musanze', 'Volcanic'),
('South Field', 3.2, 'Huye', 'Clay'),
('East Field', 4.8, 'Nyagatare', 'Loamy');

INSERT INTO Crop
(FieldID, CropName, PlantingDate, HarvestDate, Status)
VALUES
(1, 'Irish Potatoes', '2026-01-10', '2026-04-10', 'Harvested'),
(1, 'Beans', '2026-02-01', '2026-05-01', 'Sold'),
(2, 'Maize', '2026-01-15', '2026-06-15', 'Harvested'),
(2, 'Rice', '2026-03-01', NULL, 'Growing'),
(3, 'Soybeans', '2026-02-15', '2026-06-15', 'Sold');

INSERT INTO Worker
(FullName, Role, Contact, DailyWage)
VALUES
('John Smith', 'Farm Supervisor', '0781000001', 10000),
('Mary Jones', 'Farm Worker', '0781000002', 7000),
('Peter Brown', 'Harvest Worker', '0781000003', 7500),
('Alice Green', 'Agronomist', '0781000004', 12000),
('David White', 'Farm Worker', '0781000005', 7000);

INSERT INTO Fertilizer
(CropID, Name, QuantityUsed, Cost, DateApplied)
VALUES
(1, 'Organic Fertilizer', 50, 30000, '2026-02-01'),
(2, 'NPK Fertilizer', 40, 25000, '2026-02-15'),
(3, 'Urea', 60, 35000, '2026-03-01'),
(4, 'Organic Fertilizer', 30, 20000, '2026-03-15'),
(5, 'NPK Fertilizer', 45, 28000, '2026-03-20');

INSERT INTO Harvest
(CropID, WorkerID, QuantityKG, DateCollected, Grade, Buyer)
VALUES
(1, 2, 2000, '2026-04-10', 'A', 'Fresh Market'),
(2, 3, 1200, '2026-05-01', 'A', 'Local Cooperative'),
(3, 5, 3000, '2026-06-15', 'B', 'Grain Traders'),
(5, 2, 1500, '2026-06-15', 'A', 'Export Company');

INSERT INTO Sale
(HarvestID, Buyer, QuantitySold, PricePerKG, SaleDate)
VALUES
(1, 'Fresh Market', 2000, 500, '2026-04-12'),
(2, 'Local Cooperative', 1200, 800, '2026-05-03'),
(3, 'Grain Traders', 3000, 400, '2026-06-18'),
(4, 'Export Company', 1500, 900, '2026-06-20');
```

### 4. Retrieve harvest yield per field

```sql
SELECT
    f.FieldID,
    f.FieldName,
    f.Location,
    SUM(h.QuantityKG) AS TotalHarvestKG
FROM Field f
JOIN Crop c ON f.FieldID = c.FieldID
JOIN Harvest h ON c.CropID = h.CropID
GROUP BY f.FieldID, f.FieldName, f.Location
ORDER BY TotalHarvestKG DESC;
```

**Explanation:** The query joins Field, Crop, and Harvest to calculate the total kilograms harvested from each field.

To include fields without any harvest records, use `LEFT JOIN`:

```sql
SELECT
    f.FieldID,
    f.FieldName,
    COALESCE(SUM(h.QuantityKG), 0) AS TotalHarvestKG
FROM Field f
LEFT JOIN Crop c ON f.FieldID = c.FieldID
LEFT JOIN Harvest h ON c.CropID = h.CropID
GROUP BY f.FieldID, f.FieldName;
```

### 5. Update crop status after sale completion

```sql
UPDATE Crop
SET Status = 'Sold'
WHERE CropID IN (
    SELECT CropID
    FROM Harvest
    JOIN Sale USING (HarvestID)
);
```

This updates crops that have at least one associated sale.

**Note:** This is a simplified status rule. A crop may have several harvests and only some of its harvest may have been sold. A production system should track remaining harvest stock before marking the entire crop as sold.

### 6. Identify the most profitable crop of the season

Revenue is calculated as:

`QuantitySold × PricePerKG`

Profit is estimated as:

`Total Sales Revenue − Fertilizer Cost`

The assignment does not provide other production expenses, such as wages, transport, and equipment costs. Therefore, this is an estimated profit based only on fertilizer costs.

```sql
SELECT
    c.CropID,
    c.CropName,
    COALESCE(SUM(s.QuantitySold * s.PricePerKG), 0)
        AS TotalRevenue,
    COALESCE(fert.TotalFertilizerCost, 0)
        AS TotalFertilizerCost,
    COALESCE(SUM(s.QuantitySold * s.PricePerKG), 0)
        - COALESCE(fert.TotalFertilizerCost, 0)
        AS EstimatedProfit
FROM Crop c
LEFT JOIN Harvest h ON c.CropID = h.CropID
LEFT JOIN Sale s ON h.HarvestID = s.HarvestID
LEFT JOIN (
    SELECT
        CropID,
        SUM(Cost) AS TotalFertilizerCost
    FROM Fertilizer
    GROUP BY CropID
) fert ON c.CropID = fert.CropID
GROUP BY
    c.CropID,
    c.CropName,
    fert.TotalFertilizerCost
ORDER BY EstimatedProfit DESC
LIMIT 1;
```

**Why use a subquery?** If Fertilizer and Sale were joined directly, multiple fertilizer records and multiple sales could multiply each other and produce incorrect totals. The subquery aggregates fertilizer costs before joining.

### 7. Create a view summarizing total fertilizer cost per crop

```sql
CREATE VIEW CropFertilizerCost AS
SELECT
    c.CropID,
    c.CropName,
    COALESCE(SUM(f.Cost), 0) AS TotalFertilizerCost,
    COALESCE(SUM(f.QuantityUsed), 0) AS TotalQuantityUsed
FROM Crop c
LEFT JOIN Fertilizer f ON c.CropID = f.CropID
GROUP BY c.CropID, c.CropName;
```

Retrieve the view:

```sql
SELECT * FROM CropFertilizerCost;
```

### 8. Implement a trigger preventing fertilizer application before planting date

```sql
DELIMITER //

CREATE TRIGGER prevent_fertilizer_before_planting
BEFORE INSERT ON Fertilizer
FOR EACH ROW
BEGIN
    DECLARE planting_date DATE;

    SELECT PlantingDate
    INTO planting_date
    FROM Crop
    WHERE CropID = NEW.CropID;

    IF NEW.DateApplied < planting_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Fertilizer cannot be applied before crop planting date';
    END IF;
END//

CREATE TRIGGER prevent_fertilizer_date_update
BEFORE UPDATE ON Fertilizer
FOR EACH ROW
BEGIN
    DECLARE planting_date DATE;

    SELECT PlantingDate
    INTO planting_date
    FROM Crop
    WHERE CropID = NEW.CropID;

    IF NEW.DateApplied < planting_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Fertilizer date cannot be earlier than planting date';
    END IF;
END//

DELIMITER ;
```

### Exam tips — Case 8

- `SUM(QuantityKG)` calculates total harvest.
- `SUM(QuantitySold * PricePerKG)` calculates sales revenue.
- Profit is revenue minus costs.
- `LIMIT 1` returns the highest or lowest result after sorting.
- A subquery can aggregate data before joining to avoid duplicate totals.
- `BEFORE INSERT` triggers can validate records before they are saved.
- `SIGNAL SQLSTATE '45000'` rejects invalid data.
- A foreign key ensures every harvest refers to an existing crop and worker.

---

# STUDENT 9 — DIGITAL HEALTH INSURANCE AND CLAIM SETTLEMENT SYSTEM

### 1. Database design

**Tables:** PolicyHolder, Hospital, Claim, Service, Assessor, Payment.

**Relationships:**

- PolicyHolder → Claim: one-to-many.
- Hospital → Claim: one-to-many.
- Claim → Service: one-to-many.
- Claim → Payment: one-to-one.
- Assessor → Payment: one-to-many.

**Schema extension:** The assignment requires a trigger rejecting claims above the policyholder's plan limit, but does not specify a limit field or plan-limit values. The solution adds `PlanLimit` to PolicyHolder. The values used in the sample data are illustrative.

### 2. Create the database and tables

```sql
CREATE DATABASE HealthInsurance;
USE HealthInsurance;

CREATE TABLE PolicyHolder (
    HolderID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    NationalID VARCHAR(30) NOT NULL UNIQUE,
    PlanType ENUM('Basic', 'Standard', 'Premium') NOT NULL,
    PlanLimit DECIMAL(12,2) NOT NULL CHECK (PlanLimit > 0),
    JoinDate DATE NOT NULL
);

CREATE TABLE Hospital (
    HospitalID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Contact VARCHAR(20),
    Type VARCHAR(50)
);

CREATE TABLE Claim (
    ClaimID INT AUTO_INCREMENT PRIMARY KEY,
    HolderID INT NOT NULL,
    HospitalID INT NOT NULL,
    DateFiled DATE NOT NULL,
    AmountClaimed DECIMAL(12,2) NOT NULL CHECK (AmountClaimed > 0),
    Status ENUM('Pending', 'Approved', 'Rejected', 'Settled')
        NOT NULL DEFAULT 'Pending',

    FOREIGN KEY (HolderID)
        REFERENCES PolicyHolder(HolderID),

    FOREIGN KEY (HospitalID)
        REFERENCES Hospital(HospitalID)
);

CREATE TABLE Service (
    ServiceID INT AUTO_INCREMENT PRIMARY KEY,
    ClaimID INT NOT NULL,
    Description VARCHAR(200) NOT NULL,
    Cost DECIMAL(12,2) NOT NULL CHECK (Cost >= 0),
    ServiceDate DATE NOT NULL,

    FOREIGN KEY (ClaimID)
        REFERENCES Claim(ClaimID)
        ON DELETE CASCADE
);

CREATE TABLE Assessor (
    AssessorID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Department VARCHAR(100),
    Contact VARCHAR(20),
    Region VARCHAR(100)
);

CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    ClaimID INT NOT NULL UNIQUE,
    AssessorID INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method ENUM('Cash', 'Bank Transfer', 'Mobile Money', 'Card')
        NOT NULL,

    FOREIGN KEY (ClaimID)
        REFERENCES Claim(ClaimID),

    FOREIGN KEY (AssessorID)
        REFERENCES Assessor(AssessorID)
);
```

**Explanation:** `UNIQUE` on `Payment.ClaimID` implements the one-to-one relationship. The assignment only requests cascading deletion between Claim and Service, so that is the only cascade defined here.

### 3. Insert 5 hospitals, 10 policyholders, and 10 claims

```sql
INSERT INTO Hospital (Name, Address, Contact, Type)
VALUES
('Kigali Central Hospital', 'Kigali', '0783000001', 'Public'),
('Musanze Medical Centre', 'Musanze', '0783000002', 'Private'),
('Huye Teaching Hospital', 'Huye', '0783000003', 'Public'),
('Rubavu Health Centre', 'Rubavu', '0783000004', 'Public'),
('East Medical Hospital', 'Nyagatare', '0783000005', 'Private');

INSERT INTO PolicyHolder
(FullName, Contact, NationalID, PlanType, PlanLimit, JoinDate)
VALUES
('John Smith', '0781000001', 'ID001', 'Basic', 500000, '2025-01-01'),
('Mary Jones', '0781000002', 'ID002', 'Standard', 1000000, '2025-02-01'),
('Peter Brown', '0781000003', 'ID003', 'Premium', 3000000, '2025-03-01'),
('Alice Green', '0781000004', 'ID004', 'Basic', 500000, '2025-04-01'),
('David White', '0781000005', 'ID005', 'Standard', 1000000, '2025-05-01'),
('Grace Taylor', '0781000006', 'ID006', 'Premium', 3000000, '2025-06-01'),
('Michael Wilson', '0781000007', 'ID007', 'Basic', 500000, '2025-07-01'),
('Sarah Martin', '0781000008', 'ID008', 'Standard', 1000000, '2025-08-01'),
('James Anderson', '0781000009', 'ID009', 'Premium', 3000000, '2025-09-01'),
('Linda Thomas', '0781000010', 'ID010', 'Basic', 500000, '2025-10-01');

INSERT INTO Assessor
(FullName, Department, Contact, Region)
VALUES
('Robert King', 'Claims', '0784000001', 'Kigali'),
('Linda Brown', 'Medical Review', '0784000002', 'Northern'),
('Michael Green', 'Claims', '0784000003', 'Southern');

INSERT INTO Claim
(HolderID, HospitalID, DateFiled, AmountClaimed, Status)
VALUES
(1, 1, '2026-11-01', 200000, 'Pending'),
(2, 2, '2026-11-02', 450000, 'Approved'),
(3, 3, '2026-11-03', 1200000, 'Approved'),
(4, 4, '2026-11-04', 150000, 'Pending'),
(5, 5, '2026-11-05', 700000, 'Approved'),
(6, 1, '2026-11-06', 1800000, 'Approved'),
(7, 2, '2026-11-07', 300000, 'Rejected'),
(8, 3, '2026-11-08', 650000, 'Approved'),
(9, 4, '2026-11-09', 2500000, 'Pending'),
(10, 5, '2026-11-10', 350000, 'Approved');

INSERT INTO Service
(ClaimID, Description, Cost, ServiceDate)
VALUES
(1, 'Consultation', 50000, '2026-10-30'),
(2, 'Surgery', 450000, '2026-11-01'),
(3, 'Medical treatment', 1200000, '2026-11-02'),
(4, 'Consultation', 150000, '2026-11-03'),
(5, 'Laboratory services', 700000, '2026-11-04'),
(6, 'Emergency treatment', 1800000, '2026-11-05'),
(7, 'Consultation', 300000, '2026-11-06'),
(8, 'Medical treatment', 650000, '2026-11-07'),
(9, 'Surgery', 2500000, '2026-11-08'),
(10, 'Consultation', 350000, '2026-11-09');

INSERT INTO Payment
(ClaimID, AssessorID, Amount, PaymentDate, Method)
VALUES
(2, 1, 450000, '2026-11-10', 'Bank Transfer'),
(3, 2, 1200000, '2026-11-11', 'Mobile Money'),
(5, 3, 700000, '2026-11-12', 'Bank Transfer'),
(6, 1, 1800000, '2026-11-13', 'Card'),
(8, 2, 650000, '2026-11-14', 'Bank Transfer'),
(10, 3, 350000, '2026-11-15', 'Mobile Money');
```

### 4. Retrieve total approved claim amounts per hospital

```sql
SELECT
    h.HospitalID,
    h.Name AS HospitalName,
    SUM(c.AmountClaimed) AS TotalApprovedClaims
FROM Hospital h
JOIN Claim c ON h.HospitalID = c.HospitalID
WHERE c.Status = 'Approved'
GROUP BY h.HospitalID, h.Name
ORDER BY TotalApprovedClaims DESC;
```

**Explanation:** The `WHERE` clause selects only approved claims. `SUM()` calculates the total claimed amount per hospital.

### 5. Update payment records after approval

First, approve a claim:

```sql
UPDATE Claim
SET Status = 'Approved'
WHERE ClaimID = 1;
```

Then record its payment:

```sql
INSERT INTO Payment
(ClaimID, AssessorID, Amount, PaymentDate, Method)
VALUES
(1, 1, 200000, CURDATE(), 'Mobile Money');
```

After payment is made, update the claim status:

```sql
UPDATE Claim
SET Status = 'Settled'
WHERE ClaimID = 1;
```

**Explanation:** Approval and settlement are separate stages. A claim can be approved but not yet paid.

### 6. Identify hospitals with the highest claim frequency

```sql
SELECT
    h.HospitalID,
    h.Name AS HospitalName,
    COUNT(c.ClaimID) AS NumberOfClaims
FROM Hospital h
JOIN Claim c ON h.HospitalID = c.HospitalID
GROUP BY h.HospitalID, h.Name
ORDER BY NumberOfClaims DESC;
```

To return only the hospital with the highest claim count:

```sql
SELECT
    h.Name AS HospitalName,
    COUNT(c.ClaimID) AS NumberOfClaims
FROM Hospital h
JOIN Claim c ON h.HospitalID = c.HospitalID
GROUP BY h.HospitalID, h.Name
ORDER BY NumberOfClaims DESC
LIMIT 1;
```

### 7. Create a view summarizing claim settlements by assessor

```sql
CREATE VIEW ClaimSettlementByAssessor AS
SELECT
    a.AssessorID,
    a.FullName AS AssessorName,
    COUNT(p.PaymentID) AS NumberOfSettlements,
    COALESCE(SUM(p.Amount), 0) AS TotalSettledAmount
FROM Assessor a
LEFT JOIN Payment p ON a.AssessorID = p.AssessorID
GROUP BY a.AssessorID, a.FullName;
```

Retrieve the view:

```sql
SELECT * FROM ClaimSettlementByAssessor;
```

### 8. Implement a trigger that rejects claim insertion if amount exceeds plan limit

```sql
DELIMITER //

CREATE TRIGGER validate_claim_plan_limit
BEFORE INSERT ON Claim
FOR EACH ROW
BEGIN
    DECLARE maximum_limit DECIMAL(12,2);

    SELECT PlanLimit
    INTO maximum_limit
    FROM PolicyHolder
    WHERE HolderID = NEW.HolderID;

    IF NEW.AmountClaimed > maximum_limit THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Claim amount exceeds the policyholder plan limit';
    END IF;
END//

CREATE TRIGGER validate_claim_plan_limit_update
BEFORE UPDATE ON Claim
FOR EACH ROW
BEGIN
    DECLARE maximum_limit DECIMAL(12,2);

    SELECT PlanLimit
    INTO maximum_limit
    FROM PolicyHolder
    WHERE HolderID = NEW.HolderID;

    IF NEW.AmountClaimed > maximum_limit THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Claim amount exceeds the policyholder plan limit';
    END IF;
END//

DELIMITER ;
```

**Explanation:** The trigger retrieves the policyholder's maximum claim limit and compares it with the new claim amount. If the amount is greater, the database rejects the insert or update.

**Important:** This implements a simple per-claim ceiling. Real insurance products may also have remaining annual limits, exclusions, deductibles, co-payments, and coverage categories. Those are not specified in the assignment.

### Exam tips — Case 9

- `SUM(AmountClaimed)` calculates total claim amounts.
- `COUNT(ClaimID)` counts claims.
- `GROUP BY` groups claims by hospital or assessor.
- `LEFT JOIN` includes assessors with no payment records.
- `UNIQUE` enforces a one-to-one relationship.
- A `BEFORE INSERT` trigger validates a claim before it is stored.
- `SIGNAL SQLSTATE '45000'` rejects an invalid claim.
- Claim approval and claim settlement are different business processes.

---

# STUDENT 10 — MUNICIPAL WATER BILLING AND CONSUMPTION TRACKING SYSTEM

### 1. Database design

**Tables:** Customer, Meter, Reading, Bill, Payment, Maintenance.

**Relationships:**

- Customer → Meter: one-to-many.
- Meter → Reading: one-to-many.
- Reading → Bill: one-to-one.
- Bill → Payment: one-to-one.
- Meter → Maintenance: one-to-many.

**Schema extension:** The assignment does not provide water tariffs. The solution adds `RatePerUnit` to Customer. This allows each customer to have a defined billing rate.

### 2. Create the database and tables

```sql
CREATE DATABASE WaterBilling;
USE WaterBilling;

CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Type ENUM('Residential', 'Commercial') NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    RatePerUnit DECIMAL(10,2) NOT NULL CHECK (RatePerUnit > 0)
);

CREATE TABLE Meter (
    MeterID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    InstallationDate DATE NOT NULL,
    Status ENUM('Active', 'Inactive', 'Faulty')
        NOT NULL DEFAULT 'Active',
    LastReading DECIMAL(12,2) NOT NULL DEFAULT 0
        CHECK (LastReading >= 0),

    FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID)
);

CREATE TABLE Reading (
    ReadingID INT AUTO_INCREMENT PRIMARY KEY,
    MeterID INT NOT NULL,
    ReadingDate DATE NOT NULL,
    CurrentReading DECIMAL(12,2) NOT NULL
        CHECK (CurrentReading >= 0),
    Consumption DECIMAL(12,2) NOT NULL DEFAULT 0
        CHECK (Consumption >= 0),

    FOREIGN KEY (MeterID)
        REFERENCES Meter(MeterID)
);

CREATE TABLE Bill (
    BillID INT AUTO_INCREMENT PRIMARY KEY,
    ReadingID INT NOT NULL UNIQUE,
    AmountDue DECIMAL(12,2) NOT NULL CHECK (AmountDue >= 0),
    DueDate DATE NOT NULL,
    Status ENUM('Unpaid', 'Partially Paid', 'Paid')
        NOT NULL DEFAULT 'Unpaid',

    FOREIGN KEY (ReadingID)
        REFERENCES Reading(ReadingID)
);

CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    BillID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method ENUM('Cash', 'Mobile Money', 'Bank Transfer', 'Card')
        NOT NULL,

    FOREIGN KEY (BillID)
        REFERENCES Bill(BillID)
        ON DELETE CASCADE
);

CREATE TABLE Maintenance (
    MaintID INT AUTO_INCREMENT PRIMARY KEY,
    MeterID INT NOT NULL,
    Issue VARCHAR(255) NOT NULL,
    Technician VARCHAR(100) NOT NULL,
    DateFixed DATE,
    Cost DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Cost >= 0),

    FOREIGN KEY (MeterID)
        REFERENCES Meter(MeterID)
);
```

**Explanation:**

- `UNIQUE` on `ReadingID` ensures one bill per reading.
- `UNIQUE` on `BillID` ensures one payment record per bill.
- `ON DELETE CASCADE` removes a payment when its bill is deleted.
- `RatePerUnit` allows the database to calculate bills using a defined tariff.

**Note:** The one-to-one Payment relationship means the schema supports one payment record per bill. It does not support multiple partial payments. If partial payments are required, remove `UNIQUE` from `Payment.BillID` and use a payment-balance calculation.

### 3. Insert 10 customers and 10 readings

```sql
INSERT INTO Customer
(FullName, Address, Type, Contact, RatePerUnit)
VALUES
('John Smith', 'Kigali', 'Residential', '0781000001', 500),
('Mary Jones', 'Musanze', 'Residential', '0781000002', 500),
('Peter Brown', 'Huye', 'Commercial', '0781000003', 800),
('Alice Green', 'Rubavu', 'Residential', '0781000004', 500),
('David White', 'Kigali', 'Commercial', '0781000005', 800),
('Grace Taylor', 'Nyagatare', 'Residential', '0781000006', 500),
('Michael Wilson', 'Kigali', 'Commercial', '0781000007', 800),
('Sarah Martin', 'Huye', 'Residential', '0781000008', 500),
('James Anderson', 'Rubavu', 'Residential', '0781000009', 500),
('Linda Thomas', 'Musanze', 'Commercial', '0781000010', 800);

INSERT INTO Meter
(CustomerID, InstallationDate, Status, LastReading)
VALUES
(1, '2025-01-01', 'Active', 100),
(2, '2025-01-02', 'Active', 200),
(3, '2025-01-03', 'Active', 300),
(4, '2025-01-04', 'Active', 150),
(5, '2025-01-05', 'Active', 500),
(6, '2025-01-06', 'Active', 250),
(7, '2025-01-07', 'Active', 400),
(8, '2025-01-08', 'Active', 100),
(9, '2025-01-09', 'Active', 350),
(10, '2025-01-10', 'Active', 600);

INSERT INTO Reading
(MeterID, ReadingDate, CurrentReading, Consumption)
VALUES
(1, '2026-12-01', 130, 0),
(2, '2026-12-01', 245, 0),
(3, '2026-12-01', 380, 0),
(4, '2026-12-01', 180, 0),
(5, '2026-12-01', 570, 0),
(6, '2026-12-01', 280, 0),
(7, '2026-12-01', 460, 0),
(8, '2026-12-01', 120, 0),
(9, '2026-12-01', 390, 0),
(10, '2026-12-01', 680, 0);
```

The readings above are sample cumulative meter readings. The trigger below calculates consumption using the previous meter reading.

### 4. Retrieve unpaid bills per customer

```sql
SELECT
    c.CustomerID,
    c.FullName,
    c.Address,
    m.MeterID,
    r.ReadingID,
    b.BillID,
    b.AmountDue,
    b.DueDate,
    b.Status
FROM Customer c
JOIN Meter m ON c.CustomerID = m.CustomerID
JOIN Reading r ON m.MeterID = r.MeterID
JOIN Bill b ON r.ReadingID = b.ReadingID
WHERE b.Status <> 'Paid'
ORDER BY b.DueDate;
```

**Explanation:** The query joins customers to meters, readings, and bills. It filters records whose bill status is not Paid.

### 5. Update meter's last reading after billing

```sql
UPDATE Meter m
JOIN Reading r ON m.MeterID = r.MeterID
SET m.LastReading = r.CurrentReading
WHERE r.ReadingID = 1;
```

For all readings:

```sql
UPDATE Meter m
JOIN (
    SELECT
        MeterID,
        MAX(ReadingID) AS LatestReadingID
    FROM Reading
    GROUP BY MeterID
) latest ON m.MeterID = latest.MeterID
JOIN Reading r
    ON r.ReadingID = latest.LatestReadingID
SET m.LastReading = r.CurrentReading;
```

**Explanation:** The first query updates one meter. The second updates every meter using its latest reading record.

### 6. Identify high-consumption customers

Example: customers whose recorded consumption exceeds 50 units.

```sql
SELECT
    c.CustomerID,
    c.FullName,
    m.MeterID,
    r.Consumption,
    c.Type
FROM Customer c
JOIN Meter m ON c.CustomerID = m.CustomerID
JOIN Reading r ON m.MeterID = r.MeterID
WHERE r.Consumption > 50
ORDER BY r.Consumption DESC;
```

The threshold of 50 units is an example. A real threshold should be defined by the utility.

### 7. Create a view summarizing total payments per month

```sql
CREATE VIEW MonthlyWaterPayments AS
SELECT
    DATE_FORMAT(p.PaymentDate, '%Y-%m') AS PaymentMonth,
    COUNT(p.PaymentID) AS NumberOfPayments,
    SUM(p.Amount) AS TotalPayments
FROM Payment p
GROUP BY DATE_FORMAT(p.PaymentDate, '%Y-%m');
```

Retrieve the view:

```sql
SELECT * FROM MonthlyWaterPayments;
```

### 8. Implement a trigger that calculates bill automatically after new reading entry

The trigger should:

1. Retrieve the meter's previous reading.
2. Calculate water consumption.
3. Update the meter's last reading.
4. Calculate the bill using the customer's rate.
5. Insert the bill automatically.

First, create the trigger:

```sql
DELIMITER //

CREATE TRIGGER calculate_water_bill
AFTER INSERT ON Reading
FOR EACH ROW
BEGIN
    DECLARE previous_reading DECIMAL(12,2);
    DECLARE consumption_value DECIMAL(12,2);
    DECLARE unit_rate DECIMAL(10,2);
    DECLARE bill_amount DECIMAL(12,2);

    SELECT LastReading
    INTO previous_reading
    FROM Meter
    WHERE MeterID = NEW.MeterID;

    IF NEW.CurrentReading < previous_reading THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'New meter reading cannot be lower than previous reading';
    END IF;

    SET consumption_value =
        NEW.CurrentReading - previous_reading;

    SELECT c.RatePerUnit
    INTO unit_rate
    FROM Customer c
    JOIN Meter m ON c.CustomerID = m.CustomerID
    WHERE m.MeterID = NEW.MeterID;

    SET bill_amount = consumption_value * unit_rate;

    UPDATE Reading
    SET Consumption = consumption_value
    WHERE ReadingID = NEW.ReadingID;

    UPDATE Meter
    SET LastReading = NEW.CurrentReading
    WHERE MeterID = NEW.MeterID;

    INSERT INTO Bill
    (ReadingID, AmountDue, DueDate, Status)
    VALUES
    (
        NEW.ReadingID,
        bill_amount,
        DATE_ADD(NEW.ReadingDate, INTERVAL 30 DAY),
        'Unpaid'
    );
END//

DELIMITER ;
```

**Important implementation note:** The trigger uses the previous meter reading to calculate consumption. It assumes that each new reading is inserted in chronological order and that `LastReading` is correctly maintained. The trigger rejects a lower reading, which helps prevent negative consumption.

To test it, insert a new reading after creating the trigger:

```sql
INSERT INTO Reading
(MeterID, ReadingDate, CurrentReading, Consumption)
VALUES
(1, '2027-01-01', 160, 0);
```

The trigger should:

- Calculate consumption as 30 units.
- Update Meter 1's last reading to 160.
- Calculate the bill using the customer's rate.
- Insert a new unpaid bill.

Check the results:

```sql
SELECT * FROM Reading WHERE MeterID = 1;

SELECT *
FROM Bill
WHERE ReadingID = (
    SELECT MAX(ReadingID)
    FROM Reading
    WHERE MeterID = 1
);

SELECT * FROM Meter WHERE MeterID = 1;
```

### Exam tips — Case 10

- `SUM()` calculates total payments.
- `WHERE Status <> 'Paid'` retrieves unpaid and partially paid bills.
- `DATE_ADD()` calculates a future due date.
- `MAX()` identifies the latest reading identifier in this example.
- Consumption is calculated as:

\[
\text{Consumption} =
\text{Current Reading} - \text{Previous Reading}
\]

- Bill amount is calculated as:

\[
\text{Bill Amount} =
\text{Consumption} \times \text{Rate Per Unit}
\]

- An `AFTER INSERT` trigger can automate calculations after a reading is recorded.
- `SIGNAL SQLSTATE '45000'` prevents invalid readings from being accepted.

---

**Progress: Case Studies 1–10 completed.** The next section is Case Studies 11–15: Film Production, Emergency Response, Restaurant Orders, Library Management, and Gym Membership.

# STUDENT 11 – Film Production and Crew Management System

## 1. Case Study Overview

The Film Production and Crew Management System manages film projects, crew members, crew assignments, shooting schedules, production expenses, and payments.

The database allows a film studio to:

- Manage multiple film projects.
- Register crew members and their professional roles.
- Assign crew members to different projects.
- Record shooting schedules.
- Track project expenses.
- Record payments made to assigned crew members.
- Monitor project budgets and prevent overspending.

## 2. Database Tables and Relationships

### Tables

1. `Project(ProjectID, Title, Director, StartDate, EndDate, Budget)`
2. `Crew(CrewID, FullName, Role, Contact, ExperienceYears)`
3. `Assignment(AssignID, ProjectID, CrewID, StartDate, EndDate, DailyRate)`
4. `Schedule(ScheduleID, ProjectID, Scene, Location, ShootDate, Status)`
5. `Expense(ExpenseID, ProjectID, Description, Amount, DateIncurred)`
6. `Payment(PaymentID, AssignID, Amount, PaymentDate, Method)`

### Relationships

- Project → Assignment: One-to-Many.
- Crew → Assignment: One-to-Many.
- Project → Schedule: One-to-Many.
- Project → Expense: One-to-Many.
- Assignment → Payment: One-to-One.

## 3. Create the Database

```sql
CREATE DATABASE FilmProductionDB;

USE FilmProductionDB;
```

## 4. Create the Tables

### Table 1: Project

```sql
CREATE TABLE Project (
    ProjectID INT AUTO_INCREMENT PRIMARY KEY,
    Title VARCHAR(150) NOT NULL,
    Director VARCHAR(100) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    Budget DECIMAL(15,2) NOT NULL,
    CHECK (Budget >= 0),
    CHECK (EndDate IS NULL OR EndDate >= StartDate)
);
```

### Table 2: Crew

```sql
CREATE TABLE Crew (
    CrewID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Role VARCHAR(80) NOT NULL,
    Contact VARCHAR(30) UNIQUE,
    ExperienceYears INT NOT NULL DEFAULT 0,
    CHECK (ExperienceYears >= 0)
);
```

### Table 3: Assignment

```sql
CREATE TABLE Assignment (
    AssignID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT NOT NULL,
    CrewID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    DailyRate DECIMAL(12,2) NOT NULL,

    CONSTRAINT fk_assignment_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID)
        ON DELETE CASCADE,

    CONSTRAINT fk_assignment_crew
        FOREIGN KEY (CrewID)
        REFERENCES Crew(CrewID)
        ON DELETE CASCADE,

    CHECK (DailyRate > 0),
    CHECK (EndDate IS NULL OR EndDate >= StartDate)
);
```

### Table 4: Schedule

```sql
CREATE TABLE Schedule (
    ScheduleID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT NOT NULL,
    Scene VARCHAR(100) NOT NULL,
    Location VARCHAR(150) NOT NULL,
    ShootDate DATE NOT NULL,
    Status ENUM(
        'Planned',
        'In Progress',
        'Completed',
        'Cancelled'
    ) DEFAULT 'Planned',

    CONSTRAINT fk_schedule_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID)
        ON DELETE CASCADE
);
```

### Table 5: Expense

```sql
CREATE TABLE Expense (
    ExpenseID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT NOT NULL,
    Description VARCHAR(200) NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    DateIncurred DATE NOT NULL,

    CONSTRAINT fk_expense_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID)
        ON DELETE CASCADE,

    CHECK (Amount > 0)
);
```

### Table 6: Payment

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    AssignID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    Method ENUM(
        'Cash',
        'Bank Transfer',
        'Mobile Money',
        'Cheque'
    ) NOT NULL,

    CONSTRAINT fk_payment_assignment
        FOREIGN KEY (AssignID)
        REFERENCES Assignment(AssignID)
        ON DELETE CASCADE,

    CHECK (Amount > 0)
);
```

**Important:** `UNIQUE` on `Payment.AssignID` enforces the required one-to-one relationship between Assignment and Payment. This means each assignment can have only one payment record. If the studio needs instalments or multiple payments, the relationship would need to change to one-to-many.

## 5. Insert Sample Data

### Insert Three Film Projects

```sql
INSERT INTO Project
(Title, Director, StartDate, EndDate, Budget)
VALUES
('The Last Kingdom', 'John Smith', '2026-01-10', '2026-06-30', 50000000),
('Beyond the Hills', 'Mary Johnson', '2026-02-01', '2026-07-30', 35000000),
('African Dreams', 'Peter James', '2026-03-01', '2026-09-30', 40000000);
```

### Insert Ten Crew Members

```sql
INSERT INTO Crew
(FullName, Role, Contact, ExperienceYears)
VALUES
('David Brown', 'Camera Operator', '0788000001', 5),
('Sarah Green', 'Editor', '0788000002', 4),
('Michael White', 'Sound Engineer', '0788000003', 6),
('Grace Taylor', 'Makeup Artist', '0788000004', 3),
('James Wilson', 'Lighting Technician', '0788000005', 7),
('Anna Martin', 'Production Assistant', '0788000006', 2),
('Robert Clark', 'Cinematographer', '0788000007', 8),
('Linda Lewis', 'Costume Designer', '0788000008', 5),
('Daniel Walker', 'Actor', '0788000009', 4),
('Emily Hall', 'Script Supervisor', '0788000010', 6);
```

### Insert Crew Assignments

```sql
INSERT INTO Assignment
(ProjectID, CrewID, StartDate, EndDate, DailyRate)
VALUES
(1, 1, '2026-01-10', '2026-03-10', 150000),
(1, 2, '2026-01-15', '2026-04-15', 120000),
(1, 3, '2026-01-20', '2026-03-20', 100000),
(2, 4, '2026-02-01', '2026-05-01', 90000),
(2, 5, '2026-02-05', '2026-06-01', 110000),
(2, 6, '2026-02-10', '2026-04-10', 70000),
(3, 7, '2026-03-01', '2026-07-01', 180000),
(3, 8, '2026-03-05', '2026-06-05', 100000),
(3, 9, '2026-03-10', '2026-08-10', 130000),
(1, 10, '2026-02-01', '2026-05-01', 95000);
```

### Insert Shooting Schedules

```sql
INSERT INTO Schedule
(ProjectID, Scene, Location, ShootDate, Status)
VALUES
(1, 'Scene 1', 'Kigali', '2026-02-10', 'Completed'),
(1, 'Scene 2', 'Musanze', '2026-02-15', 'Completed'),
(2, 'Scene 1', 'Huye', '2026-03-10', 'Planned'),
(2, 'Scene 2', 'Rubavu', '2026-03-15', 'Planned'),
(3, 'Scene 1', 'Kigali', '2026-04-01', 'In Progress');
```

### Insert Production Expenses

```sql
INSERT INTO Expense
(ProjectID, Description, Amount, DateIncurred)
VALUES
(1, 'Camera equipment rental', 2000000, '2026-02-10'),
(1, 'Transport', 500000, '2026-02-12'),
(1, 'Location fees', 750000, '2026-02-15'),
(2, 'Costumes', 1200000, '2026-03-01'),
(2, 'Lighting equipment', 1800000, '2026-03-05'),
(3, 'Studio rental', 2500000, '2026-04-01');
```

### Insert Crew Payments

```sql
INSERT INTO Payment
(AssignID, Amount, PaymentDate, Method)
VALUES
(1, 3000000, '2026-03-10', 'Bank Transfer'),
(2, 2500000, '2026-04-15', 'Mobile Money'),
(3, 2000000, '2026-03-20', 'Cash'),
(4, 1500000, '2026-05-01', 'Bank Transfer'),
(5, 2200000, '2026-06-01', 'Mobile Money');
```

## 6. Perform the Required Tasks

### Task 1: Create All Tables with Appropriate Constraints and Foreign Keys

The six tables are created above using:

- `PRIMARY KEY` to uniquely identify each record.
- `FOREIGN KEY` to maintain relationships between tables.
- `NOT NULL` to prevent missing required information.
- `UNIQUE` to enforce one payment per assignment.
- `CHECK` to prevent invalid values.
- `ON DELETE CASCADE` to maintain referential integrity when parent records are deleted.

### Task 2: Apply CASCADE DELETE Between Assignment and Payment

This is already implemented in the Payment table:

```sql
FOREIGN KEY (AssignID)
REFERENCES Assignment(AssignID)
ON DELETE CASCADE
```

If an assignment is deleted, its associated payment record is automatically deleted.

### Task 3: Insert Three Film Projects and Ten Crew Members

The required records have already been inserted in Section 5.

Verify the records:

```sql
SELECT * FROM Project;

SELECT * FROM Crew;
```

### Task 4: Retrieve Total Expenses Per Film Project

```sql
SELECT
    p.ProjectID,
    p.Title,
    COALESCE(SUM(e.Amount), 0) AS TotalExpenses
FROM Project p
LEFT JOIN Expense e
    ON p.ProjectID = e.ProjectID
GROUP BY p.ProjectID, p.Title
ORDER BY TotalExpenses DESC;
```

**Explanation:**

- `LEFT JOIN` ensures projects without expenses also appear.
- `SUM(e.Amount)` calculates total expenses.
- `COALESCE()` changes NULL to zero.
- `GROUP BY` calculates the total separately for each project.

### Task 5: Update Project Budget After Each Expense

For this solution, `Project.Budget` represents the remaining budget, not the original allocated budget.

Whenever an expense is recorded, the remaining budget is reduced automatically.

Create the trigger:

```sql
DELIMITER //

CREATE TRIGGER deduct_project_budget_after_expense
AFTER INSERT ON Expense
FOR EACH ROW
BEGIN
    UPDATE Project
    SET Budget = Budget - NEW.Amount
    WHERE ProjectID = NEW.ProjectID;
END //

DELIMITER ;
```

Example:

```sql
INSERT INTO Expense
(ProjectID, Description, Amount, DateIncurred)
VALUES
(1, 'Additional camera rental', 500000, '2026-03-01');
```

Check the remaining budget:

```sql
SELECT
    ProjectID,
    Title,
    Budget AS RemainingBudget
FROM Project;
```

**Explanation:** The trigger automatically deducts the expense amount from the project's remaining budget after a new expense is inserted.

### Task 6: Identify Crew Members Who Worked on Multiple Projects

```sql
SELECT
    c.CrewID,
    c.FullName,
    c.Role,
    COUNT(DISTINCT a.ProjectID) AS NumberOfProjects
FROM Crew c
INNER JOIN Assignment a
    ON c.CrewID = a.CrewID
GROUP BY
    c.CrewID,
    c.FullName,
    c.Role
HAVING COUNT(DISTINCT a.ProjectID) > 1;
```

**Explanation:**

- `JOIN` connects crew members with their assignments.
- `COUNT(DISTINCT ProjectID)` counts different projects.
- `HAVING` filters crew members who worked on more than one project.

### Task 7: Create a View Showing Cost Breakdown by Film

The cost breakdown should include both production expenses and crew payments.

```sql
CREATE VIEW FilmCostBreakdown AS

SELECT
    p.ProjectID,
    p.Title,
    COALESCE(e.TotalExpenses, 0) AS ProductionExpenses,
    COALESCE(pay.TotalPayments, 0) AS CrewPayments,
    COALESCE(e.TotalExpenses, 0)
        + COALESCE(pay.TotalPayments, 0) AS TotalCost
FROM Project p

LEFT JOIN (
    SELECT
        ProjectID,
        SUM(Amount) AS TotalExpenses
    FROM Expense
    GROUP BY ProjectID
) e
    ON p.ProjectID = e.ProjectID

LEFT JOIN (
    SELECT
        a.ProjectID,
        SUM(pay.Amount) AS TotalPayments
    FROM Assignment a
    INNER JOIN Payment pay
        ON a.AssignID = pay.AssignID
    GROUP BY a.ProjectID
) pay
    ON p.ProjectID = pay.ProjectID;
```

Retrieve the view:

```sql
SELECT * FROM FilmCostBreakdown;
```

**Explanation:** The view combines production expenses and crew payments to show the total recorded cost of each film.

### Task 8: Implement a Trigger Preventing Payment If Project Budget Is Exceeded

Because the budget is maintained as a remaining balance, the system must check that a proposed payment does not exceed the available budget.

Create a BEFORE INSERT trigger:

```sql
DELIMITER //

CREATE TRIGGER check_project_budget_before_payment
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE remaining_budget DECIMAL(15,2);

    SELECT p.Budget
    INTO remaining_budget
    FROM Project p
    INNER JOIN Assignment a
        ON p.ProjectID = a.ProjectID
    WHERE a.AssignID = NEW.AssignID
    FOR UPDATE;

    IF remaining_budget IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Project budget could not be determined';
    END IF;

    IF NEW.Amount > remaining_budget THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment rejected: project budget exceeded';
    END IF;
END //

DELIMITER ;
```

A second trigger deducts the payment from the remaining budget after the payment is successfully inserted:

```sql
DELIMITER //

CREATE TRIGGER deduct_budget_after_payment
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    UPDATE Project p
    INNER JOIN Assignment a
        ON p.ProjectID = a.ProjectID
    SET p.Budget = p.Budget - NEW.Amount
    WHERE a.AssignID = NEW.AssignID;
END //

DELIMITER ;
```

Test the trigger:

```sql
-- This payment should be accepted if sufficient budget remains.
INSERT INTO Payment
(AssignID, Amount, PaymentDate, Method)
VALUES
(6, 1000000, '2026-04-15', 'Bank Transfer');
```

Try a payment that exceeds the available budget:

```sql
INSERT INTO Payment
(AssignID, Amount, PaymentDate, Method)
VALUES
(7, 999999999, '2026-05-01', 'Cash');
```

The second statement should be rejected if the project does not have sufficient remaining budget.

**Important:** The expense and payment triggers both deduct from the same remaining-budget field. This avoids counting the same cost twice when checking available funds. For a production-grade system, budget adjustments, expense edits, payment reversals, and concurrent transactions should also be handled.

## 7. Additional Useful Queries

### Retrieve All Crew Members Assigned to a Film

```sql
SELECT
    p.Title,
    c.FullName,
    c.Role,
    a.StartDate,
    a.EndDate,
    a.DailyRate
FROM Assignment a
INNER JOIN Project p
    ON a.ProjectID = p.ProjectID
INNER JOIN Crew c
    ON a.CrewID = c.CrewID
WHERE p.ProjectID = 1;
```

### Retrieve All Shooting Schedules for a Project

```sql
SELECT
    p.Title,
    s.Scene,
    s.Location,
    s.ShootDate,
    s.Status
FROM Schedule s
INNER JOIN Project p
    ON s.ProjectID = p.ProjectID
WHERE p.ProjectID = 1
ORDER BY s.ShootDate;
```

### Retrieve Projects With Their Remaining Budgets

```sql
SELECT
    ProjectID,
    Title,
    Budget AS RemainingBudget
FROM Project
ORDER BY Budget DESC;
```

## 8. Examination Tips

Remember these concepts:

1. `PRIMARY KEY` uniquely identifies a record.
2. `FOREIGN KEY` connects related tables.
3. `ON DELETE CASCADE` automatically deletes dependent records.
4. `SUM()` calculates total expenses or payments.
5. `GROUP BY` groups records for aggregate calculations.
6. `HAVING` filters grouped results.
7. A `VIEW` stores a reusable SQL query.
8. A `TRIGGER` executes automatically when a database event occurs.
9. `BEFORE INSERT` validates data before insertion.
10. `AFTER INSERT` performs an action after successful insertion.

---

# STUDENT 12 – Emergency Response and Dispatch Management System

## 1. Case Study Overview

The Emergency Response and Dispatch Management System manages emergency incidents, dispatch centers, responders, vehicles, assignments, and incident reports.

The system helps emergency agencies:

- Register incidents.
- Identify the dispatch center responsible for an incident.
- Manage responders and emergency vehicles.
- Assign responders and vehicles to incidents.
- Record dispatch and arrival times.
- Monitor response efficiency.
- Prevent responders from being assigned to overlapping incidents.

## 2. Database Tables and Relationships

### Tables

1. `DispatchCenter(CenterID, Name, Location, Contact, District)`
2. `Incident(IncidentID, CenterID, Type, Location, DateReported, Severity)`
3. `Responder(ResponderID, FullName, Role, Contact, Availability)`
4. `Vehicle(VehicleID, Type, PlateNo, Status, CenterID)`
5. `Assignment(AssignID, IncidentID, ResponderID, VehicleID, DispatchTime, ArrivalTime)`
6. `Report(ReportID, AssignID, Resolution, Duration, Remarks)`

### Relationships

- DispatchCenter → Incident: One-to-Many.
- DispatchCenter → Vehicle: One-to-Many.
- Incident → Assignment: One-to-Many.
- Responder → Assignment: One-to-Many.
- Assignment → Report: One-to-One.

**Necessary schema addition:** The assignment does not include a release or completion time for responders. However, the task requires detecting overlapping assignments. Dispatch time and arrival time alone cannot determine how long a responder remains occupied after arriving. Therefore, this solution adds `ReleaseTime` to the Assignment table. It records when the responder becomes available again.

## 3. Create the Database

```sql
CREATE DATABASE EmergencyResponseDB;

USE EmergencyResponseDB;
```

## 4. Create the Tables

### Table 1: DispatchCenter

```sql
CREATE TABLE DispatchCenter (
    CenterID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(120) NOT NULL,
    Location VARCHAR(150) NOT NULL,
    Contact VARCHAR(30) UNIQUE,
    District VARCHAR(100) NOT NULL
);
```

### Table 2: Incident

```sql
CREATE TABLE Incident (
    IncidentID INT AUTO_INCREMENT PRIMARY KEY,
    CenterID INT NOT NULL,
    Type VARCHAR(100) NOT NULL,
    Location VARCHAR(150) NOT NULL,
    DateReported DATETIME NOT NULL,
    Severity ENUM(
        'Low',
        'Medium',
        'High',
        'Critical'
    ) NOT NULL,

    CONSTRAINT fk_incident_center
        FOREIGN KEY (CenterID)
        REFERENCES DispatchCenter(CenterID)
        ON DELETE CASCADE
);
```

### Table 3: Responder

```sql
CREATE TABLE Responder (
    ResponderID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Role VARCHAR(80) NOT NULL,
    Contact VARCHAR(30) UNIQUE,
    Availability ENUM(
        'Available',
        'Busy',
        'Off Duty'
    ) DEFAULT 'Available'
);
```

### Table 4: Vehicle

```sql
CREATE TABLE Vehicle (
    VehicleID INT AUTO_INCREMENT PRIMARY KEY,
    Type VARCHAR(80) NOT NULL,
    PlateNo VARCHAR(30) NOT NULL UNIQUE,
    Status ENUM(
        'Available',
        'Dispatched',
        'Maintenance'
    ) DEFAULT 'Available',
    CenterID INT NOT NULL,

    CONSTRAINT fk_vehicle_center
        FOREIGN KEY (CenterID)
        REFERENCES DispatchCenter(CenterID)
        ON DELETE CASCADE
);
```

### Table 5: Assignment

```sql
CREATE TABLE Assignment (
    AssignID INT AUTO_INCREMENT PRIMARY KEY,
    IncidentID INT NOT NULL,
    ResponderID INT NOT NULL,
    VehicleID INT NOT NULL,
    DispatchTime DATETIME NOT NULL,
    ArrivalTime DATETIME,
    ReleaseTime DATETIME NULL,

    CONSTRAINT fk_assignment_incident
        FOREIGN KEY (IncidentID)
        REFERENCES Incident(IncidentID)
        ON DELETE CASCADE,

    CONSTRAINT fk_assignment_responder
        FOREIGN KEY (ResponderID)
        REFERENCES Responder(ResponderID)
        ON DELETE CASCADE,

    CONSTRAINT fk_assignment_vehicle
        FOREIGN KEY (VehicleID)
        REFERENCES Vehicle(VehicleID)
        ON DELETE CASCADE,

    CHECK (
        ArrivalTime IS NULL
        OR ArrivalTime >= DispatchTime
    ),

    CHECK (
        ReleaseTime IS NULL
        OR (
            ArrivalTime IS NOT NULL
            AND ReleaseTime >= ArrivalTime
        )
    )
);
```

### Table 6: Report

```sql
CREATE TABLE Report (
    ReportID INT AUTO_INCREMENT PRIMARY KEY,
    AssignID INT NOT NULL UNIQUE,
    Resolution VARCHAR(200) NOT NULL,
    Duration INT NOT NULL,
    Remarks TEXT,

    CONSTRAINT fk_report_assignment
        FOREIGN KEY (AssignID)
        REFERENCES Assignment(AssignID)
        ON DELETE CASCADE,

    CHECK (Duration >= 0)
);
```

**Explanation:**

- `Assignment` connects an incident to a responder and a vehicle.
- `ArrivalTime` records when the responder reaches the incident location.
- `ReleaseTime` records when the responder finishes the assignment.
- `UNIQUE` on `Report.AssignID` enforces one report per assignment.
- `CHECK` constraints prevent invalid times and negative report durations.

## 5. Insert Sample Data

### Insert Three Dispatch Centers

```sql
INSERT INTO DispatchCenter
(Name, Location, Contact, District)
VALUES
('Kigali Central Dispatch', 'Nyarugenge', '0788111001', 'Nyarugenge'),
('Musanze Emergency Center', 'Musanze Town', '0788111002', 'Musanze'),
('Huye Response Center', 'Huye Town', '0788111003', 'Huye');
```

### Insert Ten Responders

```sql
INSERT INTO Responder
(FullName, Role, Contact, Availability)
VALUES
('John Doe', 'Paramedic', '0788222001', 'Available'),
('Mary Smith', 'Firefighter', '0788222002', 'Available'),
('Peter Brown', 'Police Officer', '0788222003', 'Available'),
('Grace Wilson', 'Paramedic', '0788222004', 'Available'),
('David Taylor', 'Driver', '0788222005', 'Available'),
('Sarah Johnson', 'Firefighter', '0788222006', 'Available'),
('Michael White', 'Paramedic', '0788222007', 'Available'),
('Anna Martin', 'Police Officer', '0788222008', 'Available'),
('James Clark', 'Driver', '0788222009', 'Available'),
('Linda Lewis', 'Paramedic', '0788222010', 'Available');
```

### Insert Emergency Vehicles

```sql
INSERT INTO Vehicle
(Type, PlateNo, Status, CenterID)
VALUES
('Ambulance', 'RAB101A', 'Available', 1),
('Fire Truck', 'RAB102B', 'Available', 1),
('Police Vehicle', 'RAB103C', 'Available', 1),
('Ambulance', 'RAB201D', 'Available', 2),
('Fire Truck', 'RAB202E', 'Available', 2),
('Police Vehicle', 'RAB301F', 'Available', 3);
```

### Insert Emergency Incidents

```sql
INSERT INTO Incident
(CenterID, Type, Location, DateReported, Severity)
VALUES
(1, 'Road Accident', 'Kigali City', '2026-03-10 08:00:00', 'Critical'),
(1, 'Fire Outbreak', 'Nyarugenge', '2026-03-10 09:00:00', 'High'),
(1, 'Medical Emergency', 'Kicukiro', '2026-03-11 10:00:00', 'Medium'),
(2, 'Road Accident', 'Musanze Town', '2026-03-12 11:00:00', 'High'),
(2, 'Fire Outbreak', 'Kinigi', '2026-03-12 12:00:00', 'Critical'),
(3, 'Medical Emergency', 'Huye Town', '2026-03-13 13:00:00', 'Medium'),
(3, 'Road Accident', 'Ngoma', '2026-03-14 14:00:00', 'High'),
(1, 'Medical Emergency', 'Remera', '2026-03-15 15:00:00', 'Low');
```

### Insert Assignments

```sql
INSERT INTO Assignment
(IncidentID, ResponderID, VehicleID, DispatchTime, ArrivalTime, ReleaseTime)
VALUES
(1, 1, 1, '2026-03-10 08:05:00', '2026-03-10 08:20:00', '2026-03-10 09:30:00'),
(2, 2, 2, '2026-03-10 09:05:00', '2026-03-10 09:18:00', '2026-03-10 11:00:00'),
(3, 3, 3, '2026-03-11 10:05:00', '2026-03-11 10:25:00', '2026-03-11 11:00:00'),
(4, 4, 4, '2026-03-12 11:05:00', '2026-03-12 11:22:00', '2026-03-12 12:30:00'),
(5, 5, 5, '2026-03-12 12:05:00', '2026-03-12 12:15:00', '2026-03-12 14:00:00'),
(6, 6, 6, '2026-03-13 13:05:00', '2026-03-13 13:30:00', '2026-03-13 14:00:00'),
(7, 7, 1, '2026-03-14 14:05:00', '2026-03-14 14:18:00', '2026-03-14 15:30:00'),
(8, 8, 3, '2026-03-15 15:05:00', '2026-03-15 15:15:00', '2026-03-15 16:00:00');
```

### Insert Incident Reports

```sql
INSERT INTO Report
(AssignID, Resolution, Duration, Remarks)
VALUES
(1, 'Patient transported to hospital', 70, 'Emergency treatment provided'),
(2, 'Fire successfully controlled', 102, 'No further danger'),
(3, 'Incident resolved', 35, 'Police report completed'),
(4, 'Patient transported to hospital', 68, 'Patient stabilized'),
(5, 'Fire extinguished', 105, 'Area secured'),
(6, 'Patient treated', 30, 'Medical assistance provided'),
(7, 'Road cleared', 72, 'Traffic restored'),
(8, 'Patient treated', 45, 'Incident resolved');
```

## 6. Perform the Required Tasks

### Task 1: Define Schema with Strong Primary Key, Foreign Key, and CHECK Constraints

The six tables above implement the required constraints.

Examples:

```sql
-- Primary key
IncidentID INT AUTO_INCREMENT PRIMARY KEY

-- Foreign key
FOREIGN KEY (CenterID)
REFERENCES DispatchCenter(CenterID)

-- Check constraint
CHECK (Duration >= 0)

-- Unique constraint
PlateNo VARCHAR(30) NOT NULL UNIQUE
```

These constraints help maintain data integrity and prevent invalid records.

### Task 2: Apply CASCADE DELETE Between Assignment and Report

This is implemented in the Report table:

```sql
FOREIGN KEY (AssignID)
REFERENCES Assignment(AssignID)
ON DELETE CASCADE
```

If an assignment is deleted, its corresponding report is automatically deleted.

### Task 3: Insert Data for Three Dispatch Centers and Ten Responders

The required records have already been inserted in Section 5.

Verify:

```sql
SELECT * FROM DispatchCenter;

SELECT * FROM Responder;
```

### Task 4: Retrieve Total Incidents Handled Per District

```sql
SELECT
    dc.District,
    COUNT(i.IncidentID) AS TotalIncidents
FROM DispatchCenter dc
LEFT JOIN Incident i
    ON dc.CenterID = i.CenterID
GROUP BY dc.District
ORDER BY TotalIncidents DESC;
```

**Explanation:**

- `JOIN` connects dispatch centers with incidents.
- `COUNT()` counts the incidents.
- `GROUP BY` groups incidents according to district.
- `LEFT JOIN` includes districts with no incidents.

### Task 5: Update Vehicle Status After Incident Completion

When an incident is completed, the assigned vehicle should become available again.

For a specific assignment:

```sql
UPDATE Vehicle v
INNER JOIN Assignment a
    ON v.VehicleID = a.VehicleID
SET v.Status = 'Available'
WHERE a.AssignID = 1;
```

To update the responder's availability as well:

```sql
UPDATE Responder r
INNER JOIN Assignment a
    ON r.ResponderID = a.ResponderID
SET r.Availability = 'Available'
WHERE a.AssignID = 1;
```

A more complete completion operation records the release time and updates both resources together:

```sql
START TRANSACTION;

UPDATE Assignment
SET ReleaseTime = NOW()
WHERE AssignID = 1;

UPDATE Vehicle v
INNER JOIN Assignment a
    ON v.VehicleID = a.VehicleID
SET v.Status = 'Available'
WHERE a.AssignID = 1;

UPDATE Responder r
INNER JOIN Assignment a
    ON r.ResponderID = a.ResponderID
SET r.Availability = 'Available'
WHERE a.AssignID = 1;

COMMIT;
```

**Explanation:** The transaction ensures that the assignment completion and resource availability updates are committed together.

### Task 6: Identify Responders with the Fastest Response Times

Response time is calculated as the difference between dispatch time and arrival time.

```sql
SELECT
    r.ResponderID,
    r.FullName,
    COUNT(a.AssignID) AS TotalAssignments,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                MINUTE,
                a.DispatchTime,
                a.ArrivalTime
            )
        ),
        2
    ) AS AverageResponseMinutes
FROM Responder r
INNER JOIN Assignment a
    ON r.ResponderID = a.ResponderID
WHERE a.ArrivalTime IS NOT NULL
GROUP BY
    r.ResponderID,
    r.FullName
ORDER BY AverageResponseMinutes ASC;
```

To retrieve only the three fastest responders:

```sql
SELECT
    r.FullName,
    AVG(
        TIMESTAMPDIFF(
            MINUTE,
            a.DispatchTime,
            a.ArrivalTime
        )
    ) AS AverageResponseMinutes
FROM Responder r
INNER JOIN Assignment a
    ON r.ResponderID = a.ResponderID
WHERE a.ArrivalTime IS NOT NULL
GROUP BY r.ResponderID, r.FullName
ORDER BY AverageResponseMinutes ASC
LIMIT 3;
```

**Explanation:**

- `TIMESTAMPDIFF()` calculates the time between dispatch and arrival.
- `AVG()` calculates each responder's average response time.
- `ORDER BY ASC` puts the shortest response time first.
- `LIMIT 3` returns the three fastest responders.

### Task 7: Create a View Summarizing Incidents by Severity Level

```sql
CREATE VIEW IncidentSeveritySummary AS
SELECT
    Severity,
    COUNT(*) AS TotalIncidents
FROM Incident
GROUP BY Severity;
```

Retrieve the view:

```sql
SELECT * FROM IncidentSeveritySummary;
```

To see the distribution of incidents by dispatch district and severity:

```sql
SELECT
    dc.District,
    i.Severity,
    COUNT(i.IncidentID) AS TotalIncidents
FROM DispatchCenter dc
LEFT JOIN Incident i
    ON dc.CenterID = i.CenterID
GROUP BY
    dc.District,
    i.Severity
ORDER BY
    dc.District,
    TotalIncidents DESC;
```

### Task 8: Implement a Trigger Alerting When a Responder Is Double-Booked for Overlapping Times

The Assignment table contains:

- `DispatchTime`: when the responder is dispatched.
- `ArrivalTime`: when the responder reaches the incident.
- `ReleaseTime`: when the responder becomes available again.

Two assignments overlap if the new dispatch occurs before an existing assignment ends, and the new assignment ends after an existing assignment begins.

Create a trigger:

```sql
DELIMITER //

CREATE TRIGGER prevent_responder_double_booking
BEFORE INSERT ON Assignment
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Assignment a
        WHERE a.ResponderID = NEW.ResponderID

        AND (
            a.ReleaseTime IS NULL
            OR NEW.DispatchTime < a.ReleaseTime
        )

        AND (
            NEW.ReleaseTime IS NULL
            OR a.DispatchTime < NEW.ReleaseTime
        )
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Assignment rejected: responder has an overlapping assignment';

    END IF;
END //

DELIMITER ;
```

**Explanation:**

The trigger checks whether the same responder already has an assignment that overlaps with the new assignment.

- If an existing assignment has no `ReleaseTime`, it is treated as still active.
- If the new assignment has no `ReleaseTime`, it is treated as continuing indefinitely until completed.
- If the periods overlap, MySQL rejects the new assignment.

Test the trigger:

```sql
-- This should be rejected because responder 1
-- already has an assignment during this period.

INSERT INTO Assignment
(
    IncidentID,
    ResponderID,
    VehicleID,
    DispatchTime,
    ArrivalTime,
    ReleaseTime
)
VALUES
(
    2,
    1,
    2,
    '2026-03-10 08:30:00',
    '2026-03-10 08:45:00',
    '2026-03-10 10:00:00'
);
```

The database should return an error indicating that the responder already has an overlapping assignment.

**Important:** The trigger checks new assignments. In a real dispatch platform, you should also validate updates to existing assignments and prevent concurrent transactions from assigning the same responder at the same time. A production system would need transaction-level locking or another concurrency-control mechanism.

## 7. Additional Useful Queries

### Retrieve All Incidents With Their Dispatch Centers

```sql
SELECT
    i.IncidentID,
    i.Type,
    i.Location,
    i.DateReported,
    i.Severity,
    dc.Name AS DispatchCenter,
    dc.District
FROM Incident i
INNER JOIN DispatchCenter dc
    ON i.CenterID = dc.CenterID;
```

### Retrieve Responders Assigned to Each Incident

```sql
SELECT
    i.IncidentID,
    i.Type AS IncidentType,
    r.FullName AS Responder,
    r.Role,
    v.Type AS VehicleType,
    v.PlateNo,
    a.DispatchTime,
    a.ArrivalTime,
    a.ReleaseTime
FROM Assignment a
INNER JOIN Incident i
    ON a.IncidentID = i.IncidentID
INNER JOIN Responder r
    ON a.ResponderID = r.ResponderID
INNER JOIN Vehicle v
    ON a.VehicleID = v.VehicleID;
```

### Retrieve Incidents That Have Not Yet Been Resolved

```sql
SELECT
    i.IncidentID,
    i.Type,
    i.Location,
    i.Severity,
    i.DateReported
FROM Incident i
WHERE NOT EXISTS (
    SELECT 1
    FROM Assignment a
    INNER JOIN Report rp
        ON a.AssignID = rp.AssignID
    WHERE a.IncidentID = i.IncidentID
);
```

## 8. Examination Tips

Remember these important SQL concepts:

1. `PRIMARY KEY` identifies each record uniquely.
2. `FOREIGN KEY` connects related tables.
3. `CHECK` validates values before they are stored.
4. `UNIQUE` prevents duplicate values.
5. `COUNT()` counts records.
6. `AVG()` calculates averages.
7. `TIMESTAMPDIFF()` calculates the difference between dates or times.
8. `ORDER BY ASC` sorts from smallest to largest.
9. `VIEW` stores a reusable query.
10. `BEFORE INSERT` triggers execute before a new record is inserted.
11. `SIGNAL SQLSTATE '45000'` raises a custom SQL error.
12. `START TRANSACTION`, `COMMIT`, and `ROLLBACK` help maintain consistency when multiple database operations must succeed or fail together.

---



# STUDENT 13 – Restaurant Order and Billing Management System

## 1. Case Study Overview

The Restaurant Order and Billing Management System manages menus, customers, restaurant tables, staff members, food orders, and order details.

It helps restaurant management:
- Manage food items and their prices.
- Record customers and their orders.
- Assign orders to restaurant tables and staff members.
- Identify the most frequently ordered food items.
- Track sales per staff member.
- Calculate revenue by food category.
- Automatically update table availability when an order starts.

## 2. Database Tables and Relationships

### Tables

1. `Menu(MenuID, ItemName, Category, UnitPrice, Availability)`
2. `Customer(CustomerID, FullName, Contact, Email, Gender)`
3. `TableInfo(TableID, TableNo, Capacity, Status)`
4. `Staff(StaffID, FullName, Role, Contact, Shift)`
5. `OrderInfo(OrderID, CustomerID, StaffID, TableID, OrderDate, Status)`
6. `OrderDetail(DetailID, OrderID, MenuID, Quantity, SubTotal)`

### Relationships

- Menu → OrderDetail: One-to-Many.
- Customer → OrderInfo: One-to-Many.
- TableInfo → OrderInfo: One-to-Many.
- Staff → OrderInfo: One-to-Many.
- OrderInfo → OrderDetail: One-to-Many.

## 3. Create the Database

```sql
CREATE DATABASE RestaurantDB;

USE RestaurantDB;
```

## 4. Create the Tables

### Table 1: Menu

```sql
CREATE TABLE Menu (
    MenuID INT AUTO_INCREMENT PRIMARY KEY,
    ItemName VARCHAR(120) NOT NULL,
    Category VARCHAR(80) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    Availability ENUM(
        'Available',
        'Unavailable'
    ) DEFAULT 'Available',

    CHECK (UnitPrice > 0)
);
```

### Table 2: Customer

```sql
CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Contact VARCHAR(30) UNIQUE,
    Email VARCHAR(120) UNIQUE,
    Gender ENUM(
        'Male',
        'Female',
        'Other'
    )
);
```

### Table 3: TableInfo

```sql
CREATE TABLE TableInfo (
    TableID INT AUTO_INCREMENT PRIMARY KEY,
    TableNo INT NOT NULL UNIQUE,
    Capacity INT NOT NULL,
    Status ENUM(
        'Available',
        'Occupied',
        'Reserved'
    ) DEFAULT 'Available',

    CHECK (Capacity > 0)
);
```

### Table 4: Staff

```sql
CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Role VARCHAR(80) NOT NULL,
    Contact VARCHAR(30) UNIQUE,
    Shift ENUM(
        'Morning',
        'Afternoon',
        'Night'
    ) NOT NULL
);
```

### Table 5: OrderInfo

```sql
CREATE TABLE OrderInfo (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    StaffID INT NOT NULL,
    TableID INT NOT NULL,
    OrderDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Status ENUM(
        'Pending',
        'Preparing',
        'Served',
        'Paid',
        'Cancelled'
    ) DEFAULT 'Pending',

    CONSTRAINT fk_order_customer
        FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID),

    CONSTRAINT fk_order_staff
        FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID),

    CONSTRAINT fk_order_table
        FOREIGN KEY (TableID)
        REFERENCES TableInfo(TableID)
);
```

### Table 6: OrderDetail

```sql
CREATE TABLE OrderDetail (
    DetailID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    MenuID INT NOT NULL,
    Quantity INT NOT NULL,
    SubTotal DECIMAL(12,2) NOT NULL,

    CONSTRAINT fk_detail_order
        FOREIGN KEY (OrderID)
        REFERENCES OrderInfo(OrderID)
        ON DELETE CASCADE,

    CONSTRAINT fk_detail_menu
        FOREIGN KEY (MenuID)
        REFERENCES Menu(MenuID),

    CHECK (Quantity > 0),
    CHECK (SubTotal > 0)
);
```

**Explanation:**

- Each order belongs to one customer.
- Each order is handled by one staff member.
- Each order uses one restaurant table.
- An order can contain multiple food items.
- `ON DELETE CASCADE` ensures that deleting an order also deletes its order-detail records.

## 5. Insert Sample Data

### Insert Ten Menu Items

```sql
INSERT INTO Menu
(ItemName, Category, UnitPrice, Availability)
VALUES
('Grilled Chicken', 'Main Course', 8500, 'Available'),
('Beef Burger', 'Main Course', 6500, 'Available'),
('Vegetable Pizza', 'Main Course', 9000, 'Available'),
('French Fries', 'Side Dish', 3000, 'Available'),
('Caesar Salad', 'Salad', 4500, 'Available'),
('Fresh Juice', 'Drinks', 2500, 'Available'),
('Mineral Water', 'Drinks', 1000, 'Available'),
('Chocolate Cake', 'Dessert', 4000, 'Available'),
('Fish Fillet', 'Main Course', 10000, 'Available'),
('Ice Cream', 'Dessert', 3000, 'Available');
```

### Insert Five Staff Members

```sql
INSERT INTO Staff
(FullName, Role, Contact, Shift)
VALUES
('John Doe', 'Waiter', '0788111001', 'Morning'),
('Mary Smith', 'Waiter', '0788111002', 'Afternoon'),
('Peter Brown', 'Chef', '0788111003', 'Morning'),
('Grace Wilson', 'Waiter', '0788111004', 'Night'),
('David Taylor', 'Restaurant Manager', '0788111005', 'Afternoon');
```

### Insert Five Customers

```sql
INSERT INTO Customer
(FullName, Contact, Email, Gender)
VALUES
('Alice Johnson', '0788222001', 'alice@example.com', 'Female'),
('Robert Smith', '0788222002', 'robert@example.com', 'Male'),
('Sarah Brown', '0788222003', 'sarah@example.com', 'Female'),
('Michael Wilson', '0788222004', 'michael@example.com', 'Male'),
('Grace Taylor', '0788222005', 'grace@example.com', 'Female');
```

### Insert Restaurant Tables

```sql
INSERT INTO TableInfo
(TableNo, Capacity, Status)
VALUES
(1, 2, 'Available'),
(2, 4, 'Available'),
(3, 4, 'Available'),
(4, 6, 'Available'),
(5, 8, 'Available');
```

### Insert Orders

```sql
INSERT INTO OrderInfo
(CustomerID, StaffID, TableID, OrderDate, Status)
VALUES
(1, 1, 1, '2026-04-01 10:00:00', 'Served'),
(2, 2, 2, '2026-04-01 11:00:00', 'Paid'),
(3, 1, 3, '2026-04-01 12:00:00', 'Paid'),
(4, 4, 4, '2026-04-02 13:00:00', 'Served'),
(5, 2, 5, '2026-04-02 14:00:00', 'Paid'),
(1, 1, 1, '2026-04-03 10:00:00', 'Paid');
```

### Insert Order Details

```sql
INSERT INTO OrderDetail
(OrderID, MenuID, Quantity, SubTotal)
VALUES
(1, 1, 2, 17000),
(1, 6, 2, 5000),
(2, 2, 2, 13000),
(2, 4, 2, 6000),
(3, 3, 1, 9000),
(3, 7, 2, 2000),
(4, 9, 2, 20000),
(4, 5, 1, 4500),
(5, 1, 1, 8500),
(5, 8, 2, 8000),
(6, 2, 1, 6500),
(6, 6, 2, 5000);
```

## 6. Perform the Required Tasks

### Task 1: Create All Six Tables With PK, FK, NOT NULL, and CHECK Constraints

All six tables have been created above.

Examples:

```sql
-- Primary key
MenuID INT AUTO_INCREMENT PRIMARY KEY

-- Foreign key
FOREIGN KEY (OrderID)
REFERENCES OrderInfo(OrderID)

-- NOT NULL
ItemName VARCHAR(120) NOT NULL

-- CHECK
CHECK (Quantity > 0)
```

### Task 2: Apply CASCADE DELETE Between OrderInfo and OrderDetail

This is implemented in the OrderDetail table:

```sql
FOREIGN KEY (OrderID)
REFERENCES OrderInfo(OrderID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM OrderInfo
WHERE OrderID = 6;
```

The associated order-detail records are automatically deleted.

### Task 3: Insert at Least Ten Menu Items, Five Staff Members, and Five Customers

The required records have already been inserted.

Verify:

```sql
SELECT * FROM Menu;

SELECT * FROM Staff;

SELECT * FROM Customer;
```

### Task 4: Retrieve the Top Three Most Frequently Ordered Menu Items

```sql
SELECT
    m.MenuID,
    m.ItemName,
    SUM(od.Quantity) AS TotalQuantityOrdered
FROM Menu m
INNER JOIN OrderDetail od
    ON m.MenuID = od.MenuID
INNER JOIN OrderInfo o
    ON od.OrderID = o.OrderID
WHERE o.Status <> 'Cancelled'
GROUP BY
    m.MenuID,
    m.ItemName
ORDER BY TotalQuantityOrdered DESC
LIMIT 3;
```

**Explanation:**

- `JOIN` connects menu items with their order details.
- `SUM(Quantity)` calculates how many units of each item were ordered.
- `GROUP BY` groups orders by menu item.
- `ORDER BY DESC` ranks the most ordered items first.
- `LIMIT 3` returns only the top three.

### Task 5: Update an Order's Status After Payment Is Received

```sql
UPDATE OrderInfo
SET Status = 'Paid'
WHERE OrderID = 1;
```

Verify:

```sql
SELECT
    OrderID,
    OrderDate,
    Status
FROM OrderInfo
WHERE OrderID = 1;
```

**Explanation:** The `UPDATE` statement changes the order status after the customer completes payment.

**Note:** The assignment does not include a separate Payment table. This solution therefore records payment completion through the order's `Status` field. A real restaurant billing system should normally have a dedicated payment table.

### Task 6: Generate the Total Daily Sales Report Per Staff Member

```sql
SELECT
    DATE(o.OrderDate) AS SalesDate,
    s.StaffID,
    s.FullName AS StaffMember,
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    SUM(od.SubTotal) AS TotalSales
FROM OrderInfo o
INNER JOIN Staff s
    ON o.StaffID = s.StaffID
INNER JOIN OrderDetail od
    ON o.OrderID = od.OrderID
WHERE o.Status = 'Paid'
GROUP BY
    DATE(o.OrderDate),
    s.StaffID,
    s.FullName
ORDER BY
    SalesDate,
    TotalSales DESC;
```

**Explanation:**

- `DATE()` extracts the date from the order datetime.
- `COUNT(DISTINCT OrderID)` counts orders handled by each staff member.
- `SUM(SubTotal)` calculates the sales generated.
- `GROUP BY` separates sales by date and staff member.
- The query includes paid orders only.

### Task 7: Create a View Showing Total Revenue Per Category

```sql
CREATE VIEW CategoryRevenue AS
SELECT
    m.Category,
    SUM(od.SubTotal) AS TotalRevenue,
    SUM(od.Quantity) AS TotalItemsSold
FROM Menu m
INNER JOIN OrderDetail od
    ON m.MenuID = od.MenuID
INNER JOIN OrderInfo o
    ON od.OrderID = o.OrderID
WHERE o.Status = 'Paid'
GROUP BY m.Category;
```

Retrieve the view:

```sql
SELECT *
FROM CategoryRevenue
ORDER BY TotalRevenue DESC;
```

**Explanation:** The view groups sales by food category and calculates the revenue and quantity sold for each category.

### Task 8: Implement a Trigger to Automatically Update Table Status to Occupied When an Order Starts

The assignment uses the order status to indicate whether an order has started.

For this solution, an order starts when its status changes from `Pending` to `Preparing`.

Create the trigger:

```sql
DELIMITER //

CREATE TRIGGER occupy_table_when_order_starts
AFTER UPDATE ON OrderInfo
FOR EACH ROW
BEGIN
    IF OLD.Status = 'Pending'
       AND NEW.Status = 'Preparing' THEN

        UPDATE TableInfo
        SET Status = 'Occupied'
        WHERE TableID = NEW.TableID;

    END IF;
END //

DELIMITER ;
```

Test:

```sql
UPDATE OrderInfo
SET Status = 'Preparing'
WHERE OrderID = 1;
```

Check the table:

```sql
SELECT
    TableNo,
    Status
FROM TableInfo
WHERE TableID = 1;
```

Expected result: the table status becomes `Occupied`.

**Important:** The assignment does not provide an explicit order-start time. The transition from `Pending` to `Preparing` is therefore used as the definition of when an order starts.

A production system should also release the table after the customer leaves and the order is closed.

## 7. Additional Useful Queries

### Retrieve Orders With Customer and Staff Names

```sql
SELECT
    o.OrderID,
    c.FullName AS Customer,
    s.FullName AS StaffMember,
    t.TableNo,
    o.OrderDate,
    o.Status
FROM OrderInfo o
INNER JOIN Customer c
    ON o.CustomerID = c.CustomerID
INNER JOIN Staff s
    ON o.StaffID = s.StaffID
INNER JOIN TableInfo t
    ON o.TableID = t.TableID;
```

### Calculate the Total Amount for Each Order

```sql
SELECT
    o.OrderID,
    c.FullName AS Customer,
    SUM(od.SubTotal) AS OrderTotal
FROM OrderInfo o
INNER JOIN Customer c
    ON o.CustomerID = c.CustomerID
INNER JOIN OrderDetail od
    ON o.OrderID = od.OrderID
GROUP BY
    o.OrderID,
    c.FullName;
```

### Retrieve Currently Occupied Tables

```sql
SELECT
    TableID,
    TableNo,
    Capacity,
    Status
FROM TableInfo
WHERE Status = 'Occupied';
```

## 8. Examination Tips

1. `SUM()` calculates total sales.
2. `COUNT()` counts records.
3. `GROUP BY` groups sales by category, staff member, or date.
4. `ORDER BY DESC` ranks the highest values first.
5. `LIMIT 3` returns three records.
6. `DATE()` extracts the date from a datetime value.
7. `CREATE VIEW` creates a reusable query.
8. `AFTER UPDATE` triggers execute after an update.
9. `ON DELETE CASCADE` deletes dependent records automatically.
10. `OLD` and `NEW` allow triggers to access previous and updated values.

---

# STUDENT 14 – Library Management and Fine System

## 1. Case Study Overview

The Library Management and Fine System manages books, authors, library members, staff members, borrowing activities, and fines.

The system helps the library:
- Register authors and books.
- Register library members.
- Record book borrowing activities.
- Track due dates and return dates.
- Identify overdue books.
- Calculate and record fines.
- Track fines collected each month.
- Automatically mark returned books as available.

## 2. Database Tables and Relationships

### Tables

1. `Author(AuthorID, FullName, Nationality, BirthYear)`
2. `Book(BookID, Title, AuthorID, Genre, PublicationYear, Status)`
3. `Member(MemberID, FullName, Contact, Address, Email)`
4. `Staff(StaffID, FullName, Role, Phone, Shift)`
5. `Borrow(BorrowID, BookID, MemberID, StaffID, BorrowDate, DueDate, ReturnDate)`
6. `Fine(FineID, BorrowID, Amount, PaymentDate, Status)`

### Relationships

- Author → Book: One-to-Many.
- Book → Borrow: One-to-Many.
- Member → Borrow: One-to-Many.
- Staff → Borrow: One-to-Many.
- Borrow → Fine: One-to-One.

## 3. Create the Database

```sql
CREATE DATABASE LibraryDB;

USE LibraryDB;
```

## 4. Create the Tables

### Table 1: Author

```sql
CREATE TABLE Author (
    AuthorID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Nationality VARCHAR(80),
    BirthYear YEAR
);
```

### Table 2: Book

```sql
CREATE TABLE Book (
    BookID INT AUTO_INCREMENT PRIMARY KEY,
    Title VARCHAR(200) NOT NULL,
    AuthorID INT NOT NULL,
    Genre VARCHAR(80),
    PublicationYear YEAR,
    Status ENUM(
        'Available',
        'Borrowed',
        'Reserved'
    ) DEFAULT 'Available',

    CONSTRAINT fk_book_author
        FOREIGN KEY (AuthorID)
        REFERENCES Author(AuthorID)
);
```

### Table 3: Member

```sql
CREATE TABLE Member (
    MemberID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Contact VARCHAR(30) UNIQUE,
    Address VARCHAR(200),
    Email VARCHAR(120) UNIQUE
);
```

### Table 4: Staff

```sql
CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Role VARCHAR(80) NOT NULL,
    Phone VARCHAR(30) UNIQUE,
    Shift ENUM(
        'Morning',
        'Afternoon',
        'Night'
    ) NOT NULL
);
```

### Table 5: Borrow

```sql
CREATE TABLE Borrow (
    BorrowID INT AUTO_INCREMENT PRIMARY KEY,
    BookID INT NOT NULL,
    MemberID INT NOT NULL,
    StaffID INT NOT NULL,
    BorrowDate DATE NOT NULL,
    DueDate DATE NOT NULL,
    ReturnDate DATE NULL,

    CONSTRAINT fk_borrow_book
        FOREIGN KEY (BookID)
        REFERENCES Book(BookID),

    CONSTRAINT fk_borrow_member
        FOREIGN KEY (MemberID)
        REFERENCES Member(MemberID),

    CONSTRAINT fk_borrow_staff
        FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID),

    CHECK (DueDate >= BorrowDate),

    CHECK (
        ReturnDate IS NULL
        OR ReturnDate >= BorrowDate
    )
);
```

### Table 6: Fine

```sql
CREATE TABLE Fine (
    FineID INT AUTO_INCREMENT PRIMARY KEY,
    BorrowID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentDate DATE NULL,
    Status ENUM(
        'Unpaid',
        'Paid',
        'Waived'
    ) DEFAULT 'Unpaid',

    CONSTRAINT fk_fine_borrow
        FOREIGN KEY (BorrowID)
        REFERENCES Borrow(BorrowID)
        ON DELETE CASCADE,

    CHECK (Amount >= 0)
);
```

**Explanation:**

- `Book.AuthorID` identifies the author of each book.
- `Borrow` connects a book, a member, and a staff member.
- `ReturnDate` can be NULL while a book is still borrowed.
- `Fine.BorrowID` is UNIQUE because the assignment specifies a one-to-one relationship.
- `ON DELETE CASCADE` removes the fine record if its borrowing record is deleted.

## 5. Insert Sample Data

### Insert Five Authors

```sql
INSERT INTO Author
(FullName, Nationality, BirthYear)
VALUES
('Chinua Achebe', 'Nigerian', 1930),
('Ngugi wa Thiong’o', 'Kenyan', 1938),
('George Orwell', 'British', 1903),
('William Shakespeare', 'English', 1564),
('J.K. Rowling', 'British', 1965);
```

### Insert Ten Books

```sql
INSERT INTO Book
(Title, AuthorID, Genre, PublicationYear, Status)
VALUES
('Things Fall Apart', 1, 'Fiction', 1958, 'Available'),
('No Longer at Ease', 1, 'Fiction', 1960, 'Available'),
('Petals of Blood', 2, 'Fiction', 1977, 'Available'),
('A Grain of Wheat', 2, 'Historical Fiction', 1967, 'Available'),
('Animal Farm', 3, 'Political Fiction', 1945, 'Available'),
('1984', 3, 'Dystopian Fiction', 1949, 'Available'),
('Hamlet', 4, 'Drama', 1603, 'Available'),
('Macbeth', 4, 'Drama', 1606, 'Available'),
('Harry Potter and the Philosopher''s Stone', 5, 'Fantasy', 1997, 'Available'),
('Harry Potter and the Chamber of Secrets', 5, 'Fantasy', 1998, 'Available');
```

### Insert Ten Members

```sql
INSERT INTO Member
(FullName, Contact, Address, Email)
VALUES
('Alice Johnson', '0788111001', 'Kigali', 'alice@example.com'),
('Robert Smith', '0788111002', 'Musanze', 'robert@example.com'),
('Mary Brown', '0788111003', 'Huye', 'mary@example.com'),
('Peter Wilson', '0788111004', 'Rubavu', 'peter@example.com'),
('Grace Taylor', '0788111005', 'Kigali', 'grace@example.com'),
('David Martin', '0788111006', 'Huye', 'david@example.com'),
('Sarah Clark', '0788111007', 'Musanze', 'sarah@example.com'),
('James Lewis', '0788111008', 'Kigali', 'james@example.com'),
('Linda Walker', '0788111009', 'Rubavu', 'linda@example.com'),
('Michael Hall', '0788111010', 'Kigali', 'michael@example.com');
```

### Insert Library Staff

```sql
INSERT INTO Staff
(FullName, Role, Phone, Shift)
VALUES
('John Doe', 'Librarian', '0788222001', 'Morning'),
('Anna Smith', 'Assistant Librarian', '0788222002', 'Afternoon'),
('Peter Brown', 'Library Manager', '0788222003', 'Morning');
```

### Insert Borrowing Records

```sql
INSERT INTO Borrow
(BookID, MemberID, StaffID, BorrowDate, DueDate, ReturnDate)
VALUES
(1, 1, 1, '2026-03-01', '2026-03-08', '2026-03-07'),
(2, 2, 1, '2026-03-02', '2026-03-09', NULL),
(3, 3, 2, '2026-03-03', '2026-03-10', '2026-03-15'),
(4, 4, 2, '2026-03-04', '2026-03-11', NULL),
(5, 5, 1, '2026-03-05', '2026-03-12', '2026-03-12'),
(6, 6, 2, '2026-03-06', '2026-03-13', NULL),
(7, 7, 1, '2026-03-07', '2026-03-14', '2026-03-20'),
(8, 8, 2, '2026-03-08', '2026-03-15', NULL),
(9, 9, 1, '2026-03-09', '2026-03-16', '2026-03-15'),
(10, 10, 2, '2026-03-10', '2026-03-17', NULL);
```

### Insert Fine Records

For this example, assume the library charges RWF 500 per overdue day.

```sql
INSERT INTO Fine
(BorrowID, Amount, PaymentDate, Status)
VALUES
(3, 2500, '2026-03-16', 'Paid'),
(7, 3000, NULL, 'Unpaid');
```

### Update Book Status Based on Existing Borrowing Records

```sql
UPDATE Book b
SET Status = 'Borrowed'
WHERE EXISTS (
    SELECT 1
    FROM Borrow br
    WHERE br.BookID = b.BookID
      AND br.ReturnDate IS NULL
);
```

## 6. Perform the Required Tasks

### Task 1: Create All Six Tables With PK, FK, and CHECK Constraints

The six tables have been created above.

Examples:

```sql
-- Primary key
BookID INT AUTO_INCREMENT PRIMARY KEY

-- Foreign key
FOREIGN KEY (AuthorID)
REFERENCES Author(AuthorID)

-- Check constraint
CHECK (DueDate >= BorrowDate)

-- Unique constraint
BorrowID INT NOT NULL UNIQUE
```

### Task 2: Apply CASCADE DELETE From Borrow to Fine

This is implemented in the Fine table:

```sql
FOREIGN KEY (BorrowID)
REFERENCES Borrow(BorrowID)
ON DELETE CASCADE
```

If a borrowing record is deleted, the associated fine record is automatically deleted.

### Task 3: Insert Sample Data for Five Authors, Ten Books, and Ten Members

The required sample records have already been inserted.

Verify:

```sql
SELECT * FROM Author;

SELECT * FROM Book;

SELECT * FROM Member;
```

### Task 4: Retrieve All Books Currently Borrowed and Their Due Dates

```sql
SELECT
    b.BookID,
    b.Title,
    m.FullName AS BorrowedBy,
    br.BorrowDate,
    br.DueDate,
    br.ReturnDate
FROM Borrow br
INNER JOIN Book b
    ON br.BookID = b.BookID
INNER JOIN Member m
    ON br.MemberID = m.MemberID
WHERE br.ReturnDate IS NULL
ORDER BY br.DueDate;
```

**Explanation:**

- `JOIN` connects borrowing records with books and members.
- `ReturnDate IS NULL` identifies books that have not been returned.
- `ORDER BY DueDate` sorts books by their return deadlines.

### Task 5: Update a Fine Record When Payment Is Received

```sql
UPDATE Fine
SET
    Status = 'Paid',
    PaymentDate = CURRENT_DATE
WHERE FineID = 2;
```

Verify:

```sql
SELECT
    FineID,
    BorrowID,
    Amount,
    PaymentDate,
    Status
FROM Fine
WHERE FineID = 2;
```

**Explanation:** When the member pays the fine, the system changes its status to `Paid` and records the payment date.

### Task 6: List Members With Overdue Returns Beyond Seven Days

The query below identifies members whose books have not been returned and whose due dates are more than seven days in the past.

```sql
SELECT
    m.MemberID,
    m.FullName,
    b.Title,
    br.BorrowDate,
    br.DueDate,
    DATEDIFF(CURRENT_DATE, br.DueDate) AS DaysOverdue
FROM Borrow br
INNER JOIN Member m
    ON br.MemberID = m.MemberID
INNER JOIN Book b
    ON br.BookID = b.BookID
WHERE br.ReturnDate IS NULL
  AND DATEDIFF(CURRENT_DATE, br.DueDate) > 7
ORDER BY DaysOverdue DESC;
```

**Explanation:**

- `CURRENT_DATE` returns today's date.
- `DATEDIFF()` calculates the difference between two dates.
- `ReturnDate IS NULL` identifies books not yet returned.
- `> 7` selects books overdue by more than seven days.

To include books that were returned late as well, use this alternative:

```sql
SELECT
    m.FullName,
    b.Title,
    br.DueDate,
    br.ReturnDate,
    DATEDIFF(
        COALESCE(br.ReturnDate, CURRENT_DATE),
        br.DueDate
    ) AS DaysOverdue
FROM Borrow br
INNER JOIN Member m
    ON br.MemberID = m.MemberID
INNER JOIN Book b
    ON br.BookID = b.BookID
WHERE DATEDIFF(
    COALESCE(br.ReturnDate, CURRENT_DATE),
    br.DueDate
) > 7;
```

### Task 7: Create a View Summarizing Fines Collected by Month

```sql
CREATE VIEW MonthlyFineCollection AS
SELECT
    YEAR(PaymentDate) AS PaymentYear,
    MONTH(PaymentDate) AS PaymentMonth,
    MONTHNAME(PaymentDate) AS MonthName,
    COUNT(FineID) AS NumberOfPayments,
    SUM(Amount) AS TotalFinesCollected
FROM Fine
WHERE Status = 'Paid'
  AND PaymentDate IS NOT NULL
GROUP BY
    YEAR(PaymentDate),
    MONTH(PaymentDate),
    MONTHNAME(PaymentDate);
```

Retrieve the view:

```sql
SELECT *
FROM MonthlyFineCollection
ORDER BY PaymentYear, PaymentMonth;
```

**Explanation:**

- `YEAR()` extracts the year.
- `MONTH()` extracts the month number.
- `MONTHNAME()` returns the month name.
- `SUM()` calculates total fines collected.
- `WHERE Status = 'Paid'` excludes unpaid fines.

### Task 8: Implement a Trigger to Mark a Book as Available Upon Return

When a borrowing record receives a return date, the book should automatically become available.

Create the trigger:

```sql
DELIMITER //

CREATE TRIGGER mark_book_available_after_return
AFTER UPDATE ON Borrow
FOR EACH ROW
BEGIN
    IF OLD.ReturnDate IS NULL
       AND NEW.ReturnDate IS NOT NULL THEN

        UPDATE Book
        SET Status = 'Available'
        WHERE BookID = NEW.BookID;

    END IF;
END //

DELIMITER ;
```

Test:

```sql
UPDATE Borrow
SET ReturnDate = CURRENT_DATE
WHERE BorrowID = 2;
```

Check the book:

```sql
SELECT
    BookID,
    Title,
    Status
FROM Book
WHERE BookID = 2;
```

Expected result: the book status becomes `Available`.

**Important:** This simple trigger assumes that only one member can borrow a particular physical book at a time. The database should also prevent borrowing a book that is already borrowed. In addition, if the library owns multiple physical copies of a title, each copy should have its own inventory record.

## 7. Additional Useful Queries

### Retrieve All Books With Their Authors

```sql
SELECT
    b.BookID,
    b.Title,
    a.FullName AS Author,
    b.Genre,
    b.PublicationYear,
    b.Status
FROM Book b
INNER JOIN Author a
    ON b.AuthorID = a.AuthorID;
```

### Calculate Fines for Currently Overdue Books

```sql
SELECT
    br.BorrowID,
    m.FullName,
    b.Title,
    br.DueDate,
    DATEDIFF(CURRENT_DATE, br.DueDate) AS DaysOverdue,
    DATEDIFF(CURRENT_DATE, br.DueDate) * 500 AS EstimatedFine
FROM Borrow br
INNER JOIN Member m
    ON br.MemberID = m.MemberID
INNER JOIN Book b
    ON br.BookID = b.BookID
WHERE br.ReturnDate IS NULL
  AND CURRENT_DATE > br.DueDate;
```

This example assumes a daily fine of RWF 500. The assignment does not specify an actual fine rate.

### Retrieve Members With Unpaid Fines

```sql
SELECT
    m.FullName,
    b.Title,
    f.Amount,
    f.Status
FROM Fine f
INNER JOIN Borrow br
    ON f.BorrowID = br.BorrowID
INNER JOIN Member m
    ON br.MemberID = m.MemberID
INNER JOIN Book b
    ON br.BookID = b.BookID
WHERE f.Status = 'Unpaid';
```

## 8. Examination Tips

1. `IS NULL` checks for missing values.
2. `DATEDIFF()` calculates the number of days between dates.
3. `CURRENT_DATE` returns the current date.
4. `COALESCE()` replaces NULL with another value.
5. `YEAR()` extracts the year.
6. `MONTH()` extracts the month number.
7. `MONTHNAME()` extracts the month name.
8. `SUM()` calculates total fines.
9. `CREATE VIEW` creates a reusable query.
10. `AFTER UPDATE` triggers execute after an update.
11. `OLD` represents the previous record.
12. `NEW` represents the updated record.

---

# STUDENT 15 – Gym Membership and Attendance Tracking System

## 1. Case Study Overview

The Gym Membership and Attendance Tracking System manages gym members, trainers, subscriptions, training sessions, attendance records, and payments.

It helps the gym:
- Register members and trainers.
- Manage membership subscriptions.
- Record training sessions.
- Track member attendance.
- Monitor subscription expiration.
- Calculate monthly membership revenue.
- Identify the most active members.
- Send reminders when membership payments are approaching their due dates.

## 2. Database Tables and Relationships

### Tables

1. `Member(MemberID, FullName, Gender, Phone, Email, JoinDate)`
2. `Trainer(TrainerID, FullName, Specialty, Contact, Salary)`
3. `Subscription(SubscriptionID, MemberID, StartDate, EndDate, PlanType, Status)`
4. `Session(SessionID, TrainerID, MemberID, SessionDate, Duration, Type)`
5. `Attendance(AttendanceID, SessionID, Status, CheckInTime, CheckOutTime)`
6. `Payment(PaymentID, SubscriptionID, Amount, PaymentDate, Method)`

### Relationships

- Trainer → Session: One-to-Many.
- Member → Subscription: One-to-Many.
- Subscription → Payment: One-to-Many.
- Session → Attendance: One-to-Many.
- Member → Session: One-to-Many.

**Important schema limitation:** The assignment requests a trigger that records payment reminders when a due date approaches, but the provided Subscription table has no payment due-date field, and there is no reminder table. This solution adds a `NextPaymentDue` field to Subscription and a `PaymentReminder` table to store reminder records. The reminder table is an additional table, not one of the original six.

A normal MySQL trigger does not execute simply because time passes. The solution uses a MySQL Event Scheduler to check upcoming due dates daily and insert reminders.

## 3. Create the Database

```sql
CREATE DATABASE GymManagementDB;

USE GymManagementDB;
```

## 4. Create the Tables

### Table 1: Member

```sql
CREATE TABLE Member (
    MemberID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Gender ENUM(
        'Male',
        'Female',
        'Other'
    ) NOT NULL,
    Phone VARCHAR(30) NOT NULL UNIQUE,
    Email VARCHAR(120) UNIQUE,
    JoinDate DATE NOT NULL
);
```

### Table 2: Trainer

```sql
CREATE TABLE Trainer (
    TrainerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Specialty VARCHAR(100) NOT NULL,
    Contact VARCHAR(30) UNIQUE,
    Salary DECIMAL(12,2) NOT NULL,

    CHECK (Salary >= 0)
);
```

### Table 3: Subscription

```sql
CREATE TABLE Subscription (
    SubscriptionID INT AUTO_INCREMENT PRIMARY KEY,
    MemberID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    PlanType ENUM(
        'Monthly',
        'Quarterly',
        'Annual'
    ) NOT NULL,
    Status ENUM(
        'Active',
        'Expired',
        'Suspended'
    ) DEFAULT 'Active',

    -- Additional field required for payment reminders
    NextPaymentDue DATE,

    CONSTRAINT fk_subscription_member
        FOREIGN KEY (MemberID)
        REFERENCES Member(MemberID),

    CHECK (EndDate >= StartDate),

    CHECK (
        NextPaymentDue IS NULL
        OR NextPaymentDue >= StartDate
    )
);
```

### Table 4: Session

```sql
CREATE TABLE Session (
    SessionID INT AUTO_INCREMENT PRIMARY KEY,
    TrainerID INT NOT NULL,
    MemberID INT NOT NULL,
    SessionDate DATETIME NOT NULL,
    Duration INT NOT NULL,
    Type VARCHAR(80) NOT NULL,

    CONSTRAINT fk_session_trainer
        FOREIGN KEY (TrainerID)
        REFERENCES Trainer(TrainerID),

    CONSTRAINT fk_session_member
        FOREIGN KEY (MemberID)
        REFERENCES Member(MemberID),

    CHECK (Duration > 0)
);
```

### Table 5: Attendance

```sql
CREATE TABLE Attendance (
    AttendanceID INT AUTO_INCREMENT PRIMARY KEY,
    SessionID INT NOT NULL,
    Status ENUM(
        'Present',
        'Absent',
        'Late'
    ) NOT NULL,
    CheckInTime DATETIME NULL,
    CheckOutTime DATETIME NULL,

    CONSTRAINT fk_attendance_session
        FOREIGN KEY (SessionID)
        REFERENCES Session(SessionID),

    CHECK (
        CheckOutTime IS NULL
        OR (
            CheckInTime IS NOT NULL
            AND CheckOutTime >= CheckInTime
        )
    )
);
```

### Table 6: Payment

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    SubscriptionID INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    Method ENUM(
        'Cash',
        'Bank Transfer',
        'Mobile Money',
        'Card'
    ) NOT NULL,

    CONSTRAINT fk_payment_subscription
        FOREIGN KEY (SubscriptionID)
        REFERENCES Subscription(SubscriptionID),

    CHECK (Amount > 0)
);
```

### Additional Table: PaymentReminder

```sql
CREATE TABLE PaymentReminder (
    ReminderID INT AUTO_INCREMENT PRIMARY KEY,
    SubscriptionID INT NOT NULL,
    ReminderDate DATE NOT NULL,
    Message VARCHAR(255) NOT NULL,
    Status ENUM(
        'Pending',
        'Sent'
    ) DEFAULT 'Pending',

    CONSTRAINT fk_reminder_subscription
        FOREIGN KEY (SubscriptionID)
        REFERENCES Subscription(SubscriptionID)
        ON DELETE CASCADE,

    UNIQUE (SubscriptionID, ReminderDate)
);
```

**Explanation:**

- `Subscription` stores membership information.
- `NextPaymentDue` stores the next expected payment date.
- `PaymentReminder` stores reminders generated for members.
- The `UNIQUE` constraint prevents duplicate reminders for the same subscription on the same date.

## 5. Insert Sample Data

### Insert Five Trainers

```sql
INSERT INTO Trainer
(FullName, Specialty, Contact, Salary)
VALUES
('John Doe', 'Weight Training', '0788111001', 500000),
('Mary Smith', 'Yoga', '0788111002', 450000),
('Peter Brown', 'Cardio Training', '0788111003', 480000),
('Grace Wilson', 'Personal Fitness', '0788111004', 550000),
('David Taylor', 'Bodybuilding', '0788111005', 600000);
```

### Insert Ten Members

```sql
INSERT INTO Member
(FullName, Gender, Phone, Email, JoinDate)
VALUES
('Alice Johnson', 'Female', '0788222001', 'alice@example.com', '2026-01-01'),
('Robert Smith', 'Male', '0788222002', 'robert@example.com', '2026-01-05'),
('Mary Brown', 'Female', '0788222003', 'mary@example.com', '2026-01-10'),
('Peter Wilson', 'Male', '0788222004', 'peter@example.com', '2026-01-15'),
('Grace Taylor', 'Female', '0788222005', 'grace@example.com', '2026-02-01'),
('David Martin', 'Male', '0788222006', 'david@example.com', '2026-02-05'),
('Sarah Clark', 'Female', '0788222007', 'sarah@example.com', '2026-02-10'),
('James Lewis', 'Male', '0788222008', 'james@example.com', '2026-02-15'),
('Linda Walker', 'Female', '0788222009', 'linda@example.com', '2026-03-01'),
('Michael Hall', 'Male', '0788222010', 'michael@example.com', '2026-03-05');
```

### Insert Subscriptions

```sql
INSERT INTO Subscription
(MemberID, StartDate, EndDate, PlanType, Status, NextPaymentDue)
VALUES
(1, '2026-01-01', '2026-12-31', 'Annual', 'Active', '2026-12-01'),
(2, '2026-01-05', '2026-04-05', 'Quarterly', 'Active', '2026-04-05'),
(3, '2026-01-10', '2026-02-10', 'Monthly', 'Expired', '2026-02-10'),
(4, '2026-01-15', '2026-12-15', 'Annual', 'Active', '2026-12-15'),
(5, '2026-02-01', '2026-03-01', 'Monthly', 'Expired', '2026-03-01'),
(6, '2026-02-05', '2026-05-05', 'Quarterly', 'Active', '2026-05-05'),
(7, '2026-02-10', '2027-02-10', 'Annual', 'Active', '2027-02-10'),
(8, '2026-02-15', '2026-03-15', 'Monthly', 'Expired', '2026-03-15'),
(9, '2026-03-01', '2026-04-01', 'Monthly', 'Active', '2026-04-01'),
(10, '2026-03-05', '2027-03-05', 'Annual', 'Active', '2027-03-05');
```

### Insert Training Sessions

```sql
INSERT INTO Session
(TrainerID, MemberID, SessionDate, Duration, Type)
VALUES
(1, 1, '2026-03-01 08:00:00', 60, 'Weight Training'),
(2, 2, '2026-03-01 09:00:00', 45, 'Yoga'),
(3, 3, '2026-03-02 08:00:00', 50, 'Cardio'),
(4, 4, '2026-03-02 10:00:00', 60, 'Personal Training'),
(5, 5, '2026-03-03 08:00:00', 60, 'Bodybuilding'),
(1, 6, '2026-03-03 09:00:00', 45, 'Weight Training'),
(2, 7, '2026-03-04 08:00:00', 45, 'Yoga'),
(3, 8, '2026-03-04 10:00:00', 50, 'Cardio'),
(4, 1, '2026-03-05 08:00:00', 60, 'Personal Training'),
(5, 2, '2026-03-05 09:00:00', 60, 'Bodybuilding'),
(1, 1, '2026-03-06 08:00:00', 60, 'Weight Training'),
(3, 4, '2026-03-06 10:00:00', 45, 'Cardio');
```

### Insert Attendance Records

```sql
INSERT INTO Attendance
(SessionID, Status, CheckInTime, CheckOutTime)
VALUES
(1, 'Present', '2026-03-01 08:00:00', '2026-03-01 09:00:00'),
(2, 'Present', '2026-03-01 09:00:00', '2026-03-01 09:45:00'),
(3, 'Present', '2026-03-02 08:00:00', '2026-03-02 08:50:00'),
(4, 'Present', '2026-03-02 10:00:00', '2026-03-02 11:00:00'),
(5, 'Absent', NULL, NULL),
(6, 'Present', '2026-03-03 09:00:00', '2026-03-03 09:45:00'),
(7, 'Late', '2026-03-04 08:10:00', '2026-03-04 08:55:00'),
(8, 'Present', '2026-03-04 10:00:00', '2026-03-04 10:50:00'),
(9, 'Present', '2026-03-05 08:00:00', '2026-03-05 09:00:00'),
(10, 'Present', '2026-03-05 09:00:00', '2026-03-05 10:00:00'),
(11, 'Present', '2026-03-06 08:00:00', '2026-03-06 09:00:00'),
(12, 'Present', '2026-03-06 10:00:00', '2026-03-06 10:45:00');
```

### Insert Membership Payments

```sql
INSERT INTO Payment
(SubscriptionID, Amount, PaymentDate, Method)
VALUES
(1, 120000, '2026-01-01', 'Mobile Money'),
(2, 90000, '2026-01-05', 'Cash'),
(3, 35000, '2026-01-10', 'Bank Transfer'),
(4, 120000, '2026-01-15', 'Mobile Money'),
(5, 35000, '2026-02-01', 'Cash'),
(6, 90000, '2026-02-05', 'Bank Transfer'),
(7, 120000, '2026-02-10', 'Mobile Money'),
(8, 35000, '2026-02-15', 'Cash'),
(9, 35000, '2026-03-01', 'Mobile Money'),
(10, 120000, '2026-03-05', 'Bank Transfer');
```

## 6. Perform the Required Tasks

### Task 1: Define All Tables With Referential Integrity Constraints

All six original tables have been created with:

- Primary keys.
- Foreign keys.
- NOT NULL constraints.
- UNIQUE constraints.
- CHECK constraints.
- ENUM constraints for valid categories and statuses.

Example:

```sql
FOREIGN KEY (MemberID)
REFERENCES Member(MemberID)
```

This ensures that a subscription cannot be assigned to a member who does not exist.

### Task 2: Enforce CHECK on Session Duration and Payment Amount Greater Than Zero

The Session table contains:

```sql
CHECK (Duration > 0)
```

The Payment table contains:

```sql
CHECK (Amount > 0)
```

These constraints prevent invalid session durations and non-positive payment amounts.

Test:

```sql
-- This should fail because duration cannot be zero.
INSERT INTO Session
(TrainerID, MemberID, SessionDate, Duration, Type)
VALUES
(1, 1, NOW(), 0, 'Weight Training');
```

```sql
-- This should fail because payment must be greater than zero.
INSERT INTO Payment
(SubscriptionID, Amount, PaymentDate, Method)
VALUES
(1, 0, CURRENT_DATE, 'Cash');
```

### Task 3: Insert at Least Five Trainers and Ten Members

The required records have already been inserted.

Verify:

```sql
SELECT * FROM Trainer;

SELECT * FROM Member;
```

### Task 4: Retrieve Total Sessions Conducted by Each Trainer

```sql
SELECT
    t.TrainerID,
    t.FullName,
    t.Specialty,
    COUNT(s.SessionID) AS TotalSessions
FROM Trainer t
LEFT JOIN Session s
    ON t.TrainerID = s.TrainerID
GROUP BY
    t.TrainerID,
    t.FullName,
    t.Specialty
ORDER BY TotalSessions DESC;
```

**Explanation:**

- `LEFT JOIN` includes trainers who have not conducted sessions.
- `COUNT()` calculates the number of sessions.
- `GROUP BY` groups sessions by trainer.
- `ORDER BY DESC` displays the busiest trainers first.

### Task 5: Update Subscription Status After Expiration

A subscription expires when its `EndDate` is earlier than the current date.

```sql
UPDATE Subscription
SET Status = 'Expired'
WHERE EndDate < CURRENT_DATE
  AND Status = 'Active';
```

Verify:

```sql
SELECT
    SubscriptionID,
    MemberID,
    StartDate,
    EndDate,
    Status
FROM Subscription;
```

**Explanation:** The query identifies active subscriptions whose expiration dates have passed and changes their status to `Expired`.

For automatic daily updates, MySQL Event Scheduler can be used:

```sql
SET GLOBAL event_scheduler = ON;
```

```sql
CREATE EVENT expire_gym_subscriptions
ON SCHEDULE EVERY 1 DAY
DO
    UPDATE Subscription
    SET Status = 'Expired'
    WHERE EndDate < CURRENT_DATE
      AND Status = 'Active';
```

This event runs daily, provided the MySQL Event Scheduler is enabled and the database user has the required privileges.

### Task 6: Calculate Monthly Revenue Collected From Memberships

```sql
SELECT
    YEAR(PaymentDate) AS PaymentYear,
    MONTH(PaymentDate) AS PaymentMonth,
    MONTHNAME(PaymentDate) AS MonthName,
    COUNT(PaymentID) AS TotalPayments,
    SUM(Amount) AS MonthlyRevenue
FROM Payment
GROUP BY
    YEAR(PaymentDate),
    MONTH(PaymentDate),
    MONTHNAME(PaymentDate)
ORDER BY
    PaymentYear,
    PaymentMonth;
```

**Explanation:**

- `YEAR()` extracts the year.
- `MONTH()` extracts the month number.
- `MONTHNAME()` returns the month name.
- `COUNT()` counts payments.
- `SUM()` calculates monthly revenue.

### Task 7: Create a View Listing the Most Active Members Based on Attendance

A member's activity is measured by the number of sessions they attended.

```sql
CREATE VIEW MostActiveMembers AS
SELECT
    m.MemberID,
    m.FullName,
    COUNT(a.AttendanceID) AS SessionsAttended
FROM Member m
INNER JOIN Session s
    ON m.MemberID = s.MemberID
INNER JOIN Attendance a
    ON s.SessionID = a.SessionID
WHERE a.Status IN ('Present', 'Late')
GROUP BY
    m.MemberID,
    m.FullName;
```

Retrieve the view:

```sql
SELECT *
FROM MostActiveMembers
ORDER BY SessionsAttended DESC;
```

**Explanation:**

- `JOIN` connects members to their sessions and attendance records.
- `WHERE` includes members who were present or late.
- `COUNT()` calculates attendance.
- `GROUP BY` produces one result per member.

### Task 8: Implement a Trigger to Record Payment Reminders When the Due Date Approaches

The original schema does not contain a reminder table or a payment due-date field. These were added earlier:

- `Subscription.NextPaymentDue`
- `PaymentReminder`

The following event checks for upcoming payment dates every day and creates reminders seven days before payment is due.

First, enable the event scheduler:

```sql
SET GLOBAL event_scheduler = ON;
```

Create the scheduled event:

```sql
CREATE EVENT generate_gym_payment_reminders
ON SCHEDULE EVERY 1 DAY
DO
    INSERT INTO PaymentReminder
    (
        SubscriptionID,
        ReminderDate,
        Message,
        Status
    )
    SELECT
        SubscriptionID,
        CURRENT_DATE,
        CONCAT(
            'Your gym membership payment is due on ',
            DATE_FORMAT(NextPaymentDue, '%Y-%m-%d')
        ),
        'Pending'
    FROM Subscription
    WHERE NextPaymentDue BETWEEN
        CURRENT_DATE AND
        DATE_ADD(CURRENT_DATE, INTERVAL 7 DAY)
      AND Status = 'Active'
    ON DUPLICATE KEY UPDATE
        ReminderID = ReminderID;
```

Retrieve generated reminders:

```sql
SELECT
    pr.ReminderID,
    m.FullName,
    s.NextPaymentDue,
    pr.ReminderDate,
    pr.Message,
    pr.Status
FROM PaymentReminder pr
INNER JOIN Subscription s
    ON pr.SubscriptionID = s.SubscriptionID
INNER JOIN Member m
    ON s.MemberID = m.MemberID
ORDER BY pr.ReminderDate;
```

To mark a reminder as sent:

```sql
UPDATE PaymentReminder
SET Status = 'Sent'
WHERE ReminderID = 1;
```

**Why use an event instead of a trigger?**

A trigger runs when a database operation such as INSERT, UPDATE, or DELETE occurs. It does not run automatically just because a date approaches.

A scheduled event is appropriate because the database needs to check due dates every day, even when no user is actively updating records.

The event records reminders; an application or notification service would still need to deliver them through SMS, email, or another channel.

## 7. Additional Useful Queries

### Retrieve Members and Their Subscription Details

```sql
SELECT
    m.FullName,
    s.PlanType,
    s.StartDate,
    s.EndDate,
    s.Status
FROM Member m
INNER JOIN Subscription s
    ON m.MemberID = s.MemberID;
```

### Retrieve Payments Made by Each Member

```sql
SELECT
    m.FullName,
    p.PaymentID,
    p.Amount,
    p.PaymentDate,
    p.Method
FROM Payment p
INNER JOIN Subscription s
    ON p.SubscriptionID = s.SubscriptionID
INNER JOIN Member m
    ON s.MemberID = m.MemberID
ORDER BY p.PaymentDate DESC;
```

### Identify Members With Expired Subscriptions

```sql
SELECT
    m.FullName,
    m.Phone,
    s.PlanType,
    s.EndDate,
    s.Status
FROM Subscription s
INNER JOIN Member m
    ON s.MemberID = m.MemberID
WHERE s.Status = 'Expired';
```

### Retrieve Attendance Records for a Specific Member

```sql
SELECT
    m.FullName,
    s.SessionDate,
    s.Type,
    a.Status,
    a.CheckInTime,
    a.CheckOutTime
FROM Attendance a
INNER JOIN Session s
    ON a.SessionID = s.SessionID
INNER JOIN Member m
    ON s.MemberID = m.MemberID
WHERE m.MemberID = 1
ORDER BY s.SessionDate DESC;
```

## 8. Examination Tips

1. `PRIMARY KEY` uniquely identifies each record.
2. `FOREIGN KEY` maintains relationships between tables.
3. `CHECK` validates values.
4. `COUNT()` counts records.
5. `SUM()` calculates revenue.
6. `AVG()` calculates average values.
7. `GROUP BY` groups records for calculations.
8. `ORDER BY DESC` sorts from highest to lowest.
9. `YEAR()` and `MONTH()` extract date components.
10. `CREATE VIEW` creates a reusable query.
11. `UPDATE` changes existing records.
12. `CREATE EVENT` schedules database operations.
13. Triggers respond to database changes; events respond to scheduled time intervals.

---



# STUDENT 16 – Event Booking and Ticketing Platform

## 1. Case Study Overview

The Event Booking and Ticketing Platform manages venues, organizers, events, customers, tickets, and payments.

Customers can book tickets for events, while the system tracks ticket sales, event attendance, and revenue.

The system helps management:
- Register event venues and organizers.
- Create and manage events.
- Register customers.
- Sell tickets and record payments.
- Monitor ticket sales and event capacity.
- Identify the most attended events.
- Calculate revenue generated by each organizer.
- Prevent ticket sales when an event reaches its capacity.

## 2. Database Tables and Relationships

### Tables

1. `Venue(VenueID, VenueName, Location, Capacity, Contact)`
2. `Organizer(OrganizerID, FullName, Company, Email, Phone)`
3. `Event(EventID, OrganizerID, VenueID, Title, EventDate, Category)`
4. `Customer(CustomerID, FullName, Contact, Email, City)`
5. `Ticket(TicketID, EventID, CustomerID, SeatNo, Price, Status)`
6. `Payment(PaymentID, TicketID, Amount, PaymentDate, Method)`

### Relationships

- Organizer → Event: One-to-Many.
- Venue → Event: One-to-Many.
- Event → Ticket: One-to-Many.
- Customer → Ticket: One-to-Many.
- Ticket → Payment: One-to-One.

**Schema clarification:** The case description says an event may have one or more organizers, but the supplied Event table contains only one `OrganizerID`. The implementation follows the supplied six-table structure, meaning each event has one organizer. A true many-to-many organizer relationship would require an additional junction table.

The task also asks to update event capacity after every ticket sale. The supplied Event table does not contain a capacity field. This solution adds `Capacity` and `TicketsSold` to Event. Capacity is initially copied from the venue's capacity.

## 3. Create the Database

```sql
CREATE DATABASE EventBookingDB;

USE EventBookingDB;
```

## 4. Create the Tables

### Table 1: Venue

```sql
CREATE TABLE Venue (
    VenueID INT AUTO_INCREMENT PRIMARY KEY,
    VenueName VARCHAR(150) NOT NULL,
    Location VARCHAR(200) NOT NULL,
    Capacity INT NOT NULL,
    Contact VARCHAR(30) UNIQUE,

    CHECK (Capacity > 0)
);
```

### Table 2: Organizer

```sql
CREATE TABLE Organizer (
    OrganizerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Company VARCHAR(150),
    Email VARCHAR(120) UNIQUE,
    Phone VARCHAR(30) UNIQUE
);
```

### Table 3: Event

```sql
CREATE TABLE Event (
    EventID INT AUTO_INCREMENT PRIMARY KEY,
    OrganizerID INT NOT NULL,
    VenueID INT NOT NULL,
    Title VARCHAR(150) NOT NULL,
    EventDate DATETIME NOT NULL,
    Category VARCHAR(80) NOT NULL,

    -- Additional fields for capacity management
    Capacity INT NOT NULL,
    TicketsSold INT DEFAULT 0,

    CONSTRAINT fk_event_organizer
        FOREIGN KEY (OrganizerID)
        REFERENCES Organizer(OrganizerID),

    CONSTRAINT fk_event_venue
        FOREIGN KEY (VenueID)
        REFERENCES Venue(VenueID),

    CHECK (Capacity > 0),
    CHECK (TicketsSold >= 0),
    CHECK (TicketsSold <= Capacity)
);
```

### Table 4: Customer

```sql
CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Contact VARCHAR(30) UNIQUE,
    Email VARCHAR(120) UNIQUE,
    City VARCHAR(100)
);
```

### Table 5: Ticket

```sql
CREATE TABLE Ticket (
    TicketID INT AUTO_INCREMENT PRIMARY KEY,
    EventID INT NOT NULL,
    CustomerID INT NOT NULL,
    SeatNo VARCHAR(20) NOT NULL,
    Price DECIMAL(12,2) NOT NULL,
    Status ENUM(
        'Booked',
        'Paid',
        'Cancelled',
        'Used'
    ) DEFAULT 'Booked',

    CONSTRAINT fk_ticket_event
        FOREIGN KEY (EventID)
        REFERENCES Event(EventID)
        ON DELETE CASCADE,

    CONSTRAINT fk_ticket_customer
        FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID),

    CHECK (Price > 0),

    UNIQUE (EventID, SeatNo)
);
```

### Table 6: Payment

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    TicketID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Method ENUM(
        'Cash',
        'Mobile Money',
        'Bank Transfer',
        'Card'
    ) NOT NULL,

    CONSTRAINT fk_payment_ticket
        FOREIGN KEY (TicketID)
        REFERENCES Ticket(TicketID)
        ON DELETE CASCADE,

    CHECK (Amount > 0)
);
```

**Explanation:**

- `Venue` stores event locations and their maximum capacity.
- `Organizer` stores event organizers.
- `Event` connects an organizer to a venue.
- `Customer` stores ticket buyers.
- `Ticket` records tickets purchased for events.
- `Payment` records ticket payments.
- `UNIQUE (EventID, SeatNo)` prevents two tickets from being assigned the same seat at the same event.
- `TicketID UNIQUE` in Payment enforces the one-to-one relationship.
- `ON DELETE CASCADE` removes tickets and their payments when an event is deleted.

## 5. Insert Sample Data

### Insert Five Venues

```sql
INSERT INTO Venue
(VenueName, Location, Capacity, Contact)
VALUES
('Kigali Convention Centre', 'Kigali', 5000, '0788111001'),
('BK Arena', 'Kigali', 10000, '0788111002'),
('Musanze Stadium', 'Musanze', 3000, '0788111003'),
('Huye Cultural Centre', 'Huye', 1500, '0788111004'),
('Rubavu Conference Hall', 'Rubavu', 2000, '0788111005');
```

### Insert Five Organizers

```sql
INSERT INTO Organizer
(FullName, Company, Email, Phone)
VALUES
('John Doe', 'Events Rwanda', 'john@example.com', '0788222001'),
('Mary Smith', 'Kigali Events Ltd', 'mary@example.com', '0788222002'),
('Peter Brown', 'Creative Events', 'peter@example.com', '0788222003'),
('Grace Wilson', 'Music Africa', 'grace@example.com', '0788222004'),
('David Taylor', 'Rwanda Conference Group', 'david@example.com', '0788222005');
```

### Insert Five Events

```sql
INSERT INTO Event
(OrganizerID, VenueID, Title, EventDate, Category, Capacity)
VALUES
(1, 1, 'Technology Conference 2026', '2026-06-10 09:00:00', 'Technology', 5000),
(2, 2, 'Kigali Music Festival', '2026-06-15 18:00:00', 'Music', 10000),
(3, 3, 'Business Innovation Summit', '2026-06-20 09:00:00', 'Business', 3000),
(4, 4, 'African Cultural Festival', '2026-06-25 10:00:00', 'Culture', 1500),
(5, 5, 'Digital Skills Workshop', '2026-06-30 08:00:00', 'Education', 2000);
```

### Insert Ten Customers

```sql
INSERT INTO Customer
(FullName, Contact, Email, City)
VALUES
('Alice Johnson', '0788333001', 'alice@example.com', 'Kigali'),
('Robert Smith', '0788333002', 'robert@example.com', 'Musanze'),
('Mary Brown', '0788333003', 'mary@example.com', 'Huye'),
('Peter Wilson', '0788333004', 'peter@example.com', 'Rubavu'),
('Grace Taylor', '0788333005', 'grace@example.com', 'Kigali'),
('David Martin', '0788333006', 'david@example.com', 'Kigali'),
('Sarah Clark', '0788333007', 'sarah@example.com', 'Musanze'),
('James Lewis', '0788333008', 'james@example.com', 'Huye'),
('Linda Walker', '0788333009', 'linda@example.com', 'Rubavu'),
('Michael Hall', '0788333010', 'michael@example.com', 'Kigali');
```

### Insert Tickets

```sql
INSERT INTO Ticket
(EventID, CustomerID, SeatNo, Price, Status)
VALUES
(1, 1, 'A01', 15000, 'Paid'),
(1, 2, 'A02', 15000, 'Paid'),
(1, 3, 'A03', 15000, 'Booked'),
(2, 4, 'B01', 25000, 'Paid'),
(2, 5, 'B02', 25000, 'Paid'),
(2, 6, 'B03', 25000, 'Paid'),
(3, 7, 'C01', 10000, 'Paid'),
(3, 8, 'C02', 10000, 'Booked'),
(4, 9, 'D01', 8000, 'Paid'),
(5, 10, 'E01', 12000, 'Paid');
```

### Insert Payments

```sql
INSERT INTO Payment
(TicketID, Amount, PaymentDate, Method)
VALUES
(1, 15000, '2026-05-01', 'Mobile Money'),
(2, 15000, '2026-05-02', 'Cash'),
(4, 25000, '2026-05-03', 'Card'),
(5, 25000, '2026-05-04', 'Mobile Money'),
(6, 25000, '2026-05-05', 'Bank Transfer'),
(7, 10000, '2026-05-06', 'Cash'),
(9, 8000, '2026-05-07', 'Mobile Money'),
(10, 12000, '2026-05-08', 'Card');
```

## 6. Perform the Required Tasks

### Task 1: Create All Tables With PK, FK, and CHECK Constraints

All six tables have been created above.

Examples:

```sql
-- Primary key
VenueID INT AUTO_INCREMENT PRIMARY KEY

-- Foreign key
FOREIGN KEY (VenueID)
REFERENCES Venue(VenueID)

-- Check constraint
CHECK (Capacity > 0)

-- Unique constraint
TicketID INT NOT NULL UNIQUE
```

### Task 2: Enforce CASCADE DELETE Between Event and Ticket

This is implemented in the Ticket table:

```sql
FOREIGN KEY (EventID)
REFERENCES Event(EventID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM Event
WHERE EventID = 5;
```

The tickets associated with that event are automatically deleted. Their associated payments are also deleted because Payment has a cascading foreign key to Ticket.

### Task 3: Insert Five Events and Ten Customers

The required sample records have already been inserted.

Verify:

```sql
SELECT * FROM Event;

SELECT * FROM Customer;
```

### Task 4: Retrieve Tickets Sold Per Event With Revenue Totals

```sql
SELECT
    e.EventID,
    e.Title,
    e.Category,
    COUNT(
        CASE
            WHEN t.Status IN ('Paid', 'Used')
            THEN t.TicketID
        END
    ) AS TicketsSold,
    COALESCE(SUM(
        CASE
            WHEN p.PaymentID IS NOT NULL
            THEN p.Amount
            ELSE 0
        END
    ), 0) AS TotalRevenue
FROM Event e
LEFT JOIN Ticket t
    ON e.EventID = t.EventID
LEFT JOIN Payment p
    ON t.TicketID = p.TicketID
GROUP BY
    e.EventID,
    e.Title,
    e.Category
ORDER BY TotalRevenue DESC;
```

**Explanation:**

- `LEFT JOIN` includes events with no tickets or payments.
- `COUNT()` counts tickets with Paid or Used status.
- `SUM()` calculates actual recorded payments.
- `COALESCE()` returns zero instead of NULL when there are no payments.
- `GROUP BY` summarizes results per event.

### Task 5: Update Event Capacity After Each Ticket Sale

The implementation maintains the number of tickets sold in `Event.TicketsSold`.

Create an AFTER INSERT trigger:

```sql
DELIMITER //

CREATE TRIGGER update_event_ticket_count
AFTER INSERT ON Ticket
FOR EACH ROW
BEGIN
    IF NEW.Status IN ('Paid', 'Used') THEN

        UPDATE Event
        SET TicketsSold = TicketsSold + 1
        WHERE EventID = NEW.EventID;

    END IF;
END //

DELIMITER ;
```

The initial sample tickets were inserted before creating this trigger. Recalculate the existing ticket counts:

```sql
UPDATE Event e
SET TicketsSold = (
    SELECT COUNT(*)
    FROM Ticket t
    WHERE t.EventID = e.EventID
      AND t.Status IN ('Paid', 'Used')
);
```

Verify:

```sql
SELECT
    EventID,
    Title,
    Capacity,
    TicketsSold,
    Capacity - TicketsSold AS RemainingCapacity
FROM Event;
```

**Explanation:** Every inserted paid or used ticket increases the event's sold-ticket count.

### Task 6: Identify the Most Attended Events by Category

```sql
SELECT
    e.Category,
    e.Title,
    COUNT(t.TicketID) AS TotalAttendees
FROM Event e
LEFT JOIN Ticket t
    ON e.EventID = t.EventID
WHERE t.Status IN ('Paid', 'Used')
GROUP BY
    e.Category,
    e.Title
ORDER BY TotalAttendees DESC;
```

**Explanation:**

- The query groups ticket holders by event and category.
- It counts paid or used tickets.
- The result identifies events with the highest recorded ticket attendance.

**Note:** This measures paid or used tickets, not physically verified attendance. A production system would need a ticket check-in record to confirm actual attendance.

### Task 7: Create a View Summarizing Total Payments by Organizer

```sql
CREATE VIEW OrganizerRevenue AS
SELECT
    o.OrganizerID,
    o.FullName AS Organizer,
    o.Company,
    COUNT(DISTINCT e.EventID) AS TotalEvents,
    COUNT(p.PaymentID) AS TotalPayments,
    COALESCE(SUM(p.Amount), 0) AS TotalRevenue
FROM Organizer o
LEFT JOIN Event e
    ON o.OrganizerID = e.OrganizerID
LEFT JOIN Ticket t
    ON e.EventID = t.EventID
LEFT JOIN Payment p
    ON t.TicketID = p.TicketID
GROUP BY
    o.OrganizerID,
    o.FullName,
    o.Company;
```

Retrieve the view:

```sql
SELECT *
FROM OrganizerRevenue
ORDER BY TotalRevenue DESC;
```

**Explanation:** The view calculates the total payments generated by events managed by each organizer.

### Task 8: Implement a Trigger That Blocks Ticket Purchases if Capacity Is Exceeded

Create a BEFORE INSERT trigger:

```sql
DELIMITER //

CREATE TRIGGER prevent_event_overbooking
BEFORE INSERT ON Ticket
FOR EACH ROW
BEGIN
    DECLARE current_sold INT;
    DECLARE max_capacity INT;

    SELECT TicketsSold, Capacity
    INTO current_sold, max_capacity
    FROM Event
    WHERE EventID = NEW.EventID
    FOR UPDATE;

    IF current_sold >= max_capacity
       AND NEW.Status IN ('Paid', 'Used') THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Ticket purchase rejected: event capacity exceeded';

    END IF;
END //

DELIMITER ;
```

**Explanation:**

1. The trigger runs before a new ticket is inserted.
2. It retrieves the event's current ticket count and capacity.
3. It compares the two values.
4. If capacity is already reached, it blocks the ticket insertion.
5. `SIGNAL SQLSTATE '45000'` generates a custom database error.

**Important implementation note:** The two triggers above demonstrate the required logic, but a production ticketing system should handle ticket status changes and cancellations as well as inserts. It should also use transactional inventory control for concurrent purchases. The capacity check should be applied to every status transition that makes a ticket count as sold.

## 7. Additional Useful Queries

### Retrieve All Tickets With Event and Customer Details

```sql
SELECT
    t.TicketID,
    e.Title AS EventName,
    c.FullName AS Customer,
    t.SeatNo,
    t.Price,
    t.Status
FROM Ticket t
INNER JOIN Event e
    ON t.EventID = e.EventID
INNER JOIN Customer c
    ON t.CustomerID = c.CustomerID;
```

### Retrieve Remaining Capacity for Every Event

```sql
SELECT
    Title,
    Capacity,
    TicketsSold,
    Capacity - TicketsSold AS RemainingCapacity
FROM Event;
```

### Retrieve All Unpaid or Unconfirmed Tickets

```sql
SELECT
    t.TicketID,
    e.Title,
    c.FullName,
    t.Price,
    t.Status
FROM Ticket t
INNER JOIN Event e
    ON t.EventID = e.EventID
INNER JOIN Customer c
    ON t.CustomerID = c.CustomerID
WHERE t.Status = 'Booked';
```

## 8. Examination Tips

1. `PRIMARY KEY` uniquely identifies each record.
2. `FOREIGN KEY` establishes relationships.
3. `CHECK` validates data.
4. `UNIQUE` prevents duplicate values.
5. `COUNT()` counts records.
6. `SUM()` calculates revenue.
7. `COALESCE()` replaces NULL with a default value.
8. `LEFT JOIN` includes records even when matching records do not exist.
9. `BEFORE INSERT` triggers execute before insertion.
10. `AFTER INSERT` triggers execute after insertion.
11. `SIGNAL SQLSTATE '45000'` raises a custom error.
12. `ON DELETE CASCADE` automatically deletes dependent records.

---

# STUDENT 17 – NGO Project Funding and Expenditure Tracking

## 1. Case Study Overview

The NGO Project Funding and Expenditure Tracking System manages donors, projects, expenses, staff members, activities, and project reports.

Each donor can support multiple projects. Each project has a budget, assigned staff, activities, and recorded expenses.

The system helps an NGO:
- Register donors and funding organizations.
- Create and manage projects.
- Record project budgets.
- Track project expenses.
- Assign staff to projects.
- Schedule project activities.
- Record submitted reports.
- Monitor spending against project budgets.
- Prevent project expenses from exceeding allocated budgets.

## 2. Database Tables and Relationships

### Tables

1. `Donor(DonorID, FullName, Organization, Contact, Email)`
2. `Project(ProjectID, DonorID, Title, Budget, StartDate, EndDate)`
3. `Expense(ExpenseID, ProjectID, Description, Cost, DateIncurred)`
4. `Staff(StaffID, FullName, Role, Contact, ProjectID)`
5. `Activity(ActivityID, ProjectID, Title, ScheduleDate, Status)`
6. `Report(ReportID, ProjectID, SubmittedBy, DateSubmitted, Summary)`

### Relationships

- Donor → Project: One-to-Many.
- Project → Expense: One-to-Many.
- Project → Staff: One-to-Many.
- Project → Activity: One-to-Many.
- Project → Report: One-to-Many.

**Schema clarification:** The supplied Project table does not include a project status field, but one of the tasks requires updating project status after a final report is submitted. This solution adds a `Status` field to Project.

## 3. Create the Database

```sql
CREATE DATABASE NGOManagementDB;

USE NGOManagementDB;
```

## 4. Create the Tables

### Table 1: Donor

```sql
CREATE TABLE Donor (
    DonorID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Organization VARCHAR(150),
    Contact VARCHAR(30) UNIQUE,
    Email VARCHAR(120) UNIQUE
);
```

### Table 2: Project

```sql
CREATE TABLE Project (
    ProjectID INT AUTO_INCREMENT PRIMARY KEY,
    DonorID INT NOT NULL,
    Title VARCHAR(180) NOT NULL,
    Budget DECIMAL(15,2) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,

    -- Additional field required for project status
    Status ENUM(
        'Planned',
        'Ongoing',
        'Completed',
        'Suspended'
    ) DEFAULT 'Planned',

    CONSTRAINT fk_project_donor
        FOREIGN KEY (DonorID)
        REFERENCES Donor(DonorID),

    CHECK (Budget > 0),
    CHECK (EndDate >= StartDate)
);
```

### Table 3: Expense

```sql
CREATE TABLE Expense (
    ExpenseID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT NOT NULL,
    Description VARCHAR(200) NOT NULL,
    Cost DECIMAL(12,2) NOT NULL,
    DateIncurred DATE NOT NULL,

    CONSTRAINT fk_expense_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID)
        ON DELETE CASCADE,

    CHECK (Cost > 0)
);
```

### Table 4: Staff

```sql
CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Role VARCHAR(100) NOT NULL,
    Contact VARCHAR(30) UNIQUE,
    ProjectID INT NOT NULL,

    CONSTRAINT fk_staff_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID)
);
```

### Table 5: Activity

```sql
CREATE TABLE Activity (
    ActivityID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT NOT NULL,
    Title VARCHAR(180) NOT NULL,
    ScheduleDate DATE NOT NULL,
    Status ENUM(
        'Planned',
        'In Progress',
        'Completed',
        'Cancelled'
    ) DEFAULT 'Planned',

    CONSTRAINT fk_activity_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID)
        ON DELETE CASCADE
);
```

### Table 6: Report

```sql
CREATE TABLE Report (
    ReportID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT NOT NULL,
    SubmittedBy INT NOT NULL,
    DateSubmitted DATE NOT NULL,
    Summary TEXT NOT NULL,

    CONSTRAINT fk_report_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID)
        ON DELETE CASCADE,

    CONSTRAINT fk_report_staff
        FOREIGN KEY (SubmittedBy)
        REFERENCES Staff(StaffID)
);
```

**Explanation:**

- Donor stores funding organizations and individuals.
- Project stores funded projects and their budgets.
- Expense records money spent on a project.
- Staff stores employees assigned to projects.
- Activity records scheduled project activities.
- Report stores submitted project reports.
- `ON DELETE CASCADE` removes project expenses, activities, and reports when a project is deleted.
- The `Report.SubmittedBy` foreign key ensures that a report is submitted by a registered staff member.

## 5. Insert Sample Data

### Insert Three Donors

```sql
INSERT INTO Donor
(FullName, Organization, Contact, Email)
VALUES
('John Smith', 'Global Development Fund', '0788111001', 'john@globalfund.org'),
('Mary Johnson', 'African Community Foundation', '0788111002', 'mary@acf.org'),
('Peter Brown', 'International Aid Organization', '0788111003', 'peter@iao.org');
```

### Insert Five Projects

```sql
INSERT INTO Project
(DonorID, Title, Budget, StartDate, EndDate, Status)
VALUES
(1, 'Community Education Program', 50000000, '2026-01-01', '2026-12-31', 'Ongoing'),
(1, 'Clean Water Initiative', 75000000, '2026-02-01', '2026-11-30', 'Ongoing'),
(2, 'Youth Skills Development', 40000000, '2026-03-01', '2026-10-31', 'Ongoing'),
(2, 'Community Health Outreach', 60000000, '2026-01-15', '2026-12-15', 'Ongoing'),
(3, 'Agricultural Development', 90000000, '2026-01-01', '2026-12-31', 'Ongoing');
```

### Insert Staff Members

```sql
INSERT INTO Staff
(FullName, Role, Contact, ProjectID)
VALUES
('Alice Johnson', 'Project Manager', '0788222001', 1),
('Robert Smith', 'Finance Officer', '0788222002', 1),
('Mary Brown', 'Field Coordinator', '0788222003', 2),
('Peter Wilson', 'Project Officer', '0788222004', 3),
('Grace Taylor', 'Health Coordinator', '0788222005', 4),
('David Martin', 'Agriculture Officer', '0788222006', 5);
```

### Insert Project Expenses

```sql
INSERT INTO Expense
(ProjectID, Description, Cost, DateIncurred)
VALUES
(1, 'Learning materials', 5000000, '2026-02-01'),
(1, 'Teacher training', 3000000, '2026-03-01'),
(2, 'Water equipment', 10000000, '2026-03-05'),
(2, 'Transport costs', 2500000, '2026-03-10'),
(3, 'Training materials', 4000000, '2026-03-15'),
(3, 'Venue rental', 1500000, '2026-03-20'),
(4, 'Medical supplies', 8000000, '2026-02-15'),
(5, 'Agricultural seeds', 12000000, '2026-02-20');
```

### Insert Project Activities

```sql
INSERT INTO Activity
(ProjectID, Title, ScheduleDate, Status)
VALUES
(1, 'Teacher Training Workshop', '2026-04-10', 'Planned'),
(1, 'Community School Visits', '2026-05-15', 'Planned'),
(2, 'Water Source Assessment', '2026-04-20', 'Planned'),
(3, 'Youth Entrepreneurship Training', '2026-05-01', 'Planned'),
(4, 'Community Medical Screening', '2026-06-10', 'Planned'),
(5, 'Farmers Training Program', '2026-06-15', 'Planned');
```

### Insert Project Reports

```sql
INSERT INTO Report
(ProjectID, SubmittedBy, DateSubmitted, Summary)
VALUES
(1, 1, '2026-03-30', 'First quarterly education project progress report.'),
(2, 3, '2026-03-31', 'Initial water project implementation report.'),
(3, 4, '2026-03-31', 'Youth skills training progress report.');
```

## 6. Perform the Required Tasks

### Task 1: Create All Tables With Integrity Rules and CHECK Constraints

All six tables have been created above.

Examples:

```sql
-- Primary key
ProjectID INT AUTO_INCREMENT PRIMARY KEY

-- Foreign key
FOREIGN KEY (DonorID)
REFERENCES Donor(DonorID)

-- Budget validation
CHECK (Budget > 0)

-- Expense validation
CHECK (Cost > 0)

-- Date validation
CHECK (EndDate >= StartDate)
```

These constraints ensure that:

- Every project has a valid donor.
- Project budgets are positive.
- Expenses are positive.
- Project end dates cannot precede start dates.
- Every expense belongs to an existing project.

### Task 2: Ensure CASCADE DELETE Between Project and Expense, and Project and Report

The Expense table contains:

```sql
FOREIGN KEY (ProjectID)
REFERENCES Project(ProjectID)
ON DELETE CASCADE
```

The Report table contains:

```sql
FOREIGN KEY (ProjectID)
REFERENCES Project(ProjectID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM Project
WHERE ProjectID = 5;
```

The expenses, activities, and reports associated with Project 5 are automatically deleted.

**Warning:** Deleting a project also removes its dependent records. In a real NGO financial system, retaining audit history is usually preferable to deleting completed projects and their financial records.

### Task 3: Insert at Least Three Donors and Five Projects

The required sample data has already been inserted.

Verify:

```sql
SELECT * FROM Donor;

SELECT * FROM Project;
```

### Task 4: Retrieve All Projects and Their Total Expenses

```sql
SELECT
    p.ProjectID,
    p.Title,
    p.Budget,
    COALESCE(SUM(e.Cost), 0) AS TotalExpenses
FROM Project p
LEFT JOIN Expense e
    ON p.ProjectID = e.ProjectID
GROUP BY
    p.ProjectID,
    p.Title,
    p.Budget
ORDER BY TotalExpenses DESC;
```

**Explanation:**

- `LEFT JOIN` includes projects without expenses.
- `SUM()` calculates total project spending.
- `COALESCE()` replaces NULL with zero.
- `GROUP BY` produces one result per project.

### Task 5: Update Project Status After Final Report Submission

The assignment requires the project status to be updated after final report submission.

A simple solution is to update the project manually:

```sql
UPDATE Project
SET Status = 'Completed'
WHERE ProjectID = 1;
```

However, the system should not mark a project as completed after every report because projects can have multiple progress reports.

A more appropriate approach is to identify a final report explicitly. The original Report table does not have a report type, so add one:

```sql
ALTER TABLE Report
ADD ReportType ENUM(
    'Progress',
    'Final'
) DEFAULT 'Progress';
```

Create a trigger:

```sql
DELIMITER //

CREATE TRIGGER complete_project_after_final_report
AFTER INSERT ON Report
FOR EACH ROW
BEGIN
    IF NEW.ReportType = 'Final' THEN

        UPDATE Project
        SET Status = 'Completed'
        WHERE ProjectID = NEW.ProjectID;

    END IF;
END //

DELIMITER ;
```

Test:

```sql
INSERT INTO Report
(ProjectID, SubmittedBy, DateSubmitted, Summary, ReportType)
VALUES
(1, 1, CURRENT_DATE,
 'Final project completion report.',
 'Final');
```

Verify:

```sql
SELECT
    ProjectID,
    Title,
    Status
FROM Project
WHERE ProjectID = 1;
```

Expected result: the project's status becomes `Completed`.

### Task 6: Identify Donors Funding More Than One Project

```sql
SELECT
    d.DonorID,
    d.FullName,
    d.Organization,
    COUNT(p.ProjectID) AS TotalProjects,
    SUM(p.Budget) AS TotalAllocatedBudget
FROM Donor d
INNER JOIN Project p
    ON d.DonorID = p.DonorID
GROUP BY
    d.DonorID,
    d.FullName,
    d.Organization
HAVING COUNT(p.ProjectID) > 1;
```

**Explanation:**

- `GROUP BY` groups projects by donor.
- `COUNT()` counts projects supported by each donor.
- `HAVING` filters grouped results.
- `> 1` identifies donors supporting more than one project.

**Important examination distinction:**

- `WHERE` filters individual rows before grouping.
- `HAVING` filters grouped results after aggregation.

### Task 7: Create a View Showing Total Spending Per Project

```sql
CREATE VIEW ProjectSpending AS
SELECT
    p.ProjectID,
    p.Title,
    p.Budget,
    COALESCE(SUM(e.Cost), 0) AS TotalSpent,
    p.Budget - COALESCE(SUM(e.Cost), 0) AS RemainingBudget
FROM Project p
LEFT JOIN Expense e
    ON p.ProjectID = e.ProjectID
GROUP BY
    p.ProjectID,
    p.Title,
    p.Budget;
```

Retrieve the view:

```sql
SELECT *
FROM ProjectSpending
ORDER BY TotalSpent DESC;
```

**Explanation:** The view summarizes project budgets, total spending, and remaining budgets.

### Task 8: Implement a Trigger to Prevent Expenses Exceeding Project Budget

Create a BEFORE INSERT trigger:

```sql
DELIMITER //

CREATE TRIGGER prevent_project_budget_exceeded
BEFORE INSERT ON Expense
FOR EACH ROW
BEGIN
    DECLARE project_budget DECIMAL(15,2);
    DECLARE current_expenses DECIMAL(15,2);

    SELECT Budget
    INTO project_budget
    FROM Project
    WHERE ProjectID = NEW.ProjectID
    FOR UPDATE;

    SELECT COALESCE(SUM(Cost), 0)
    INTO current_expenses
    FROM Expense
    WHERE ProjectID = NEW.ProjectID;

    IF current_expenses + NEW.Cost > project_budget THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Expense rejected: project budget would be exceeded';

    END IF;
END //

DELIMITER ;
```

Test:

```sql
-- This should fail if the project does not have enough
-- remaining budget for the proposed expense.

INSERT INTO Expense
(ProjectID, Description, Cost, DateIncurred)
VALUES
(1, 'Additional project expenditure', 100000000, CURRENT_DATE);
```

**Explanation:**

1. The trigger runs before a new expense is inserted.
2. It retrieves the project's allocated budget.
3. It calculates the expenses already recorded.
4. It adds the proposed expense.
5. If the total exceeds the budget, the trigger rejects the insertion.

**Important:** This trigger covers INSERT operations. A complete implementation should also validate UPDATE operations on existing expenses. For high-concurrency financial systems, budget validation should be implemented with appropriate transaction and locking controls.

## 7. Additional Useful Queries

### Retrieve Projects With Their Donors

```sql
SELECT
    p.ProjectID,
    p.Title,
    d.FullName AS Donor,
    d.Organization,
    p.Budget,
    p.Status
FROM Project p
INNER JOIN Donor d
    ON p.DonorID = d.DonorID;
```

### Retrieve Staff Assigned to Each Project

```sql
SELECT
    p.Title AS Project,
    s.FullName AS StaffMember,
    s.Role,
    s.Contact
FROM Staff s
INNER JOIN Project p
    ON s.ProjectID = p.ProjectID
ORDER BY p.Title;
```

### Retrieve Projects That Have Exceeded 80% of Their Budgets

```sql
SELECT
    p.Title,
    p.Budget,
    SUM(e.Cost) AS TotalSpent,
    ROUND(
        (SUM(e.Cost) / p.Budget) * 100,
        2
    ) AS BudgetUsedPercentage
FROM Project p
INNER JOIN Expense e
    ON p.ProjectID = e.ProjectID
GROUP BY
    p.ProjectID,
    p.Title,
    p.Budget
HAVING (SUM(e.Cost) / p.Budget) * 100 >= 80;
```

### Retrieve Project Activities

```sql
SELECT
    p.Title AS Project,
    a.Title AS Activity,
    a.ScheduleDate,
    a.Status
FROM Activity a
INNER JOIN Project p
    ON a.ProjectID = p.ProjectID
ORDER BY a.ScheduleDate;
```

## 8. Examination Tips

1. `SUM()` calculates total expenses.
2. `COUNT()` counts projects.
3. `GROUP BY` groups records by donor or project.
4. `HAVING` filters aggregated results.
5. `COALESCE()` replaces NULL values.
6. `LEFT JOIN` includes projects with no expenses.
7. `CREATE VIEW` creates a reusable query.
8. `BEFORE INSERT` triggers execute before insertion.
9. `AFTER INSERT` triggers execute after insertion.
10. `SIGNAL SQLSTATE '45000'` raises a custom error.
11. `ON DELETE CASCADE` removes dependent records.
12. `CHECK` enforces data validation rules.

---

# STUDENT 18 – Courier Delivery and Logistics System

## 1. Case Study Overview

The Courier Delivery and Logistics System manages senders, receivers, delivery agents, packages, delivery routes, and payments.

Each package is assigned to a delivery agent who handles its delivery route, tracking, and payment.

The system helps a courier company:
- Register senders and receivers.
- Register delivery agents.
- Record package details.
- Assign packages to delivery agents.
- Manage delivery routes.
- Track package delivery status.
- Record payments.
- Identify the busiest delivery agents.
- Monitor deliveries by city.
- Prevent an agent from receiving more than five pending deliveries.

## 2. Database Tables and Relationships

### Tables

1. `Sender(SenderID, FullName, Address, Contact, City)`
2. `Receiver(ReceiverID, FullName, Address, City, Phone)`
3. `DeliveryAgent(AgentID, FullName, Region, Phone, VehicleNo)`
4. `Package(PackageID, SenderID, ReceiverID, Weight, Status, AgentID)`
5. `Route(RouteID, AgentID, StartPoint, EndPoint, DistanceKM)`
6. `Payment(PaymentID, PackageID, Amount, Method, PaymentDate)`

### Relationships

- Sender → Package: One-to-Many.
- Receiver → Package: One-to-Many.
- DeliveryAgent → Package: One-to-Many.
- Package → Payment: One-to-One.
- DeliveryAgent → Route: One-to-Many.

## 3. Create the Database

```sql
CREATE DATABASE CourierDB;

USE CourierDB;
```

## 4. Create the Tables

### Table 1: Sender

```sql
CREATE TABLE Sender (
    SenderID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Contact VARCHAR(30) NOT NULL UNIQUE,
    City VARCHAR(100) NOT NULL
);
```

### Table 2: Receiver

```sql
CREATE TABLE Receiver (
    ReceiverID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    City VARCHAR(100) NOT NULL,
    Phone VARCHAR(30) NOT NULL UNIQUE
);
```

### Table 3: DeliveryAgent

```sql
CREATE TABLE DeliveryAgent (
    AgentID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Region VARCHAR(100) NOT NULL,
    Phone VARCHAR(30) NOT NULL UNIQUE,
    VehicleNo VARCHAR(30) NOT NULL UNIQUE
);
```

### Table 4: Package

```sql
CREATE TABLE Package (
    PackageID INT AUTO_INCREMENT PRIMARY KEY,
    SenderID INT NOT NULL,
    ReceiverID INT NOT NULL,
    Weight DECIMAL(10,2) NOT NULL,
    Status ENUM(
        'Pending',
        'In Transit',
        'Delivered',
        'Cancelled'
    ) DEFAULT 'Pending',
    AgentID INT NOT NULL,

    CONSTRAINT fk_package_sender
        FOREIGN KEY (SenderID)
        REFERENCES Sender(SenderID),

    CONSTRAINT fk_package_receiver
        FOREIGN KEY (ReceiverID)
        REFERENCES Receiver(ReceiverID),

    CONSTRAINT fk_package_agent
        FOREIGN KEY (AgentID)
        REFERENCES DeliveryAgent(AgentID),

    CHECK (Weight > 0)
);
```

### Table 5: Route

```sql
CREATE TABLE Route (
    RouteID INT AUTO_INCREMENT PRIMARY KEY,
    AgentID INT NOT NULL,
    StartPoint VARCHAR(150) NOT NULL,
    EndPoint VARCHAR(150) NOT NULL,
    DistanceKM DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_route_agent
        FOREIGN KEY (AgentID)
        REFERENCES DeliveryAgent(AgentID),

    CHECK (DistanceKM > 0)
);
```

### Table 6: Payment

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    PackageID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    Method ENUM(
        'Cash',
        'Mobile Money',
        'Bank Transfer',
        'Card'
    ) NOT NULL,
    PaymentDate DATE NOT NULL,

    CONSTRAINT fk_payment_package
        FOREIGN KEY (PackageID)
        REFERENCES Package(PackageID)
        ON DELETE CASCADE,

    CHECK (Amount > 0)
);
```

**Explanation:**

- Sender stores package senders.
- Receiver stores package recipients.
- DeliveryAgent stores delivery personnel.
- Package records the shipment and its delivery status.
- Route stores delivery routes assigned to agents.
- Payment records package payments.
- `UNIQUE (PackageID)` enforces one payment record per package.
- `ON DELETE CASCADE` deletes a package's payment record when the package is deleted.

## 5. Insert Sample Data

### Insert Five Senders

```sql
INSERT INTO Sender
(FullName, Address, Contact, City)
VALUES
('Alice Johnson', 'KG 10 Avenue', '0788111001', 'Kigali'),
('Robert Smith', 'Town Centre', '0788111002', 'Musanze'),
('Mary Brown', 'Main Street', '0788111003', 'Huye'),
('Peter Wilson', 'Lake Road', '0788111004', 'Rubavu'),
('Grace Taylor', 'City Centre', '0788111005', 'Kigali');
```

### Insert Five Receivers

```sql
INSERT INTO Receiver
(FullName, Address, City, Phone)
VALUES
('John Doe', 'KN 5 Road', 'Kigali', '0788222001'),
('Sarah Clark', 'Town Centre', 'Musanze', '0788222002'),
('James Lewis', 'Main Street', 'Huye', '0788222003'),
('Linda Walker', 'Lake Road', 'Rubavu', '0788222004'),
('Michael Hall', 'City Centre', 'Kigali', '0788222005');
```

### Insert Five Delivery Agents

```sql
INSERT INTO DeliveryAgent
(FullName, Region, Phone, VehicleNo)
VALUES
('David Martin', 'Kigali', '0788333001', 'RAD101A'),
('Peter Brown', 'Musanze', '0788333002', 'RAD102A'),
('Grace Wilson', 'Huye', '0788333003', 'RAD103A'),
('Robert Taylor', 'Rubavu', '0788333004', 'RAD104A'),
('Mary Smith', 'Kigali', '0788333005', 'RAD105A');
```

### Insert Five Delivery Routes

```sql
INSERT INTO Route
(AgentID, StartPoint, EndPoint, DistanceKM)
VALUES
(1, 'Kigali', 'Musanze', 95),
(1, 'Kigali', 'Huye', 130),
(2, 'Musanze', 'Rubavu', 65),
(3, 'Huye', 'Kigali', 130),
(4, 'Rubavu', 'Musanze', 65);
```

### Insert Ten Packages

```sql
INSERT INTO Package
(SenderID, ReceiverID, Weight, Status, AgentID)
VALUES
(1, 1, 2.50, 'Delivered', 1),
(2, 2, 1.20, 'Delivered', 2),
(3, 3, 5.00, 'In Transit', 3),
(4, 4, 3.50, 'Pending', 4),
(5, 5, 2.00, 'Delivered', 1),
(1, 2, 1.50, 'Pending', 1),
(2, 3, 4.00, 'In Transit', 2),
(3, 4, 2.80, 'Pending', 3),
(4, 5, 1.00, 'Delivered', 4),
(5, 1, 6.00, 'Pending', 5);
```

### Insert Package Payments

```sql
INSERT INTO Payment
(PackageID, Amount, Method, PaymentDate)
VALUES
(1, 5000, 'Mobile Money', '2026-04-01'),
(2, 4000, 'Cash', '2026-04-02'),
(3, 8000, 'Bank Transfer', '2026-04-03'),
(4, 6000, 'Mobile Money', '2026-04-04'),
(5, 5000, 'Cash', '2026-04-05'),
(6, 4500, 'Mobile Money', '2026-04-06'),
(7, 7000, 'Bank Transfer', '2026-04-07'),
(8, 5500, 'Cash', '2026-04-08'),
(9, 4000, 'Mobile Money', '2026-04-09'),
(10, 9000, 'Card', '2026-04-10');
```

## 6. Perform the Required Tasks

### Task 1: Create All Tables With PK, FK, and CHECK Constraints

All six tables have been created above.

Examples:

```sql
-- Primary key
PackageID INT AUTO_INCREMENT PRIMARY KEY

-- Foreign key
FOREIGN KEY (SenderID)
REFERENCES Sender(SenderID)

-- Weight validation
CHECK (Weight > 0)

-- Payment validation
CHECK (Amount > 0)
```

### Task 2: Apply CASCADE DELETE From Package to Payment

This is implemented in the Payment table:

```sql
FOREIGN KEY (PackageID)
REFERENCES Package(PackageID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM Package
WHERE PackageID = 10;
```

The associated payment record is automatically deleted.

### Task 3: Insert Sample Records for Agents and Packages

The required sample records have already been inserted.

Verify:

```sql
SELECT * FROM DeliveryAgent;

SELECT * FROM Package;
```

### Task 4: Retrieve All Delivered Packages With Sender and Receiver Details

```sql
SELECT
    p.PackageID,
    s.FullName AS Sender,
    s.City AS SenderCity,
    r.FullName AS Receiver,
    r.City AS ReceiverCity,
    p.Weight,
    p.Status
FROM Package p
INNER JOIN Sender s
    ON p.SenderID = s.SenderID
INNER JOIN Receiver r
    ON p.ReceiverID = r.ReceiverID
WHERE p.Status = 'Delivered'
ORDER BY p.PackageID;
```

**Explanation:**

- `INNER JOIN` connects packages with sender and receiver records.
- `WHERE Status = 'Delivered'` filters completed deliveries.
- The query returns the package details and both parties involved.

### Task 5: Update Package Status to Delivered and Adjust Agent Performance Report

Update a package:

```sql
UPDATE Package
SET Status = 'Delivered'
WHERE PackageID = 3;
```

Generate an agent performance report:

```sql
SELECT
    da.AgentID,
    da.FullName,
    COUNT(p.PackageID) AS TotalAssigned,
    SUM(
        CASE
            WHEN p.Status = 'Delivered' THEN 1
            ELSE 0
        END
    ) AS TotalDelivered,
    SUM(
        CASE
            WHEN p.Status = 'Pending' THEN 1
            ELSE 0
        END
    ) AS PendingDeliveries,
    SUM(
        CASE
            WHEN p.Status = 'In Transit' THEN 1
            ELSE 0
        END
    ) AS InTransitDeliveries
FROM DeliveryAgent da
LEFT JOIN Package p
    ON da.AgentID = p.AgentID
GROUP BY
    da.AgentID,
    da.FullName
ORDER BY TotalDelivered DESC;
```

**Explanation:**

- `COUNT()` counts packages assigned to each agent.
- `SUM(CASE WHEN ...)` counts packages according to delivery status.
- `LEFT JOIN` includes agents who have not received any packages.
- `ORDER BY` ranks agents by completed deliveries.

### Task 6: Identify the Busiest Delivery Agent by Route Count

```sql
SELECT
    da.AgentID,
    da.FullName,
    COUNT(r.RouteID) AS TotalRoutes
FROM DeliveryAgent da
LEFT JOIN Route r
    ON da.AgentID = r.AgentID
GROUP BY
    da.AgentID,
    da.FullName
ORDER BY TotalRoutes DESC
LIMIT 1;
```

**Explanation:**

- `JOIN` connects delivery agents with their routes.
- `COUNT()` calculates the number of routes per agent.
- `ORDER BY DESC` places the agent with the highest route count first.
- `LIMIT 1` returns the busiest agent.

**Note:** The assignment defines busiest by route count, not by total packages delivered. These are different performance measures.

### Task 7: Create a View Showing Total Deliveries Per City

The receiver's city is used as the destination city.

```sql
CREATE VIEW DeliveriesPerCity AS
SELECT
    r.City,
    COUNT(p.PackageID) AS TotalPackages,
    SUM(
        CASE
            WHEN p.Status = 'Delivered' THEN 1
            ELSE 0
        END
    ) AS DeliveredPackages
FROM Receiver r
INNER JOIN Package p
    ON r.ReceiverID = p.ReceiverID
GROUP BY r.City;
```

Retrieve the view:

```sql
SELECT *
FROM DeliveriesPerCity
ORDER BY TotalPackages DESC;
```

**Explanation:** The view groups packages by receiver city and calculates the total packages and completed deliveries for each city.

### Task 8: Implement a Trigger to Block Assignment if an Agent Has More Than Five Pending Deliveries

Create a BEFORE INSERT trigger:

```sql
DELIMITER //

CREATE TRIGGER prevent_agent_overloading
BEFORE INSERT ON Package
FOR EACH ROW
BEGIN
    DECLARE pending_count INT;

    SELECT COUNT(*)
    INTO pending_count
    FROM Package
    WHERE AgentID = NEW.AgentID
      AND Status IN ('Pending', 'In Transit');

    IF pending_count >= 5
       AND NEW.Status IN ('Pending', 'In Transit') THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Assignment rejected: agent already has five active deliveries';

    END IF;
END //

DELIMITER ;
```

**Explanation:**

1. The trigger executes before inserting a package.
2. It counts packages already assigned to the selected agent.
3. It counts both Pending and In Transit packages as active deliveries.
4. If the agent already has five active deliveries, the new assignment is rejected.
5. `SIGNAL SQLSTATE '45000'` displays a custom error.

**Important:** The task says more than five pending deliveries. The trigger uses five active deliveries (`Pending` and `In Transit`) to avoid assigning an agent more work while existing deliveries are still underway. If your lecturer expects only the literal `Pending` status, replace:

```sql
AND Status IN ('Pending', 'In Transit')
```

with:

```sql
AND Status = 'Pending'
```

A production system should also validate package reassignment through a BEFORE UPDATE trigger.

## 7. Additional Useful Queries

### Retrieve All Packages With Agent Names

```sql
SELECT
    p.PackageID,
    p.Weight,
    p.Status,
    da.FullName AS DeliveryAgent,
    da.Region
FROM Package p
INNER JOIN DeliveryAgent da
    ON p.AgentID = da.AgentID;
```

### Calculate Total Payment Revenue

```sql
SELECT
    COUNT(PaymentID) AS TotalPayments,
    SUM(Amount) AS TotalRevenue
FROM Payment;
```

### Retrieve Pending Deliveries for Each Agent

```sql
SELECT
    da.FullName,
    p.PackageID,
    p.Weight,
    p.Status
FROM Package p
INNER JOIN DeliveryAgent da
    ON p.AgentID = da.AgentID
WHERE p.Status = 'Pending'
ORDER BY da.FullName;
```

### Retrieve Packages Delivered to a Specific City

```sql
SELECT
    p.PackageID,
    r.FullName AS Receiver,
    r.City,
    p.Status
FROM Package p
INNER JOIN Receiver r
    ON p.ReceiverID = r.ReceiverID
WHERE r.City = 'Kigali'
  AND p.Status = 'Delivered';
```

## 8. Examination Tips

1. `INNER JOIN` combines matching records from tables.
2. `LEFT JOIN` includes records without matching rows.
3. `COUNT()` counts records.
4. `SUM()` calculates totals.
5. `CASE WHEN` applies conditional logic.
6. `GROUP BY` groups records for aggregation.
7. `ORDER BY DESC` sorts from highest to lowest.
8. `LIMIT 1` returns one record.
9. `CREATE VIEW` creates a reusable query.
10. `BEFORE INSERT` triggers execute before insertion.
11. `SIGNAL SQLSTATE '45000'` raises a custom error.
12. `ON DELETE CASCADE` automatically removes dependent records.

---


# STUDENT 19 – Blood Bank and Donor Tracking System

## 1. Case Study Overview

The Blood Bank Database manages donors, donations, blood units, recipients, staff, and transfusion records. It ensures traceability of each blood unit from donor to recipient and manages screening and transfusion safety records.

### Tables and Relationships

1. Donor(DonorID, FullName, Gender, BloodGroup, Contact, City)
2. Donation(DonationID, DonorID, DateDonated, VolumeML, Tested, Status)
3. BloodUnit(UnitID, DonationID, Type, ExpiryDate, Availability)
4. Recipient(RecipientID, FullName, BloodGroup, Hospital, Contact)
5. Transfusion(TransfusionID, UnitID, RecipientID, DateTransfused, StaffID)
6. Staff(StaffID, FullName, Role, Department, Contact)

Relationships:

- Donor → Donation (1:N)
- Donation → BloodUnit (1:N)
- BloodUnit → Transfusion (1:N)
- Recipient → Transfusion (1:N)
- Staff → Transfusion (1:N)

## 2. Create the Database

```sql
CREATE DATABASE BloodBankDB;
USE BloodBankDB;
```

## 3. Create Tables

```sql
CREATE TABLE Donor (
    DonorID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    BloodGroup ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    City VARCHAR(80) NOT NULL
);

CREATE TABLE Donation (
    DonationID INT AUTO_INCREMENT PRIMARY KEY,
    DonorID INT NOT NULL,
    DateDonated DATE NOT NULL,
    VolumeML INT NOT NULL,
    Tested BOOLEAN NOT NULL DEFAULT FALSE,
    Status ENUM('Pending', 'Approved', 'Rejected') NOT NULL DEFAULT 'Pending',

    CONSTRAINT fk_donation_donor
        FOREIGN KEY (DonorID)
        REFERENCES Donor(DonorID),

    CONSTRAINT chk_donation_volume
        CHECK (VolumeML > 0)
);

CREATE TABLE BloodUnit (
    UnitID INT AUTO_INCREMENT PRIMARY KEY,
    DonationID INT NOT NULL,
    Type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    ExpiryDate DATE NOT NULL,
    Availability ENUM('Available', 'Transfused', 'Expired', 'Reserved')
        NOT NULL DEFAULT 'Available',

    CONSTRAINT fk_bloodunit_donation
        FOREIGN KEY (DonationID)
        REFERENCES Donation(DonationID)
        ON DELETE CASCADE
);

CREATE TABLE Recipient (
    RecipientID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    BloodGroup ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    Hospital VARCHAR(120) NOT NULL,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(80) NOT NULL,
    Department VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Transfusion (
    TransfusionID INT AUTO_INCREMENT PRIMARY KEY,
    UnitID INT NOT NULL,
    RecipientID INT NOT NULL,
    DateTransfused DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    StaffID INT NOT NULL,

    CONSTRAINT fk_transfusion_unit
        FOREIGN KEY (UnitID)
        REFERENCES BloodUnit(UnitID),

    CONSTRAINT fk_transfusion_recipient
        FOREIGN KEY (RecipientID)
        REFERENCES Recipient(RecipientID),

    CONSTRAINT fk_transfusion_staff
        FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
);
```

**Important design note:** The assignment specifies BloodUnit → Transfusion as 1:N. However, a physical blood unit should normally be transfused only once. The implementation below enforces that practical rule by preventing a second transfusion of the same unit.

## 4. Insert Sample Data

### Donors

```sql
INSERT INTO Donor (FullName, Gender, BloodGroup, Contact, City)
VALUES
('John Niyonzima', 'Male', 'A+', '0788000001', 'Kigali'),
('Alice Mukamana', 'Female', 'O+', '0788000002', 'Musanze'),
('Peter Habimana', 'Male', 'B+', '0788000003', 'Rubavu'),
('Grace Uwase', 'Female', 'AB+', '0788000004', 'Kigali'),
('David Nkurunziza', 'Male', 'O-', '0788000005', 'Huye'),
('Mary Ingabire', 'Female', 'A-', '0788000006', 'Kigali'),
('Samuel Bizimana', 'Male', 'B-', '0788000007', 'Musanze'),
('Diane Uwamahoro', 'Female', 'O+', '0788000008', 'Rubavu'),
('Eric Mugisha', 'Male', 'AB-', '0788000009', 'Kigali'),
('Claudine Nyirahabimana', 'Female', 'A+', '0788000010', 'Huye');
```

### Donations

```sql
INSERT INTO Donation
(DonorID, DateDonated, VolumeML, Tested, Status)
VALUES
(1, '2026-11-01', 450, TRUE, 'Approved'),
(2, '2026-11-02', 450, TRUE, 'Approved'),
(3, '2026-11-03', 450, TRUE, 'Approved'),
(4, '2026-11-04', 450, TRUE, 'Approved'),
(5, '2026-11-05', 450, TRUE, 'Approved'),
(6, '2026-11-06', 450, TRUE, 'Approved'),
(7, '2026-11-07', 450, TRUE, 'Approved'),
(8, '2026-11-08', 450, TRUE, 'Approved'),
(9, '2026-11-09', 450, TRUE, 'Approved'),
(10, '2026-11-10', 450, TRUE, 'Approved');
```

### Blood Units

```sql
INSERT INTO BloodUnit
(DonationID, Type, ExpiryDate, Availability)
VALUES
(1, 'A+', '2027-01-01', 'Available'),
(2, 'O+', '2027-01-02', 'Available'),
(3, 'B+', '2027-01-03', 'Available'),
(4, 'AB+', '2027-01-04', 'Available'),
(5, 'O-', '2027-01-05', 'Available'),
(6, 'A-', '2027-01-06', 'Available'),
(7, 'B-', '2027-01-07', 'Available'),
(8, 'O+', '2027-01-08', 'Available'),
(9, 'AB-', '2027-01-09', 'Available'),
(10, 'A+', '2027-01-10', 'Available');
```

### Recipients

```sql
INSERT INTO Recipient
(FullName, BloodGroup, Hospital, Contact)
VALUES
('Michael Rukundo', 'A+', 'King Faisal Hospital', '0788110001'),
('Sarah Mukamana', 'O+', 'CHUK', '0788110002'),
('James Nshimiyimana', 'B+', 'Ruhengeri Hospital', '0788110003'),
('Beatrice Uwera', 'AB+', 'King Faisal Hospital', '0788110004'),
('Joseph Mugenzi', 'O-', 'CHUK', '0788110005');
```

### Staff

```sql
INSERT INTO Staff
(FullName, Role, Department, Contact)
VALUES
('Dr. Emmanuel Karemera', 'Blood Bank Officer', 'Blood Bank', '0788220001'),
('Alice Nyiransabimana', 'Laboratory Technician', 'Laboratory', '0788220002'),
('David Ndayisenga', 'Transfusion Officer', 'Clinical Services', '0788220003');
```

### Transfusions

```sql
INSERT INTO Transfusion
(UnitID, RecipientID, DateTransfused, StaffID)
VALUES
(1, 1, '2026-11-12 09:00:00', 1),
(2, 2, '2026-11-12 10:00:00', 2),
(3, 3, '2026-11-13 11:00:00', 1),
(4, 4, '2026-11-14 12:00:00', 3);
```

## 5. Perform the Required Tasks

### Task 1: Define tables with data validation constraints

The six tables above use:

- PRIMARY KEY to uniquely identify each record.
- FOREIGN KEY to enforce relationships.
- NOT NULL to prevent missing required information.
- ENUM to restrict values to approved categories.
- CHECK to validate donation volume.
- ON DELETE CASCADE to remove blood units when their parent donation is deleted.

### Task 2: Enforce CASCADE DELETE between Donation and BloodUnit

This is already implemented in the BloodUnit table:

```sql
FOREIGN KEY (DonationID)
REFERENCES Donation(DonationID)
ON DELETE CASCADE
```

Example:

```sql
DELETE FROM Donation
WHERE DonationID = 10;
```

The blood unit associated with DonationID 10 is automatically deleted.

### Task 3: Insert at least 10 donors and 10 blood units

The sample data above inserts:

- 10 donors.
- 10 donations.
- 10 blood units.
- 5 recipients.
- 3 staff members.
- 4 transfusion records.

Verify:

```sql
SELECT COUNT(*) AS TotalDonors FROM Donor;

SELECT COUNT(*) AS TotalBloodUnits FROM BloodUnit;
```

### Task 4: Retrieve total available blood per group

```sql
SELECT
    Type AS BloodGroup,
    COUNT(*) AS AvailableUnits
FROM BloodUnit
WHERE Availability = 'Available'
  AND ExpiryDate >= CURDATE()
GROUP BY Type
ORDER BY Type;
```

This query groups blood units according to blood group and counts the units currently available and not expired.

If the system records different unit volumes, a volume-based total can be calculated by joining Donation:

```sql
SELECT
    bu.Type AS BloodGroup,
    SUM(d.VolumeML) AS TotalAvailableVolumeML
FROM BloodUnit bu
JOIN Donation d
    ON bu.DonationID = d.DonationID
WHERE bu.Availability = 'Available'
  AND bu.ExpiryDate >= CURDATE()
  AND d.Tested = TRUE
  AND d.Status = 'Approved'
GROUP BY bu.Type;
```

### Task 5: Update unit status after transfusion

Create a trigger that automatically marks a unit as transfused after a transfusion record is inserted.

```sql
DELIMITER //

CREATE TRIGGER trg_update_bloodunit_after_transfusion
AFTER INSERT ON Transfusion
FOR EACH ROW
BEGIN
    UPDATE BloodUnit
    SET Availability = 'Transfused'
    WHERE UnitID = NEW.UnitID;
END //

DELIMITER ;
```

Test:

```sql
SELECT UnitID, Availability
FROM BloodUnit;
```

The unit used in a transfusion should now have the status `Transfused`.

### Task 6: Identify staff who performed the most transfusions

```sql
SELECT
    s.StaffID,
    s.FullName,
    s.Role,
    COUNT(t.TransfusionID) AS TotalTransfusions
FROM Staff s
JOIN Transfusion t
    ON s.StaffID = t.StaffID
GROUP BY s.StaffID, s.FullName, s.Role
ORDER BY TotalTransfusions DESC
LIMIT 1;
```

This identifies the staff member with the highest number of recorded transfusions.

### Task 7: Create a view summarizing transfusions by hospital

```sql
CREATE VIEW HospitalTransfusionSummary AS
SELECT
    r.Hospital,
    COUNT(t.TransfusionID) AS TotalTransfusions,
    COUNT(DISTINCT r.RecipientID) AS TotalRecipients
FROM Recipient r
LEFT JOIN Transfusion t
    ON r.RecipientID = t.RecipientID
GROUP BY r.Hospital;
```

Retrieve the report:

```sql
SELECT *
FROM HospitalTransfusionSummary;
```

### Task 8: Implement automatic marking of expired blood units

A MySQL trigger cannot execute merely because the calendar date changes. Triggers execute in response to database events such as INSERT, UPDATE, and DELETE.

The correct mechanism for automatic date-based updates is a scheduled MySQL event.

First, enable the event scheduler:

```sql
SET GLOBAL event_scheduler = ON;
```

Then create the scheduled event:

```sql
CREATE EVENT evt_mark_expired_blood_units
ON SCHEDULE EVERY 1 DAY
DO
    UPDATE BloodUnit
    SET Availability = 'Expired'
    WHERE ExpiryDate < CURDATE()
      AND Availability = 'Available';
```

This checks blood units daily and marks expired available units as `Expired`.

To verify:

```sql
SELECT *
FROM BloodUnit
WHERE Availability = 'Expired';
```

**Additional safety trigger:** Prevent transfusion of an expired, unavailable, or unapproved blood unit.

```sql
DELIMITER //

CREATE TRIGGER trg_validate_blood_transfusion
BEFORE INSERT ON Transfusion
FOR EACH ROW
BEGIN
    DECLARE unit_status VARCHAR(20);
    DECLARE expiry_date DATE;
    DECLARE tested_status BOOLEAN;
    DECLARE donation_status VARCHAR(20);

    SELECT
        bu.Availability,
        bu.ExpiryDate,
        d.Tested,
        d.Status
    INTO
        unit_status,
        expiry_date,
        tested_status,
        donation_status
    FROM BloodUnit bu
    JOIN Donation d
        ON bu.DonationID = d.DonationID
    WHERE bu.UnitID = NEW.UnitID;

    IF unit_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Blood unit is not available';
    END IF;

    IF expiry_date < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Blood unit has expired';
    END IF;

    IF tested_status = FALSE OR donation_status <> 'Approved' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Blood unit has not passed screening';
    END IF;
END //

DELIMITER ;
```

This validation is important because a blood unit should not be transfused simply because its database status says `Available`.

## 6. Important Examination Notes

- A primary key uniquely identifies a record.
- A foreign key connects related tables.
- CASCADE DELETE automatically deletes dependent records.
- GROUP BY groups records for aggregate calculations.
- COUNT() counts records.
- SUM() calculates totals.
- JOIN combines related tables.
- A VIEW stores a reusable query definition.
- A TRIGGER executes automatically in response to a database event.
- A scheduled EVENT executes according to a defined time schedule.

**Important distinction:** An ordinary trigger cannot automatically detect that a blood unit has expired overnight. A scheduled event is the appropriate MySQL mechanism.

---

# STUDENT 20 – Logistics Fleet and Maintenance Monitoring System

## 1. Case Study Overview

The Logistics Fleet System manages vehicles, drivers, routes, cargo shipments, maintenance activities, and payments. It supports delivery tracking, vehicle health monitoring, and driver performance reporting.

### Tables and Relationships

1. Vehicle(VehicleID, Model, PlateNo, Type, Status, Capacity)
2. Driver(DriverID, FullName, LicenseNo, Contact, ExperienceYears)
3. Route(RouteID, StartLocation, EndLocation, DistanceKM, Type)
4. Shipment(ShipmentID, VehicleID, DriverID, RouteID, StartDate, EndDate, Status)
5. Maintenance(MaintenanceID, VehicleID, Date, Cost, Description)
6. Payment(PaymentID, ShipmentID, Amount, Method, PaymentDate)

Relationships:

- Vehicle → Shipment (1:N)
- Driver → Shipment (1:N)
- Route → Shipment (1:N)
- Vehicle → Maintenance (1:N)
- Shipment → Payment (1:1)

## 2. Create the Database

```sql
CREATE DATABASE LogisticsFleetDB;
USE LogisticsFleetDB;
```

## 3. Create Tables

The supplied Maintenance table has only one date field. To represent vehicle downtime accurately, this implementation adds MaintenanceEndDate and MaintenanceStatus.

```sql
CREATE TABLE Vehicle (
    VehicleID INT AUTO_INCREMENT PRIMARY KEY,
    Model VARCHAR(100) NOT NULL,
    PlateNo VARCHAR(20) NOT NULL UNIQUE,
    Type ENUM('Truck', 'Van', 'Motorcycle', 'Pickup') NOT NULL,
    Status ENUM('Available', 'In Use', 'Under Maintenance')
        NOT NULL DEFAULT 'Available',
    Capacity DECIMAL(10,2) NOT NULL,

    CONSTRAINT chk_vehicle_capacity
        CHECK (Capacity > 0)
);

CREATE TABLE Driver (
    DriverID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    LicenseNo VARCHAR(50) NOT NULL UNIQUE,
    Contact VARCHAR(20) NOT NULL,
    ExperienceYears INT NOT NULL,

    CONSTRAINT chk_driver_experience
        CHECK (ExperienceYears >= 0)
);

CREATE TABLE Route (
    RouteID INT AUTO_INCREMENT PRIMARY KEY,
    StartLocation VARCHAR(100) NOT NULL,
    EndLocation VARCHAR(100) NOT NULL,
    DistanceKM DECIMAL(10,2) NOT NULL,
    Type ENUM('Local', 'Regional', 'International') NOT NULL,

    CONSTRAINT chk_route_distance
        CHECK (DistanceKM > 0)
);

CREATE TABLE Shipment (
    ShipmentID INT AUTO_INCREMENT PRIMARY KEY,
    VehicleID INT NOT NULL,
    DriverID INT NOT NULL,
    RouteID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    Status ENUM('Pending', 'In Transit', 'Completed', 'Cancelled')
        NOT NULL DEFAULT 'Pending',

    CONSTRAINT fk_shipment_vehicle
        FOREIGN KEY (VehicleID)
        REFERENCES Vehicle(VehicleID),

    CONSTRAINT fk_shipment_driver
        FOREIGN KEY (DriverID)
        REFERENCES Driver(DriverID),

    CONSTRAINT fk_shipment_route
        FOREIGN KEY (RouteID)
        REFERENCES Route(RouteID),

    CONSTRAINT chk_shipment_dates
        CHECK (EndDate IS NULL OR EndDate >= StartDate)
);

CREATE TABLE Maintenance (
    MaintenanceID INT AUTO_INCREMENT PRIMARY KEY,
    VehicleID INT NOT NULL,
    Date DATE NOT NULL,
    MaintenanceEndDate DATE,
    Cost DECIMAL(12,2) NOT NULL,
    Description VARCHAR(255) NOT NULL,
    MaintenanceStatus ENUM('Scheduled', 'In Progress', 'Completed')
        NOT NULL DEFAULT 'Scheduled',

    CONSTRAINT fk_maintenance_vehicle
        FOREIGN KEY (VehicleID)
        REFERENCES Vehicle(VehicleID)
        ON DELETE CASCADE,

    CONSTRAINT chk_maintenance_cost
        CHECK (Cost >= 0),

    CONSTRAINT chk_maintenance_dates
        CHECK (
            MaintenanceEndDate IS NULL
            OR MaintenanceEndDate >= Date
        )
);

CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    ShipmentID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    Method ENUM('Cash', 'Bank Transfer', 'Mobile Money', 'Card') NOT NULL,
    PaymentDate DATE NOT NULL,

    CONSTRAINT fk_payment_shipment
        FOREIGN KEY (ShipmentID)
        REFERENCES Shipment(ShipmentID),

    CONSTRAINT chk_payment_amount
        CHECK (Amount >= 0)
);
```

## 4. Insert Sample Data

### Vehicles

```sql
INSERT INTO Vehicle
(Model, PlateNo, Type, Status, Capacity)
VALUES
('Isuzu FSR', 'RAA101A', 'Truck', 'Available', 5000),
('Toyota Hiace', 'RAB202B', 'Van', 'Available', 1500),
('Yamaha Cargo', 'RAC303C', 'Motorcycle', 'Available', 200),
('Mitsubishi Canter', 'RAD404D', 'Truck', 'Available', 4000),
('Toyota Hilux', 'RAE505E', 'Pickup', 'Available', 1200);
```

### Drivers

```sql
INSERT INTO Driver
(FullName, LicenseNo, Contact, ExperienceYears)
VALUES
('Jean Claude Niyonzima', 'DL1001', '0788330001', 8),
('Eric Habimana', 'DL1002', '0788330002', 5),
('Patrick Mugisha', 'DL1003', '0788330003', 10);
```

### Routes

```sql
INSERT INTO Route
(StartLocation, EndLocation, DistanceKM, Type)
VALUES
('Kigali', 'Musanze', 95, 'Regional'),
('Kigali', 'Rubavu', 157, 'Regional'),
('Kigali', 'Huye', 135, 'Regional'),
('Musanze', 'Rubavu', 65, 'Local'),
('Kigali', 'Rwamagana', 50, 'Local');
```

### Shipments

```sql
INSERT INTO Shipment
(VehicleID, DriverID, RouteID, StartDate, EndDate, Status)
VALUES
(1, 1, 1, '2026-11-01', '2026-11-02', 'Completed'),
(2, 2, 2, '2026-11-03', '2026-11-04', 'Completed'),
(3, 3, 3, '2026-11-05', '2026-11-05', 'Completed'),
(4, 1, 4, '2026-11-06', '2026-11-07', 'Completed'),
(5, 2, 5, '2026-11-08', NULL, 'In Transit');
```

### Maintenance

```sql
INSERT INTO Maintenance
(VehicleID, Date, MaintenanceEndDate, Cost, Description, MaintenanceStatus)
VALUES
(1, '2026-11-10', '2026-11-12', 150000, 'Engine servicing', 'Completed'),
(2, '2026-11-11', '2026-11-13', 80000, 'Brake repair', 'Completed'),
(3, '2026-11-12', '2026-11-12', 30000, 'Tyre replacement', 'Completed'),
(4, '2026-11-14', NULL, 200000, 'Engine inspection', 'In Progress');
```

### Payments

```sql
INSERT INTO Payment
(ShipmentID, Amount, Method, PaymentDate)
VALUES
(1, 250000, 'Bank Transfer', '2026-11-02'),
(2, 180000, 'Mobile Money', '2026-11-04'),
(3, 100000, 'Cash', '2026-11-05'),
(4, 150000, 'Bank Transfer', '2026-11-07');
```

## 5. Perform the Required Tasks

### Task 1: Create tables with foreign key and CHECK constraints

The schema includes:

- PRIMARY KEY for unique identification.
- FOREIGN KEY for relationships.
- UNIQUE for vehicle registration and driver license numbers.
- NOT NULL for required fields.
- CHECK for positive capacity, distance, and non-negative costs.
- ENUM for controlled status and category values.

### Task 2: Apply CASCADE DELETE for Vehicle → Maintenance

This relationship is implemented in the Maintenance table:

```sql
FOREIGN KEY (VehicleID)
REFERENCES Vehicle(VehicleID)
ON DELETE CASCADE
```

Example:

```sql
DELETE FROM Vehicle
WHERE VehicleID = 5;
```

The maintenance records belonging to VehicleID 5 are automatically deleted.

**Note:** Cascading deletion of maintenance history may be undesirable in a real fleet-management system because maintenance records are important audit evidence. The assignment specifically requests CASCADE DELETE, so it is implemented here.

### Task 3: Insert at least 5 vehicles and 3 drivers

The sample data contains exactly:

- 5 vehicles.
- 3 drivers.
- 5 routes.
- 5 shipments.
- 4 maintenance records.
- 4 payments.

Verify:

```sql
SELECT COUNT(*) AS TotalVehicles FROM Vehicle;

SELECT COUNT(*) AS TotalDrivers FROM Driver;
```

### Task 4: Retrieve total revenue per vehicle type

```sql
SELECT
    v.Type AS VehicleType,
    SUM(p.Amount) AS TotalRevenue
FROM Vehicle v
JOIN Shipment s
    ON v.VehicleID = s.VehicleID
JOIN Payment p
    ON s.ShipmentID = p.ShipmentID
GROUP BY v.Type
ORDER BY TotalRevenue DESC;
```

This query joins vehicles, shipments, and payments to calculate revenue generated by each vehicle type.

### Task 5: Update maintenance cost and observe vehicle downtime

First, update a maintenance cost:

```sql
UPDATE Maintenance
SET Cost = 175000
WHERE MaintenanceID = 1;
```

Calculate the downtime for completed maintenance records:

```sql
SELECT
    v.VehicleID,
    v.Model,
    v.PlateNo,
    m.Description,
    m.Date AS MaintenanceStart,
    m.MaintenanceEndDate,
    DATEDIFF(m.MaintenanceEndDate, m.Date) + 1 AS DowntimeDays,
    m.Cost
FROM Vehicle v
JOIN Maintenance m
    ON v.VehicleID = m.VehicleID
WHERE m.MaintenanceStatus = 'Completed';
```

The `DATEDIFF()` function calculates the difference between two dates. Adding 1 counts both the starting and ending dates as maintenance days.

To identify vehicles currently undergoing maintenance:

```sql
SELECT
    v.VehicleID,
    v.Model,
    v.PlateNo,
    m.Description,
    m.Date AS MaintenanceStart
FROM Vehicle v
JOIN Maintenance m
    ON v.VehicleID = m.VehicleID
WHERE m.MaintenanceStatus = 'In Progress';
```

### Task 6: Identify the most efficient driver by completed shipments

```sql
SELECT
    d.DriverID,
    d.FullName,
    COUNT(s.ShipmentID) AS CompletedShipments
FROM Driver d
JOIN Shipment s
    ON d.DriverID = s.DriverID
WHERE s.Status = 'Completed'
GROUP BY d.DriverID, d.FullName
ORDER BY CompletedShipments DESC
LIMIT 1;
```

This query identifies the driver with the highest number of completed shipments.

**Interpretation:** The assignment uses completed shipment count as the measure of driver efficiency. In an actual fleet system, efficiency could also consider delivery time, distance, fuel consumption, and delivery success rate.

### Task 7: Create a view summarizing cost and income balance per vehicle

```sql
CREATE VIEW VehicleFinancialSummary AS
SELECT
    v.VehicleID,
    v.Model,
    v.PlateNo,
    v.Type,

    COALESCE((
        SELECT SUM(p.Amount)
        FROM Shipment s
        JOIN Payment p
            ON s.ShipmentID = p.ShipmentID
        WHERE s.VehicleID = v.VehicleID
    ), 0) AS TotalIncome,

    COALESCE((
        SELECT SUM(m.Cost)
        FROM Maintenance m
        WHERE m.VehicleID = v.VehicleID
    ), 0) AS TotalMaintenanceCost,

    COALESCE((
        SELECT SUM(p.Amount)
        FROM Shipment s
        JOIN Payment p
            ON s.ShipmentID = p.ShipmentID
        WHERE s.VehicleID = v.VehicleID
    ), 0)
    -
    COALESCE((
        SELECT SUM(m.Cost)
        FROM Maintenance m
        WHERE m.VehicleID = v.VehicleID
    ), 0) AS NetBalance

FROM Vehicle v;
```

Retrieve the financial report:

```sql
SELECT *
FROM VehicleFinancialSummary
ORDER BY NetBalance DESC;
```

The view calculates:

**Net Balance = Total Income − Total Maintenance Cost**

The use of `COALESCE()` ensures that vehicles without payments or maintenance expenses return zero instead of NULL.

### Task 8: Implement a trigger that marks vehicles unavailable during maintenance

The trigger below marks a vehicle as `Under Maintenance` when a maintenance activity starts.

```sql
DELIMITER //

CREATE TRIGGER trg_vehicle_under_maintenance
AFTER INSERT ON Maintenance
FOR EACH ROW
BEGIN
    IF NEW.MaintenanceStatus = 'In Progress' THEN
        UPDATE Vehicle
        SET Status = 'Under Maintenance'
        WHERE VehicleID = NEW.VehicleID;
    END IF;
END //

DELIMITER ;
```

A second trigger restores the vehicle's availability when maintenance is completed, provided no other maintenance activity remains in progress.

```sql
DELIMITER //

CREATE TRIGGER trg_vehicle_maintenance_completed
AFTER UPDATE ON Maintenance
FOR EACH ROW
BEGIN
    IF NEW.MaintenanceStatus = 'Completed' THEN

        IF NOT EXISTS (
            SELECT 1
            FROM Maintenance
            WHERE VehicleID = NEW.VehicleID
              AND MaintenanceStatus = 'In Progress'
              AND MaintenanceID <> NEW.MaintenanceID
        ) THEN
            UPDATE Vehicle
            SET Status = 'Available'
            WHERE VehicleID = NEW.VehicleID;
        END IF;

    END IF;
END //

DELIMITER ;
```

Test the trigger:

```sql
INSERT INTO Maintenance
(VehicleID, Date, MaintenanceEndDate, Cost, Description, MaintenanceStatus)
VALUES
(5, CURDATE(), NULL, 50000, 'Routine inspection', 'In Progress');
```

Check the vehicle:

```sql
SELECT VehicleID, Model, Status
FROM Vehicle
WHERE VehicleID = 5;
```

The vehicle should now show `Under Maintenance`.

Complete the maintenance:

```sql
UPDATE Maintenance
SET MaintenanceStatus = 'Completed',
    MaintenanceEndDate = CURDATE()
WHERE VehicleID = 5
  AND MaintenanceStatus = 'In Progress';
```

Check the vehicle status again:

```sql
SELECT VehicleID, Model, Status
FROM Vehicle
WHERE VehicleID = 5;
```

The vehicle should return to `Available` if no other maintenance activity is in progress.

## 6. Important Examination Notes

- `SUM()` calculates total revenue or costs.
- `COUNT()` counts completed shipments.
- `JOIN` combines information from related tables.
- `GROUP BY` groups results by vehicle type or driver.
- `DATEDIFF()` calculates the difference between dates.
- `COALESCE()` replaces NULL with a specified value.
- A VIEW stores a reusable query definition.
- An AFTER INSERT trigger runs after a new maintenance record is inserted.
- An AFTER UPDATE trigger runs after an existing maintenance record is changed.
- ON DELETE CASCADE removes dependent records when the referenced parent record is deleted.

**Important design distinction:** The original Maintenance table only provides one date. A start date and end date are necessary to calculate downtime accurately. The added `MaintenanceEndDate` and `MaintenanceStatus` fields make the requested functionality possible.

---


# STUDENT 21 – Manufacturing Production Control and Quality Assurance System

## 1. Case Study Overview

The Manufacturing Production Control System manages the production process, including raw materials, suppliers, machines, production orders, finished products, and quality inspections.

It enables managers to trace products from raw material inputs through production and final inspection.

### Tables and Relationships

1. Supplier(SupplierID, Name, Contact, Address, Rating)
2. RawMaterial(MaterialID, SupplierID, MaterialName, UnitCost, StockLevel, Status)
3. Machine(MachineID, Model, Type, Status, Location)
4. ProductionOrder(OrderID, MaterialID, MachineID, StartDate, EndDate, QuantityProduced)
5. Product(ProductID, OrderID, ProductName, BatchNo, UnitPrice, StockQuantity)
6. QualityCheck(CheckID, ProductID, Inspector, DateChecked, Result, Remarks)

Relationships:

- Supplier → RawMaterial (1:N)
- RawMaterial → ProductionOrder (1:N)
- Machine → ProductionOrder (1:N)
- ProductionOrder → Product (1:N)
- Product → QualityCheck (1:N)

## 2. Create the Database

```sql
CREATE DATABASE ManufacturingDB;
USE ManufacturingDB;
```

## 3. Create Tables

The original RawMaterial table does not specify a minimum stock threshold. An additional `ReorderLevel` field is required to determine when stock becomes low.

```sql
CREATE TABLE Supplier (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(120) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Rating DECIMAL(3,2) NOT NULL,

    CONSTRAINT chk_supplier_rating
        CHECK (Rating BETWEEN 0 AND 5)
);

CREATE TABLE RawMaterial (
    MaterialID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierID INT NOT NULL,
    MaterialName VARCHAR(120) NOT NULL,
    UnitCost DECIMAL(12,2) NOT NULL,
    StockLevel INT NOT NULL,
    ReorderLevel INT NOT NULL DEFAULT 10,
    Status ENUM('Available', 'Low', 'Out of Stock')
        NOT NULL DEFAULT 'Available',

    CONSTRAINT fk_material_supplier
        FOREIGN KEY (SupplierID)
        REFERENCES Supplier(SupplierID),

    CONSTRAINT chk_material_cost
        CHECK (UnitCost >= 0),

    CONSTRAINT chk_material_stock
        CHECK (StockLevel >= 0),

    CONSTRAINT chk_material_reorder
        CHECK (ReorderLevel >= 0)
);

CREATE TABLE Machine (
    MachineID INT AUTO_INCREMENT PRIMARY KEY,
    Model VARCHAR(100) NOT NULL,
    Type VARCHAR(80) NOT NULL,
    Status ENUM('Available', 'In Use', 'Under Maintenance')
        NOT NULL DEFAULT 'Available',
    Location VARCHAR(100) NOT NULL
);

CREATE TABLE ProductionOrder (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    MaterialID INT NOT NULL,
    MachineID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    QuantityProduced INT NOT NULL,

    CONSTRAINT fk_order_material
        FOREIGN KEY (MaterialID)
        REFERENCES RawMaterial(MaterialID),

    CONSTRAINT fk_order_machine
        FOREIGN KEY (MachineID)
        REFERENCES Machine(MachineID),

    CONSTRAINT chk_production_quantity
        CHECK (QuantityProduced > 0),

    CONSTRAINT chk_production_dates
        CHECK (EndDate IS NULL OR EndDate >= StartDate)
);

CREATE TABLE Product (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductName VARCHAR(120) NOT NULL,
    BatchNo VARCHAR(50) NOT NULL UNIQUE,
    UnitPrice DECIMAL(12,2) NOT NULL,
    StockQuantity INT NOT NULL DEFAULT 0,

    CONSTRAINT fk_product_order
        FOREIGN KEY (OrderID)
        REFERENCES ProductionOrder(OrderID)
        ON DELETE CASCADE,

    CONSTRAINT chk_product_price
        CHECK (UnitPrice >= 0),

    CONSTRAINT chk_product_stock
        CHECK (StockQuantity >= 0)
);

CREATE TABLE QualityCheck (
    CheckID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT NOT NULL,
    Inspector VARCHAR(100) NOT NULL,
    DateChecked DATE NOT NULL,
    Result ENUM('Passed', 'Failed', 'Pending') NOT NULL,
    Remarks TEXT,

    CONSTRAINT fk_quality_product
        FOREIGN KEY (ProductID)
        REFERENCES Product(ProductID)
        ON DELETE CASCADE
);
```

## 4. Insert Sample Data

### Suppliers

```sql
INSERT INTO Supplier (Name, Contact, Address, Rating)
VALUES
('Rwanda Steel Ltd', '0788001001', 'Kigali', 4.50),
('Musanze Raw Materials', '0788001002', 'Musanze', 4.20),
('East Africa Industrial Supply', '0788001003', 'Rubavu', 4.70);
```

### Machines

```sql
INSERT INTO Machine (Model, Type, Status, Location)
VALUES
('CNC-100', 'Cutting Machine', 'Available', 'Factory A'),
('MILL-200', 'Milling Machine', 'Available', 'Factory A'),
('PRESS-300', 'Hydraulic Press', 'Available', 'Factory B'),
('LATHE-400', 'Lathe Machine', 'Available', 'Factory B');
```

### Raw Materials

```sql
INSERT INTO RawMaterial
(SupplierID, MaterialName, UnitCost, StockLevel, ReorderLevel, Status)
VALUES
(1, 'Steel Sheets', 25000, 100, 20, 'Available'),
(1, 'Steel Rods', 18000, 15, 20, 'Low'),
(2, 'Aluminium Sheets', 30000, 80, 15, 'Available'),
(2, 'Copper Wire', 12000, 5, 10, 'Low'),
(3, 'Industrial Bolts', 500, 200, 30, 'Available');
```

### Production Orders

```sql
INSERT INTO ProductionOrder
(MaterialID, MachineID, StartDate, EndDate, QuantityProduced)
VALUES
(1, 1, '2026-11-01', '2026-11-02', 100),
(2, 2, '2026-11-03', '2026-11-04', 80),
(3, 3, '2026-11-05', '2026-11-06', 120),
(4, 4, '2026-11-07', '2026-11-08', 60),
(5, 1, '2026-11-09', '2026-11-10', 150);
```

### Products

```sql
INSERT INTO Product
(OrderID, ProductName, BatchNo, UnitPrice, StockQuantity)
VALUES
(1, 'Steel Brackets', 'BATCH-001', 5000, 100),
(2, 'Steel Frames', 'BATCH-002', 8500, 80),
(3, 'Aluminium Panels', 'BATCH-003', 7000, 120),
(4, 'Copper Connectors', 'BATCH-004', 2500, 60),
(5, 'Industrial Fasteners', 'BATCH-005', 1000, 150);
```

### Quality Checks

```sql
INSERT INTO QualityCheck
(ProductID, Inspector, DateChecked, Result, Remarks)
VALUES
(1, 'John Peter', '2026-11-03', 'Passed', 'Meets required dimensions'),
(2, 'Alice Uwase', '2026-11-05', 'Failed', 'Surface defects detected'),
(3, 'John Peter', '2026-11-07', 'Passed', 'Quality standards met'),
(4, 'David Mugisha', '2026-11-09', 'Failed', 'Material strength below standard'),
(5, 'Alice Uwase', '2026-11-11', 'Passed', 'Approved for distribution');
```

## 5. Perform the Required Tasks

### Task 1: Create the schema with PK, FK, NOT NULL, and CHECK constraints

The schema above implements:

- PRIMARY KEY for unique identification.
- FOREIGN KEY for relationships.
- NOT NULL for mandatory fields.
- CHECK for supplier rating, material cost, stock, production quantity, and product price.
- UNIQUE for product batch numbers.
- ENUM for controlled status and quality-result values.

### Task 2: Apply CASCADE DELETE between ProductionOrder → Product and Product → QualityCheck

Both relationships already use `ON DELETE CASCADE`.

Example:

```sql
DELETE FROM ProductionOrder
WHERE OrderID = 5;
```

The products linked to ProductionOrder 5 are deleted automatically. Their quality inspection records are also deleted because Product → QualityCheck uses CASCADE DELETE.

### Task 3: Insert sample data for suppliers, machines, and materials

The sample data contains:

- 3 suppliers.
- 4 machines.
- 5 raw materials.
- 5 production orders.
- 5 products.
- 5 quality inspection records.

Verify:

```sql
SELECT COUNT(*) AS TotalSuppliers FROM Supplier;

SELECT COUNT(*) AS TotalMachines FROM Machine;

SELECT COUNT(*) AS TotalMaterials FROM RawMaterial;
```

### Task 4: Retrieve all production orders and their quality inspection outcomes

```sql
SELECT
    po.OrderID,
    po.StartDate,
    po.EndDate,
    po.QuantityProduced,

    rm.MaterialName,

    m.Model AS MachineModel,

    p.ProductID,
    p.ProductName,
    p.BatchNo,

    qc.Inspector,
    qc.DateChecked,
    qc.Result,
    qc.Remarks

FROM ProductionOrder po

JOIN RawMaterial rm
    ON po.MaterialID = rm.MaterialID

JOIN Machine m
    ON po.MachineID = m.MachineID

LEFT JOIN Product p
    ON po.OrderID = p.OrderID

LEFT JOIN QualityCheck qc
    ON p.ProductID = qc.ProductID

ORDER BY po.OrderID;
```

This query connects production orders with their raw materials, machines, finished products, and inspection outcomes.

`LEFT JOIN` is used for products and quality checks so that production orders without inspection records are still displayed.

### Task 5: Update a product batch result after quality reinspection

For example, suppose batch `BATCH-002` was reinspected and passed.

```sql
INSERT INTO QualityCheck
(ProductID, Inspector, DateChecked, Result, Remarks)
VALUES
(2, 'Senior Inspector', CURDATE(), 'Passed',
 'Batch passed after corrective processing');
```

Retrieve the latest inspection:

```sql
SELECT
    p.BatchNo,
    p.ProductName,
    qc.Inspector,
    qc.DateChecked,
    qc.Result,
    qc.Remarks
FROM Product p
JOIN QualityCheck qc
    ON p.ProductID = qc.ProductID
WHERE p.BatchNo = 'BATCH-002'
ORDER BY qc.DateChecked DESC, qc.CheckID DESC
LIMIT 1;
```

**Important:** The database retains the original failed inspection and adds a new inspection record. This preserves the quality-control history rather than overwriting an earlier result.

### Task 6: Identify suppliers associated with defective product batches

```sql
SELECT DISTINCT
    s.SupplierID,
    s.Name AS SupplierName,
    rm.MaterialName,
    p.BatchNo,
    p.ProductName,
    qc.Result,
    qc.DateChecked

FROM Supplier s

JOIN RawMaterial rm
    ON s.SupplierID = rm.SupplierID

JOIN ProductionOrder po
    ON rm.MaterialID = po.MaterialID

JOIN Product p
    ON po.OrderID = p.OrderID

JOIN QualityCheck qc
    ON p.ProductID = qc.ProductID

WHERE qc.Result = 'Failed';
```

This query identifies suppliers whose supplied raw materials were used in production batches that failed quality inspection.

**Interpretation limitation:** A failed product batch does not automatically prove that the supplier caused the defect. It only identifies the supplier associated with the raw material used in that batch.

### Task 7: Create a view showing daily production totals per machine

```sql
CREATE VIEW DailyMachineProduction AS
SELECT
    m.MachineID,
    m.Model,
    po.StartDate AS ProductionDate,
    SUM(po.QuantityProduced) AS TotalQuantityProduced,
    COUNT(po.OrderID) AS TotalOrders

FROM Machine m

JOIN ProductionOrder po
    ON m.MachineID = po.MachineID

GROUP BY
    m.MachineID,
    m.Model,
    po.StartDate;
```

Retrieve the view:

```sql
SELECT *
FROM DailyMachineProduction
ORDER BY ProductionDate, Model;
```

The view summarizes production quantities and order counts per machine per production start date.

### Task 8: Implement a trigger to mark material status as Low when stock falls below threshold

```sql
DELIMITER //

CREATE TRIGGER trg_material_low_stock
BEFORE UPDATE ON RawMaterial
FOR EACH ROW
BEGIN
    IF NEW.StockLevel = 0 THEN
        SET NEW.Status = 'Out of Stock';

    ELSEIF NEW.StockLevel < NEW.ReorderLevel THEN
        SET NEW.Status = 'Low';

    ELSE
        SET NEW.Status = 'Available';
    END IF;
END //

DELIMITER ;
```

Test the trigger:

```sql
UPDATE RawMaterial
SET StockLevel = 8
WHERE MaterialID = 1;
```

Check the result:

```sql
SELECT
    MaterialID,
    MaterialName,
    StockLevel,
    ReorderLevel,
    Status
FROM RawMaterial
WHERE MaterialID = 1;
```

Because the stock level is below the reorder level, the status should become `Low`.

Test the out-of-stock condition:

```sql
UPDATE RawMaterial
SET StockLevel = 0
WHERE MaterialID = 1;
```

The status should become `Out of Stock`.

**Additional note:** The trigger handles stock changes through UPDATE. If new materials can be inserted with stock below their reorder level, a corresponding BEFORE INSERT trigger should also be implemented.

## 6. Important Examination Notes

- PRIMARY KEY uniquely identifies records.
- FOREIGN KEY establishes relationships.
- CHECK validates values before they are stored.
- ON DELETE CASCADE deletes dependent records.
- JOIN combines related records.
- LEFT JOIN includes unmatched records from the left table.
- DISTINCT removes duplicate results.
- GROUP BY groups records for aggregation.
- SUM() calculates production totals.
- A VIEW provides a reusable query.
- A TRIGGER executes automatically when a database event occurs.

**Remember:** The quality inspection table has a one-to-many relationship with Product because one product batch can be inspected multiple times.

---

# STUDENT 22 – University Staff Information and Payroll Portal

## 1. Case Study Overview

The Staff Information System manages employee profiles, department assignments, roles, salary structures, leave applications, payroll details, and attendance records.

It supports administration in monitoring employee compensation, workload, leave, and attendance.

### Tables and Relationships

1. Department(DeptID, DeptName, Location, Head)
2. Staff(StaffID, FullName, DeptID, Role, Email, HireDate)
3. Salary(SalaryID, StaffID, BasePay, Allowances, Deductions)
4. Payroll(PayrollID, SalaryID, PeriodStart, PeriodEnd, NetPay)
5. LeaveRecord(LeaveID, StaffID, StartDate, EndDate, Type, Status)
6. Attendance(AttendanceID, StaffID, Date, Status, HoursWorked)

Relationships:

- Department → Staff (1:N)
- Staff → Salary (1:N)
- Salary → Payroll (1:N)
- Staff → LeaveRecord (1:N)
- Staff → Attendance (1:N)

## 2. Create the Database

```sql
CREATE DATABASE UniversityPayrollDB;
USE UniversityPayrollDB;
```

## 3. Create Tables

```sql
CREATE TABLE Department (
    DeptID INT AUTO_INCREMENT PRIMARY KEY,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100) NOT NULL,
    Head VARCHAR(100) NOT NULL
);

CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    DeptID INT NOT NULL,
    Role VARCHAR(100) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    HireDate DATE NOT NULL,

    CONSTRAINT fk_staff_department
        FOREIGN KEY (DeptID)
        REFERENCES Department(DeptID)
);

CREATE TABLE Salary (
    SalaryID INT AUTO_INCREMENT PRIMARY KEY,
    StaffID INT NOT NULL,
    BasePay DECIMAL(12,2) NOT NULL,
    Allowances DECIMAL(12,2) NOT NULL DEFAULT 0,
    Deductions DECIMAL(12,2) NOT NULL DEFAULT 0,

    CONSTRAINT fk_salary_staff
        FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID),

    CONSTRAINT chk_salary_base
        CHECK (BasePay >= 0),

    CONSTRAINT chk_salary_allowances
        CHECK (Allowances >= 0),

    CONSTRAINT chk_salary_deductions
        CHECK (Deductions >= 0)
);

CREATE TABLE Payroll (
    PayrollID INT AUTO_INCREMENT PRIMARY KEY,
    SalaryID INT NOT NULL,
    PeriodStart DATE NOT NULL,
    PeriodEnd DATE NOT NULL,
    NetPay DECIMAL(12,2) NOT NULL,

    CONSTRAINT fk_payroll_salary
        FOREIGN KEY (SalaryID)
        REFERENCES Salary(SalaryID),

    CONSTRAINT chk_payroll_netpay
        CHECK (NetPay >= 0),

    CONSTRAINT chk_payroll_period
        CHECK (PeriodEnd >= PeriodStart),

    CONSTRAINT uq_salary_payroll_period
        UNIQUE (SalaryID, PeriodStart, PeriodEnd)
);

CREATE TABLE LeaveRecord (
    LeaveID INT AUTO_INCREMENT PRIMARY KEY,
    StaffID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Type ENUM('Annual', 'Sick', 'Maternity', 'Paternity', 'Unpaid', 'Other')
        NOT NULL,
    Status ENUM('Pending', 'Approved', 'Rejected')
        NOT NULL DEFAULT 'Pending',

    CONSTRAINT fk_leave_staff
        FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
        ON DELETE CASCADE,

    CONSTRAINT chk_leave_dates
        CHECK (EndDate >= StartDate)
);

CREATE TABLE Attendance (
    AttendanceID INT AUTO_INCREMENT PRIMARY KEY,
    StaffID INT NOT NULL,
    Date DATE NOT NULL,
    Status ENUM('Present', 'Absent', 'Late', 'On Leave')
        NOT NULL,
    HoursWorked DECIMAL(4,2) NOT NULL DEFAULT 0,

    CONSTRAINT fk_attendance_staff
        FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
        ON DELETE CASCADE,

    CONSTRAINT chk_attendance_hours
        CHECK (HoursWorked BETWEEN 0 AND 24),

    CONSTRAINT uq_staff_attendance_date
        UNIQUE (StaffID, Date)
);
```

## 4. Insert Sample Data

### Departments

```sql
INSERT INTO Department (DeptName, Location, Head)
VALUES
('Information Technology', 'Block A', 'Dr. John Nkurunziza'),
('Finance', 'Block B', 'Mrs. Alice Uwase'),
('Human Resources', 'Block C', 'Mr. Peter Habimana'),
('Academic Affairs', 'Block D', 'Dr. Grace Mukamana'),
('Administration', 'Block E', 'Mr. David Mugisha');
```

### Staff Members

```sql
INSERT INTO Staff
(FullName, DeptID, Role, Email, HireDate)
VALUES
('Jean Niyonzima', 1, 'Systems Administrator', 'jean@university.rw', '2020-01-15'),
('Alice Mukamana', 1, 'Software Engineer', 'alice@university.rw', '2021-03-10'),
('Peter Habimana', 2, 'Accountant', 'peter@university.rw', '2019-06-01'),
('Grace Uwase', 2, 'Finance Officer', 'grace@university.rw', '2022-02-15'),
('David Mugisha', 3, 'HR Officer', 'david@university.rw', '2020-08-20'),
('Mary Ingabire', 3, 'HR Assistant', 'mary@university.rw', '2023-01-05'),
('Samuel Bizimana', 4, 'Lecturer', 'samuel@university.rw', '2018-09-01'),
('Diane Uwamahoro', 4, 'Academic Coordinator', 'diane@university.rw', '2021-07-12'),
('Eric Nkurunziza', 5, 'Administrator', 'eric@university.rw', '2019-04-22'),
('Claudine Nyirahabimana', 5, 'Office Assistant', 'claudine@university.rw', '2022-11-01');
```

### Salary Records

```sql
INSERT INTO Salary
(StaffID, BasePay, Allowances, Deductions)
VALUES
(1, 900000, 150000, 50000),
(2, 850000, 100000, 40000),
(3, 750000, 100000, 30000),
(4, 700000, 80000, 25000),
(5, 800000, 120000, 40000),
(6, 500000, 50000, 20000),
(7, 1000000, 200000, 60000),
(8, 850000, 100000, 35000),
(9, 750000, 90000, 30000),
(10, 450000, 50000, 15000);
```

### Payroll Records

```sql
INSERT INTO Payroll
(SalaryID, PeriodStart, PeriodEnd, NetPay)
SELECT
    SalaryID,
    '2026-11-01',
    '2026-11-30',
    BasePay + Allowances - Deductions
FROM Salary;
```

### Leave Records

```sql
INSERT INTO LeaveRecord
(StaffID, StartDate, EndDate, Type, Status)
VALUES
(1, '2026-11-10', '2026-11-12', 'Annual', 'Pending'),
(2, '2026-11-15', '2026-11-16', 'Sick', 'Approved'),
(3, '2026-11-20', '2026-11-22', 'Annual', 'Pending'),
(5, '2026-11-05', '2026-11-06', 'Other', 'Rejected'),
(7, '2026-11-25', '2026-11-27', 'Annual', 'Approved');
```

### Attendance Records

```sql
INSERT INTO Attendance
(StaffID, Date, Status, HoursWorked)
VALUES
(1, '2026-11-01', 'Present', 8),
(1, '2026-11-02', 'Absent', 0),
(1, '2026-11-03', 'Absent', 0),
(2, '2026-11-01', 'Present', 8),
(2, '2026-11-02', 'Late', 6),
(3, '2026-11-01', 'Present', 8),
(3, '2026-11-02', 'Absent', 0),
(4, '2026-11-01', 'Present', 8),
(5, '2026-11-01', 'Absent', 0),
(5, '2026-11-02', 'Absent', 0),
(6, '2026-11-01', 'Present', 8),
(7, '2026-11-01', 'Present', 8),
(8, '2026-11-01', 'Late', 6),
(9, '2026-11-01', 'Present', 8),
(10, '2026-11-01', 'Present', 8);
```

## 5. Perform the Required Tasks

### Task 1: Create all tables with appropriate constraints and data types

The schema uses:

- PRIMARY KEY for unique identification.
- FOREIGN KEY for relationships.
- NOT NULL for required values.
- UNIQUE for department names, staff emails, and attendance dates per staff member.
- CHECK for salary amounts, attendance hours, and date ranges.
- ENUM for leave types, attendance status, and leave approval status.

### Task 2: Apply CASCADE DELETE from Staff → Attendance and Staff → LeaveRecord

Both relationships are already implemented:

```sql
FOREIGN KEY (StaffID)
REFERENCES Staff(StaffID)
ON DELETE CASCADE
```

Example:

```sql
DELETE FROM Staff
WHERE StaffID = 10;
```

The attendance and leave records associated with StaffID 10 are automatically deleted.

**Note:** In a real HR system, deleting an employee can destroy important audit history. A better production design would normally deactivate staff records rather than delete them. The assignment explicitly requires CASCADE DELETE.

### Task 3: Insert data for 5 departments and 10 staff members

The sample data includes exactly 5 departments and 10 staff members.

Verify:

```sql
SELECT COUNT(*) AS TotalDepartments
FROM Department;

SELECT COUNT(*) AS TotalStaff
FROM Staff;
```

### Task 4: Retrieve payroll reports per department

```sql
SELECT
    d.DeptID,
    d.DeptName,
    s.StaffID,
    s.FullName,
    s.Role,
    p.PeriodStart,
    p.PeriodEnd,
    p.NetPay

FROM Department d

JOIN Staff s
    ON d.DeptID = s.DeptID

JOIN Salary sa
    ON s.StaffID = sa.StaffID

JOIN Payroll p
    ON sa.SalaryID = p.SalaryID

ORDER BY d.DeptName, s.FullName;
```

To calculate total payroll per department:

```sql
SELECT
    d.DeptName,
    SUM(p.NetPay) AS TotalPayrollCost
FROM Department d
JOIN Staff s
    ON d.DeptID = s.DeptID
JOIN Salary sa
    ON s.StaffID = sa.StaffID
JOIN Payroll p
    ON sa.SalaryID = p.SalaryID
GROUP BY d.DeptID, d.DeptName
ORDER BY TotalPayrollCost DESC;
```

### Task 5: Update leave status when approved by HR

```sql
UPDATE LeaveRecord
SET Status = 'Approved'
WHERE LeaveID = 1;
```

Verify:

```sql
SELECT
    l.LeaveID,
    s.FullName,
    l.Type,
    l.StartDate,
    l.EndDate,
    l.Status
FROM LeaveRecord l
JOIN Staff s
    ON l.StaffID = s.StaffID
WHERE l.LeaveID = 1;
```

This changes the leave request from Pending to Approved.

### Task 6: Identify staff with repeated absence in attendance records

```sql
SELECT
    s.StaffID,
    s.FullName,
    d.DeptName,
    COUNT(a.AttendanceID) AS TotalAbsences

FROM Staff s

JOIN Department d
    ON s.DeptID = d.DeptID

JOIN Attendance a
    ON s.StaffID = a.StaffID

WHERE a.Status = 'Absent'

GROUP BY
    s.StaffID,
    s.FullName,
    d.DeptName

HAVING COUNT(a.AttendanceID) >= 2

ORDER BY TotalAbsences DESC;
```

The `HAVING` clause filters grouped results. It identifies staff members who have at least two recorded absences.

### Task 7: Create a view summarizing payroll costs per department

```sql
CREATE VIEW DepartmentPayrollSummary AS
SELECT
    d.DeptID,
    d.DeptName,
    COUNT(DISTINCT s.StaffID) AS TotalStaff,
    COALESCE(SUM(p.NetPay), 0) AS TotalPayrollCost,
    COALESCE(AVG(p.NetPay), 0) AS AverageStaffPay

FROM Department d

LEFT JOIN Staff s
    ON d.DeptID = s.DeptID

LEFT JOIN Salary sa
    ON s.StaffID = sa.StaffID

LEFT JOIN Payroll p
    ON sa.SalaryID = p.SalaryID

GROUP BY d.DeptID, d.DeptName;
```

Retrieve the report:

```sql
SELECT *
FROM DepartmentPayrollSummary
ORDER BY TotalPayrollCost DESC;
```

### Task 8: Implement a trigger recalculating payroll when salary changes

The payroll formula is:

**Net Pay = Base Pay + Allowances − Deductions**

When an existing salary record is updated, the trigger recalculates the payroll records associated with that salary.

```sql
DELIMITER //

CREATE TRIGGER trg_recalculate_payroll
AFTER UPDATE ON Salary
FOR EACH ROW
BEGIN
    UPDATE Payroll
    SET NetPay = NEW.BasePay + NEW.Allowances - NEW.Deductions
    WHERE SalaryID = NEW.SalaryID;
END //

DELIMITER ;
```

Test the trigger:

```sql
UPDATE Salary
SET BasePay = 950000,
    Allowances = 150000,
    Deductions = 50000
WHERE SalaryID = 1;
```

Verify the payroll:

```sql
SELECT
    p.PayrollID,
    s.StaffID,
    st.FullName,
    s.BasePay,
    s.Allowances,
    s.Deductions,
    p.NetPay
FROM Payroll p
JOIN Salary s
    ON p.SalaryID = s.SalaryID
JOIN Staff st
    ON s.StaffID = st.StaffID
WHERE s.SalaryID = 1;
```

The new net pay should be:

```text
950000 + 150000 - 50000 = 1050000
```

**Important limitation:** This trigger recalculates existing payroll records when salary changes. It does not automatically create a payroll record for a new salary period. Payroll generation for each new period should be handled separately.

## 6. Important Examination Notes

- PRIMARY KEY uniquely identifies each record.
- FOREIGN KEY establishes relationships.
- ON DELETE CASCADE removes dependent records.
- JOIN combines related tables.
- SUM() calculates total payroll.
- AVG() calculates average salary.
- COUNT() counts records.
- GROUP BY groups records.
- HAVING filters grouped results.
- UPDATE modifies existing records.
- CREATE VIEW creates a reusable query.
- AFTER UPDATE triggers execute after a record is changed.

**Remember:** The payroll formula is BasePay + Allowances − Deductions. A trigger can automatically recalculate payroll when the salary structure changes.

---

# STUDENT 23 – School Examination and Result Management System

## 1. Case Study Overview

The School Examination and Result Management System records students, subjects, examinations, examination results, teachers, and classes.

It automates examination result entry and generates academic performance reports.

### Tables and Relationships

1. Class(ClassID, ClassName, Year, TeacherID)
2. Teacher(TeacherID, FullName, Subject, Email, Contact)
3. Student(StudentID, FullName, Gender, ClassID, DOB, Contact)
4. Subject(SubjectID, Name, Credits, TeacherID)
5. Exam(ExamID, SubjectID, ExamDate, Term, Type)
6. Result(ResultID, ExamID, StudentID, Marks, Grade)

Relationships:

- Teacher → Class (1:N)
- Class → Student (1:N)
- Subject → Exam (1:N)
- Exam → Result (1:N)
- Student → Result (1:N)

## 2. Create the Database

```sql
CREATE DATABASE SchoolExaminationDB;
USE SchoolExaminationDB;
```

## 3. Create Tables

The Class table references Teacher, so Teacher must be created first.

```sql
CREATE TABLE Teacher (
    TeacherID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Subject VARCHAR(100) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Class (
    ClassID INT AUTO_INCREMENT PRIMARY KEY,
    ClassName VARCHAR(80) NOT NULL,
    Year INT NOT NULL,
    TeacherID INT NOT NULL,

    CONSTRAINT fk_class_teacher
        FOREIGN KEY (TeacherID)
        REFERENCES Teacher(TeacherID),

    CONSTRAINT chk_class_year
        CHECK (Year >= 1)
);

CREATE TABLE Student (
    StudentID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    ClassID INT NOT NULL,
    DOB DATE NOT NULL,
    Contact VARCHAR(20),

    CONSTRAINT fk_student_class
        FOREIGN KEY (ClassID)
        REFERENCES Class(ClassID)
);

CREATE TABLE Subject (
    SubjectID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL UNIQUE,
    Credits INT NOT NULL,
    TeacherID INT NOT NULL,

    CONSTRAINT fk_subject_teacher
        FOREIGN KEY (TeacherID)
        REFERENCES Teacher(TeacherID),

    CONSTRAINT chk_subject_credits
        CHECK (Credits > 0)
);

CREATE TABLE Exam (
    ExamID INT AUTO_INCREMENT PRIMARY KEY,
    SubjectID INT NOT NULL,
    ExamDate DATE NOT NULL,
    Term ENUM('Term 1', 'Term 2', 'Term 3') NOT NULL,
    Type ENUM('Quiz', 'Midterm', 'Final', 'Practical') NOT NULL,

    CONSTRAINT fk_exam_subject
        FOREIGN KEY (SubjectID)
        REFERENCES Subject(SubjectID)
);

CREATE TABLE Result (
    ResultID INT AUTO_INCREMENT PRIMARY KEY,
    ExamID INT NOT NULL,
    StudentID INT NOT NULL,
    Marks DECIMAL(5,2) NOT NULL,
    Grade VARCHAR(2) NOT NULL,

    CONSTRAINT fk_result_exam
        FOREIGN KEY (ExamID)
        REFERENCES Exam(ExamID)
        ON DELETE CASCADE,

    CONSTRAINT fk_result_student
        FOREIGN KEY (StudentID)
        REFERENCES Student(StudentID),

    CONSTRAINT chk_result_marks
        CHECK (Marks BETWEEN 0 AND 100),

    CONSTRAINT uq_exam_student
        UNIQUE (ExamID, StudentID)
);
```

**Design note:** The assignment states that each teacher handles multiple subjects. The Subject table supports that relationship. It also states Teacher → Class (1:N), so each class has one assigned class teacher.

## 4. Insert Sample Data

### Teachers

```sql
INSERT INTO Teacher
(FullName, Subject, Email, Contact)
VALUES
('John Nkurunziza', 'Mathematics', 'john@school.rw', '0788440001'),
('Alice Mukamana', 'English', 'alice@school.rw', '0788440002'),
('Peter Habimana', 'Science', 'peter@school.rw', '0788440003'),
('Grace Uwase', 'Computer Science', 'grace@school.rw', '0788440004'),
('David Mugisha', 'Geography', 'david@school.rw', '0788440005');
```

### Classes

```sql
INSERT INTO Class
(ClassName, Year, TeacherID)
VALUES
('Senior 1 A', 1, 1),
('Senior 1 B', 1, 2),
('Senior 2 A', 2, 3),
('Senior 2 B', 2, 4),
('Senior 3 A', 3, 5);
```

### Students

```sql
INSERT INTO Student
(FullName, Gender, ClassID, DOB, Contact)
VALUES
('Eric Niyonzima', 'Male', 1, '2010-02-10', '0788550001'),
('Diane Uwase', 'Female', 1, '2010-05-15', '0788550002'),
('Samuel Mugisha', 'Male', 1, '2010-07-20', '0788550003'),
('Mary Ingabire', 'Female', 2, '2010-03-12', '0788550004'),
('Jean Habimana', 'Male', 2, '2010-09-18', '0788550005'),
('Claudine Uwera', 'Female', 2, '2010-11-22', '0788550006'),
('David Nkurunziza', 'Male', 3, '2009-01-05', '0788550007'),
('Alice Nyirahabimana', 'Female', 3, '2009-04-14', '0788550008'),
('Patrick Bizimana', 'Male', 4, '2009-06-25', '0788550009'),
('Grace Mukamana', 'Female', 5, '2008-08-30', '0788550010');
```

### Subjects

```sql
INSERT INTO Subject
(Name, Credits, TeacherID)
VALUES
('Mathematics', 4, 1),
('English', 3, 2),
('Biology', 3, 3),
('Computer Science', 4, 4),
('Geography', 2, 5);
```

### Examinations

```sql
INSERT INTO Exam
(SubjectID, ExamDate, Term, Type)
VALUES
(1, '2026-11-10', 'Term 1', 'Final'),
(2, '2026-11-11', 'Term 1', 'Final'),
(3, '2026-11-12', 'Term 1', 'Final'),
(4, '2026-11-13', 'Term 1', 'Final'),
(5, '2026-11-14', 'Term 1', 'Final');
```

### Results

```sql
INSERT INTO Result
(ExamID, StudentID, Marks, Grade)
VALUES
(1, 1, 85, 'A'),
(1, 2, 92, 'A'),
(1, 3, 65, 'C'),
(1, 4, 70, 'B'),
(1, 5, 55, 'C'),
(1, 6, 78, 'B'),
(2, 1, 75, 'B'),
(2, 2, 88, 'A'),
(2, 4, 90, 'A'),
(2, 5, 60, 'C'),
(3, 7, 80, 'A'),
(3, 8, 95, 'A'),
(4, 9, 72, 'B'),
(5, 10, 89, 'A');
```

## 5. Perform the Required Tasks

### Task 1: Build the schema with constraints and foreign keys

The schema above includes:

- PRIMARY KEY for unique identification.
- FOREIGN KEY to establish relationships.
- NOT NULL for required values.
- UNIQUE for teacher emails, subject names, and one result per student per exam.
- CHECK to restrict marks to 0–100 and require positive subject credits.
- ENUM for gender, examination term, and examination type.

### Task 2: Use CASCADE DELETE between Exam → Result

This is already implemented in the Result table:

```sql
FOREIGN KEY (ExamID)
REFERENCES Exam(ExamID)
ON DELETE CASCADE
```

Example:

```sql
DELETE FROM Exam
WHERE ExamID = 5;
```

All result records associated with ExamID 5 are automatically deleted.

### Task 3: Insert sample data for classes, teachers, and students

The sample records include:

- 5 teachers.
- 5 classes.
- 10 students.
- 5 subjects.
- 5 examinations.
- 14 result records.

Verify:

```sql
SELECT COUNT(*) AS TotalTeachers FROM Teacher;

SELECT COUNT(*) AS TotalClasses FROM Class;

SELECT COUNT(*) AS TotalStudents FROM Student;
```

### Task 4: Retrieve top 3 performing students per class

The following query calculates the average examination mark for each student and ranks students within their respective classes.

```sql
WITH StudentPerformance AS (
    SELECT
        s.StudentID,
        s.FullName,
        c.ClassID,
        c.ClassName,
        AVG(r.Marks) AS AverageMarks,

        DENSE_RANK() OVER (
            PARTITION BY c.ClassID
            ORDER BY AVG(r.Marks) DESC
        ) AS PerformanceRank

    FROM Student s

    JOIN Class c
        ON s.ClassID = c.ClassID

    JOIN Result r
        ON s.StudentID = r.StudentID

    GROUP BY
        s.StudentID,
        s.FullName,
        c.ClassID,
        c.ClassName
)

SELECT
    ClassName,
    StudentID,
    FullName,
    AverageMarks,
    PerformanceRank

FROM StudentPerformance

WHERE PerformanceRank <= 3

ORDER BY ClassName, PerformanceRank;
```

**Explanation:**

- AVG() calculates each student's average marks.
- PARTITION BY separates students into their classes.
- DENSE_RANK() ranks students within each class.
- WHERE PerformanceRank <= 3 returns the top three ranks.

**MySQL requirement:** This query uses Common Table Expressions and window functions, available in MySQL 8.0 and later.

### Task 5: Update result grade thresholds based on revised policy

Assume the revised grading policy is:

| Marks | Grade |
|---|---|
| 80–100 | A |
| 70–79.99 | B |
| 60–69.99 | C |
| 50–59.99 | D |
| 0–49.99 | F |

Update existing grades:

```sql
UPDATE Result
SET Grade =
    CASE
        WHEN Marks >= 80 THEN 'A'
        WHEN Marks >= 70 THEN 'B'
        WHEN Marks >= 60 THEN 'C'
        WHEN Marks >= 50 THEN 'D'
        ELSE 'F'
    END;
```

Verify:

```sql
SELECT
    StudentID,
    ExamID,
    Marks,
    Grade
FROM Result
ORDER BY StudentID, ExamID;
```

The `CASE` expression evaluates the marks and assigns the appropriate grade.

### Task 6: Identify teachers whose subjects have the lowest class average

```sql
SELECT
    t.TeacherID,
    t.FullName AS TeacherName,
    sub.Name AS SubjectName,
    AVG(r.Marks) AS AverageMarks

FROM Teacher t

JOIN Subject sub
    ON t.TeacherID = sub.TeacherID

JOIN Exam e
    ON sub.SubjectID = e.SubjectID

JOIN Result r
    ON e.ExamID = r.ExamID

GROUP BY
    t.TeacherID,
    t.FullName,
    sub.SubjectID,
    sub.Name

ORDER BY AverageMarks ASC;
```

This query calculates average marks for each teacher's subject and sorts the results from the lowest average to the highest.

To return only the teacher associated with the lowest average:

```sql
SELECT
    t.FullName AS TeacherName,
    sub.Name AS SubjectName,
    AVG(r.Marks) AS AverageMarks

FROM Teacher t

JOIN Subject sub
    ON t.TeacherID = sub.TeacherID

JOIN Exam e
    ON sub.SubjectID = e.SubjectID

JOIN Result r
    ON e.ExamID = r.ExamID

GROUP BY
    t.TeacherID,
    t.FullName,
    sub.SubjectID,
    sub.Name

ORDER BY AverageMarks ASC
LIMIT 1;
```

**Interpretation:** This identifies the subject with the lowest recorded average mark. It does not establish that the teacher caused the low performance.

### Task 7: Create a view summarizing exam statistics per term

```sql
CREATE VIEW TermExamStatistics AS
SELECT
    e.Term,
    e.Type,
    COUNT(DISTINCT e.ExamID) AS TotalExams,
    COUNT(r.ResultID) AS TotalResults,
    ROUND(AVG(r.Marks), 2) AS AverageMarks,
    MAX(r.Marks) AS HighestMarks,
    MIN(r.Marks) AS LowestMarks

FROM Exam e

LEFT JOIN Result r
    ON e.ExamID = r.ExamID

GROUP BY e.Term, e.Type;
```

Retrieve the view:

```sql
SELECT *
FROM TermExamStatistics
ORDER BY Term, Type;
```

The view summarizes:

- Number of examinations.
- Number of submitted results.
- Average marks.
- Highest marks.
- Lowest marks.

### Task 8: Implement a trigger updating student grade distribution automatically

The six supplied tables do not include a grade-distribution table. To store the distribution, create an additional summary table.

The summary will count how many result records fall into each grade for each class.

```sql
CREATE TABLE GradeDistribution (
    ClassID INT NOT NULL,
    Grade VARCHAR(2) NOT NULL,
    TotalResults INT NOT NULL DEFAULT 0,

    PRIMARY KEY (ClassID, Grade),

    CONSTRAINT fk_distribution_class
        FOREIGN KEY (ClassID)
        REFERENCES Class(ClassID)
        ON DELETE CASCADE
);
```

Create a procedure to rebuild the distribution from the Result table:

```sql
DELIMITER //

CREATE PROCEDURE RefreshGradeDistribution()
BEGIN
    DELETE FROM GradeDistribution;

    INSERT INTO GradeDistribution
    (ClassID, Grade, TotalResults)

    SELECT
        s.ClassID,
        r.Grade,
        COUNT(*) AS TotalResults

    FROM Result r

    JOIN Student s
        ON r.StudentID = s.StudentID

    GROUP BY s.ClassID, r.Grade;
END //

DELIMITER ;
```

Create a trigger to update the distribution after a result is inserted:

```sql
DELIMITER //

CREATE TRIGGER trg_grade_distribution_insert
AFTER INSERT ON Result
FOR EACH ROW
BEGIN
    CALL RefreshGradeDistribution();
END //

DELIMITER ;
```

Create a trigger to update the distribution after a result is changed:

```sql
DELIMITER //

CREATE TRIGGER trg_grade_distribution_update
AFTER UPDATE ON Result
FOR EACH ROW
BEGIN
    CALL RefreshGradeDistribution();
END //

DELIMITER ;
```

Create a trigger to update the distribution after a result is deleted:

```sql
DELIMITER //

CREATE TRIGGER trg_grade_distribution_delete
AFTER DELETE ON Result
FOR EACH ROW
BEGIN
    CALL RefreshGradeDistribution();
END //

DELIMITER ;
```

Initialize the distribution for records already in the database:

```sql
CALL RefreshGradeDistribution();
```

Retrieve the grade distribution:

```sql
SELECT
    c.ClassName,
    gd.Grade,
    gd.TotalResults

FROM GradeDistribution gd

JOIN Class c
    ON gd.ClassID = c.ClassID

ORDER BY c.ClassName, gd.Grade;
```

**How it works:**

1. A result is inserted, updated, or deleted.
2. The corresponding trigger executes.
3. The procedure recalculates the distribution using the current Result records.
4. The GradeDistribution table is refreshed.

**Important technical note:** This implementation uses a stored procedure called by triggers. MySQL allows a trigger to call a stored procedure provided that the procedure does not perform prohibited transaction control or modify the table currently being changed by the triggering statement. Here, the procedure modifies GradeDistribution, not Result.

For a very large examination database, incrementally updating only the affected class and grade would be more efficient than rebuilding the entire summary after every change.

## 6. Important Examination Notes

- PRIMARY KEY uniquely identifies a record.
- FOREIGN KEY establishes relationships between tables.
- ON DELETE CASCADE deletes dependent records.
- AVG() calculates average marks.
- MAX() returns the highest value.
- MIN() returns the lowest value.
- COUNT() counts records.
- CASE assigns values based on conditions.
- GROUP BY groups records.
- ORDER BY sorts results.
- LIMIT restricts the number of returned records.
- DENSE_RANK() ranks records without skipping rank numbers when ties occur.
- PARTITION BY divides window-function calculations into groups.
- A VIEW stores a reusable query.
- A TRIGGER executes automatically after a database event.
- A stored procedure contains reusable SQL statements.

**Remember:** A student's grade is stored in the Result table. GradeDistribution is an additional summary table that makes it possible to report how many results of each grade exist in each class.

---


# STUDENT 24 – Hospital Laboratory Reporting and Diagnostics System

## 1. Case Study Overview

The Laboratory Information System (LIS) manages patient tests, laboratory technicians, test results, and billing. Doctors place test orders, technicians analyze samples, and the system stores diagnostic results.

### Tables and Relationships

1. Patient(PatientID, FullName, Gender, DOB, Contact)
2. Doctor(DoctorID, FullName, Specialty, Department, Phone)
3. LabTest(TestID, TestName, Cost, Unit, NormalRange)
4. TestOrder(OrderID, PatientID, DoctorID, TestID, OrderDate, Status)
5. TestResult(ResultID, OrderID, TechnicianID, ResultValue, DateIssued, Interpretation)
6. Technician(TechnicianID, FullName, Qualification, Contact, Shift)

Relationships:

- Doctor → TestOrder (1:N)
- Patient → TestOrder (1:N)
- LabTest → TestOrder (1:N)
- TestOrder → TestResult (1:1)
- Technician → TestResult (1:N)

## 2. Create the Database

```sql
CREATE DATABASE HospitalLaboratoryDB;
USE HospitalLaboratoryDB;
```

## 3. Create Tables

```sql
CREATE TABLE Patient (
    PatientID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    DOB DATE NOT NULL,
    Contact VARCHAR(20)
);

CREATE TABLE Doctor (
    DoctorID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Specialty VARCHAR(100) NOT NULL,
    Department VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL
);

CREATE TABLE LabTest (
    TestID INT AUTO_INCREMENT PRIMARY KEY,
    TestName VARCHAR(120) NOT NULL UNIQUE,
    Cost DECIMAL(12,2) NOT NULL,
    Unit VARCHAR(40) NOT NULL,
    NormalRange VARCHAR(100) NOT NULL,

    CONSTRAINT chk_labtest_cost
        CHECK (Cost >= 0)
);

CREATE TABLE Technician (
    TechnicianID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Qualification VARCHAR(120) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Shift ENUM('Morning', 'Afternoon', 'Night') NOT NULL
);

CREATE TABLE TestOrder (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    TestID INT NOT NULL,
    OrderDate DATE NOT NULL,
    Status ENUM('Pending', 'Processing', 'Completed', 'Cancelled')
        NOT NULL DEFAULT 'Pending',

    CONSTRAINT fk_order_patient
        FOREIGN KEY (PatientID)
        REFERENCES Patient(PatientID),

    CONSTRAINT fk_order_doctor
        FOREIGN KEY (DoctorID)
        REFERENCES Doctor(DoctorID),

    CONSTRAINT fk_order_test
        FOREIGN KEY (TestID)
        REFERENCES LabTest(TestID)
);

CREATE TABLE TestResult (
    ResultID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    TechnicianID INT NOT NULL,
    ResultValue VARCHAR(120) NOT NULL,
    DateIssued DATE NOT NULL,
    Interpretation TEXT,

    CONSTRAINT fk_result_order
        FOREIGN KEY (OrderID)
        REFERENCES TestOrder(OrderID)
        ON DELETE CASCADE,

    CONSTRAINT fk_result_technician
        FOREIGN KEY (TechnicianID)
        REFERENCES Technician(TechnicianID)
);
```

**Important:** `UNIQUE` on `TestResult.OrderID` enforces the one-to-one relationship between TestOrder and TestResult. A test order cannot have more than one result record.

## 4. Insert Sample Data

### Patients

```sql
INSERT INTO Patient
(FullName, Gender, DOB, Contact)
VALUES
('Jean Niyonzima', 'Male', '1990-04-12', '0788111001'),
('Alice Mukamana', 'Female', '1985-07-20', '0788111002'),
('Peter Habimana', 'Male', '1978-02-15', '0788111003'),
('Grace Uwase', 'Female', '1995-11-05', '0788111004'),
('David Mugisha', 'Male', '2000-08-18', '0788111005'),
('Mary Ingabire', 'Female', '1992-01-25', '0788111006');
```

### Doctors

```sql
INSERT INTO Doctor
(FullName, Specialty, Department, Phone)
VALUES
('Dr. John Nkurunziza', 'General Medicine', 'Outpatient', '0788222001'),
('Dr. Alice Uwase', 'Cardiology', 'Cardiology', '0788222002'),
('Dr. Peter Mugisha', 'Pediatrics', 'Pediatrics', '0788222003');
```

### Laboratory Tests

```sql
INSERT INTO LabTest
(TestName, Cost, Unit, NormalRange)
VALUES
('Full Blood Count', 15000, 'cells/uL', 'Laboratory-specific reference'),
('Blood Glucose', 8000, 'mmol/L', 'Laboratory-specific reference'),
('Malaria Test', 5000, 'Result', 'Negative'),
('Urine Analysis', 10000, 'Result', 'Laboratory-specific reference'),
('Lipid Profile', 25000, 'mmol/L', 'Laboratory-specific reference');
```

### Technicians

```sql
INSERT INTO Technician
(FullName, Qualification, Contact, Shift)
VALUES
('Samuel Bizimana', 'BSc Medical Laboratory Sciences', '0788333001', 'Morning'),
('Diane Uwamahoro', 'Diploma in Laboratory Technology', '0788333002', 'Afternoon'),
('Eric Nkurunziza', 'BSc Biomedical Sciences', '0788333003', 'Night');
```

### Test Orders

```sql
INSERT INTO TestOrder
(PatientID, DoctorID, TestID, OrderDate, Status)
VALUES
(1, 1, 1, '2026-11-01', 'Completed'),
(2, 2, 5, '2026-11-02', 'Completed'),
(3, 1, 2, '2026-11-03', 'Completed'),
(4, 3, 3, '2026-11-04', 'Completed'),
(5, 1, 4, '2026-11-05', 'Pending'),
(6, 2, 1, '2026-11-06', 'Completed'),
(1, 3, 3, '2026-11-07', 'Completed');
```

### Test Results

```sql
INSERT INTO TestResult
(OrderID, TechnicianID, ResultValue, DateIssued, Interpretation)
VALUES
(1, 1, 'Normal', '2026-11-02', 'Within reference range'),
(2, 2, 'Elevated', '2026-11-03', 'Requires clinical review'),
(3, 1, '5.4', '2026-11-04', 'Within reference range'),
(4, 3, 'Negative', '2026-11-05', 'No malaria parasites detected'),
(6, 2, 'Normal', '2026-11-07', 'Within reference range'),
(7, 1, 'Positive', '2026-11-08', 'Clinical follow-up required');
```

## 5. Perform the Required Tasks

### Task 1: Create all six tables with constraints

The schema implements:

- PRIMARY KEY for unique records.
- FOREIGN KEY for all relationships.
- NOT NULL for mandatory fields.
- CHECK to ensure laboratory test costs are not negative.
- UNIQUE to enforce one result per test order.
- ENUM to control patient gender, technician shift, and test-order status.

### Task 2: Enforce CASCADE DELETE between TestOrder → TestResult

This is already implemented:

```sql
FOREIGN KEY (OrderID)
REFERENCES TestOrder(OrderID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM TestOrder
WHERE OrderID = 7;
```

The associated result record is automatically deleted.

### Task 3: Insert sample data for patients, doctors, and tests

The sample data includes:

- 6 patients.
- 3 doctors.
- 5 laboratory tests.
- 3 technicians.
- 7 test orders.
- 6 test results.

Verify:

```sql
SELECT COUNT(*) AS TotalPatients FROM Patient;
SELECT COUNT(*) AS TotalDoctors FROM Doctor;
SELECT COUNT(*) AS TotalTests FROM LabTest;
```

### Task 4: Retrieve all completed test results per doctor

```sql
SELECT
    d.DoctorID,
    d.FullName AS DoctorName,
    d.Specialty,

    p.FullName AS PatientName,

    lt.TestName,
    o.OrderDate,
    o.Status,

    tr.ResultValue,
    tr.DateIssued,
    tr.Interpretation,

    t.FullName AS TechnicianName

FROM Doctor d

JOIN TestOrder o
    ON d.DoctorID = o.DoctorID

JOIN Patient p
    ON o.PatientID = p.PatientID

JOIN LabTest lt
    ON o.TestID = lt.TestID

JOIN TestResult tr
    ON o.OrderID = tr.OrderID

JOIN Technician t
    ON tr.TechnicianID = t.TechnicianID

WHERE o.Status = 'Completed'

ORDER BY d.FullName, o.OrderDate;
```

This retrieves completed tests, their patients, test results, and responsible technicians, grouped by doctor through sorting.

### Task 5: Update test order status after issuing results

```sql
UPDATE TestOrder
SET Status = 'Completed'
WHERE OrderID = 5;
```

Verify:

```sql
SELECT
    OrderID,
    PatientID,
    TestID,
    OrderDate,
    Status
FROM TestOrder
WHERE OrderID = 5;
```

**Important:** In this example, the order is marked completed after the result has been issued. In a production system, the update should be performed only after a valid result has been inserted.

### Task 6: Identify technicians who handled the most tests

```sql
SELECT
    t.TechnicianID,
    t.FullName,
    t.Qualification,
    COUNT(tr.ResultID) AS TotalTestsHandled

FROM Technician t

JOIN TestResult tr
    ON t.TechnicianID = tr.TechnicianID

GROUP BY
    t.TechnicianID,
    t.FullName,
    t.Qualification

ORDER BY TotalTestsHandled DESC;
```

To retrieve only the technician who handled the most tests:

```sql
SELECT
    t.FullName,
    COUNT(tr.ResultID) AS TotalTestsHandled

FROM Technician t

JOIN TestResult tr
    ON t.TechnicianID = tr.TechnicianID

GROUP BY t.TechnicianID, t.FullName

ORDER BY TotalTestsHandled DESC
LIMIT 1;
```

### Task 7: Create a view summarizing test revenue per month

```sql
CREATE VIEW MonthlyTestRevenue AS
SELECT
    YEAR(o.OrderDate) AS RevenueYear,
    MONTH(o.OrderDate) AS RevenueMonth,
    COUNT(o.OrderID) AS TotalCompletedTests,
    SUM(lt.Cost) AS TotalRevenue

FROM TestOrder o

JOIN LabTest lt
    ON o.TestID = lt.TestID

WHERE o.Status = 'Completed'

GROUP BY
    YEAR(o.OrderDate),
    MONTH(o.OrderDate);
```

Retrieve the view:

```sql
SELECT *
FROM MonthlyTestRevenue
ORDER BY RevenueYear, RevenueMonth;
```

This view calculates revenue from completed test orders using the listed test costs.

**Accounting limitation:** This represents the value of completed tests, not necessarily cash received. A real billing system would require invoice and payment records.

### Task 8: Implement a trigger preventing duplicate test orders for the same patient on the same day

```sql
DELIMITER //

CREATE TRIGGER trg_prevent_duplicate_test_order
BEFORE INSERT ON TestOrder
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM TestOrder
        WHERE PatientID = NEW.PatientID
          AND TestID = NEW.TestID
          AND OrderDate = NEW.OrderDate
          AND Status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Duplicate test order for this patient on the same day';
    END IF;
END //

DELIMITER ;
```

Test the trigger:

```sql
INSERT INTO TestOrder
(PatientID, DoctorID, TestID, OrderDate, Status)
VALUES
(1, 1, 1, '2026-11-01', 'Pending');
```

This should fail because Patient 1 already has the same test order on that date.

**Why use a trigger?**

The trigger checks whether an equivalent order already exists before inserting a new record. If it does, `SIGNAL SQLSTATE '45000'` raises a custom database error and prevents the duplicate.

**Concurrency limitation:** A trigger alone is not a complete guarantee against simultaneous duplicate inserts from different transactions. For strict production enforcement, use an appropriate unique key or a separate normalized daily-order control mechanism.

## 6. Important Examination Notes

- PRIMARY KEY uniquely identifies records.
- FOREIGN KEY establishes relationships.
- UNIQUE enforces uniqueness.
- CHECK validates values.
- ON DELETE CASCADE deletes dependent records.
- JOIN combines related tables.
- COUNT() counts technician workload.
- SUM() calculates revenue.
- GROUP BY groups records.
- YEAR() and MONTH() extract date components.
- CREATE VIEW creates a reusable query.
- BEFORE INSERT triggers execute before insertion.
- EXISTS checks whether a matching record exists.
- SIGNAL raises a custom database error.

**Remember:** The one-to-one relationship between TestOrder and TestResult is enforced by making `TestResult.OrderID` UNIQUE.

---

# STUDENT 25 – Construction Project Cost and Resource Management

## 1. Case Study Overview

The Construction Management System tracks contractors, projects, materials, equipment, expenses, and payments.

It supports project budgeting, resource allocation, expenditure monitoring, and contractor payment tracking.

### Tables and Relationships

1. Contractor(ContractorID, Name, Contact, Company, ExperienceYears)
2. Project(ProjectID, ContractorID, Name, Location, StartDate, EndDate, Budget)
3. Material(MaterialID, ProjectID, MaterialName, Cost, Quantity, Supplier)
4. Equipment(EquipmentID, ProjectID, Name, CostPerDay, Status)
5. Expense(ExpenseID, ProjectID, Description, Amount, Date)
6. Payment(PaymentID, ContractorID, ProjectID, Amount, PaymentDate, Method)

Relationships:

- Contractor → Project (1:N)
- Project → Material (1:N)
- Project → Equipment (1:N)
- Project → Expense (1:N)
- Contractor → Payment (1:N)

## 2. Create the Database

```sql
CREATE DATABASE ConstructionManagementDB;
USE ConstructionManagementDB;
```

## 3. Create Tables

```sql
CREATE TABLE Contractor (
    ContractorID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(120) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Company VARCHAR(120) NOT NULL,
    ExperienceYears INT NOT NULL,

    CONSTRAINT chk_contractor_experience
        CHECK (ExperienceYears >= 0)
);

CREATE TABLE Project (
    ProjectID INT AUTO_INCREMENT PRIMARY KEY,
    ContractorID INT NOT NULL,
    Name VARCHAR(150) NOT NULL,
    Location VARCHAR(150) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    Budget DECIMAL(14,2) NOT NULL,

    CONSTRAINT fk_project_contractor
        FOREIGN KEY (ContractorID)
        REFERENCES Contractor(ContractorID),

    CONSTRAINT chk_project_budget
        CHECK (Budget > 0),

    CONSTRAINT chk_project_dates
        CHECK (EndDate IS NULL OR EndDate >= StartDate)
);

CREATE TABLE Material (
    MaterialID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT NOT NULL,
    MaterialName VARCHAR(120) NOT NULL,
    Cost DECIMAL(12,2) NOT NULL,
    Quantity DECIMAL(12,2) NOT NULL,
    Supplier VARCHAR(120) NOT NULL,

    CONSTRAINT fk_material_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID)
        ON DELETE CASCADE,

    CONSTRAINT chk_material_cost
        CHECK (Cost >= 0),

    CONSTRAINT chk_material_quantity
        CHECK (Quantity > 0)
);

CREATE TABLE Equipment (
    EquipmentID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT NOT NULL,
    Name VARCHAR(120) NOT NULL,
    CostPerDay DECIMAL(12,2) NOT NULL,
    Status ENUM('Available', 'In Use', 'Under Repair')
        NOT NULL DEFAULT 'Available',

    CONSTRAINT fk_equipment_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID),

    CONSTRAINT chk_equipment_cost
        CHECK (CostPerDay >= 0)
);

CREATE TABLE Expense (
    ExpenseID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT NOT NULL,
    Description VARCHAR(200) NOT NULL,
    Amount DECIMAL(14,2) NOT NULL,
    Date DATE NOT NULL,

    CONSTRAINT fk_expense_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID)
        ON DELETE CASCADE,

    CONSTRAINT chk_expense_amount
        CHECK (Amount > 0)
);

CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    ContractorID INT NOT NULL,
    ProjectID INT NOT NULL,
    Amount DECIMAL(14,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    Method ENUM('Cash', 'Bank Transfer', 'Mobile Money', 'Cheque')
        NOT NULL,

    CONSTRAINT fk_payment_contractor
        FOREIGN KEY (ContractorID)
        REFERENCES Contractor(ContractorID),

    CONSTRAINT fk_payment_project
        FOREIGN KEY (ProjectID)
        REFERENCES Project(ProjectID),

    CONSTRAINT chk_payment_amount
        CHECK (Amount > 0)
);
```

## 4. Insert Sample Data

### Contractors

```sql
INSERT INTO Contractor
(Name, Contact, Company, ExperienceYears)
VALUES
('John Nkurunziza', '0788112001', 'BuildRight Ltd', 12),
('Alice Mukamana', '0788112002', 'Modern Structures Ltd', 8),
('Peter Habimana', '0788112003', 'Prime Construction Ltd', 15);
```

### Projects

```sql
INSERT INTO Project
(ContractorID, Name, Location, StartDate, EndDate, Budget)
VALUES
(1, 'Residential Housing Project', 'Kigali', '2026-01-10', '2026-12-20', 50000000),
(1, 'Office Building Project', 'Musanze', '2026-02-01', '2026-11-30', 80000000),
(2, 'School Construction', 'Rubavu', '2026-03-01', '2026-12-15', 60000000),
(2, 'Road Improvement Project', 'Huye', '2026-04-01', '2026-10-30', 40000000),
(3, 'Commercial Building', 'Kigali', '2026-01-15', '2026-12-31', 100000000);
```

### Materials

```sql
INSERT INTO Material
(ProjectID, MaterialName, Cost, Quantity, Supplier)
VALUES
(1, 'Cement', 15000, 500, 'Rwanda Cement Ltd'),
(1, 'Steel Bars', 25000, 200, 'Steel Suppliers Ltd'),
(2, 'Cement', 15000, 800, 'Rwanda Cement Ltd'),
(2, 'Roofing Sheets', 12000, 300, 'RoofTech Ltd'),
(3, 'Bricks', 500, 10000, 'Local Brick Supplier'),
(3, 'Sand', 8000, 100, 'Musanze Quarry'),
(4, 'Gravel', 10000, 500, 'Huye Quarry'),
(5, 'Concrete Blocks', 1000, 5000, 'Build Materials Ltd');
```

### Equipment

```sql
INSERT INTO Equipment
(ProjectID, Name, CostPerDay, Status)
VALUES
(1, 'Concrete Mixer', 50000, 'Available'),
(1, 'Excavator', 150000, 'In Use'),
(2, 'Crane', 250000, 'Under Repair'),
(3, 'Bulldozer', 180000, 'Available'),
(4, 'Road Roller', 120000, 'In Use'),
(5, 'Concrete Pump', 200000, 'Available');
```

### Expenses

```sql
INSERT INTO Expense
(ProjectID, Description, Amount, Date)
VALUES
(1, 'Labor costs', 12000000, '2026-05-01'),
(1, 'Transport costs', 5000000, '2026-05-05'),
(2, 'Equipment rental', 20000000, '2026-05-10'),
(2, 'Labor costs', 25000000, '2026-06-01'),
(3, 'Material transportation', 8000000, '2026-06-05'),
(3, 'Labor costs', 42000000, '2026-07-01'),
(4, 'Road materials', 15000000, '2026-07-10'),
(5, 'Foundation work', 70000000, '2026-08-01');
```

### Payments

```sql
INSERT INTO Payment
(ContractorID, ProjectID, Amount, PaymentDate, Method)
VALUES
(1, 1, 10000000, '2026-05-15', 'Bank Transfer'),
(1, 2, 15000000, '2026-06-15', 'Bank Transfer'),
(2, 3, 20000000, '2026-07-15', 'Cheque'),
(2, 4, 12000000, '2026-08-01', 'Mobile Money'),
(3, 5, 30000000, '2026-08-15', 'Bank Transfer');
```

## 5. Perform the Required Tasks

### Task 1: Create tables with PK, FK, and CHECK constraints

The schema implements:

- PRIMARY KEY for unique records.
- FOREIGN KEY for project and contractor relationships.
- NOT NULL for mandatory fields.
- CHECK to ensure project budgets are greater than zero.
- CHECK to prevent negative material costs, expenses, and payments.
- ENUM for equipment status and payment method.

### Task 2: Apply CASCADE DELETE between Project → Material and Project → Expense

Both foreign keys already include `ON DELETE CASCADE`.

Example:

```sql
DELETE FROM Project
WHERE ProjectID = 4;
```

The database automatically deletes the material and expense records belonging to ProjectID 4.

**Note:** Equipment and Payment are not configured for cascade deletion. This follows the specific cascade relationships requested in the assignment.

### Task 3: Insert records for 3 contractors and 5 projects

The sample data contains:

- 3 contractors.
- 5 projects.
- 8 material records.
- 6 equipment records.
- 8 expense records.
- 5 payment records.

Verify:

```sql
SELECT COUNT(*) AS TotalContractors FROM Contractor;

SELECT COUNT(*) AS TotalProjects FROM Project;
```

### Task 4: Retrieve all expenses per project

```sql
SELECT
    p.ProjectID,
    p.Name AS ProjectName,
    p.Location,
    e.ExpenseID,
    e.Description,
    e.Amount,
    e.Date

FROM Project p

LEFT JOIN Expense e
    ON p.ProjectID = e.ProjectID

ORDER BY p.ProjectID, e.Date;
```

Calculate total expenses per project:

```sql
SELECT
    p.ProjectID,
    p.Name AS ProjectName,
    p.Budget,
    COALESCE(SUM(e.Amount), 0) AS TotalExpenses

FROM Project p

LEFT JOIN Expense e
    ON p.ProjectID = e.ProjectID

GROUP BY
    p.ProjectID,
    p.Name,
    p.Budget

ORDER BY TotalExpenses DESC;
```

### Task 5: Update equipment status after repair

Suppose the crane associated with Project 2 has been repaired.

```sql
UPDATE Equipment
SET Status = 'Available'
WHERE EquipmentID = 3;
```

Verify:

```sql
SELECT
    EquipmentID,
    Name,
    Status
FROM Equipment
WHERE EquipmentID = 3;
```

The equipment status changes from `Under Repair` to `Available`.

### Task 6: Identify projects exceeding 80% of their budget

```sql
SELECT
    p.ProjectID,
    p.Name AS ProjectName,
    p.Budget,

    SUM(e.Amount) AS TotalExpenses,

    ROUND(
        (SUM(e.Amount) / p.Budget) * 100,
        2
    ) AS BudgetUsagePercentage

FROM Project p

JOIN Expense e
    ON p.ProjectID = e.ProjectID

GROUP BY
    p.ProjectID,
    p.Name,
    p.Budget

HAVING SUM(e.Amount) > p.Budget * 0.80

ORDER BY BudgetUsagePercentage DESC;
```

This query identifies projects whose recorded expenses exceed 80% of their allocated budgets.

### Task 7: Create a view showing total payments by contractor

```sql
CREATE VIEW ContractorPaymentSummary AS
SELECT
    c.ContractorID,
    c.Name AS ContractorName,
    c.Company,

    COUNT(pay.PaymentID) AS TotalPayments,

    COALESCE(SUM(pay.Amount), 0) AS TotalAmountPaid

FROM Contractor c

LEFT JOIN Payment pay
    ON c.ContractorID = pay.ContractorID

GROUP BY
    c.ContractorID,
    c.Name,
    c.Company;
```

Retrieve the view:

```sql
SELECT *
FROM ContractorPaymentSummary
ORDER BY TotalAmountPaid DESC;
```

This view summarizes the number of payments and total amount paid to each contractor.

### Task 8: Implement a trigger preventing new expenses if total exceeds project budget

```sql
DELIMITER //

CREATE TRIGGER trg_prevent_budget_overrun
BEFORE INSERT ON Expense
FOR EACH ROW
BEGIN
    DECLARE current_expenses DECIMAL(14,2);
    DECLARE project_budget DECIMAL(14,2);

    SELECT Budget
    INTO project_budget
    FROM Project
    WHERE ProjectID = NEW.ProjectID;

    SELECT COALESCE(SUM(Amount), 0)
    INTO current_expenses
    FROM Expense
    WHERE ProjectID = NEW.ProjectID;

    IF current_expenses + NEW.Amount > project_budget THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Expense rejected: project budget would be exceeded';

    END IF;
END //

DELIMITER ;
```

Test the trigger:

```sql
INSERT INTO Expense
(ProjectID, Description, Amount, Date)
VALUES
(1, 'Additional construction costs', 40000000, CURDATE());
```

Project 1 has a budget of 50,000,000 and already has recorded expenses of 17,000,000.

Adding 40,000,000 would produce total expenses of 57,000,000. The trigger should reject the insertion.

**Important limitation:** This trigger checks new expense INSERT operations. It does not prevent budget overruns caused by UPDATE operations, and a simple aggregate check can be vulnerable to concurrent transactions. A production implementation should enforce the budget rule transactionally and validate both INSERT and UPDATE operations.

## 6. Important Examination Notes

- PRIMARY KEY uniquely identifies records.
- FOREIGN KEY enforces relationships.
- CHECK validates values.
- ON DELETE CASCADE removes dependent records.
- SUM() calculates total expenses.
- COALESCE() replaces NULL with a specified value.
- GROUP BY groups expenses by project.
- HAVING filters aggregated results.
- LEFT JOIN includes projects without expenses.
- CREATE VIEW creates a reusable query.
- BEFORE INSERT triggers execute before a new record is inserted.
- DECLARE creates local variables inside stored programs.
- SELECT ... INTO assigns query results to variables.
- SIGNAL raises a custom error.

**Remember:** To calculate budget usage:

\[
\text{Budget Usage} =
\frac{\text{Total Expenses}}{\text{Project Budget}} \times 100
\]

A project exceeds 80% of its budget when:

\[
\text{Total Expenses} > 0.8 \times \text{Budget}
\]

---


# STUDENT 26 – Insurance Claim and Policy Management System

## 1. Case Study Overview

The Insurance Claim and Policy Management System manages insurance agents, clients, insurance policies, claims, claim assessments, and claim payments.

The database maintains relationships between clients and their policies, agents and the policies they sell, and claims and their assessments or payments. It also supports claim approval, payment processing, policy monitoring, and agent performance analysis.

### Main Entities

1. **Agent** – Stores insurance agent information.
2. **Client** – Stores insurance customer details.
3. **Policy** – Stores insurance policies purchased by clients through agents.
4. **Claim** – Records claims submitted against insurance policies.
5. **ClaimAssessment** – Stores claim evaluation and approval decisions.
6. **Payment** – Records payments made for approved claims.

### Relationships

- Agent → Policy (1:N)
- Client → Policy (1:N)
- Policy → Claim (1:N)
- Claim → ClaimAssessment (1:1)
- Claim → Payment (1:1)

## 2. Database Creation

```sql
CREATE DATABASE InsuranceManagementDB;

USE InsuranceManagementDB;
```

## 3. Creating the Six Tables

### Table 1: Agent

Stores insurance agents responsible for selling policies.

```sql
CREATE TABLE Agent (
    AgentID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Branch VARCHAR(100) NOT NULL,
    Experience INT NOT NULL,

    CONSTRAINT chk_agent_experience
        CHECK (Experience >= 0),

    CONSTRAINT uq_agent_contact
        UNIQUE (Contact)
);
```

### Table 2: Client

Stores information about insurance clients.

```sql
CREATE TABLE Client (
    ClientID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL
);
```

### Table 3: Policy

Stores insurance policies purchased by clients.

```sql
CREATE TABLE Policy (
    PolicyID INT AUTO_INCREMENT PRIMARY KEY,
    ClientID INT NOT NULL,
    AgentID INT NOT NULL,
    Type VARCHAR(50) NOT NULL,
    Premium DECIMAL(12,2) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status ENUM(
        'Active',
        'Expired',
        'Suspended',
        'Closed'
    ) DEFAULT 'Active',

    CONSTRAINT chk_policy_premium
        CHECK (Premium > 0),

    CONSTRAINT chk_policy_dates
        CHECK (EndDate > StartDate),

    CONSTRAINT fk_policy_client
        FOREIGN KEY (ClientID)
        REFERENCES Client(ClientID),

    CONSTRAINT fk_policy_agent
        FOREIGN KEY (AgentID)
        REFERENCES Agent(AgentID)
);
```

### Table 4: Claim

Stores insurance claims submitted by clients.

```sql
CREATE TABLE Claim (
    ClaimID INT AUTO_INCREMENT PRIMARY KEY,
    PolicyID INT NOT NULL,
    DateFiled DATE NOT NULL,
    Type VARCHAR(100) NOT NULL,
    Status ENUM(
        'Filed',
        'Under Review',
        'Approved',
        'Rejected',
        'Paid',
        'Closed'
    ) DEFAULT 'Filed',
    ClaimedAmount DECIMAL(12,2) NOT NULL,

    CONSTRAINT chk_claim_amount
        CHECK (ClaimedAmount > 0),

    CONSTRAINT fk_claim_policy
        FOREIGN KEY (PolicyID)
        REFERENCES Policy(PolicyID)
);
```

### Table 5: ClaimAssessment

Stores the results of claim evaluations performed by claim officers.

```sql
CREATE TABLE ClaimAssessment (
    AssessmentID INT AUTO_INCREMENT PRIMARY KEY,
    ClaimID INT NOT NULL UNIQUE,
    Officer VARCHAR(100) NOT NULL,
    AssessmentDate DATE NOT NULL,
    ApprovedAmount DECIMAL(12,2) NOT NULL,
    Decision ENUM(
        'Approved',
        'Rejected',
        'Pending'
    ) NOT NULL,

    CONSTRAINT chk_approved_amount
        CHECK (ApprovedAmount >= 0),

    CONSTRAINT fk_assessment_claim
        FOREIGN KEY (ClaimID)
        REFERENCES Claim(ClaimID)
);
```

The `UNIQUE` constraint on `ClaimID` enforces the one-to-one relationship between Claim and ClaimAssessment.

### Table 6: Payment

Stores payments made against approved insurance claims.

The original case study does not include a payment status column. However, a `PaymentStatus` field is added because Task 8 requires the system to identify when a payment has been completed.

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    ClaimID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    Method ENUM(
        'Cash',
        'Bank Transfer',
        'Mobile Money',
        'Cheque'
    ) NOT NULL,
    PaymentStatus ENUM(
        'Pending',
        'Completed'
    ) DEFAULT 'Pending',

    CONSTRAINT chk_payment_amount
        CHECK (Amount > 0),

    CONSTRAINT fk_payment_claim
        FOREIGN KEY (ClaimID)
        REFERENCES Claim(ClaimID)
        ON DELETE CASCADE
);
```

The `UNIQUE` constraint on `ClaimID` ensures that each claim has at most one payment record.

The `ON DELETE CASCADE` rule implements the required relationship between Claim and Payment.

## 4. Inserting Sample Data

### Insert Agents

```sql
INSERT INTO Agent
(FullName, Contact, Branch, Experience)
VALUES
('John Kamali', '0788111001', 'Kigali', 8),
('Mary Uwase', '0788111002', 'Musanze', 5),
('Peter Niyonzima', '0788111003', 'Huye', 10);
```

### Insert Clients

```sql
INSERT INTO Client
(FullName, Contact, Email, Gender)
VALUES
('Alice Mukamana', '0788222001', 'alice@gmail.com', 'Female'),
('David Nkurunziza', '0788222002', 'david@gmail.com', 'Male'),
('Grace Ingabire', '0788222003', 'grace@gmail.com', 'Female'),
('Samuel Habimana', '0788222004', 'samuel@gmail.com', 'Male'),
('Diane Uwamahoro', '0788222005', 'diane@gmail.com', 'Female');
```

### Insert Policies

```sql
INSERT INTO Policy
(ClientID, AgentID, Type, Premium, StartDate, EndDate, Status)
VALUES
(1, 1, 'Health Insurance', 250000, '2026-01-01', '2026-12-31', 'Active'),
(2, 2, 'Vehicle Insurance', 180000, '2026-02-01', '2027-01-31', 'Active'),
(3, 1, 'Life Insurance', 350000, '2026-01-15', '2027-01-14', 'Active'),
(4, 3, 'Property Insurance', 420000, '2026-03-01', '2027-02-28', 'Active'),
(5, 2, 'Health Insurance', 300000, '2026-04-01', '2027-03-31', 'Active');
```

### Insert Claims

```sql
INSERT INTO Claim
(PolicyID, DateFiled, Type, Status, ClaimedAmount)
VALUES
(1, '2026-03-10', 'Hospital Treatment', 'Approved', 150000),
(2, '2026-03-15', 'Vehicle Accident', 'Approved', 120000),
(3, '2026-04-02', 'Life Insurance Benefit', 'Under Review', 200000),
(4, '2026-04-10', 'Property Damage', 'Approved', 300000),
(5, '2026-05-05', 'Medical Expenses', 'Filed', 180000),
(1, '2026-06-01', 'Medical Treatment', 'Rejected', 80000);
```

### Insert Claim Assessments

```sql
INSERT INTO ClaimAssessment
(ClaimID, Officer, AssessmentDate, ApprovedAmount, Decision)
VALUES
(1, 'Officer James', '2026-03-12', 140000, 'Approved'),
(2, 'Officer Alice', '2026-03-18', 100000, 'Approved'),
(3, 'Officer Peter', '2026-04-05', 0, 'Pending'),
(4, 'Officer James', '2026-04-12', 280000, 'Approved'),
(6, 'Officer Alice', '2026-06-04', 0, 'Rejected');
```

### Insert Payments

```sql
INSERT INTO Payment
(ClaimID, Amount, PaymentDate, Method, PaymentStatus)
VALUES
(1, 140000, '2026-03-20', 'Bank Transfer', 'Completed'),
(2, 100000, '2026-03-25', 'Mobile Money', 'Completed'),
(4, 280000, '2026-04-20', 'Bank Transfer', 'Completed');
```

## 5. Performing the Required Tasks

### Task 1: Build All Tables with Referential Integrity

All six tables have been created with:

- Primary keys to uniquely identify records.
- Foreign keys to enforce relationships.
- NOT NULL constraints for mandatory fields.
- UNIQUE constraints for one-to-one relationships and unique client information.
- CHECK constraints to validate financial values and dates.
- ENUM constraints to restrict values to valid categories.

The foreign keys ensure that a policy cannot reference a nonexistent client or agent, and a claim cannot reference a nonexistent policy.

### Task 2: Apply CASCADE DELETE Between Claim and Payment

The cascade rule was implemented when creating the Payment table:

```sql
FOREIGN KEY (ClaimID)
REFERENCES Claim(ClaimID)
ON DELETE CASCADE
```

Example:

```sql
DELETE FROM Claim
WHERE ClaimID = 6;
```

When Claim 6 is deleted, its associated payment record, if one exists, is automatically deleted.

**Important:** Cascading deletion is appropriate for demonstrating the assignment requirement. In a real insurance system, deleting financial and claim records may violate audit and regulatory requirements. Such records would normally be retained and marked inactive or archived.

### Task 3: Insert Data for Five Clients, Three Agents, and Five Policies

The sample data inserted above satisfies the minimum requirements:

| Entity | Records inserted |
|---|---:|
| Agents | 3 |
| Clients | 5 |
| Policies | 5 |
| Claims | 6 |
| Claim Assessments | 5 |
| Payments | 3 |

Verify the records:

```sql
SELECT * FROM Agent;
SELECT * FROM Client;
SELECT * FROM Policy;
SELECT * FROM Claim;
SELECT * FROM ClaimAssessment;
SELECT * FROM Payment;
```

### Task 4: Retrieve All Approved Claims with Payment Amounts

This query joins Claim, Policy, Client, ClaimAssessment, and Payment to display approved claims together with their corresponding payment amounts.

```sql
SELECT
    cl.ClaimID,
    c.FullName AS ClientName,
    p.PolicyID,
    p.Type AS PolicyType,
    cl.Type AS ClaimType,
    cl.ClaimedAmount,
    ca.ApprovedAmount,
    COALESCE(pay.Amount, 0) AS PaymentAmount,
    COALESCE(pay.PaymentStatus, 'Not Paid') AS PaymentStatus
FROM Claim cl
JOIN Policy p
    ON cl.PolicyID = p.PolicyID
JOIN Client c
    ON p.ClientID = c.ClientID
JOIN ClaimAssessment ca
    ON cl.ClaimID = ca.ClaimID
LEFT JOIN Payment pay
    ON cl.ClaimID = pay.ClaimID
WHERE ca.Decision = 'Approved';
```

**Explanation:**

- `JOIN` connects the claim to its policy, client, and assessment.
- `LEFT JOIN` includes approved claims even when payment has not yet been recorded.
- `COALESCE()` replaces missing payment values with zero.
- The `WHERE` clause returns only claims whose assessment decision is Approved.

### Task 5: Update Policy Status After Claim Closure

A policy may be closed after its claims have been settled and the insurer has completed its review.

First, close a claim:

```sql
UPDATE Claim
SET Status = 'Closed'
WHERE ClaimID = 1;
```

Then update the related policy status:

```sql
UPDATE Policy p
SET p.Status = 'Closed'
WHERE EXISTS (
    SELECT 1
    FROM Claim cl
    WHERE cl.PolicyID = p.PolicyID
      AND cl.Status = 'Closed'
);
```

Verify the changes:

```sql
SELECT
    p.PolicyID,
    c.FullName AS ClientName,
    p.Type AS PolicyType,
    p.Status AS PolicyStatus,
    cl.ClaimID,
    cl.Status AS ClaimStatus
FROM Policy p
JOIN Client c
    ON p.ClientID = c.ClientID
LEFT JOIN Claim cl
    ON p.PolicyID = cl.PolicyID;
```

**Explanation:**

The first query closes an individual claim. The second query closes any policy associated with at least one closed claim.

This is a simplified business rule for the assignment. In a real insurance system, closing one claim should not automatically close an otherwise active policy. Policy closure should depend on the contract terms and the insurer's business rules.

### Task 6: Identify the Agent with the Highest Total Policy Value

The total policy value is calculated using the sum of premiums associated with each agent.

```sql
SELECT
    a.AgentID,
    a.FullName AS AgentName,
    a.Branch,
    COUNT(p.PolicyID) AS PoliciesSold,
    SUM(p.Premium) AS TotalPolicyValue
FROM Agent a
JOIN Policy p
    ON a.AgentID = p.AgentID
GROUP BY
    a.AgentID,
    a.FullName,
    a.Branch
ORDER BY TotalPolicyValue DESC
LIMIT 1;
```

**Explanation:**

- `JOIN` connects agents to the policies they sold.
- `COUNT()` calculates the number of policies sold by each agent.
- `SUM()` calculates the total premium value.
- `GROUP BY` groups policies according to their agents.
- `ORDER BY DESC` ranks agents from highest to lowest policy value.
- `LIMIT 1` returns the highest-performing agent.

### Task 7: Create a View Showing Claims by Approval Rate

The approval rate is the percentage of assessed claims that were approved.

Formula:

Approval Rate = (Approved Claims / Total Assessed Claims) × 100

```sql
CREATE VIEW ClaimApprovalRate AS
SELECT
    a.AgentID,
    a.FullName AS AgentName,
    COUNT(ca.AssessmentID) AS TotalAssessedClaims,

    SUM(
        CASE
            WHEN ca.Decision = 'Approved' THEN 1
            ELSE 0
        END
    ) AS ApprovedClaims,

    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN ca.Decision = 'Approved' THEN 1
                ELSE 0
            END
        ) / NULLIF(COUNT(ca.AssessmentID), 0),
        2
    ) AS ApprovalRate
FROM Agent a
JOIN Policy p
    ON a.AgentID = p.AgentID
JOIN Claim cl
    ON p.PolicyID = cl.PolicyID
JOIN ClaimAssessment ca
    ON cl.ClaimID = ca.ClaimID
GROUP BY
    a.AgentID,
    a.FullName;
```

Retrieve the view:

```sql
SELECT *
FROM ClaimApprovalRate
ORDER BY ApprovalRate DESC;
```

**Explanation:**

- `COUNT()` calculates the total assessed claims associated with each agent's policies.
- `SUM(CASE...)` counts approved claims.
- `NULLIF()` prevents division by zero.
- `ROUND()` formats the approval rate to two decimal places.

The view groups approval performance by agent. It measures claim outcomes associated with policies sold by each agent; it does not imply that the agent personally assessed those claims.

### Task 8: Implement a Trigger That Automatically Updates Claim Status After Payment Completion

A trigger is used to automatically change a claim's status to `Paid` whenever its payment status becomes `Completed`.

The trigger is activated after inserting or updating a payment record.

```sql
DELIMITER //

CREATE TRIGGER trg_UpdateClaimAfterPayment
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN

    IF NEW.PaymentStatus = 'Completed' THEN

        UPDATE Claim
        SET Status = 'Paid'
        WHERE ClaimID = NEW.ClaimID;

    END IF;

END //

DELIMITER ;
```

Because payment records may also be updated from Pending to Completed, create a second trigger:

```sql
DELIMITER //

CREATE TRIGGER trg_UpdateClaimAfterPaymentUpdate
AFTER UPDATE ON Payment
FOR EACH ROW
BEGIN

    IF NEW.PaymentStatus = 'Completed'
       AND OLD.PaymentStatus <> 'Completed' THEN

        UPDATE Claim
        SET Status = 'Paid'
        WHERE ClaimID = NEW.ClaimID;

    END IF;

END //

DELIMITER ;
```

**Testing the Trigger**

Insert a pending payment:

```sql
INSERT INTO Payment
(ClaimID, Amount, PaymentDate, Method, PaymentStatus)
VALUES
(5, 180000, '2026-06-15', 'Mobile Money', 'Pending');
```

At this stage, Claim 5 remains in its existing status.

Complete the payment:

```sql
UPDATE Payment
SET PaymentStatus = 'Completed'
WHERE ClaimID = 5;
```

Check the claim status:

```sql
SELECT
    ClaimID,
    PolicyID,
    ClaimedAmount,
    Status
FROM Claim
WHERE ClaimID = 5;
```

Expected result:

| ClaimID | PolicyID | ClaimedAmount | Status |
|---:|---:|---:|---|
| 5 | 5 | 180000.00 | Paid |

**Explanation:**

- `AFTER INSERT` executes after a payment record is inserted.
- `AFTER UPDATE` executes after an existing payment record is changed.
- `NEW.PaymentStatus` represents the new payment status.
- `OLD.PaymentStatus` represents the previous payment status.
- When payment becomes Completed, the trigger updates the associated claim to Paid.

The trigger demonstrates automatic synchronization between payment processing and claim records.

**Important business rule:** The example assumes that a payment marked Completed represents settlement of the claim. In a production system, the payment amount should also be validated against the approved claim amount, and partial payments should be tracked separately.

## 6. Additional Useful SQL Queries

These queries are not separate assignment requirements, but they help demonstrate practical understanding of the database.

### A. Retrieve All Policies with Client and Agent Names

```sql
SELECT
    p.PolicyID,
    c.FullName AS ClientName,
    a.FullName AS AgentName,
    p.Type AS PolicyType,
    p.Premium,
    p.StartDate,
    p.EndDate,
    p.Status
FROM Policy p
JOIN Client c
    ON p.ClientID = c.ClientID
JOIN Agent a
    ON p.AgentID = a.AgentID;
```

### B. Retrieve Claims That Are Still Under Review

```sql
SELECT
    ClaimID,
    PolicyID,
    Type,
    ClaimedAmount,
    DateFiled,
    Status
FROM Claim
WHERE Status = 'Under Review';
```

### C. Calculate Total Payments Per Client

```sql
SELECT
    c.ClientID,
    c.FullName AS ClientName,
    SUM(pay.Amount) AS TotalPayments
FROM Client c
JOIN Policy p
    ON c.ClientID = p.ClientID
JOIN Claim cl
    ON p.PolicyID = cl.PolicyID
JOIN Payment pay
    ON cl.ClaimID = pay.ClaimID
WHERE pay.PaymentStatus = 'Completed'
GROUP BY
    c.ClientID,
    c.FullName;
```

### D. Retrieve Policies That Have Expired

```sql
SELECT
    PolicyID,
    ClientID,
    Type,
    EndDate,
    Status
FROM Policy
WHERE EndDate < CURDATE()
   OR Status = 'Expired';
```

### E. Update Expired Policies Automatically

```sql
UPDATE Policy
SET Status = 'Expired'
WHERE EndDate < CURDATE()
  AND Status = 'Active';
```

## 7. Testing and Verification

Run the following commands to verify the database objects:

```sql
SHOW TABLES;

SHOW CREATE TABLE Policy;

SHOW CREATE TABLE Claim;

SHOW CREATE TABLE Payment;

SHOW TRIGGERS;

SELECT * FROM ClaimApprovalRate;
```

### Expected Database Objects

| Database Object | Purpose |
|---|---|
| Agent | Stores insurance agents |
| Client | Stores insurance clients |
| Policy | Stores insurance policies |
| Claim | Stores insurance claims |
| ClaimAssessment | Stores claim assessment decisions |
| Payment | Stores claim payments |
| ClaimApprovalRate | Summarizes claim approval performance |
| trg_UpdateClaimAfterPayment | Updates claim status after payment insertion |
| trg_UpdateClaimAfterPaymentUpdate | Updates claim status after payment completion |

## 8. Conclusion

The Insurance Claim and Policy Management System provides a relational database solution for managing insurance operations.

The database maintains referential integrity between clients, agents, policies, claims, assessments, and payments. It supports the retrieval of approved claims, policy status management, agent performance analysis, and claim approval reporting.

The implementation also demonstrates the use of primary keys, foreign keys, UNIQUE constraints, CHECK constraints, cascading deletion, joins, aggregate functions, views, and triggers.

The payment triggers automate claim status updates, reducing the need for manual intervention and improving consistency between payment and claim records.

Overall, the system provides a foundation for accurate insurance policy administration, claim assessment, and payment tracking.
```

**Technical notes to understand before an exam:**

1. A `UNIQUE` foreign key implements the one-to-one relationships between Claim–ClaimAssessment and Claim–Payment.
2. `ON DELETE CASCADE` means deleting a parent claim automatically deletes its associated payment. It does not mean deleting a policy automatically deletes all its claims.
3. The approval-rate view measures approved claims against assessed claims, excluding claims that have not yet been assessed.
4. The payment trigger assumes a completed payment settles the claim. A real system would need stronger validation for partial payments, approved amounts, refunds, and audit history.

---


# STUDENT 27 – Waste Recycling and Collection Monitoring System

## 1. System Overview

The Waste Recycling and Collection Monitoring System manages waste collectors, clients, waste categories, collection activities, processing plants, and disposal records.

The database helps municipal authorities monitor:
- Total waste collected by city.
- Collector performance.
- Recycling and processing output.
- Processing plant capacity.
- Waste collection limits based on vehicle capacity.

### Important Design Adjustment

The supplied `Collector` table does not contain vehicle capacity, yet Task 8 requires a trigger that prevents collections exceeding vehicle capacity.

To implement this requirement correctly, the solution adds `VehicleCapacityKG` to the Collector table. This assumes each collector is assigned one vehicle.

## 2. Database Creation

```sql
CREATE DATABASE WasteRecyclingDB;
USE WasteRecyclingDB;
```

## 3. Table Creation

### Collector Table

```sql
CREATE TABLE Collector (
    CollectorID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Zone VARCHAR(80) NOT NULL,
    Contact VARCHAR(20),
    VehicleNo VARCHAR(30) NOT NULL UNIQUE,
    VehicleCapacityKG DECIMAL(10,2) NOT NULL,
    CHECK (VehicleCapacityKG > 0)
);
```

### Client Table

```sql
CREATE TABLE Client (
    ClientID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Address VARCHAR(200),
    City VARCHAR(80) NOT NULL,
    Category ENUM(
        'Residential',
        'Commercial',
        'Industrial',
        'Institutional'
    ) NOT NULL
);
```

### WasteType Table

```sql
CREATE TABLE WasteType (
    TypeID INT AUTO_INCREMENT PRIMARY KEY,
    TypeName VARCHAR(100) NOT NULL UNIQUE,
    DisposalMethod VARCHAR(100) NOT NULL,
    Recyclable BOOLEAN NOT NULL DEFAULT FALSE,
    UnitCost DECIMAL(10,2) NOT NULL,
    CHECK (UnitCost >= 0)
);
```

### Collection Table

```sql
CREATE TABLE Collection (
    CollectionID INT AUTO_INCREMENT PRIMARY KEY,
    CollectorID INT NOT NULL,
    ClientID INT NOT NULL,
    TypeID INT NOT NULL,
    DateCollected DATE NOT NULL,
    Weight DECIMAL(10,2) NOT NULL,

    CHECK (Weight > 0),

    FOREIGN KEY (CollectorID)
        REFERENCES Collector(CollectorID),

    FOREIGN KEY (ClientID)
        REFERENCES Client(ClientID),

    FOREIGN KEY (TypeID)
        REFERENCES WasteType(TypeID)
);
```

### ProcessingPlant Table

```sql
CREATE TABLE ProcessingPlant (
    PlantID INT AUTO_INCREMENT PRIMARY KEY,
    Location VARCHAR(150) NOT NULL,
    Capacity DECIMAL(12,2) NOT NULL,
    Supervisor VARCHAR(100) NOT NULL,

    CHECK (Capacity > 0)
);
```

### Disposal Table

```sql
CREATE TABLE Disposal (
    DisposalID INT AUTO_INCREMENT PRIMARY KEY,
    CollectionID INT NOT NULL,
    PlantID INT NOT NULL,
    DateProcessed DATE NOT NULL,
    Output DECIMAL(10,2) NOT NULL,
    Status ENUM(
        'Pending',
        'Processing',
        'Completed',
        'Rejected'
    ) NOT NULL DEFAULT 'Pending',

    CHECK (Output >= 0),

    FOREIGN KEY (CollectionID)
        REFERENCES Collection(CollectionID)
        ON DELETE CASCADE,

    FOREIGN KEY (PlantID)
        REFERENCES ProcessingPlant(PlantID)
);
```

## 4. Relationships

| Relationship | Cardinality |
|---|---|
| Collector → Collection | One-to-Many |
| Client → Collection | One-to-Many |
| WasteType → Collection | One-to-Many |
| Collection → Disposal | One-to-Many |
| ProcessingPlant → Disposal | One-to-Many |

The foreign keys enforce referential integrity. Deleting a collection also deletes its associated disposal records because the assignment requires CASCADE DELETE.

## 5. Insert Sample Data

### Insert Collectors

```sql
INSERT INTO Collector
(FullName, Zone, Contact, VehicleNo, VehicleCapacityKG)
VALUES
('John Niyonzima', 'Kigali Central', '0788111111', 'RAC101A', 1000),
('Mary Uwase', 'Kicukiro', '0788222222', 'RAC102B', 800),
('Peter Habimana', 'Gasabo', '0788333333', 'RAC103C', 1200),
('Alice Mukamana', 'Nyarugenge', '0788444444', 'RAC104D', 900);
```

### Insert Clients

```sql
INSERT INTO Client
(Name, Address, City, Category)
VALUES
('Green Residence', 'KG 10 Avenue', 'Kigali', 'Residential'),
('City Supermarket', 'KN 5 Road', 'Kigali', 'Commercial'),
('Musanze Hotel', 'Town Centre', 'Musanze', 'Commercial'),
('Rwanda Manufacturing Ltd', 'Industrial Zone', 'Kigali', 'Industrial'),
('University Campus', 'Huye', 'Huye', 'Institutional');
```

### Insert Waste Types

```sql
INSERT INTO WasteType
(TypeName, DisposalMethod, Recyclable, UnitCost)
VALUES
('Plastic', 'Recycling', TRUE, 150),
('Paper', 'Recycling', TRUE, 100),
('Organic Waste', 'Composting', TRUE, 80),
('Metal', 'Metal Recovery', TRUE, 200),
('General Waste', 'Landfill', FALSE, 50);
```

### Insert Processing Plants

```sql
INSERT INTO ProcessingPlant
(Location, Capacity, Supervisor)
VALUES
('Kigali Recycling Centre', 10000, 'David Karemera'),
('Musanze Composting Plant', 6000, 'Eric Nkurunziza'),
('Huye Waste Recovery Centre', 8000, 'Grace Uwamahoro');
```

### Insert Collections

```sql
INSERT INTO Collection
(CollectorID, ClientID, TypeID, DateCollected, Weight)
VALUES
(1, 1, 1, '2026-11-01', 200),
(1, 2, 2, '2026-11-02', 150),
(2, 3, 3, '2026-11-03', 300),
(2, 4, 4, '2026-11-04', 250),
(3, 5, 1, '2026-11-05', 400),
(3, 1, 5, '2026-11-06', 350),
(4, 2, 1, '2026-11-07', 180),
(4, 3, 3, '2026-11-08', 220);
```

### Insert Disposal Records

```sql
INSERT INTO Disposal
(CollectionID, PlantID, DateProcessed, Output, Status)
VALUES
(1, 1, '2026-11-02', 180, 'Completed'),
(2, 1, '2026-11-03', 130, 'Completed'),
(3, 2, '2026-11-04', 270, 'Completed'),
(4, 1, '2026-11-05', 230, 'Completed'),
(5, 3, '2026-11-06', 370, 'Completed'),
(6, 1, '2026-11-07', 300, 'Processing'),
(7, 1, '2026-11-08', 160, 'Completed'),
(8, 2, '2026-11-09', 200, 'Pending');
```

## 6. Task 1 – Define the Schema with Keys and Constraints

All six tables have:
- Primary keys to uniquely identify records.
- Foreign keys to enforce relationships.
- NOT NULL constraints on essential fields.
- CHECK constraints to prevent invalid quantities and costs.
- ENUM constraints for controlled status and category values.

The schema above implements these requirements.

## 7. Task 2 – Apply CASCADE DELETE

The foreign key in the Disposal table already implements the required relationship:

```sql
FOREIGN KEY (CollectionID)
REFERENCES Collection(CollectionID)
ON DELETE CASCADE
```

Test the relationship:

```sql
DELETE FROM Collection
WHERE CollectionID = 1;
```

The disposal record associated with CollectionID 1 is automatically deleted.

Verify:

```sql
SELECT *
FROM Disposal
WHERE CollectionID = 1;
```

Expected result: no records.

## 8. Task 3 – Insert Sample Records

The sample data includes:
- 4 collectors.
- 5 clients.
- 5 waste types.
- 3 processing plants.
- 8 collection records.
- 8 disposal records.

Verify:

```sql
SELECT COUNT(*) AS TotalCollectors FROM Collector;
SELECT COUNT(*) AS TotalClients FROM Client;
SELECT COUNT(*) AS TotalWasteTypes FROM WasteType;
SELECT COUNT(*) AS TotalPlants FROM ProcessingPlant;
SELECT COUNT(*) AS TotalCollections FROM Collection;
SELECT COUNT(*) AS TotalDisposals FROM Disposal;
```

## 9. Task 4 – Retrieve Total Waste Collected by City

```sql
SELECT
    cl.City,
    SUM(c.Weight) AS TotalWasteCollectedKG
FROM Collection c
JOIN Client cl
    ON c.ClientID = cl.ClientID
GROUP BY cl.City
ORDER BY TotalWasteCollectedKG DESC;
```

Explanation:

- JOIN connects collection records to their respective clients.
- SUM calculates the total collected waste.
- GROUP BY groups collections according to city.
- ORDER BY ranks cities from highest to lowest collection volume.

## 10. Task 5 – Update Processing Plant Capacity After New Disposal

The system should reduce available capacity when waste is successfully processed.

A more accurate implementation tracks both total capacity and utilized capacity.

```sql
ALTER TABLE ProcessingPlant
ADD COLUMN UsedCapacity DECIMAL(12,2) NOT NULL DEFAULT 0,
ADD CHECK (UsedCapacity >= 0),
ADD CHECK (UsedCapacity <= Capacity);
```

Create a trigger to update capacity when a disposal is inserted as Completed:

```sql
DELIMITER //

CREATE TRIGGER trg_update_plant_capacity
AFTER INSERT ON Disposal
FOR EACH ROW
BEGIN
    IF NEW.Status = 'Completed' THEN

        UPDATE ProcessingPlant
        SET UsedCapacity = UsedCapacity + NEW.Output
        WHERE PlantID = NEW.PlantID;

    END IF;
END //

DELIMITER ;
```

For production use, a separate BEFORE INSERT trigger should validate that the plant has enough remaining capacity. Updates from Pending to Completed and disposal deletions should also adjust the capacity totals.

Check plant utilization:

```sql
SELECT
    PlantID,
    Location,
    Capacity,
    UsedCapacity,
    Capacity - UsedCapacity AS RemainingCapacity
FROM ProcessingPlant;
```

## 11. Task 6 – Identify Collectors with the Highest Recycling Output

```sql
SELECT
    co.CollectorID,
    co.FullName,
    SUM(d.Output) AS TotalRecyclingOutput
FROM Collector co
JOIN Collection c
    ON co.CollectorID = c.CollectorID
JOIN WasteType wt
    ON c.TypeID = wt.TypeID
JOIN Disposal d
    ON c.CollectionID = d.CollectionID
WHERE wt.Recyclable = TRUE
  AND d.Status = 'Completed'
GROUP BY co.CollectorID, co.FullName
ORDER BY TotalRecyclingOutput DESC;
```

This query considers only:
- Recyclable waste types.
- Completed disposal operations.

It ranks collectors according to the total processed output.

## 12. Task 7 – Create a View Summarizing Processed Waste per Plant

```sql
CREATE VIEW vw_processed_waste_per_plant AS
SELECT
    p.PlantID,
    p.Location,
    COUNT(d.DisposalID) AS TotalDisposalRecords,
    COALESCE(SUM(d.Output), 0) AS TotalProcessedWaste,
    p.Capacity,
    p.UsedCapacity,
    p.Capacity - p.UsedCapacity AS RemainingCapacity
FROM ProcessingPlant p
LEFT JOIN Disposal d
    ON p.PlantID = d.PlantID
   AND d.Status = 'Completed'
GROUP BY
    p.PlantID,
    p.Location,
    p.Capacity,
    p.UsedCapacity;
```

Retrieve the report:

```sql
SELECT *
FROM vw_processed_waste_per_plant;
```

A view provides a reusable reporting query without requiring the full JOIN statement every time.

## 13. Task 8 – Implement a Trigger Blocking Collections Above Vehicle Capacity

```sql
DELIMITER //

CREATE TRIGGER trg_check_vehicle_capacity
BEFORE INSERT ON Collection
FOR EACH ROW
BEGIN
    DECLARE max_capacity DECIMAL(10,2);

    SELECT VehicleCapacityKG
    INTO max_capacity
    FROM Collector
    WHERE CollectorID = NEW.CollectorID;

    IF NEW.Weight > max_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Collection rejected: waste weight exceeds vehicle capacity';
    END IF;
END //

DELIMITER ;
```

Test the trigger:

```sql
-- This should succeed.
INSERT INTO Collection
(CollectorID, ClientID, TypeID, DateCollected, Weight)
VALUES
(1, 1, 1, CURDATE(), 500);

-- This should fail because Collector 1 has a capacity of 1,000 KG.
INSERT INTO Collection
(CollectorID, ClientID, TypeID, DateCollected, Weight)
VALUES
(1, 2, 1, CURDATE(), 1500);
```

The second statement is rejected because the collection exceeds the assigned vehicle's capacity.

## 14. Additional Examination Queries

### Total Waste Collected by Waste Type

```sql
SELECT
    wt.TypeName,
    SUM(c.Weight) AS TotalWeight
FROM WasteType wt
JOIN Collection c
    ON wt.TypeID = c.TypeID
GROUP BY wt.TypeID, wt.TypeName;
```

### Collection History by Collector

```sql
SELECT
    co.FullName,
    cl.Name AS ClientName,
    wt.TypeName,
    c.Weight,
    c.DateCollected
FROM Collection c
JOIN Collector co
    ON c.CollectorID = co.CollectorID
JOIN Client cl
    ON c.ClientID = cl.ClientID
JOIN WasteType wt
    ON c.TypeID = wt.TypeID
ORDER BY c.DateCollected DESC;
```

### Recycling Rate

```sql
SELECT
    ROUND(
        SUM(CASE
            WHEN wt.Recyclable = TRUE THEN c.Weight
            ELSE 0
        END) / NULLIF(SUM(c.Weight), 0) * 100,
        2
    ) AS RecyclingCollectionRate
FROM Collection c
JOIN WasteType wt
    ON c.TypeID = wt.TypeID;
```

## 15. Important Examination Notes

1. A foreign key connects two related tables and maintains referential integrity.
2. `ON DELETE CASCADE` automatically deletes dependent records when a parent record is deleted.
3. `SUM()` calculates total waste collected or processed.
4. `GROUP BY` groups collection records by city, collector, or waste type.
5. A VIEW stores a reusable SQL query.
6. A BEFORE INSERT trigger validates a new collection before it is saved.
7. An AFTER INSERT trigger performs an operation after a record has been inserted.

**Important distinction:** Collection weight and processing output are different measurements. Collection records represent waste received, while disposal output represents the amount produced after processing. They should not be treated as interchangeable.

---

# STUDENT 28 – Beverage Factory Distribution and Sales Database

## 1. System Overview

The Beverage Factory Distribution and Sales Database manages products, production batches, distributors, deliveries, invoices, and payments.

The system tracks:
- Beverage production and expiry dates.
- Product quantities delivered to distributors.
- Sales revenue by region.
- Outstanding invoices.
- Distributor payments.
- Revenue generated by individual products.

### Important Design Consideration

The original Batch table does not include a batch status field, although Task 8 requires expired batches to be marked automatically.

This solution adds a `Status` column to the Batch table.

## 2. Database Creation

```sql
CREATE DATABASE BeverageDistributionDB;
USE BeverageDistributionDB;
```

## 3. Table Creation

### Product Table

```sql
CREATE TABLE Product (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Category VARCHAR(80) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    VolumeML INT NOT NULL,
    Status ENUM('Active', 'Inactive') DEFAULT 'Active',

    CHECK (UnitPrice > 0),
    CHECK (VolumeML > 0)
);
```

### Batch Table

```sql
CREATE TABLE Batch (
    BatchID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT NOT NULL,
    ProductionDate DATE NOT NULL,
    Quantity INT NOT NULL,
    ExpiryDate DATE NOT NULL,
    Status ENUM('Available', 'Expired', 'Depleted')
        NOT NULL DEFAULT 'Available',

    CHECK (Quantity >= 0),
    CHECK (ExpiryDate > ProductionDate),

    FOREIGN KEY (ProductID)
        REFERENCES Product(ProductID)
);
```

### Distributor Table

```sql
CREATE TABLE Distributor (
    DistributorID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(120) NOT NULL,
    Contact VARCHAR(20),
    Region VARCHAR(100) NOT NULL,
    LicenseNo VARCHAR(50) NOT NULL UNIQUE
);
```

### Delivery Table

```sql
CREATE TABLE Delivery (
    DeliveryID INT AUTO_INCREMENT PRIMARY KEY,
    BatchID INT NOT NULL,
    DistributorID INT NOT NULL,
    DateDelivered DATE NOT NULL,
    Quantity INT NOT NULL,

    CHECK (Quantity > 0),

    FOREIGN KEY (BatchID)
        REFERENCES Batch(BatchID),

    FOREIGN KEY (DistributorID)
        REFERENCES Distributor(DistributorID)
);
```

### Invoice Table

```sql
CREATE TABLE Invoice (
    InvoiceID INT AUTO_INCREMENT PRIMARY KEY,
    DeliveryID INT NOT NULL UNIQUE,
    TotalAmount DECIMAL(12,2) NOT NULL,
    DueDate DATE NOT NULL,
    Status ENUM(
        'Unpaid',
        'Partially Paid',
        'Paid',
        'Overdue'
    ) NOT NULL DEFAULT 'Unpaid',

    CHECK (TotalAmount > 0),

    FOREIGN KEY (DeliveryID)
        REFERENCES Delivery(DeliveryID)
);
```

### Payment Table

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    InvoiceID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    Method ENUM(
        'Cash',
        'Bank Transfer',
        'Mobile Money',
        'Card'
    ) NOT NULL,

    CHECK (Amount > 0),

    FOREIGN KEY (InvoiceID)
        REFERENCES Invoice(InvoiceID)
        ON DELETE CASCADE
);
```

## 4. Relationships

| Relationship | Cardinality |
|---|---|
| Product → Batch | One-to-Many |
| Batch → Delivery | One-to-Many |
| Distributor → Delivery | One-to-Many |
| Delivery → Invoice | One-to-One |
| Invoice → Payment | One-to-One |

The `UNIQUE` constraint on `Invoice.DeliveryID` ensures that one delivery cannot generate multiple invoices.

The `UNIQUE` constraint on `Payment.InvoiceID` ensures one payment record per invoice, following the supplied relationship.

**Limitation:** The one-to-one payment structure does not support multiple installments or partial payments. A real distribution platform would normally use a one-to-many Invoice → Payment relationship.

## 5. Insert Sample Data

### Insert Products

```sql
INSERT INTO Product
(ProductName, Category, UnitPrice, VolumeML, Status)
VALUES
('Sparkling Water', 'Water', 500, 500, 'Active'),
('Orange Juice', 'Juice', 1200, 500, 'Active'),
('Apple Juice', 'Juice', 1300, 500, 'Active'),
('Cola Drink', 'Soft Drink', 800, 500, 'Active'),
('Energy Drink', 'Energy Drink', 1500, 330, 'Active');
```

### Insert Batches

```sql
INSERT INTO Batch
(ProductID, ProductionDate, Quantity, ExpiryDate, Status)
VALUES
(1, '2026-10-01', 5000, '2027-10-01', 'Available'),
(2, '2026-10-05', 3000, '2027-04-05', 'Available'),
(3, '2026-10-08', 2500, '2027-04-08', 'Available'),
(4, '2026-10-10', 4000, '2027-10-10', 'Available'),
(5, '2026-10-12', 2000, '2027-05-12', 'Available');
```

### Insert Distributors

```sql
INSERT INTO Distributor
(Name, Contact, Region, LicenseNo)
VALUES
('Kigali Beverage Distributors', '0788111111', 'Kigali', 'LIC001'),
('Northern Drinks Ltd', '0788222222', 'Northern Province', 'LIC002'),
('Eastern Supply Company', '0788333333', 'Eastern Province', 'LIC003');
```

### Insert Deliveries

```sql
INSERT INTO Delivery
(BatchID, DistributorID, DateDelivered, Quantity)
VALUES
(1, 1, '2026-11-01', 500),
(2, 1, '2026-11-02', 300),
(3, 2, '2026-11-03', 200),
(4, 2, '2026-11-04', 400),
(5, 3, '2026-11-05', 150),
(1, 3, '2026-11-06', 250),
(2, 2, '2026-11-07', 350),
(3, 1, '2026-11-08', 100),
(4, 3, '2026-11-09', 300),
(5, 2, '2026-11-10', 200);
```

### Insert Invoices

The invoice amount is calculated using delivery quantity multiplied by the product's unit price.

```sql
INSERT INTO Invoice
(DeliveryID, TotalAmount, DueDate, Status)
SELECT
    d.DeliveryID,
    d.Quantity * p.UnitPrice,
    DATE_ADD(d.DateDelivered, INTERVAL 30 DAY),
    'Unpaid'
FROM Delivery d
JOIN Batch b
    ON d.BatchID = b.BatchID
JOIN Product p
    ON b.ProductID = p.ProductID;
```

### Insert Payments

```sql
INSERT INTO Payment
(InvoiceID, Amount, PaymentDate, Method)
VALUES
(1, 250000, '2026-11-10', 'Bank Transfer'),
(2, 360000, '2026-11-11', 'Mobile Money'),
(3, 260000, '2026-11-12', 'Cash'),
(4, 320000, '2026-11-13', 'Bank Transfer'),
(5, 225000, '2026-11-14', 'Mobile Money');
```

## 6. Task 1 – Create the Schema with PK, FK and Domain Constraints

The six tables implement:
- Primary keys for unique identification.
- Foreign keys for relationships.
- NOT NULL for mandatory attributes.
- CHECK constraints for positive prices, quantities, and volumes.
- ENUM constraints for controlled status and payment values.
- UNIQUE constraints for one-to-one relationships.

The table definitions above implement these requirements.

## 7. Task 2 – Apply CASCADE DELETE Between Invoice and Payment

The Payment table contains:

```sql
FOREIGN KEY (InvoiceID)
REFERENCES Invoice(InvoiceID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM Invoice
WHERE InvoiceID = 1;
```

Verify:

```sql
SELECT *
FROM Payment
WHERE InvoiceID = 1;
```

The payment record is automatically removed.

## 8. Task 3 – Insert Products, Distributors and Deliveries

The sample dataset contains:
- 5 products.
- 5 production batches.
- 3 distributors.
- 10 deliveries.
- 10 invoices.
- 5 payments.

Verify:

```sql
SELECT COUNT(*) AS TotalProducts FROM Product;
SELECT COUNT(*) AS TotalDistributors FROM Distributor;
SELECT COUNT(*) AS TotalDeliveries FROM Delivery;
SELECT COUNT(*) AS TotalInvoices FROM Invoice;
SELECT COUNT(*) AS TotalPayments FROM Payment;
```

## 9. Task 4 – Retrieve Total Sales per Region

```sql
SELECT
    dis.Region,
    SUM(i.TotalAmount) AS TotalSales
FROM Distributor dis
JOIN Delivery d
    ON dis.DistributorID = d.DistributorID
JOIN Invoice i
    ON d.DeliveryID = i.DeliveryID
GROUP BY dis.Region
ORDER BY TotalSales DESC;
```

Explanation:

- Distributor identifies the region.
- Delivery connects the distributor to the delivered products.
- Invoice provides the sales amount.
- SUM calculates total sales for each region.

This query measures invoiced sales, not necessarily cash received.

## 10. Task 5 – Update Invoice Status After Payment Completion

The supplied structure allows one payment per invoice.

Create a trigger that marks an invoice as Paid when its payment covers the invoice amount.

```sql
DELIMITER //

CREATE TRIGGER trg_update_invoice_status
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN

    UPDATE Invoice
    SET Status =
        CASE
            WHEN NEW.Amount >= TotalAmount THEN 'Paid'
            ELSE 'Partially Paid'
        END
    WHERE InvoiceID = NEW.InvoiceID;

END //

DELIMITER ;
```

The trigger uses the payment amount to determine the invoice status.

Check:

```sql
SELECT
    InvoiceID,
    TotalAmount,
    Status
FROM Invoice;
```

**Important:** This trigger handles payment insertion. If payments can be updated or deleted, corresponding triggers are required. The current one-payment-per-invoice design also limits installment payments.

## 11. Task 6 – Identify Distributors with Overdue Invoices

```sql
SELECT
    dis.DistributorID,
    dis.Name,
    dis.Region,
    i.InvoiceID,
    i.TotalAmount,
    i.DueDate
FROM Distributor dis
JOIN Delivery d
    ON dis.DistributorID = d.DistributorID
JOIN Invoice i
    ON d.DeliveryID = i.DeliveryID
WHERE i.DueDate < CURDATE()
  AND i.Status <> 'Paid'
ORDER BY i.DueDate;
```

This query identifies invoices whose due dates have passed and that are not fully paid.

An alternative query that first updates overdue invoice statuses is:

```sql
UPDATE Invoice
SET Status = 'Overdue'
WHERE DueDate < CURDATE()
  AND Status IN ('Unpaid', 'Partially Paid');
```

## 12. Task 7 – Create a View Showing Total Revenue per Product

```sql
CREATE VIEW vw_revenue_per_product AS
SELECT
    p.ProductID,
    p.ProductName,
    p.Category,
    SUM(d.Quantity) AS TotalQuantityDelivered,
    SUM(i.TotalAmount) AS TotalRevenue
FROM Product p
JOIN Batch b
    ON p.ProductID = b.ProductID
JOIN Delivery d
    ON b.BatchID = d.BatchID
JOIN Invoice i
    ON d.DeliveryID = i.DeliveryID
GROUP BY
    p.ProductID,
    p.ProductName,
    p.Category;
```

Retrieve the report:

```sql
SELECT *
FROM vw_revenue_per_product
ORDER BY TotalRevenue DESC;
```

The view calculates invoiced revenue for each product based on its deliveries.

## 13. Task 8 – Implement a Trigger Marking Expired Batches

A common examination mistake is assuming that a trigger runs automatically when the date changes.

A MySQL trigger only executes when an INSERT, UPDATE, or DELETE event occurs. It cannot independently wake up every day to check expiry dates.

Therefore, use:
1. A trigger to check the batch expiry date when a batch is inserted or updated.
2. A scheduled event to check all batches daily.

### Create the Trigger

```sql
DELIMITER //

CREATE TRIGGER trg_check_batch_expiry
BEFORE INSERT ON Batch
FOR EACH ROW
BEGIN

    IF NEW.ExpiryDate < CURDATE() THEN
        SET NEW.Status = 'Expired';
    END IF;

END //

DELIMITER ;
```

Create an UPDATE trigger as well:

```sql
DELIMITER //

CREATE TRIGGER trg_check_batch_expiry_update
BEFORE UPDATE ON Batch
FOR EACH ROW
BEGIN

    IF NEW.ExpiryDate < CURDATE() THEN
        SET NEW.Status = 'Expired';
    END IF;

END //

DELIMITER ;
```

### Create a Daily Scheduled Event

First, enable the MySQL event scheduler:

```sql
SET GLOBAL event_scheduler = ON;
```

Then create the event:

```sql
CREATE EVENT ev_mark_expired_batches
ON SCHEDULE EVERY 1 DAY
DO
    UPDATE Batch
    SET Status = 'Expired'
    WHERE ExpiryDate < CURDATE()
      AND Status = 'Available';
```

Check expired batches:

```sql
SELECT *
FROM Batch
WHERE Status = 'Expired';
```

The scheduled event is responsible for detecting batches that become expired even when nobody inserts or updates a record.

## 14. Additional Examination Queries

### Retrieve All Deliveries with Product and Distributor Details

```sql
SELECT
    d.DeliveryID,
    p.ProductName,
    dis.Name AS DistributorName,
    dis.Region,
    d.Quantity,
    d.DateDelivered
FROM Delivery d
JOIN Batch b
    ON d.BatchID = b.BatchID
JOIN Product p
    ON b.ProductID = p.ProductID
JOIN Distributor dis
    ON d.DistributorID = dis.DistributorID;
```

### Calculate Total Payments Received

```sql
SELECT
    SUM(Amount) AS TotalPaymentsReceived
FROM Payment;
```

### Retrieve Products with Low Remaining Batch Stock

```sql
SELECT
    p.ProductName,
    SUM(b.Quantity) AS TotalBatchQuantity
FROM Product p
JOIN Batch b
    ON p.ProductID = b.ProductID
WHERE b.Status = 'Available'
GROUP BY p.ProductID, p.ProductName
HAVING SUM(b.Quantity) < 500;
```

**Note:** This is only a report of recorded batch quantities. The current schema does not reduce batch quantity after deliveries. A production implementation should decrement inventory when a delivery is created and prevent deliveries from exceeding available batch stock.

## 15. Important Examination Notes

1. A production batch represents a quantity of a product manufactured at a particular time.
2. A distributor receives products through delivery records.
3. An invoice records the amount owed for a delivery.
4. A payment records money received against an invoice.
5. `GROUP BY` supports regional and product-level sales analysis.
6. `HAVING` filters grouped results.
7. Triggers respond to database events.
8. MySQL scheduled events support recurring database operations.
9. `CURDATE()` returns the current date.
10. `DATE_ADD()` calculates a future date.

---

# STUDENT 29 – Banking Transaction and Customer Service Database

## 1. System Overview

The Banking Transaction and Customer Service Database manages customers, accounts, tellers, transactions, loans, and loan repayments.

The database supports:
- Customer account management.
- Deposits and withdrawals.
- Account balance updates.
- Teller transaction monitoring.
- Loan management.
- Loan repayment reporting.
- Prevention of withdrawals that exceed available balances.

### Important Design Adjustment

The assignment names one table `Transaction`. Because `TRANSACTION` is a MySQL keyword, this implementation uses `BankTransaction` as the table name to avoid SQL syntax conflicts.

The database also uses a transaction trigger to update account balances automatically.

## 2. Database Creation

```sql
CREATE DATABASE BankingDB;
USE BankingDB;
```

## 3. Table Creation

### Customer Table

```sql
CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Email VARCHAR(120) UNIQUE,
    Phone VARCHAR(20) NOT NULL,
    City VARCHAR(80) NOT NULL
);
```

### Account Table

```sql
CREATE TABLE Account (
    AccountID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    AccountType ENUM(
        'Savings',
        'Current',
        'Business'
    ) NOT NULL,
    Balance DECIMAL(15,2) NOT NULL DEFAULT 0,
    DateOpened DATE NOT NULL,
    Status ENUM(
        'Active',
        'Inactive',
        'Frozen',
        'Closed'
    ) NOT NULL DEFAULT 'Active',

    CHECK (Balance >= 0),

    FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID)
);
```

### Teller Table

```sql
CREATE TABLE Teller (
    TellerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Branch VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL
);
```

### BankTransaction Table

```sql
CREATE TABLE BankTransaction (
    TransID INT AUTO_INCREMENT PRIMARY KEY,
    AccountID INT NOT NULL,
    TellerID INT NOT NULL,
    Amount DECIMAL(15,2) NOT NULL,
    Type ENUM(
        'Deposit',
        'Withdrawal'
    ) NOT NULL,
    DatePerformed DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CHECK (Amount > 0),

    FOREIGN KEY (AccountID)
        REFERENCES Account(AccountID),

    FOREIGN KEY (TellerID)
        REFERENCES Teller(TellerID)
);
```

### Loan Table

```sql
CREATE TABLE Loan (
    LoanID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    Amount DECIMAL(15,2) NOT NULL,
    InterestRate DECIMAL(5,2) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status ENUM(
        'Pending',
        'Approved',
        'Active',
        'Completed',
        'Defaulted'
    ) NOT NULL DEFAULT 'Pending',

    CHECK (Amount > 0),
    CHECK (InterestRate >= 0),
    CHECK (EndDate > StartDate),

    FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID)
);
```

### Payment Table

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    LoanID INT NOT NULL,
    Amount DECIMAL(15,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    Mode ENUM(
        'Cash',
        'Bank Transfer',
        'Mobile Money',
        'Card'
    ) NOT NULL,

    CHECK (Amount > 0),

    FOREIGN KEY (LoanID)
        REFERENCES Loan(LoanID)
        ON DELETE CASCADE
);
```

## 4. Relationships

| Relationship | Cardinality |
|---|---|
| Customer → Account | One-to-Many |
| Account → BankTransaction | One-to-Many |
| Teller → BankTransaction | One-to-Many |
| Customer → Loan | One-to-Many |
| Loan → Payment | One-to-Many |

A customer can own several accounts and loans. Each account can have multiple transactions, and each loan can have multiple repayment records.

## 5. Insert Sample Data

### Insert Customers

```sql
INSERT INTO Customer
(FullName, Email, Phone, City)
VALUES
('John Nkurunziza', 'john@example.com', '0788111111', 'Kigali'),
('Mary Uwase', 'mary@example.com', '0788222222', 'Huye'),
('Peter Habimana', 'peter@example.com', '0788333333', 'Musanze'),
('Alice Mukamana', 'alice@example.com', '0788444444', 'Rubavu'),
('David Karemera', 'david@example.com', '0788555555', 'Kigali');
```

### Insert Accounts

```sql
INSERT INTO Account
(CustomerID, AccountType, Balance, DateOpened, Status)
VALUES
(1, 'Savings', 500000, '2025-01-10', 'Active'),
(1, 'Current', 250000, '2025-02-15', 'Active'),
(2, 'Savings', 750000, '2025-03-01', 'Active'),
(3, 'Business', 1200000, '2025-04-10', 'Active'),
(4, 'Savings', 350000, '2025-05-05', 'Active'),
(5, 'Current', 900000, '2025-06-20', 'Active');
```

### Insert Tellers

```sql
INSERT INTO Teller
(FullName, Branch, Contact)
VALUES
('Eric Niyonzima', 'Kigali Main Branch', '0788666111'),
('Grace Uwamahoro', 'Huye Branch', '0788666222'),
('Samuel Mugisha', 'Musanze Branch', '0788666333');
```

### Insert Loans

```sql
INSERT INTO Loan
(CustomerID, Amount, InterestRate, StartDate, EndDate, Status)
VALUES
(1, 1000000, 12.5, '2026-01-01', '2027-01-01', 'Active'),
(2, 500000, 10.0, '2026-02-01', '2027-02-01', 'Active'),
(3, 1500000, 14.0, '2026-03-01', '2027-03-01', 'Active'),
(4, 800000, 11.5, '2026-04-01', '2027-04-01', 'Approved'),
(5, 600000, 9.5, '2026-05-01', '2027-05-01', 'Active');
```

### Insert Bank Transactions

```sql
INSERT INTO BankTransaction
(AccountID, TellerID, Amount, Type, DatePerformed)
VALUES
(1, 1, 100000, 'Deposit', '2026-11-01 09:00:00'),
(1, 1, 50000, 'Withdrawal', '2026-11-02 10:00:00'),
(2, 2, 75000, 'Deposit', '2026-11-03 11:00:00'),
(3, 2, 100000, 'Withdrawal', '2026-11-04 12:00:00'),
(4, 3, 200000, 'Deposit', '2026-11-05 13:00:00'),
(5, 1, 30000, 'Withdrawal', '2026-11-06 14:00:00'),
(6, 3, 150000, 'Deposit', '2026-11-07 15:00:00'),
(1, 2, 25000, 'Deposit', '2026-11-08 09:30:00'),
(3, 1, 50000, 'Deposit', '2026-11-09 10:30:00'),
(4, 3, 100000, 'Withdrawal', '2026-11-10 11:30:00');
```

The initial account balances above are starting balances. Because these sample transactions are inserted before the balance triggers are created below, the account balances are not changed by those earlier inserts.

### Insert Loan Payments

```sql
INSERT INTO Payment
(LoanID, Amount, PaymentDate, Mode)
VALUES
(1, 100000, '2026-06-01', 'Bank Transfer'),
(1, 150000, '2026-07-01', 'Mobile Money'),
(2, 50000, '2026-07-05', 'Cash'),
(3, 200000, '2026-08-01', 'Bank Transfer'),
(4, 100000, '2026-08-15', 'Mobile Money'),
(5, 75000, '2026-09-01', 'Cash');
```

## 6. Task 1 – Create All Tables with Integrity Constraints

The database includes:
- Primary keys for unique identification.
- Foreign keys to connect customers, accounts, tellers, transactions, loans, and payments.
- NOT NULL constraints for mandatory fields.
- CHECK constraints for positive transaction amounts and valid loan values.
- ENUM constraints for account types, transaction types, loan statuses, and payment methods.
- UNIQUE constraints for customer email addresses.

The six table definitions above implement these requirements.

## 7. Task 2 – Apply CASCADE DELETE Between Loan and Payment

The Payment table uses:

```sql
FOREIGN KEY (LoanID)
REFERENCES Loan(LoanID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM Loan
WHERE LoanID = 1;
```

Verify:

```sql
SELECT *
FROM Payment
WHERE LoanID = 1;
```

The associated payment records are automatically deleted.

**Practical consideration:** In a real banking system, deleting historical loans and financial transactions is generally inappropriate. Records should normally be retained for audit and regulatory purposes. CASCADE DELETE is implemented here because the assignment explicitly requires it.

## 8. Task 3 – Insert Five Customers and Ten Transactions

The sample data includes:
- 5 customers.
- 6 accounts.
- 3 tellers.
- 5 loans.
- 10 bank transactions.
- 6 loan repayment records.

Verify:

```sql
SELECT COUNT(*) AS TotalCustomers FROM Customer;
SELECT COUNT(*) AS TotalAccounts FROM Account;
SELECT COUNT(*) AS TotalTellers FROM Teller;
SELECT COUNT(*) AS TotalLoans FROM Loan;
SELECT COUNT(*) AS TotalTransactions FROM BankTransaction;
SELECT COUNT(*) AS TotalLoanPayments FROM Payment;
```

## 9. Task 4 – Retrieve Customers with the Highest Account Balances

```sql
SELECT
    c.CustomerID,
    c.FullName,
    SUM(a.Balance) AS TotalAccountBalance
FROM Customer c
JOIN Account a
    ON c.CustomerID = a.CustomerID
GROUP BY
    c.CustomerID,
    c.FullName
ORDER BY TotalAccountBalance DESC;
```

Explanation:

- JOIN connects customers to their accounts.
- SUM calculates the total balance across each customer's accounts.
- GROUP BY produces one result per customer.
- ORDER BY ranks customers by total account balance.

To retrieve only the customer with the highest balance:

```sql
SELECT
    c.FullName,
    SUM(a.Balance) AS TotalAccountBalance
FROM Customer c
JOIN Account a
    ON c.CustomerID = a.CustomerID
GROUP BY c.CustomerID, c.FullName
ORDER BY TotalAccountBalance DESC
LIMIT 1;
```

## 10. Task 5 – Update Account Balance After a Transaction

A deposit increases the account balance. A withdrawal decreases it.

### Create a BEFORE INSERT Trigger to Prevent Invalid Withdrawals

```sql
DELIMITER //

CREATE TRIGGER trg_validate_withdrawal
BEFORE INSERT ON BankTransaction
FOR EACH ROW
BEGIN

    DECLARE current_balance DECIMAL(15,2);
    DECLARE account_status VARCHAR(20);

    SELECT Balance, Status
    INTO current_balance, account_status
    FROM Account
    WHERE AccountID = NEW.AccountID;

    IF account_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Transaction rejected: account is not active';
    END IF;

    IF NEW.Type = 'Withdrawal'
       AND NEW.Amount > current_balance THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Transaction rejected: insufficient account balance';

    END IF;

END //

DELIMITER ;
```

### Create an AFTER INSERT Trigger to Update Account Balance

```sql
DELIMITER //

CREATE TRIGGER trg_update_account_balance
AFTER INSERT ON BankTransaction
FOR EACH ROW
BEGIN

    IF NEW.Type = 'Deposit' THEN

        UPDATE Account
        SET Balance = Balance + NEW.Amount
        WHERE AccountID = NEW.AccountID;

    ELSEIF NEW.Type = 'Withdrawal' THEN

        UPDATE Account
        SET Balance = Balance - NEW.Amount
        WHERE AccountID = NEW.AccountID;

    END IF;

END //

DELIMITER ;
```

### Test the Triggers

```sql
-- Deposit of 100,000 into Account 1.
INSERT INTO BankTransaction
(AccountID, TellerID, Amount, Type)
VALUES
(1, 1, 100000, 'Deposit');
```

Check the balance:

```sql
SELECT AccountID, Balance
FROM Account
WHERE AccountID = 1;
```

Test a withdrawal:

```sql
-- This succeeds only if the account has enough funds.
INSERT INTO BankTransaction
(AccountID, TellerID, Amount, Type)
VALUES
(1, 1, 50000, 'Withdrawal');
```

Test an excessive withdrawal:

```sql
-- This should fail if the account balance is below 10,000,000.
INSERT INTO BankTransaction
(AccountID, TellerID, Amount, Type)
VALUES
(1, 1, 10000000, 'Withdrawal');
```

The BEFORE INSERT trigger rejects the excessive withdrawal.

**Important concurrency note:** A production banking system must protect the balance check and update against concurrent transactions. A robust implementation uses a transaction and locks the account row with `SELECT ... FOR UPDATE`, or uses a conditional atomic UPDATE. The simple trigger demonstrates the required validation logic but should not be treated as a complete banking-grade ledger.

## 11. Task 6 – Identify Tellers Handling the Most Transactions

```sql
SELECT
    t.TellerID,
    t.FullName,
    t.Branch,
    COUNT(bt.TransID) AS TotalTransactions,
    SUM(bt.Amount) AS TotalTransactionValue
FROM Teller t
JOIN BankTransaction bt
    ON t.TellerID = bt.TellerID
GROUP BY
    t.TellerID,
    t.FullName,
    t.Branch
ORDER BY TotalTransactions DESC;
```

This query calculates:
- The number of transactions handled by each teller.
- The total monetary value of those transactions.

To identify only the teller handling the most transactions:

```sql
SELECT
    t.FullName,
    t.Branch,
    COUNT(bt.TransID) AS TotalTransactions
FROM Teller t
JOIN BankTransaction bt
    ON t.TellerID = bt.TellerID
GROUP BY t.TellerID, t.FullName, t.Branch
ORDER BY TotalTransactions DESC
LIMIT 1;
```

## 12. Task 7 – Create a View Showing Total Loan Repayments per Month

```sql
CREATE VIEW vw_monthly_loan_repayments AS
SELECT
    YEAR(PaymentDate) AS PaymentYear,
    MONTH(PaymentDate) AS PaymentMonth,
    MONTHNAME(PaymentDate) AS MonthName,
    COUNT(PaymentID) AS NumberOfPayments,
    SUM(Amount) AS TotalRepayments
FROM Payment
GROUP BY
    YEAR(PaymentDate),
    MONTH(PaymentDate),
    MONTHNAME(PaymentDate);
```

Retrieve the monthly report:

```sql
SELECT *
FROM vw_monthly_loan_repayments
ORDER BY PaymentYear, PaymentMonth;
```

Explanation:

- YEAR extracts the year from the payment date.
- MONTH extracts the month number.
- MONTHNAME returns the month name.
- SUM calculates total repayments.
- GROUP BY combines payments made in the same month and year.

## 13. Task 8 – Implement a Trigger Blocking Withdrawals Exceeding Current Balance

The BEFORE INSERT trigger created in Task 5 already implements this requirement.

The essential validation is:

```sql
IF NEW.Type = 'Withdrawal'
   AND NEW.Amount > current_balance THEN

    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT =
    'Transaction rejected: insufficient account balance';

END IF;
```

This ensures that a withdrawal cannot be recorded if the requested amount is greater than the available balance.

The trigger also checks whether the account is active before allowing a transaction.

## 14. Additional Examination Queries

### Retrieve All Transactions with Customer and Teller Details

```sql
SELECT
    bt.TransID,
    c.FullName AS CustomerName,
    a.AccountID,
    a.AccountType,
    t.FullName AS TellerName,
    bt.Amount,
    bt.Type,
    bt.DatePerformed
FROM BankTransaction bt
JOIN Account a
    ON bt.AccountID = a.AccountID
JOIN Customer c
    ON a.CustomerID = c.CustomerID
JOIN Teller t
    ON bt.TellerID = t.TellerID
ORDER BY bt.DatePerformed DESC;
```

### Retrieve Customers with Active Loans

```sql
SELECT
    c.FullName,
    l.LoanID,
    l.Amount,
    l.InterestRate,
    l.StartDate,
    l.EndDate,
    l.Status
FROM Customer c
JOIN Loan l
    ON c.CustomerID = l.CustomerID
WHERE l.Status = 'Active';
```

### Calculate Total Loan Repayments per Customer

```sql
SELECT
    c.CustomerID,
    c.FullName,
    SUM(p.Amount) AS TotalRepaid
FROM Customer c
JOIN Loan l
    ON c.CustomerID = l.CustomerID
JOIN Payment p
    ON l.LoanID = p.LoanID
GROUP BY c.CustomerID, c.FullName
ORDER BY TotalRepaid DESC;
```

### Calculate Outstanding Loan Principal

```sql
SELECT
    l.LoanID,
    c.FullName,
    l.Amount AS OriginalLoanAmount,
    COALESCE(SUM(p.Amount), 0) AS TotalRepaid,
    l.Amount - COALESCE(SUM(p.Amount), 0) AS OutstandingPrincipal
FROM Loan l
JOIN Customer c
    ON l.CustomerID = c.CustomerID
LEFT JOIN Payment p
    ON l.LoanID = p.LoanID
GROUP BY
    l.LoanID,
    c.FullName,
    l.Amount
ORDER BY OutstandingPrincipal DESC;
```

This calculation subtracts repayments from the original loan amount. It does not include accrued interest, fees, or penalties.

### Calculate Total Deposits and Withdrawals

```sql
SELECT
    AccountID,
    SUM(
        CASE
            WHEN Type = 'Deposit' THEN Amount
            ELSE 0
        END
    ) AS TotalDeposits,
    SUM(
        CASE
            WHEN Type = 'Withdrawal' THEN Amount
            ELSE 0
        END
    ) AS TotalWithdrawals
FROM BankTransaction
GROUP BY AccountID;
```

## 15. Important Examination Notes

1. A primary key uniquely identifies a record.
2. A foreign key establishes a relationship between tables.
3. A deposit increases an account balance.
4. A withdrawal decreases an account balance.
5. A trigger can validate a transaction before insertion.
6. An AFTER INSERT trigger can update the account balance after a successful transaction.
7. `SIGNAL SQLSTATE '45000'` raises a user-defined error and rejects an invalid operation.
8. `SUM()` calculates total transaction values and loan repayments.
9. `COUNT()` calculates the number of transactions handled by a teller.
10. `COALESCE()` replaces NULL values with a specified alternative.
11. A VIEW provides a reusable reporting query.
12. `SELECT ... FOR UPDATE` is useful for protecting financial balance checks in transactional applications.

**Critical distinction:** The `Account.Balance` column stores the current account balance, while `BankTransaction` stores the history of financial movements. Keeping both consistent is essential. In real banking systems, transaction records should be immutable and supported by a properly designed ledger and audit trail.

---


# STUDENT 30 – Online Learning Feedback and Course Evaluation System

## 1. System Overview

The Online Learning Feedback and Course Evaluation System manages departments, instructors, courses, students, feedback submissions, and evaluation summaries.

It enables an educational institution to:
- Collect student feedback about courses.
- Calculate average course ratings.
- Evaluate instructor performance.
- Identify poorly rated courses.
- Compare course performance across departments.
- Maintain updated evaluation summaries.

## 2. Database Creation

```sql
CREATE DATABASE LearningFeedbackDB;
USE LearningFeedbackDB;
```

## 3. Table Creation

### Department Table

```sql
CREATE TABLE Department (
    DeptID INT AUTO_INCREMENT PRIMARY KEY,
    DeptName VARCHAR(120) NOT NULL UNIQUE,
    FacultyHead VARCHAR(100) NOT NULL,
    Contact VARCHAR(20)
);
```

### Instructor Table

```sql
CREATE TABLE Instructor (
    InstructorID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    DeptID INT NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    Experience INT NOT NULL,

    CHECK (Experience >= 0),

    FOREIGN KEY (DeptID)
        REFERENCES Department(DeptID)
);
```

### Course Table

```sql
CREATE TABLE Course (
    CourseID INT AUTO_INCREMENT PRIMARY KEY,
    InstructorID INT NOT NULL,
    DeptID INT NOT NULL,
    Title VARCHAR(150) NOT NULL,
    CreditHours INT NOT NULL,
    Level ENUM(
        'Certificate',
        'Diploma',
        'Undergraduate',
        'Postgraduate'
    ) NOT NULL,

    CHECK (CreditHours > 0),

    FOREIGN KEY (InstructorID)
        REFERENCES Instructor(InstructorID),

    FOREIGN KEY (DeptID)
        REFERENCES Department(DeptID)
);
```

### Student Table

```sql
CREATE TABLE Student (
    StudentID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    YearOfStudy INT NOT NULL,

    CHECK (YearOfStudy BETWEEN 1 AND 10)
);
```

### Feedback Table

```sql
CREATE TABLE Feedback (
    FeedbackID INT AUTO_INCREMENT PRIMARY KEY,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    Rating DECIMAL(3,2) NOT NULL,
    Comment TEXT,
    DateSubmitted DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CHECK (Rating BETWEEN 1 AND 5),

    FOREIGN KEY (StudentID)
        REFERENCES Student(StudentID),

    FOREIGN KEY (CourseID)
        REFERENCES Course(CourseID),

    UNIQUE (StudentID, CourseID)
);
```

The UNIQUE constraint prevents a student from submitting more than one feedback record for the same course. If the institution allows multiple evaluations per semester, this constraint should instead include a semester or evaluation-period identifier.

### EvaluationSummary Table

```sql
CREATE TABLE EvaluationSummary (
    SummaryID INT AUTO_INCREMENT PRIMARY KEY,
    CourseID INT NOT NULL UNIQUE,
    AvgRating DECIMAL(4,2) NOT NULL DEFAULT 0,
    TotalResponses INT NOT NULL DEFAULT 0,
    EvaluationDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CHECK (AvgRating BETWEEN 0 AND 5),
    CHECK (TotalResponses >= 0),

    FOREIGN KEY (CourseID)
        REFERENCES Course(CourseID)
        ON DELETE CASCADE
);
```

The UNIQUE constraint on CourseID ensures that each course has only one evaluation summary.

## 4. Relationships

| Relationship | Cardinality |
|---|---|
| Department → Instructor | One-to-Many |
| Instructor → Course | One-to-Many |
| Department → Course | One-to-Many |
| Course → Feedback | One-to-Many |
| Student → Feedback | One-to-Many |
| Course → EvaluationSummary | One-to-One |

## 5. Insert Sample Data

### Insert Departments

```sql
INSERT INTO Department
(DeptName, FacultyHead, Contact)
VALUES
('Computer Science', 'Dr. Jean Claude', '0788111111'),
('Business Administration', 'Dr. Alice Mukamana', '0788222222'),
('Information Technology', 'Dr. Peter Nkurunziza', '0788333333');
```

### Insert Instructors

```sql
INSERT INTO Instructor
(FullName, DeptID, Email, Experience)
VALUES
('John Niyonzima', 1, 'john@university.com', 10),
('Mary Uwase', 1, 'mary@university.com', 7),
('Peter Habimana', 2, 'peter@university.com', 12),
('Alice Mukamana', 2, 'alice@university.com', 8),
('David Karemera', 3, 'david@university.com', 9);
```

### Insert Courses

```sql
INSERT INTO Course
(InstructorID, DeptID, Title, CreditHours, Level)
VALUES
(1, 1, 'Database Systems', 4, 'Undergraduate'),
(2, 1, 'Software Engineering', 4, 'Undergraduate'),
(1, 1, 'Data Structures', 3, 'Undergraduate'),
(3, 2, 'Financial Management', 3, 'Undergraduate'),
(4, 2, 'Business Statistics', 3, 'Undergraduate'),
(5, 3, 'Cloud Computing', 4, 'Postgraduate'),
(5, 3, 'Network Security', 3, 'Postgraduate');
```

### Insert Students

```sql
INSERT INTO Student
(FullName, Gender, Email, YearOfStudy)
VALUES
('Eric Mugisha', 'Male', 'eric@student.com', 2),
('Grace Uwamahoro', 'Female', 'grace@student.com', 3),
('Samuel Mugisha', 'Male', 'samuel@student.com', 1),
('Diane Ingabire', 'Female', 'diane@student.com', 4),
('Kevin Nshimiyimana', 'Male', 'kevin@student.com', 2),
('Claudine Uwimana', 'Female', 'claudine@student.com', 3),
('Patrick Ndayisenga', 'Male', 'patrick@student.com', 2),
('Olive Mukamana', 'Female', 'olive@student.com', 1),
('Emmanuel Rukundo', 'Male', 'emmanuel@student.com', 4),
('Beatrice Nyirahabimana', 'Female', 'beatrice@student.com', 3);
```

### Insert Feedback Records

```sql
INSERT INTO Feedback
(StudentID, CourseID, Rating, Comment, DateSubmitted)
VALUES
(1, 1, 4.5, 'Excellent course content', '2026-11-01 09:00:00'),
(2, 1, 4.0, 'Good teaching approach', '2026-11-02 10:00:00'),
(3, 1, 5.0, 'Very informative', '2026-11-03 11:00:00'),
(4, 2, 3.5, 'Good practical sessions', '2026-11-04 12:00:00'),
(5, 2, 4.0, 'Useful course materials', '2026-11-05 13:00:00'),
(6, 3, 2.5, 'Needs more practical examples', '2026-11-06 14:00:00'),
(7, 3, 3.0, 'Average learning experience', '2026-11-07 15:00:00'),
(8, 4, 4.5, 'Very helpful instructor', '2026-11-08 09:30:00'),
(9, 5, 3.0, 'Course could be improved', '2026-11-09 10:30:00'),
(10, 6, 5.0, 'Excellent postgraduate course', '2026-11-10 11:30:00'),
(1, 7, 4.0, 'Good security concepts', '2026-11-11 12:00:00'),
(2, 6, 4.5, 'Well structured content', '2026-11-12 13:00:00');
```

### Initialize Evaluation Summaries

```sql
INSERT INTO EvaluationSummary
(CourseID, AvgRating, TotalResponses, EvaluationDate)
SELECT
    CourseID,
    ROUND(AVG(Rating), 2),
    COUNT(FeedbackID),
    NOW()
FROM Feedback
GROUP BY CourseID;
```

This initializes the summary table using the feedback records already inserted.

## 6. Task 1 – Design the Schema and Apply Foreign Keys

The schema implements:
- Primary keys for all six tables.
- Foreign keys connecting departments, instructors, courses, students, feedback, and summaries.
- UNIQUE constraints for department names, instructor emails, student emails, and one-to-one course summaries.
- CHECK constraints for ratings, credit hours, study years, and summary values.
- ENUM constraints for gender, course level, and other controlled values.

The schema above satisfies the task.

## 7. Task 2 – Apply CASCADE DELETE Between Course and Feedback

The Feedback table uses:

```sql
FOREIGN KEY (CourseID)
REFERENCES Course(CourseID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM Course
WHERE CourseID = 7;
```

Verify:

```sql
SELECT *
FROM Feedback
WHERE CourseID = 7;
```

The feedback records associated with the deleted course are automatically removed.

The EvaluationSummary table also uses CASCADE DELETE so that the summary is removed when its course is deleted.

## 8. Task 3 – Insert at Least Five Instructors and Ten Students

The sample data includes:
- 3 departments.
- 5 instructors.
- 7 courses.
- 10 students.
- 12 feedback submissions.

Verify:

```sql
SELECT COUNT(*) AS TotalInstructors FROM Instructor;
SELECT COUNT(*) AS TotalStudents FROM Student;
SELECT COUNT(*) AS TotalCourses FROM Course;
SELECT COUNT(*) AS TotalFeedback FROM Feedback;
```

## 9. Task 4 – Retrieve Average Feedback Rating per Course

```sql
SELECT
    c.CourseID,
    c.Title,
    COUNT(f.FeedbackID) AS TotalResponses,
    ROUND(AVG(f.Rating), 2) AS AverageRating
FROM Course c
LEFT JOIN Feedback f
    ON c.CourseID = f.CourseID
GROUP BY c.CourseID, c.Title
ORDER BY AverageRating DESC;
```

Explanation:

- JOIN connects courses to feedback.
- AVG calculates the average rating.
- COUNT calculates the number of responses.
- LEFT JOIN ensures courses without feedback are also displayed.
- ROUND limits the average to two decimal places.

## 10. Task 5 – Update the Summary Table After New Feedback

The summary table should reflect the latest feedback records.

The following trigger recalculates the summary after feedback is inserted.

```sql
DELIMITER //

CREATE TRIGGER trg_update_evaluation_summary
AFTER INSERT ON Feedback
FOR EACH ROW
BEGIN

    INSERT INTO EvaluationSummary
    (CourseID, AvgRating, TotalResponses, EvaluationDate)

    SELECT
        NEW.CourseID,
        ROUND(AVG(Rating), 2),
        COUNT(FeedbackID),
        NOW()
    FROM Feedback
    WHERE CourseID = NEW.CourseID

    ON DUPLICATE KEY UPDATE
        AvgRating = VALUES(AvgRating),
        TotalResponses = VALUES(TotalResponses),
        EvaluationDate = NOW();

END //

DELIMITER ;
```

Test:

```sql
INSERT INTO Feedback
(StudentID, CourseID, Rating, Comment)
VALUES
(3, 5, 4.5, 'Very good course');
```

Retrieve the updated summary:

```sql
SELECT *
FROM EvaluationSummary
WHERE CourseID = 5;
```

The trigger automatically recalculates the average rating and total responses.

## 11. Task 6 – Identify Instructors with Lowest-Rated Courses

```sql
SELECT
    i.InstructorID,
    i.FullName AS InstructorName,
    c.Title AS CourseTitle,
    ROUND(AVG(f.Rating), 2) AS AverageRating,
    COUNT(f.FeedbackID) AS TotalResponses
FROM Instructor i
JOIN Course c
    ON i.InstructorID = c.InstructorID
JOIN Feedback f
    ON c.CourseID = f.CourseID
GROUP BY
    i.InstructorID,
    i.FullName,
    c.CourseID,
    c.Title
ORDER BY AverageRating ASC;
```

This query ranks courses from lowest to highest average rating and identifies their instructors.

To retrieve only the lowest-rated course:

```sql
SELECT
    i.FullName AS InstructorName,
    c.Title AS CourseTitle,
    ROUND(AVG(f.Rating), 2) AS AverageRating
FROM Instructor i
JOIN Course c
    ON i.InstructorID = c.InstructorID
JOIN Feedback f
    ON c.CourseID = f.CourseID
GROUP BY
    i.InstructorID,
    i.FullName,
    c.CourseID,
    c.Title
ORDER BY AverageRating ASC
LIMIT 1;
```

## 12. Task 7 – Create a View Showing Top-Rated Courses per Department

```sql
CREATE VIEW vw_top_rated_courses_per_department AS
SELECT
    DeptID,
    DepartmentName,
    CourseID,
    CourseTitle,
    AverageRating,
    RatingRank
FROM (
    SELECT
        d.DeptID,
        d.DeptName AS DepartmentName,
        c.CourseID,
        c.Title AS CourseTitle,
        ROUND(AVG(f.Rating), 2) AS AverageRating,

        RANK() OVER (
            PARTITION BY d.DeptID
            ORDER BY AVG(f.Rating) DESC
        ) AS RatingRank

    FROM Department d
    JOIN Course c
        ON d.DeptID = c.DeptID
    JOIN Feedback f
        ON c.CourseID = f.CourseID

    GROUP BY
        d.DeptID,
        d.DeptName,
        c.CourseID,
        c.Title
) ranked_courses
WHERE RatingRank = 1;
```

Retrieve the report:

```sql
SELECT *
FROM vw_top_rated_courses_per_department;
```

The RANK() function identifies the highest-rated course or courses in each department. If multiple courses have the same highest rating, they are all included.

## 13. Task 8 – Implement a Trigger Recalculating Average Rating When Feedback Is Added

The trigger created in Task 5 already implements this requirement.

Its essential operation is:

```sql
INSERT INTO EvaluationSummary
(CourseID, AvgRating, TotalResponses, EvaluationDate)

SELECT
    NEW.CourseID,
    ROUND(AVG(Rating), 2),
    COUNT(FeedbackID),
    NOW()
FROM Feedback
WHERE CourseID = NEW.CourseID

ON DUPLICATE KEY UPDATE
    AvgRating = VALUES(AvgRating),
    TotalResponses = VALUES(TotalResponses),
    EvaluationDate = NOW();
```

It performs an UPSERT:
- INSERT creates a summary if one does not exist.
- UPDATE refreshes an existing summary.
- AVG recalculates the course rating.
- COUNT recalculates the number of feedback submissions.

**Additional production consideration:** If feedback records can be edited or deleted, corresponding AFTER UPDATE and AFTER DELETE triggers should also recalculate the summary. The assignment specifically requires recalculation when feedback is added.

## 14. Additional Examination Queries

### Retrieve All Feedback for a Particular Course

```sql
SELECT
    s.FullName AS StudentName,
    c.Title AS CourseTitle,
    f.Rating,
    f.Comment,
    f.DateSubmitted
FROM Feedback f
JOIN Student s
    ON f.StudentID = s.StudentID
JOIN Course c
    ON f.CourseID = c.CourseID
WHERE c.CourseID = 1
ORDER BY f.DateSubmitted DESC;
```

### Calculate Average Rating by Department

```sql
SELECT
    d.DeptName,
    ROUND(AVG(f.Rating), 2) AS DepartmentAverageRating,
    COUNT(f.FeedbackID) AS TotalResponses
FROM Department d
JOIN Course c
    ON d.DeptID = c.DeptID
JOIN Feedback f
    ON c.CourseID = f.CourseID
GROUP BY d.DeptID, d.DeptName
ORDER BY DepartmentAverageRating DESC;
```

### Retrieve Courses Without Feedback

```sql
SELECT
    c.CourseID,
    c.Title
FROM Course c
LEFT JOIN Feedback f
    ON c.CourseID = f.CourseID
WHERE f.FeedbackID IS NULL;
```

### Display Evaluation Summary

```sql
SELECT
    c.Title,
    es.AvgRating,
    es.TotalResponses,
    es.EvaluationDate
FROM EvaluationSummary es
JOIN Course c
    ON es.CourseID = c.CourseID
ORDER BY es.AvgRating DESC;
```

## 15. Important Examination Notes

1. AVG() calculates average feedback ratings.
2. COUNT() calculates the number of feedback responses.
3. LEFT JOIN includes courses even when no feedback exists.
4. A UNIQUE constraint ensures one evaluation summary per course.
5. ON DUPLICATE KEY UPDATE supports inserting or updating summary records.
6. An AFTER INSERT trigger runs after a feedback record has been successfully inserted.
7. RANK() ranks courses within each department.
8. PARTITION BY resets ranking for each department.
9. A VIEW provides a reusable report.

**Important distinction:** The feedback table stores individual student evaluations, while the EvaluationSummary table stores aggregated results. The summary should always be recalculated from the underlying feedback records rather than manually edited.

---


# STUDENT 31 – SACCO Insurance and Member Extension System

## 1. System Overview

The SACCO Insurance and Member Extension System manages SACCO members, officers, loan accounts, insurance policies, claims, and claim payments.

It supports:
- Member registration.
- Loan account management.
- Insurance policy management.
- Claim submission and settlement.
- Monthly premium reporting.
- Automatic policy closure when the policy end date is reached.

### Important Design Adjustments

The supplied schema does not contain a separate premium transaction table. The existing Payment table records claim settlements, not insurance premiums.

Therefore, this solution adds a seventh table, `PremiumPayment`, to correctly record premium collections and generate the required monthly premium report.

A second issue concerns automatic policy closure. A MySQL trigger cannot execute merely because a date has passed. A scheduled event is required for automatic daily closure.

## 2. Database Creation

```sql
CREATE DATABASE SACCOInsuranceDB;
USE SACCOInsuranceDB;
```

## 3. Table Creation

### Member Table

```sql
CREATE TABLE Member (
    MemberID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Address VARCHAR(200),
    JoinDate DATE NOT NULL
);
```

### Officer Table

```sql
CREATE TABLE Officer (
    OfficerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Branch VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Role VARCHAR(80) NOT NULL
);
```

### LoanAccount Table

```sql
CREATE TABLE LoanAccount (
    LoanID INT AUTO_INCREMENT PRIMARY KEY,
    MemberID INT NOT NULL,
    OfficerID INT NOT NULL,
    Amount DECIMAL(15,2) NOT NULL,
    InterestRate DECIMAL(5,2) NOT NULL,
    StartDate DATE NOT NULL,
    Status ENUM(
        'Pending',
        'Approved',
        'Active',
        'Completed',
        'Defaulted'
    ) NOT NULL DEFAULT 'Pending',

    CHECK (Amount > 0),
    CHECK (InterestRate >= 0),

    FOREIGN KEY (MemberID)
        REFERENCES Member(MemberID),

    FOREIGN KEY (OfficerID)
        REFERENCES Officer(OfficerID)
);
```

### InsurancePolicy Table

```sql
CREATE TABLE InsurancePolicy (
    PolicyID INT AUTO_INCREMENT PRIMARY KEY,
    MemberID INT NOT NULL,
    Type ENUM(
        'Life',
        'Health',
        'Loan Protection',
        'Property',
        'Other'
    ) NOT NULL,
    Premium DECIMAL(12,2) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status ENUM(
        'Pending',
        'Active',
        'Expired',
        'Closed'
    ) NOT NULL DEFAULT 'Active',

    CHECK (Premium > 0),
    CHECK (EndDate > StartDate),

    FOREIGN KEY (MemberID)
        REFERENCES Member(MemberID)
);
```

### Claim Table

```sql
CREATE TABLE Claim (
    ClaimID INT AUTO_INCREMENT PRIMARY KEY,
    PolicyID INT NOT NULL,
    DateFiled DATE NOT NULL,
    AmountClaimed DECIMAL(12,2) NOT NULL,
    Status ENUM(
        'Filed',
        'Under Review',
        'Approved',
        'Rejected',
        'Settled'
    ) NOT NULL DEFAULT 'Filed',

    CHECK (AmountClaimed > 0),

    FOREIGN KEY (PolicyID)
        REFERENCES InsurancePolicy(PolicyID)
);
```

### Payment Table

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    ClaimID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    Method ENUM(
        'Cash',
        'Bank Transfer',
        'Mobile Money',
        'Card'
    ) NOT NULL,

    CHECK (Amount > 0),

    FOREIGN KEY (ClaimID)
        REFERENCES Claim(ClaimID)
        ON DELETE CASCADE
);
```

The UNIQUE constraint on ClaimID enforces the required one-to-one relationship.

### Additional Table: PremiumPayment

```sql
CREATE TABLE PremiumPayment (
    PremiumPaymentID INT AUTO_INCREMENT PRIMARY KEY,
    PolicyID INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    Method ENUM(
        'Cash',
        'Bank Transfer',
        'Mobile Money',
        'Card'
    ) NOT NULL,

    CHECK (Amount > 0),

    FOREIGN KEY (PolicyID)
        REFERENCES InsurancePolicy(PolicyID)
        ON DELETE CASCADE
);
```

This table records money collected from members for their insurance policies. It is separate from Payment, which records money paid out to settle claims.

## 4. Relationships

| Relationship | Cardinality |
|---|---|
| Member → LoanAccount | One-to-Many |
| Member → InsurancePolicy | One-to-Many |
| Officer → LoanAccount | One-to-Many |
| InsurancePolicy → Claim | One-to-Many |
| Claim → Payment | One-to-One |
| InsurancePolicy → PremiumPayment | One-to-Many |

## 5. Insert Sample Data

### Insert Members

```sql
INSERT INTO Member
(FullName, Gender, Contact, Address, JoinDate)
VALUES
('John Nkurunziza', 'Male', '0788111111', 'Kigali', '2024-01-10'),
('Mary Uwase', 'Female', '0788222222', 'Huye', '2024-02-15'),
('Peter Habimana', 'Male', '0788333333', 'Musanze', '2024-03-20'),
('Alice Mukamana', 'Female', '0788444444', 'Rubavu', '2024-04-12'),
('David Karemera', 'Male', '0788555555', 'Kigali', '2024-05-08');
```

### Insert Officers

```sql
INSERT INTO Officer
(FullName, Branch, Contact, Role)
VALUES
('Eric Niyonzima', 'Kigali Branch', '0788666111', 'Loan Officer'),
('Grace Uwamahoro', 'Huye Branch', '0788666222', 'Insurance Officer'),
('Samuel Mugisha', 'Musanze Branch', '0788666333', 'Branch Manager');
```

### Insert Loan Accounts

```sql
INSERT INTO LoanAccount
(MemberID, OfficerID, Amount, InterestRate, StartDate, Status)
VALUES
(1, 1, 1000000, 12.5, '2026-01-01', 'Active'),
(2, 2, 500000, 10.0, '2026-02-01', 'Active'),
(3, 3, 1500000, 14.0, '2026-03-01', 'Approved'),
(4, 1, 800000, 11.5, '2026-04-01', 'Active'),
(5, 2, 600000, 9.5, '2026-05-01', 'Completed');
```

### Insert Insurance Policies

```sql
INSERT INTO InsurancePolicy
(MemberID, Type, Premium, StartDate, EndDate, Status)
VALUES
(1, 'Health', 50000, '2026-01-01', '2027-01-01', 'Active'),
(1, 'Life', 75000, '2026-02-01', '2027-02-01', 'Active'),
(2, 'Loan Protection', 30000, '2026-03-01', '2027-03-01', 'Active'),
(3, 'Health', 45000, '2025-01-01', '2026-01-01', 'Active'),
(4, 'Property', 60000, '2026-04-01', '2027-04-01', 'Active'),
(5, 'Life', 80000, '2026-05-01', '2027-05-01', 'Active');
```

The fourth policy has an end date in the past. It is initially inserted as Active so the expiry event can be tested later.

### Insert Claims

```sql
INSERT INTO Claim
(PolicyID, DateFiled, AmountClaimed, Status)
VALUES
(1, '2026-06-10', 200000, 'Approved'),
(2, '2026-07-12', 150000, 'Filed'),
(3, '2026-08-15', 100000, 'Approved'),
(5, '2026-09-10', 250000, 'Under Review'),
(6, '2026-10-05', 180000, 'Approved');
```

### Insert Claim Payments

```sql
INSERT INTO Payment
(ClaimID, Amount, PaymentDate, Method)
VALUES
(1, 200000, '2026-06-20', 'Bank Transfer'),
(3, 100000, '2026-08-25', 'Mobile Money'),
(5, 180000, '2026-10-15', 'Bank Transfer');
```

### Insert Premium Payments

```sql
INSERT INTO PremiumPayment
(PolicyID, Amount, PaymentDate, Method)
VALUES
(1, 50000, '2026-01-05', 'Mobile Money'),
(2, 75000, '2026-02-05', 'Bank Transfer'),
(3, 30000, '2026-03-05', 'Cash'),
(5, 60000, '2026-04-05', 'Mobile Money'),
(6, 80000, '2026-05-05', 'Bank Transfer'),
(1, 50000, '2026-07-05', 'Mobile Money'),
(2, 75000, '2026-08-05', 'Cash');
```

## 6. Task 1 – Define All Six Tables and Their Constraints

The six required tables are:
1. Member
2. Officer
3. LoanAccount
4. InsurancePolicy
5. Claim
6. Payment

The solution includes:
- Primary keys.
- Foreign keys.
- NOT NULL constraints.
- CHECK constraints.
- ENUM constraints.
- UNIQUE constraints for one-to-one claim payments.

The additional PremiumPayment table is required for accurate premium collection reporting.

## 7. Task 2 – Apply CASCADE DELETE Between Claim and Payment

The Payment table contains:

```sql
FOREIGN KEY (ClaimID)
REFERENCES Claim(ClaimID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM Claim
WHERE ClaimID = 1;
```

Verify:

```sql
SELECT *
FROM Payment
WHERE ClaimID = 1;
```

The payment record associated with the deleted claim is automatically removed.

**Practical note:** Financial and insurance records should normally be retained for audit purposes. CASCADE DELETE is implemented because it is explicitly required by the assignment.

## 8. Task 3 – Insert Data for Five Members and Three Policies

The sample dataset includes:
- 5 members.
- 3 officers.
- 5 loan accounts.
- 6 insurance policies.
- 5 claims.
- 3 claim payments.
- 7 premium payment records.

Verify:

```sql
SELECT COUNT(*) AS TotalMembers FROM Member;
SELECT COUNT(*) AS TotalOfficers FROM Officer;
SELECT COUNT(*) AS TotalPolicies FROM InsurancePolicy;
SELECT COUNT(*) AS TotalClaims FROM Claim;
SELECT COUNT(*) AS TotalClaimPayments FROM Payment;
SELECT COUNT(*) AS TotalPremiumPayments FROM PremiumPayment;
```

## 9. Task 4 – Retrieve All Active Insurance Policies

```sql
SELECT
    ip.PolicyID,
    m.FullName AS MemberName,
    ip.Type,
    ip.Premium,
    ip.StartDate,
    ip.EndDate,
    ip.Status
FROM InsurancePolicy ip
JOIN Member m
    ON ip.MemberID = m.MemberID
WHERE ip.Status = 'Active'
  AND ip.EndDate >= CURDATE()
ORDER BY ip.EndDate;
```

Explanation:

- JOIN connects policies to their members.
- WHERE filters active policies.
- CURDATE() checks whether the policy end date has passed.
- ORDER BY sorts policies by expiry date.

## 10. Task 5 – Update Claim Status After Settlement

A claim should be marked Settled after its payment has been recorded.

Create an AFTER INSERT trigger:

```sql
DELIMITER //

CREATE TRIGGER trg_update_claim_status
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN

    UPDATE Claim
    SET Status = 'Settled'
    WHERE ClaimID = NEW.ClaimID
      AND Status = 'Approved';

END //

DELIMITER ;
```

Test:

```sql
-- First create an approved claim that has not yet been paid.
INSERT INTO Claim
(PolicyID, DateFiled, AmountClaimed, Status)
VALUES
(1, CURDATE(), 50000, 'Approved');

-- Record the settlement.
INSERT INTO Payment
(ClaimID, Amount, PaymentDate, Method)
VALUES
(LAST_INSERT_ID(), 50000, CURDATE(), 'Mobile Money');
```

Verify:

```sql
SELECT
    ClaimID,
    AmountClaimed,
    Status
FROM Claim;
```

The claim changes from Approved to Settled after payment.

The trigger only changes approved claims. A rejected or pending claim should not be marked as settled.

## 11. Task 6 – Identify Members with Multiple Insurance Policies

```sql
SELECT
    m.MemberID,
    m.FullName,
    COUNT(ip.PolicyID) AS TotalPolicies
FROM Member m
JOIN InsurancePolicy ip
    ON m.MemberID = ip.MemberID
GROUP BY
    m.MemberID,
    m.FullName
HAVING COUNT(ip.PolicyID) > 1
ORDER BY TotalPolicies DESC;
```

Explanation:

- JOIN connects members to their insurance policies.
- COUNT calculates policies held by each member.
- GROUP BY groups records by member.
- HAVING filters members with more than one policy.

## 12. Task 7 – Create a View Showing Total Premiums Collected per Month

The correct source for this report is PremiumPayment, not the claim Payment table.

```sql
CREATE VIEW vw_monthly_premium_collections AS
SELECT
    YEAR(PaymentDate) AS PaymentYear,
    MONTH(PaymentDate) AS PaymentMonth,
    MONTHNAME(PaymentDate) AS MonthName,
    COUNT(PremiumPaymentID) AS NumberOfPayments,
    SUM(Amount) AS TotalPremiumCollected
FROM PremiumPayment
GROUP BY
    YEAR(PaymentDate),
    MONTH(PaymentDate),
    MONTHNAME(PaymentDate);
```

Retrieve the report:

```sql
SELECT *
FROM vw_monthly_premium_collections
ORDER BY PaymentYear, PaymentMonth;
```

This view calculates total premium collections for each calendar month.

## 13. Task 8 – Implement Automatic Policy Closure Upon End Date

A trigger alone cannot close a policy when its end date arrives because MySQL triggers only execute in response to database events.

A complete solution uses:
- BEFORE INSERT and BEFORE UPDATE triggers to prevent expired policies from being marked Active.
- A scheduled event to close policies whose end dates have passed.

### Create an Insert Trigger

```sql
DELIMITER //

CREATE TRIGGER trg_check_policy_expiry_insert
BEFORE INSERT ON InsurancePolicy
FOR EACH ROW
BEGIN

    IF NEW.EndDate < CURDATE() THEN
        SET NEW.Status = 'Expired';
    END IF;

END //

DELIMITER ;
```

### Create an Update Trigger

```sql
DELIMITER //

CREATE TRIGGER trg_check_policy_expiry_update
BEFORE UPDATE ON InsurancePolicy
FOR EACH ROW
BEGIN

    IF NEW.EndDate < CURDATE() THEN
        SET NEW.Status = 'Expired';

    ELSEIF NEW.Status = 'Expired'
       AND NEW.EndDate >= CURDATE() THEN
        SET NEW.Status = 'Active';
    END IF;

END //

DELIMITER ;
```

### Enable the Event Scheduler

```sql
SET GLOBAL event_scheduler = ON;
```

### Create a Daily Event

```sql
CREATE EVENT ev_close_expired_policies
ON SCHEDULE EVERY 1 DAY
DO
    UPDATE InsurancePolicy
    SET Status = 'Expired'
    WHERE EndDate < CURDATE()
      AND Status = 'Active';
```

Check expired policies:

```sql
SELECT
    PolicyID,
    MemberID,
    Type,
    EndDate,
    Status
FROM InsurancePolicy
WHERE Status = 'Expired';
```

The scheduled event automatically changes expired policies to Expired.

**Note:** The assignment uses the word "closes." This solution uses the status `Expired` to distinguish natural expiry from early termination, which is represented by `Closed`.

## 14. Additional Examination Queries

### Retrieve All Claims with Member Details

```sql
SELECT
    c.ClaimID,
    m.FullName AS MemberName,
    ip.Type AS PolicyType,
    c.DateFiled,
    c.AmountClaimed,
    c.Status
FROM Claim c
JOIN InsurancePolicy ip
    ON c.PolicyID = ip.PolicyID
JOIN Member m
    ON ip.MemberID = m.MemberID
ORDER BY c.DateFiled DESC;
```

### Calculate Total Premiums Collected per Member

```sql
SELECT
    m.MemberID,
    m.FullName,
    SUM(pp.Amount) AS TotalPremiumsCollected
FROM Member m
JOIN InsurancePolicy ip
    ON m.MemberID = ip.MemberID
JOIN PremiumPayment pp
    ON ip.PolicyID = pp.PolicyID
GROUP BY m.MemberID, m.FullName
ORDER BY TotalPremiumsCollected DESC;
```

### Retrieve Unsettled Claims

```sql
SELECT
    c.ClaimID,
    m.FullName,
    c.AmountClaimed,
    c.Status
FROM Claim c
JOIN InsurancePolicy ip
    ON c.PolicyID = ip.PolicyID
JOIN Member m
    ON ip.MemberID = m.MemberID
WHERE c.Status IN ('Filed', 'Under Review', 'Approved');
```

### Calculate Total Claim Payments

```sql
SELECT
    SUM(Amount) AS TotalClaimsSettled
FROM Payment;
```

### Retrieve Loan Accounts by Officer

```sql
SELECT
    o.FullName AS OfficerName,
    o.Branch,
    COUNT(l.LoanID) AS TotalLoansManaged,
    SUM(l.Amount) AS TotalLoanValue
FROM Officer o
JOIN LoanAccount l
    ON o.OfficerID = l.OfficerID
GROUP BY o.OfficerID, o.FullName, o.Branch;
```

## 15. Important Examination Notes

1. A foreign key connects related database tables.
2. CASCADE DELETE removes dependent payment records when their parent claim is deleted.
3. COUNT() identifies members with multiple policies.
4. HAVING filters grouped records.
5. SUM() calculates total premium collections.
6. YEAR() and MONTH() extract date components.
7. A VIEW provides a reusable monthly report.
8. An AFTER INSERT trigger updates claim status after settlement.
9. A scheduled event performs recurring database operations.
10. CURDATE() returns the current date.

**Important distinction:** Claim payments are money paid by the insurer to settle claims. Premium payments are money collected from members to maintain insurance coverage. These are different financial transactions and should not be stored in the same table.

---


# STUDENT 32 – Smart Traffic Violation Monitoring System

## 1. System Overview

The Smart Traffic Violation Monitoring System manages traffic officers, drivers, vehicles, violations, fines, and fine payments.

It enables traffic authorities to:
- Register drivers and vehicles.
- Record traffic violations.
- Assign penalties and fines.
- Monitor unpaid fines.
- Track officer enforcement activity.
- Identify repeat offenders.
- Update driver records after repeated violations.

### Important Design Adjustments

Two additional attributes are necessary to implement the assignment's requirements correctly:

1. `Violation.Status` is added because Task 5 requires updating violation status after payment.
2. `Driver.OffenseCount` and `Driver.ComplianceStatus` are added because Task 8 requires updating driver records after multiple offenses.

For this solution, a driver is flagged after three recorded violations. This is an illustrative business rule; the threshold can be changed according to traffic regulations.

## 2. Database Creation

```sql
CREATE DATABASE TrafficViolationDB;
USE TrafficViolationDB;
```

## 3. Table Creation

### Officer Table

```sql
CREATE TABLE Officer (
    OfficerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Station VARCHAR(100) NOT NULL,
    BadgeNo VARCHAR(30) NOT NULL UNIQUE,
    Contact VARCHAR(20) NOT NULL
);
```

### Driver Table

```sql
CREATE TABLE Driver (
    DriverID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    LicenseNo VARCHAR(50) NOT NULL UNIQUE,
    Contact VARCHAR(20) NOT NULL,
    City VARCHAR(80) NOT NULL,
    OffenseCount INT NOT NULL DEFAULT 0,
    ComplianceStatus ENUM(
        'Good Standing',
        'Flagged'
    ) NOT NULL DEFAULT 'Good Standing',

    CHECK (OffenseCount >= 0)
);
```

### Vehicle Table

```sql
CREATE TABLE Vehicle (
    VehicleID INT AUTO_INCREMENT PRIMARY KEY,
    DriverID INT NOT NULL,
    PlateNo VARCHAR(30) NOT NULL UNIQUE,
    Type ENUM(
        'Motorcycle',
        'Car',
        'Bus',
        'Truck',
        'Van',
        'Other'
    ) NOT NULL,
    Status ENUM(
        'Active',
        'Inactive',
        'Suspended'
    ) NOT NULL DEFAULT 'Active',

    FOREIGN KEY (DriverID)
        REFERENCES Driver(DriverID)
);
```

### Violation Table

```sql
CREATE TABLE Violation (
    ViolationID INT AUTO_INCREMENT PRIMARY KEY,
    VehicleID INT NOT NULL,
    OfficerID INT NOT NULL,
    Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Type VARCHAR(100) NOT NULL,
    Penalty DECIMAL(12,2) NOT NULL,
    Status ENUM(
        'Recorded',
        'Fined',
        'Paid',
        'Disputed'
    ) NOT NULL DEFAULT 'Recorded',

    CHECK (Penalty > 0),

    FOREIGN KEY (VehicleID)
        REFERENCES Vehicle(VehicleID),

    FOREIGN KEY (OfficerID)
        REFERENCES Officer(OfficerID)
);
```

### Fine Table

```sql
CREATE TABLE Fine (
    FineID INT AUTO_INCREMENT PRIMARY KEY,
    ViolationID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    Status ENUM(
        'Unpaid',
        'Paid',
        'Overdue',
        'Disputed'
    ) NOT NULL DEFAULT 'Unpaid',
    DueDate DATE NOT NULL,

    CHECK (Amount > 0),

    FOREIGN KEY (ViolationID)
        REFERENCES Violation(ViolationID)
        ON DELETE CASCADE
);
```

The UNIQUE constraint on ViolationID ensures that each violation has one fine.

### Payment Table

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    FineID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    Method ENUM(
        'Cash',
        'Bank Transfer',
        'Mobile Money',
        'Card'
    ) NOT NULL,

    CHECK (Amount > 0),

    FOREIGN KEY (FineID)
        REFERENCES Fine(FineID)
        ON DELETE CASCADE
);
```

The UNIQUE constraint on FineID enforces the one-to-one relationship between Fine and Payment.

The CASCADE DELETE on this relationship ensures that payment records are also removed if their parent fine is deleted.

## 4. Relationships

| Relationship | Cardinality |
|---|---|
| Driver → Vehicle | One-to-Many |
| Vehicle → Violation | One-to-Many |
| Officer → Violation | One-to-Many |
| Violation → Fine | One-to-One |
| Fine → Payment | One-to-One |

## 5. Insert Sample Data

### Insert Officers

```sql
INSERT INTO Officer
(FullName, Station, BadgeNo, Contact)
VALUES
('John Niyonzima', 'Kigali Central', 'BADGE001', '0788111111'),
('Mary Uwase', 'Kicukiro Station', 'BADGE002', '0788222222'),
('Peter Habimana', 'Gasabo Station', 'BADGE003', '0788333333'),
('Alice Mukamana', 'Huye Station', 'BADGE004', '0788444444');
```

### Insert Drivers

```sql
INSERT INTO Driver
(FullName, LicenseNo, Contact, City)
VALUES
('Eric Mugisha', 'DL001', '0788555111', 'Kigali'),
('Grace Uwamahoro', 'DL002', '0788555222', 'Huye'),
('Samuel Mugisha', 'DL003', '0788555333', 'Musanze'),
('Diane Ingabire', 'DL004', '0788555444', 'Rubavu'),
('Patrick Ndayisenga', 'DL005', '0788555555', 'Kigali'),
('Olive Mukamana', 'DL006', '0788555666', 'Huye');
```

### Insert Vehicles

```sql
INSERT INTO Vehicle
(DriverID, PlateNo, Type, Status)
VALUES
(1, 'RAA101A', 'Car', 'Active'),
(1, 'RAA102B', 'Motorcycle', 'Active'),
(2, 'RAB201C', 'Car', 'Active'),
(3, 'RAC301D', 'Truck', 'Active'),
(4, 'RAD401E', 'Van', 'Active'),
(5, 'RAE501F', 'Bus', 'Active'),
(6, 'RAF601G', 'Car', 'Active');
```

### Insert Violations

```sql
INSERT INTO Violation
(VehicleID, OfficerID, Date, Type, Penalty, Status)
VALUES
(1, 1, '2026-11-01 09:00:00', 'Speeding', 50000, 'Fined'),
(2, 1, '2026-11-02 10:00:00', 'Illegal Parking', 20000, 'Fined'),
(1, 2, '2026-11-03 11:00:00', 'Using Phone While Driving', 30000, 'Fined'),
(3, 2, '2026-11-04 12:00:00', 'Speeding', 50000, 'Fined'),
(4, 3, '2026-11-05 13:00:00', 'Overloading', 80000, 'Fined'),
(5, 3, '2026-11-06 14:00:00', 'Reckless Driving', 100000, 'Fined'),
(1, 1, '2026-11-07 15:00:00', 'Ignoring Traffic Signal', 60000, 'Fined'),
(6, 4, '2026-11-08 09:30:00', 'Illegal Parking', 20000, 'Fined'),
(3, 2, '2026-11-09 10:30:00', 'Speeding', 50000, 'Fined'),
(7, 4, '2026-11-10 11:30:00', 'Driving Without Required Documents', 40000, 'Fined');
```

### Insert Fines

```sql
INSERT INTO Fine
(ViolationID, Amount, Status, DueDate)
VALUES
(1, 50000, 'Unpaid', '2026-12-01'),
(2, 20000, 'Unpaid', '2026-12-02'),
(3, 30000, 'Unpaid', '2026-12-03'),
(4, 50000, 'Unpaid', '2026-12-04'),
(5, 80000, 'Unpaid', '2026-12-05'),
(6, 100000, 'Unpaid', '2026-12-06'),
(7, 60000, 'Unpaid', '2026-12-07'),
(8, 20000, 'Unpaid', '2026-12-08'),
(9, 50000, 'Unpaid', '2026-12-09'),
(10, 40000, 'Unpaid', '2026-12-10');
```

### Insert Payments

```sql
INSERT INTO Payment
(FineID, Amount, PaymentDate, Method)
VALUES
(1, 50000, '2026-11-05', 'Mobile Money'),
(2, 20000, '2026-11-06', 'Cash'),
(4, 50000, '2026-11-07', 'Bank Transfer'),
(6, 100000, '2026-11-08', 'Mobile Money'),
(8, 20000, '2026-11-09', 'Cash');
```

## 6. Task 1 – Create the Schema with PK, FK and CHECK Constraints

The schema implements:
- Primary keys for all six tables.
- Foreign keys to connect drivers, vehicles, officers, violations, fines, and payments.
- UNIQUE constraints for license numbers, vehicle plates, badge numbers, and one-to-one relationships.
- CHECK constraints for positive fine amounts and penalties.
- ENUM constraints for vehicle types, violation statuses, and payment methods.
- NOT NULL constraints for mandatory information.

The additional driver attributes support repeat-offender monitoring.

## 7. Task 2 – Apply CASCADE DELETE from Violation to Fine

The Fine table contains:

```sql
FOREIGN KEY (ViolationID)
REFERENCES Violation(ViolationID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM Violation
WHERE ViolationID = 10;
```

Verify:

```sql
SELECT *
FROM Fine
WHERE ViolationID = 10;
```

The associated fine is automatically deleted.

Because Payment also references Fine with CASCADE DELETE, its dependent payment record would also be deleted.

**Practical consideration:** Traffic violation and payment records are legal and financial records. A real enforcement system should generally retain historical records rather than physically deleting them. The cascade behavior is included to satisfy the assignment.

## 8. Task 3 – Insert Sample Violations and Fines

The sample dataset includes:
- 4 traffic officers.
- 6 drivers.
- 7 vehicles.
- 10 violations.
- 10 fines.
- 5 payments.

Verify:

```sql
SELECT COUNT(*) AS TotalOfficers FROM Officer;
SELECT COUNT(*) AS TotalDrivers FROM Driver;
SELECT COUNT(*) AS TotalVehicles FROM Vehicle;
SELECT COUNT(*) AS TotalViolations FROM Violation;
SELECT COUNT(*) AS TotalFines FROM Fine;
SELECT COUNT(*) AS TotalPayments FROM Payment;
```

## 9. Task 4 – Retrieve Total Unpaid Fines by Driver

```sql
SELECT
    d.DriverID,
    d.FullName,
    d.City,
    COUNT(f.FineID) AS NumberOfUnpaidFines,
    SUM(f.Amount) AS TotalUnpaidAmount
FROM Driver d
JOIN Vehicle v
    ON d.DriverID = v.DriverID
JOIN Violation vi
    ON v.VehicleID = vi.VehicleID
JOIN Fine f
    ON vi.ViolationID = f.ViolationID
WHERE f.Status = 'Unpaid'
GROUP BY
    d.DriverID,
    d.FullName,
    d.City
ORDER BY TotalUnpaidAmount DESC;
```

Explanation:

- Driver connects to Vehicle.
- Vehicle connects to Violation.
- Violation connects to Fine.
- WHERE filters unpaid fines.
- COUNT calculates the number of unpaid fines.
- SUM calculates the total unpaid amount.
- GROUP BY produces a report for each driver.

## 10. Task 5 – Update Violation Status After Payment

The system should automatically mark a fine as Paid and its associated violation as Paid when payment is recorded.

### Create a BEFORE INSERT Trigger to Validate Payment Amount

```sql
DELIMITER //

CREATE TRIGGER trg_validate_fine_payment
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN

    DECLARE fine_amount DECIMAL(12,2);
    DECLARE fine_status VARCHAR(20);

    SELECT Amount, Status
    INTO fine_amount, fine_status
    FROM Fine
    WHERE FineID = NEW.FineID;

    IF fine_status = 'Paid' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Payment rejected: fine has already been paid';
    END IF;

    IF NEW.Amount <> fine_amount THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Payment rejected: amount must equal the outstanding fine';
    END IF;

END //

DELIMITER ;
```

This validates that the payment covers the full fine amount. This matches the one-to-one Fine → Payment relationship.

### Create an AFTER INSERT Trigger

```sql
DELIMITER //

CREATE TRIGGER trg_update_violation_after_payment
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN

    UPDATE Fine
    SET Status = 'Paid'
    WHERE FineID = NEW.FineID;

    UPDATE Violation vi
    JOIN Fine f
        ON vi.ViolationID = f.ViolationID
    SET vi.Status = 'Paid'
    WHERE f.FineID = NEW.FineID;

END //

DELIMITER ;
```

Test using an unpaid fine:

```sql
INSERT INTO Payment
(FineID, Amount, PaymentDate, Method)
VALUES
(3, 30000, CURDATE(), 'Mobile Money');
```

Verify:

```sql
SELECT
    f.FineID,
    f.Status AS FineStatus,
    vi.ViolationID,
    vi.Status AS ViolationStatus
FROM Fine f
JOIN Violation vi
    ON f.ViolationID = vi.ViolationID
WHERE f.FineID = 3;
```

Both the fine and violation should now show Paid.

## 11. Task 6 – Identify Officers Issuing the Most Fines

```sql
SELECT
    o.OfficerID,
    o.FullName,
    o.Station,
    COUNT(f.FineID) AS TotalFinesIssued,
    SUM(f.Amount) AS TotalPenaltyAmount
FROM Officer o
JOIN Violation vi
    ON o.OfficerID = vi.OfficerID
JOIN Fine f
    ON vi.ViolationID = f.ViolationID
GROUP BY
    o.OfficerID,
    o.FullName,
    o.Station
ORDER BY TotalFinesIssued DESC;
```

This query identifies:
- The number of fines issued by each officer.
- The total penalty value associated with those fines.

To retrieve only the officer with the highest number of fines:

```sql
SELECT
    o.FullName,
    o.Station,
    COUNT(f.FineID) AS TotalFinesIssued
FROM Officer o
JOIN Violation vi
    ON o.OfficerID = vi.OfficerID
JOIN Fine f
    ON vi.ViolationID = f.ViolationID
GROUP BY o.OfficerID, o.FullName, o.Station
ORDER BY TotalFinesIssued DESC
LIMIT 1;
```

## 12. Task 7 – Create a View Summarizing Penalties by City

The city is stored in the Driver table, so the report connects drivers to vehicles, violations, and fines.

```sql
CREATE VIEW vw_penalties_by_city AS
SELECT
    d.City,
    COUNT(DISTINCT vi.ViolationID) AS TotalViolations,
    COUNT(DISTINCT f.FineID) AS TotalFines,
    COALESCE(SUM(f.Amount), 0) AS TotalPenaltyAmount,
    SUM(
        CASE
            WHEN f.Status = 'Paid' THEN f.Amount
            ELSE 0
        END
    ) AS TotalPaid,
    SUM(
        CASE
            WHEN f.Status = 'Unpaid' THEN f.Amount
            ELSE 0
        END
    ) AS TotalUnpaid
FROM Driver d
JOIN Vehicle v
    ON d.DriverID = v.DriverID
JOIN Violation vi
    ON v.VehicleID = vi.VehicleID
JOIN Fine f
    ON vi.ViolationID = f.ViolationID
GROUP BY d.City;
```

Retrieve the report:

```sql
SELECT *
FROM vw_penalties_by_city
ORDER BY TotalPenaltyAmount DESC;
```

The view summarizes penalties, collections, and outstanding amounts for each city.

## 13. Task 8 – Implement a Trigger Updating Driver Records After Multiple Offenses

The Driver table includes:
- OffenseCount: records the number of violations.
- ComplianceStatus: identifies whether a driver is in good standing or flagged.

For this solution, three or more violations cause the driver to be flagged.

### Create the Trigger

```sql
DELIMITER //

CREATE TRIGGER trg_track_driver_offenses
AFTER INSERT ON Violation
FOR EACH ROW
BEGIN

    DECLARE assigned_driver_id INT;

    SELECT DriverID
    INTO assigned_driver_id
    FROM Vehicle
    WHERE VehicleID = NEW.VehicleID;

    UPDATE Driver
    SET
        OffenseCount = OffenseCount + 1,
        ComplianceStatus =
            CASE
                WHEN OffenseCount + 1 >= 3
                    THEN 'Flagged'
                ELSE 'Good Standing'
            END
    WHERE DriverID = assigned_driver_id;

END //

DELIMITER ;
```

Explanation:

1. A new violation is inserted.
2. The trigger identifies the vehicle involved.
3. It retrieves the vehicle's registered driver.
4. It increments the driver's offense count.
5. If the count reaches three, the driver is flagged.

### Test the Trigger

Insert three violations for a driver with no previous violations:

```sql
-- Use Driver 6's vehicle, VehicleID 7.

INSERT INTO Violation
(VehicleID, OfficerID, Date, Type, Penalty)
VALUES
(7, 1, NOW(), 'Speeding', 50000),
(7, 2, NOW(), 'Illegal Parking', 20000),
(7, 3, NOW(), 'Ignoring Traffic Signal', 60000);
```

Check the driver record:

```sql
SELECT
    DriverID,
    FullName,
    OffenseCount,
    ComplianceStatus
FROM Driver
WHERE DriverID = 6;
```

The driver should now have three recorded offenses and a ComplianceStatus of Flagged.

**Important:** This trigger counts every inserted violation, whether its fine has been paid or not. Paying a fine does not erase the underlying offense. This is usually the correct interpretation for repeat-offender monitoring.

## 14. Additional Examination Queries

### Retrieve All Violations with Driver and Officer Details

```sql
SELECT
    vi.ViolationID,
    d.FullName AS DriverName,
    d.LicenseNo,
    v.PlateNo,
    o.FullName AS OfficerName,
    vi.Type,
    vi.Penalty,
    vi.Status,
    vi.Date
FROM Violation vi
JOIN Vehicle v
    ON vi.VehicleID = v.VehicleID
JOIN Driver d
    ON v.DriverID = d.DriverID
JOIN Officer o
    ON vi.OfficerID = o.OfficerID
ORDER BY vi.Date DESC;
```

### Retrieve All Drivers with Three or More Offenses

```sql
SELECT
    DriverID,
    FullName,
    City,
    OffenseCount,
    ComplianceStatus
FROM Driver
WHERE OffenseCount >= 3
ORDER BY OffenseCount DESC;
```

### Retrieve Overdue Fines

```sql
SELECT
    f.FineID,
    d.FullName AS DriverName,
    v.PlateNo,
    f.Amount,
    f.DueDate,
    f.Status
FROM Fine f
JOIN Violation vi
    ON f.ViolationID = vi.ViolationID
JOIN Vehicle v
    ON vi.VehicleID = v.VehicleID
JOIN Driver d
    ON v.DriverID = d.DriverID
WHERE f.DueDate < CURDATE()
  AND f.Status = 'Unpaid'
ORDER BY f.DueDate;
```

### Calculate Total Fine Revenue

```sql
SELECT
    SUM(Amount) AS TotalFineRevenue
FROM Payment;
```

### Calculate Total Violations per Driver

```sql
SELECT
    d.DriverID,
    d.FullName,
    COUNT(vi.ViolationID) AS TotalViolations
FROM Driver d
JOIN Vehicle v
    ON d.DriverID = v.DriverID
JOIN Violation vi
    ON v.VehicleID = vi.VehicleID
GROUP BY d.DriverID, d.FullName
ORDER BY TotalViolations DESC;
```

## 15. Important Examination Notes

1. A foreign key maintains referential integrity.
2. CASCADE DELETE automatically removes dependent records.
3. SUM() calculates total unpaid fines and penalties.
4. COUNT() calculates violations and fines per driver or officer.
5. GROUP BY groups fines according to driver, officer, or city.
6. A VIEW provides reusable penalty reports.
7. A BEFORE INSERT trigger validates a fine payment.
8. An AFTER INSERT trigger updates fine and violation statuses.
9. A trigger can update related driver records after a violation is recorded.
10. CASE expressions support conditional updates.
11. CURDATE() returns the current date.

**Important distinction:** A driver being flagged for repeated offenses is not the same as a vehicle being suspended. The current solution flags the driver's compliance record but does not automatically suspend the vehicle. That action should depend on the applicable traffic enforcement rules.

---


# STUDENT 33 – Smart Parking Management and Ticketing System

## 1. System Overview

The Smart Parking Management System manages parking lots, parking spaces, vehicles, tickets, staff, and payments.

It supports:
- Parking lot and space registration.
- Vehicle entry and exit tracking.
- Parking ticket generation.
- Payment processing.
- Parking occupancy monitoring.
- Revenue reporting.
- Automatic release of spaces after payment.

**Design adjustments:** The original Ticket table does not include StaffID, although the assignment specifies Staff → Ticket (1:N). StaffID is therefore added to Ticket. PaymentStatus is also added to Payment to distinguish pending payments from completed payments.

## 2. Database Creation

```sql
CREATE DATABASE SmartParkingDB;
USE SmartParkingDB;
```

## 3. Table Creation

### ParkingLot

```sql
CREATE TABLE ParkingLot (
    LotID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(120) NOT NULL,
    Location VARCHAR(150) NOT NULL,
    Capacity INT NOT NULL,
    Status ENUM('Open', 'Closed', 'Maintenance')
        NOT NULL DEFAULT 'Open',

    CHECK (Capacity > 0)
);
```

### Space

```sql
CREATE TABLE Space (
    SpaceID INT AUTO_INCREMENT PRIMARY KEY,
    LotID INT NOT NULL,
    SpaceNo VARCHAR(20) NOT NULL,
    Status ENUM('Available', 'Occupied', 'Reserved', 'Maintenance')
        NOT NULL DEFAULT 'Available',
    Type ENUM('Standard', 'Accessible', 'VIP', 'Motorcycle')
        NOT NULL DEFAULT 'Standard',

    UNIQUE (LotID, SpaceNo),

    FOREIGN KEY (LotID)
        REFERENCES ParkingLot(LotID)
);
```

### Vehicle

```sql
CREATE TABLE Vehicle (
    VehicleID INT AUTO_INCREMENT PRIMARY KEY,
    PlateNo VARCHAR(30) NOT NULL UNIQUE,
    Type ENUM('Car', 'Motorcycle', 'Bus', 'Truck', 'Van')
        NOT NULL,
    OwnerName VARCHAR(120) NOT NULL,
    Contact VARCHAR(20) NOT NULL
);
```

### Staff

```sql
CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    Role VARCHAR(80) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Shift ENUM('Morning', 'Afternoon', 'Night')
        NOT NULL
);
```

### Ticket

```sql
CREATE TABLE Ticket (
    TicketID INT AUTO_INCREMENT PRIMARY KEY,
    SpaceID INT NOT NULL,
    VehicleID INT NOT NULL,
    StaffID INT NOT NULL,
    EntryTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ExitTime DATETIME NULL,
    Status ENUM(
        'Active',
        'Pending Payment',
        'Paid',
        'Cancelled'
    ) NOT NULL DEFAULT 'Active',

    CHECK (ExitTime IS NULL OR ExitTime >= EntryTime),

    FOREIGN KEY (SpaceID)
        REFERENCES Space(SpaceID),

    FOREIGN KEY (VehicleID)
        REFERENCES Vehicle(VehicleID),

    FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
);
```

### Payment

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    TicketID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL,
    PaymentDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Method ENUM(
        'Cash',
        'Card',
        'Mobile Money',
        'Bank Transfer'
    ) NOT NULL,
    PaymentStatus ENUM('Pending', 'Completed')
        NOT NULL DEFAULT 'Completed',

    CHECK (Amount > 0),

    FOREIGN KEY (TicketID)
        REFERENCES Ticket(TicketID)
        ON DELETE CASCADE
);
```

## 4. Relationships

| Relationship | Cardinality |
|---|---|
| ParkingLot → Space | One-to-Many |
| Space → Ticket | One-to-Many |
| Vehicle → Ticket | One-to-Many |
| Staff → Ticket | One-to-Many |
| Ticket → Payment | One-to-One |

## 5. Insert Sample Data

### Insert Five Parking Lots

```sql
INSERT INTO ParkingLot
(Name, Location, Capacity, Status)
VALUES
('Kigali City Parking', 'Kigali City Centre', 3, 'Open'),
('Kimironko Parking', 'Kimironko', 3, 'Open'),
('Remera Parking', 'Remera', 3, 'Open'),
('Huye Central Parking', 'Huye Town', 3, 'Open'),
('Musanze Public Parking', 'Musanze Town', 3, 'Open');
```

### Insert Parking Spaces

```sql
INSERT INTO Space
(LotID, SpaceNo, Status, Type)
VALUES
(1, 'A01', 'Occupied', 'Standard'),
(1, 'A02', 'Occupied', 'VIP'),
(1, 'A03', 'Available', 'Standard'),

(2, 'B01', 'Occupied', 'Standard'),
(2, 'B02', 'Available', 'Standard'),
(2, 'B03', 'Available', 'Accessible'),

(3, 'C01', 'Occupied', 'Standard'),
(3, 'C02', 'Available', 'Standard'),
(3, 'C03', 'Available', 'Motorcycle'),

(4, 'D01', 'Available', 'Standard'),
(4, 'D02', 'Available', 'VIP'),
(4, 'D03', 'Available', 'Standard'),

(5, 'E01', 'Available', 'Standard'),
(5, 'E02', 'Available', 'Standard'),
(5, 'E03', 'Available', 'Standard');
```

### Insert Ten Vehicles

```sql
INSERT INTO Vehicle
(PlateNo, Type, OwnerName, Contact)
VALUES
('RAA101A', 'Car', 'Eric Mugisha', '0788111111'),
('RAA102B', 'Car', 'Grace Uwase', '0788222222'),
('RAB201C', 'Motorcycle', 'Peter Habimana', '0788333333'),
('RAC301D', 'Truck', 'Samuel Mugisha', '0788444444'),
('RAD401E', 'Van', 'Diane Ingabire', '0788555555'),
('RAE501F', 'Car', 'Patrick Ndayisenga', '0788666666'),
('RAF601G', 'Bus', 'Olive Mukamana', '0788777777'),
('RAG701H', 'Car', 'David Karemera', '0788888888'),
('RAH801J', 'Motorcycle', 'Alice Uwimana', '0788999999'),
('RAI901K', 'Car', 'Kevin Nshimiyimana', '0788000000');
```

### Insert Staff

```sql
INSERT INTO Staff
(FullName, Role, Contact, Shift)
VALUES
('John Niyonzima', 'Parking Attendant', '0788111222', 'Morning'),
('Mary Uwase', 'Cashier', '0788222333', 'Afternoon'),
('Peter Habimana', 'Supervisor', '0788333444', 'Night'),
('Alice Mukamana', 'Parking Attendant', '0788444555', 'Morning'),
('David Karemera', 'Cashier', '0788555666', 'Afternoon');
```

### Insert Parking Tickets

```sql
INSERT INTO Ticket
(SpaceID, VehicleID, StaffID, EntryTime, Status)
VALUES
(1, 1, 1, '2026-12-10 08:00:00', 'Active'),
(2, 2, 1, '2026-12-10 08:30:00', 'Active'),
(4, 3, 2, '2026-12-10 09:00:00', 'Active'),
(7, 4, 3, '2026-12-10 09:30:00', 'Active'),
(1, 5, 1, '2026-12-09 10:00:00', 'Paid');
```

**Note:** The fifth record reuses SpaceID 1 to represent a previous parking session. It should be inserted only after the first session has ended in a real operational system. The following sample data assumes that the historical ticket is inserted after the active session is completed. For a clean execution sequence, insert only the first four tickets initially, then insert the fifth after the first ticket has been paid and its space released.

### Insert a Completed Payment for the Historical Ticket

For a clean initial demonstration, create a historical ticket on a separate available space, or complete Ticket 1 first and then insert the next ticket.

```sql
-- Complete Ticket 1 after creating the triggers in Task 8.
UPDATE Ticket
SET ExitTime = '2026-12-10 10:00:00',
    Status = 'Pending Payment'
WHERE TicketID = 1;

INSERT INTO Payment
(TicketID, Amount, PaymentDate, Method, PaymentStatus)
VALUES
(1, 3000, '2026-12-10 10:05:00', 'Mobile Money', 'Completed');
```

The trigger in Task 8 releases the space after payment completion.

## 6. Task 1 – Define All Six Tables with PK, FK, and CHECK Constraints

The schema implements:
- Primary keys for all tables.
- Foreign keys for parking lot, space, vehicle, staff, ticket, and payment relationships.
- CHECK constraints for positive parking capacity, positive payment amounts, and valid ticket time ranges.
- UNIQUE constraints for vehicle plate numbers, parking space numbers within each lot, and one payment per ticket.
- ENUM constraints for controlled status and category values.

## 7. Task 2 – Apply CASCADE DELETE Between Ticket and Payment

The Payment table contains:

```sql
FOREIGN KEY (TicketID)
REFERENCES Ticket(TicketID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM Ticket
WHERE TicketID = 1;
```

Verify:

```sql
SELECT *
FROM Payment
WHERE TicketID = 1;
```

The associated payment is automatically deleted.

**Practical consideration:** Parking payments are financial records. A production system should normally retain cancelled tickets and payment history instead of physically deleting them.

## 8. Task 3 – Insert Five Parking Lots and Ten Vehicles

The sample dataset contains:
- 5 parking lots.
- 15 parking spaces.
- 10 vehicles.
- 5 staff members.
- Parking tickets and payment examples.

Verify:

```sql
SELECT COUNT(*) AS TotalLots FROM ParkingLot;
SELECT COUNT(*) AS TotalSpaces FROM Space;
SELECT COUNT(*) AS TotalVehicles FROM Vehicle;
SELECT COUNT(*) AS TotalStaff FROM Staff;
SELECT COUNT(*) AS TotalTickets FROM Ticket;
```

## 9. Task 4 – Retrieve All Occupied Spaces with Vehicle Details

```sql
SELECT
    pl.Name AS ParkingLot,
    pl.Location,
    s.SpaceNo,
    s.Type AS SpaceType,
    v.PlateNo,
    v.Type AS VehicleType,
    v.OwnerName,
    t.EntryTime,
    st.FullName AS Attendant
FROM Space s
JOIN ParkingLot pl
    ON s.LotID = pl.LotID
JOIN Ticket t
    ON s.SpaceID = t.SpaceID
JOIN Vehicle v
    ON t.VehicleID = v.VehicleID
JOIN Staff st
    ON t.StaffID = st.StaffID
WHERE s.Status = 'Occupied'
  AND t.Status = 'Active'
  AND t.ExitTime IS NULL
ORDER BY pl.Name, s.SpaceNo;
```

This query displays occupied spaces and the vehicles currently using them.

## 10. Task 5 – Update Payment Status Upon Vehicle Exit

When a vehicle exits, its ticket should move to Pending Payment.

```sql
UPDATE Ticket
SET
    ExitTime = NOW(),
    Status = 'Pending Payment'
WHERE TicketID = 2
  AND Status = 'Active';
```

After the vehicle exits, the payment can be recorded.

```sql
INSERT INTO Payment
(TicketID, Amount, PaymentDate, Method, PaymentStatus)
VALUES
(2, 2500, NOW(), 'Cash', 'Completed');
```

The trigger in Task 8 automatically marks the ticket as Paid and releases the space.

## 11. Task 6 – Identify Parking Lots Nearing Full Capacity

For this example, a parking lot is considered nearly full when occupancy reaches at least 80%.

```sql
SELECT
    pl.LotID,
    pl.Name,
    pl.Capacity,
    COUNT(
        CASE
            WHEN s.Status = 'Occupied' THEN 1
        END
    ) AS OccupiedSpaces,

    ROUND(
        COUNT(
            CASE
                WHEN s.Status = 'Occupied' THEN 1
            END
        ) / pl.Capacity * 100,
        2
    ) AS OccupancyPercentage

FROM ParkingLot pl
LEFT JOIN Space s
    ON pl.LotID = s.LotID
GROUP BY
    pl.LotID,
    pl.Name,
    pl.Capacity
HAVING OccupancyPercentage >= 80
ORDER BY OccupancyPercentage DESC;
```

The 80% threshold is an illustrative business rule.

## 12. Task 7 – Create a View Showing Total Revenue per Lot

```sql
CREATE VIEW vw_parking_revenue_per_lot AS
SELECT
    pl.LotID,
    pl.Name AS ParkingLot,
    pl.Location,
    COUNT(DISTINCT t.TicketID) AS TotalTickets,
    COUNT(DISTINCT p.PaymentID) AS CompletedPayments,
    COALESCE(SUM(
        CASE
            WHEN p.PaymentStatus = 'Completed'
            THEN p.Amount
            ELSE 0
        END
    ), 0) AS TotalRevenue

FROM ParkingLot pl
LEFT JOIN Space s
    ON pl.LotID = s.LotID
LEFT JOIN Ticket t
    ON s.SpaceID = t.SpaceID
LEFT JOIN Payment p
    ON t.TicketID = p.TicketID

GROUP BY
    pl.LotID,
    pl.Name,
    pl.Location;
```

Retrieve the report:

```sql
SELECT *
FROM vw_parking_revenue_per_lot
ORDER BY TotalRevenue DESC;
```

## 13. Task 8 – Implement a Trigger to Mark Space Available After Payment Completion

### Create the Trigger

```sql
DELIMITER //

CREATE TRIGGER trg_release_space_after_payment
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN

    IF NEW.PaymentStatus = 'Completed' THEN

        UPDATE Ticket
        SET Status = 'Paid'
        WHERE TicketID = NEW.TicketID;

        UPDATE Space s
        JOIN Ticket t
            ON s.SpaceID = t.SpaceID
        SET s.Status = 'Available'
        WHERE t.TicketID = NEW.TicketID;

    END IF;

END //

DELIMITER ;
```

The trigger:
1. Runs after a payment is inserted.
2. Checks whether the payment is completed.
3. Marks the ticket as Paid.
4. Marks the associated parking space as Available.

### Test the Trigger

```sql
UPDATE Ticket
SET
    ExitTime = NOW(),
    Status = 'Pending Payment'
WHERE TicketID = 3;

INSERT INTO Payment
(TicketID, Amount, PaymentDate, Method, PaymentStatus)
VALUES
(3, 2000, NOW(), 'Mobile Money', 'Completed');
```

Verify:

```sql
SELECT
    t.TicketID,
    t.Status AS TicketStatus,
    s.SpaceNo,
    s.Status AS SpaceStatus,
    p.PaymentStatus
FROM Ticket t
JOIN Space s
    ON t.SpaceID = s.SpaceID
JOIN Payment p
    ON t.TicketID = p.TicketID
WHERE t.TicketID = 3;
```

The expected result is:
- TicketStatus = Paid.
- SpaceStatus = Available.
- PaymentStatus = Completed.

**Production improvement:** A BEFORE INSERT trigger should also reject a completed payment if the ticket has no ExitTime. This prevents a parking space from being released while the vehicle is still inside.

## 14. Additional Examination Queries

### Retrieve Vehicles Currently Parked

```sql
SELECT
    v.PlateNo,
    v.OwnerName,
    pl.Name AS ParkingLot,
    s.SpaceNo,
    t.EntryTime
FROM Ticket t
JOIN Vehicle v
    ON t.VehicleID = v.VehicleID
JOIN Space s
    ON t.SpaceID = s.SpaceID
JOIN ParkingLot pl
    ON s.LotID = pl.LotID
WHERE t.Status = 'Active'
  AND t.ExitTime IS NULL;
```

### Calculate Revenue by Payment Method

```sql
SELECT
    Method,
    COUNT(*) AS NumberOfPayments,
    SUM(Amount) AS TotalRevenue
FROM Payment
WHERE PaymentStatus = 'Completed'
GROUP BY Method
ORDER BY TotalRevenue DESC;
```

### Retrieve Available Spaces

```sql
SELECT
    pl.Name AS ParkingLot,
    s.SpaceNo,
    s.Type
FROM Space s
JOIN ParkingLot pl
    ON s.LotID = pl.LotID
WHERE s.Status = 'Available'
ORDER BY pl.Name, s.SpaceNo;
```

### Identify Parking Lots with the Highest Occupancy

```sql
SELECT
    pl.Name,
    COUNT(s.SpaceID) AS TotalSpaces,
    SUM(s.Status = 'Occupied') AS OccupiedSpaces,
    ROUND(
        SUM(s.Status = 'Occupied') / COUNT(s.SpaceID) * 100,
        2
    ) AS OccupancyRate
FROM ParkingLot pl
JOIN Space s
    ON pl.LotID = s.LotID
GROUP BY pl.LotID, pl.Name
ORDER BY OccupancyRate DESC;
```

## 15. Important Examination Notes

1. A primary key uniquely identifies each record.
2. A foreign key maintains relationships between tables.
3. CASCADE DELETE removes dependent payment records.
4. COUNT() calculates occupied spaces and ticket totals.
5. SUM() calculates parking revenue.
6. HAVING filters grouped occupancy results.
7. A VIEW provides reusable revenue reports.
8. An AFTER INSERT trigger responds to a new payment.
9. ENUM restricts a column to predefined values.
10. LEFT JOIN ensures parking lots without revenue remain in the report.

**Important distinction:** A vehicle's exit and its payment completion are separate events. The ticket should first become Pending Payment after exit; the space should be released only after payment is successfully completed.

---


# STUDENT 34 – E-Procurement and Supplier Management System

## 1. System Overview

The E-Procurement and Supplier Management System manages suppliers, purchase requests, bids, purchase orders, deliveries, and payments.

It supports:
- Supplier registration and evaluation.
- Purchase request management.
- Supplier bidding and bid approval.
- Purchase order generation.
- Delivery tracking.
- Procurement expenditure reporting.
- Automatic supplier rating updates after successful deliveries.

## 2. Database Creation

```sql
CREATE DATABASE EProcurementDB;
USE EProcurementDB;
```

## 3. Table Creation

### Supplier

```sql
CREATE TABLE Supplier (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(120) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    Rating DECIMAL(3,2) NOT NULL DEFAULT 3.00,

    CHECK (Rating BETWEEN 0 AND 5)
);
```

### PurchaseRequest

```sql
CREATE TABLE PurchaseRequest (
    RequestID INT AUTO_INCREMENT PRIMARY KEY,
    Department VARCHAR(100) NOT NULL,
    RequestedBy VARCHAR(120) NOT NULL,
    DateRequested DATE NOT NULL,
    Status ENUM(
        'Submitted',
        'Under Review',
        'Approved',
        'Rejected',
        'Completed'
    ) NOT NULL DEFAULT 'Submitted'
);
```

### Bid

```sql
CREATE TABLE Bid (
    BidID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierID INT NOT NULL,
    RequestID INT NOT NULL,
    Amount DECIMAL(14,2) NOT NULL,
    DeliveryDays INT NOT NULL,
    Decision ENUM(
        'Pending',
        'Approved',
        'Rejected',
        'Ordered'
    ) NOT NULL DEFAULT 'Pending',

    CHECK (Amount > 0),
    CHECK (DeliveryDays > 0),

    FOREIGN KEY (SupplierID)
        REFERENCES Supplier(SupplierID),

    FOREIGN KEY (RequestID)
        REFERENCES PurchaseRequest(RequestID)
);
```

### PurchaseOrder

```sql
CREATE TABLE PurchaseOrder (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    BidID INT NOT NULL UNIQUE,
    OrderDate DATE NOT NULL,
    Quantity INT NOT NULL,
    TotalAmount DECIMAL(14,2) NOT NULL,

    CHECK (Quantity > 0),
    CHECK (TotalAmount > 0),

    FOREIGN KEY (BidID)
        REFERENCES Bid(BidID)
);
```

### Delivery

```sql
CREATE TABLE Delivery (
    DeliveryID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    DeliveryDate DATE,
    Status ENUM(
        'Pending',
        'In Transit',
        'Delivered',
        'Rejected'
    ) NOT NULL DEFAULT 'Pending',
    ReceivedBy VARCHAR(120),

    FOREIGN KEY (OrderID)
        REFERENCES PurchaseOrder(OrderID)
);
```

### Payment

```sql
CREATE TABLE Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    Amount DECIMAL(14,2) NOT NULL,
    PaymentDate DATE NOT NULL,
    Method ENUM(
        'Cash',
        'Bank Transfer',
        'Mobile Money',
        'Card'
    ) NOT NULL,

    CHECK (Amount > 0),

    FOREIGN KEY (OrderID)
        REFERENCES PurchaseOrder(OrderID)
        ON DELETE CASCADE
);
```

## 4. Relationships

| Relationship | Cardinality |
|---|---|
| Supplier → Bid | One-to-Many |
| PurchaseRequest → Bid | One-to-Many |
| Bid → PurchaseOrder | One-to-One |
| PurchaseOrder → Delivery | One-to-One |
| PurchaseOrder → Payment | One-to-One |

## 5. Insert Sample Data

### Insert Three Suppliers

```sql
INSERT INTO Supplier
(Name, Contact, Email, Rating)
VALUES
('Tech Solutions Ltd', '0788111111', 'info@techsolutions.com', 4.20),
('Office Supplies Rwanda', '0788222222', 'sales@officesupplies.com', 3.80),
('BuildPro Supplies', '0788333333', 'info@buildpro.com', 4.00);
```

### Insert Five Purchase Requests

```sql
INSERT INTO PurchaseRequest
(Department, RequestedBy, DateRequested, Status)
VALUES
('Information Technology', 'John Niyonzima', '2026-11-01', 'Approved'),
('Human Resources', 'Mary Uwase', '2026-11-02', 'Approved'),
('Finance', 'Peter Habimana', '2026-11-03', 'Approved'),
('Administration', 'Alice Mukamana', '2026-11-04', 'Approved'),
('Infrastructure', 'David Karemera', '2026-11-05', 'Approved');
```

### Insert Supplier Bids

```sql
INSERT INTO Bid
(SupplierID, RequestID, Amount, DeliveryDays, Decision)
VALUES
(1, 1, 2500000, 3, 'Approved'),
(2, 1, 2600000, 5, 'Rejected'),
(1, 2, 1500000, 4, 'Approved'),
(2, 3, 1800000, 2, 'Approved'),
(3, 4, 3200000, 7, 'Approved'),
(3, 5, 4500000, 6, 'Approved'),
(2, 5, 4700000, 4, 'Rejected');
```

### Insert Purchase Orders

```sql
INSERT INTO PurchaseOrder
(BidID, OrderDate, Quantity, TotalAmount)
VALUES
(1, '2026-11-10', 10, 2500000),
(3, '2026-11-11', 5, 1500000),
(4, '2026-11-12', 20, 1800000),
(5, '2026-11-13', 15, 3200000),
(6, '2026-11-14', 8, 4500000);
```

### Insert Deliveries

```sql
INSERT INTO Delivery
(OrderID, DeliveryDate, Status, ReceivedBy)
VALUES
(1, '2026-11-13', 'Delivered', 'John Niyonzima'),
(2, '2026-11-15', 'Delivered', 'Mary Uwase'),
(3, '2026-11-14', 'Delivered', 'Peter Habimana'),
(4, '2026-11-22', 'Delivered', 'Alice Mukamana'),
(5, NULL, 'In Transit', NULL);
```

### Insert Payments

```sql
INSERT INTO Payment
(OrderID, Amount, PaymentDate, Method)
VALUES
(1, 2500000, '2026-11-14', 'Bank Transfer'),
(2, 1500000, '2026-11-16', 'Mobile Money'),
(3, 1800000, '2026-11-15', 'Bank Transfer'),
(4, 3200000, '2026-11-23', 'Bank Transfer');
```

## 6. Task 1 – Create All Tables with Foreign Keys and CHECK Constraints

The schema implements:
- Primary keys for all six tables.
- Foreign keys between suppliers, requests, bids, orders, deliveries, and payments.
- CHECK constraints for positive bid amounts, delivery periods, order quantities, payment amounts, and supplier ratings.
- UNIQUE constraints for supplier emails and one-to-one relationships.
- ENUM constraints for purchase, bid, and delivery statuses.

## 7. Task 2 – Apply CASCADE DELETE Between PurchaseOrder and Payment

The Payment table contains:

```sql
FOREIGN KEY (OrderID)
REFERENCES PurchaseOrder(OrderID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM PurchaseOrder
WHERE OrderID = 1;
```

Verify:

```sql
SELECT *
FROM Payment
WHERE OrderID = 1;
```

The payment record associated with the deleted purchase order is automatically removed.

**Practical note:** Procurement and payment records should normally be retained for financial auditing. CASCADE DELETE is implemented because the assignment explicitly requires it.

## 8. Task 3 – Insert Three Suppliers and Five Purchase Requests

The sample dataset includes:
- 3 suppliers.
- 5 purchase requests.
- 7 bids.
- 5 purchase orders.
- 5 delivery records.
- 4 payment records.

Verify:

```sql
SELECT COUNT(*) AS TotalSuppliers FROM Supplier;
SELECT COUNT(*) AS TotalRequests FROM PurchaseRequest;
SELECT COUNT(*) AS TotalBids FROM Bid;
SELECT COUNT(*) AS TotalOrders FROM PurchaseOrder;
SELECT COUNT(*) AS TotalDeliveries FROM Delivery;
SELECT COUNT(*) AS TotalPayments FROM Payment;
```

## 9. Task 4 – Retrieve All Approved Bids with Supplier Information

```sql
SELECT
    b.BidID,
    s.SupplierID,
    s.Name AS SupplierName,
    s.Contact,
    s.Email,
    pr.Department,
    pr.RequestedBy,
    b.Amount,
    b.DeliveryDays,
    b.Decision
FROM Bid b
JOIN Supplier s
    ON b.SupplierID = s.SupplierID
JOIN PurchaseRequest pr
    ON b.RequestID = pr.RequestID
WHERE b.Decision = 'Approved'
ORDER BY b.Amount ASC;
```

Explanation:

- JOIN connects bids to suppliers and purchase requests.
- WHERE filters approved bids.
- ORDER BY displays lower bid amounts first.

## 10. Task 5 – Update Bid Status After Purchase Order Creation

When a purchase order is created from an approved bid, the bid should be marked Ordered.

### Create the Trigger

```sql
DELIMITER //

CREATE TRIGGER trg_update_bid_after_order
AFTER INSERT ON PurchaseOrder
FOR EACH ROW
BEGIN

    UPDATE Bid
    SET Decision = 'Ordered'
    WHERE BidID = NEW.BidID
      AND Decision = 'Approved';

END //

DELIMITER ;
```

The trigger should be created before inserting purchase orders if you want the sample orders to demonstrate automatic bid updates. If the sample orders have already been inserted, run the following synchronization query:

```sql
UPDATE Bid b
JOIN PurchaseOrder po
    ON b.BidID = po.BidID
SET b.Decision = 'Ordered'
WHERE b.Decision = 'Approved';
```

Verify:

```sql
SELECT
    b.BidID,
    s.Name AS SupplierName,
    b.Decision,
    po.OrderID,
    po.OrderDate
FROM Bid b
JOIN Supplier s
    ON b.SupplierID = s.SupplierID
LEFT JOIN PurchaseOrder po
    ON b.BidID = po.BidID
ORDER BY b.BidID;
```

## 11. Task 6 – Identify Suppliers with the Fastest Delivery Record

The original Bid table contains DeliveryDays, which represents the supplier's promised delivery duration. Actual delivery performance should instead be calculated from OrderDate and DeliveryDate.

The following query calculates actual delivery duration for completed deliveries.

```sql
SELECT
    s.SupplierID,
    s.Name AS SupplierName,
    COUNT(d.DeliveryID) AS CompletedDeliveries,
    ROUND(
        AVG(DATEDIFF(d.DeliveryDate, po.OrderDate)),
        2
    ) AS AverageDeliveryDays
FROM Supplier s
JOIN Bid b
    ON s.SupplierID = b.SupplierID
JOIN PurchaseOrder po
    ON b.BidID = po.BidID
JOIN Delivery d
    ON po.OrderID = d.OrderID
WHERE d.Status = 'Delivered'
  AND d.DeliveryDate IS NOT NULL
GROUP BY s.SupplierID, s.Name
ORDER BY AverageDeliveryDays ASC;
```

To identify the fastest supplier:

```sql
SELECT
    s.Name AS SupplierName,
    ROUND(
        AVG(DATEDIFF(d.DeliveryDate, po.OrderDate)),
        2
    ) AS AverageDeliveryDays
FROM Supplier s
JOIN Bid b
    ON s.SupplierID = b.SupplierID
JOIN PurchaseOrder po
    ON b.BidID = po.BidID
JOIN Delivery d
    ON po.OrderID = d.OrderID
WHERE d.Status = 'Delivered'
  AND d.DeliveryDate IS NOT NULL
GROUP BY s.SupplierID, s.Name
ORDER BY AverageDeliveryDays ASC
LIMIT 1;
```

## 12. Task 7 – Create a View Summarizing Total Procurement Cost per Supplier

```sql
CREATE VIEW vw_supplier_procurement_cost AS
SELECT
    s.SupplierID,
    s.Name AS SupplierName,
    COUNT(DISTINCT po.OrderID) AS TotalOrders,
    COALESCE(SUM(po.TotalAmount), 0) AS TotalProcurementCost,
    COALESCE(SUM(p.Amount), 0) AS TotalPaid
FROM Supplier s
LEFT JOIN Bid b
    ON s.SupplierID = b.SupplierID
LEFT JOIN PurchaseOrder po
    ON b.BidID = po.BidID
LEFT JOIN Payment p
    ON po.OrderID = p.OrderID
GROUP BY s.SupplierID, s.Name;
```

Retrieve the report:

```sql
SELECT *
FROM vw_supplier_procurement_cost
ORDER BY TotalProcurementCost DESC;
```

**Important:** Because Payment is one-to-one with PurchaseOrder, the join does not multiply payment rows. If the system later supports multiple payments per order, this view should be rewritten using pre-aggregated subqueries to avoid double-counting.

## 13. Task 8 – Implement a Trigger Updating Supplier Rating After Successful Delivery

For this example, every successful delivery increases the supplier rating by 0.10 points, up to a maximum of 5.00.

### Create the Trigger

```sql
DELIMITER //

CREATE TRIGGER trg_update_supplier_rating
AFTER UPDATE ON Delivery
FOR EACH ROW
BEGIN

    IF OLD.Status <> 'Delivered'
       AND NEW.Status = 'Delivered' THEN

        UPDATE Supplier s
        JOIN Bid b
            ON s.SupplierID = b.SupplierID
        JOIN PurchaseOrder po
            ON b.BidID = po.BidID
        SET s.Rating = LEAST(5.00, s.Rating + 0.10)
        WHERE po.OrderID = NEW.OrderID;

    END IF;

END //

DELIMITER ;
```

The trigger:
1. Runs after a delivery record is updated.
2. Checks whether the new status is Delivered.
3. Confirms that the previous status was not Delivered.
4. Identifies the supplier through the order and bid.
5. Increases the supplier's rating by 0.10.
6. Prevents the rating from exceeding 5.00.

### Test the Trigger

```sql
UPDATE Delivery
SET
    Status = 'Delivered',
    DeliveryDate = CURDATE(),
    ReceivedBy = 'David Karemera'
WHERE OrderID = 5;
```

Check the supplier rating:

```sql
SELECT
    SupplierID,
    Name,
    Rating
FROM Supplier;
```

**Note:** The rating increment is an illustrative scoring policy. A production procurement system should calculate supplier ratings from several factors, such as delivery timeliness, quality, completeness, and compliance.

## 14. Additional Examination Queries

### Retrieve All Purchase Orders with Supplier Details

```sql
SELECT
    po.OrderID,
    s.Name AS SupplierName,
    pr.Department,
    po.OrderDate,
    po.Quantity,
    po.TotalAmount
FROM PurchaseOrder po
JOIN Bid b
    ON po.BidID = b.BidID
JOIN Supplier s
    ON b.SupplierID = s.SupplierID
JOIN PurchaseRequest pr
    ON b.RequestID = pr.RequestID
ORDER BY po.OrderDate DESC;
```

### Identify Suppliers with More Than One Bid

```sql
SELECT
    s.SupplierID,
    s.Name,
    COUNT(b.BidID) AS TotalBids
FROM Supplier s
JOIN Bid b
    ON s.SupplierID = b.SupplierID
GROUP BY s.SupplierID, s.Name
HAVING COUNT(b.BidID) > 1;
```

### Calculate Outstanding Procurement Amounts

```sql
SELECT
    po.OrderID,
    s.Name AS SupplierName,
    po.TotalAmount,
    COALESCE(p.Amount, 0) AS AmountPaid,
    po.TotalAmount - COALESCE(p.Amount, 0) AS OutstandingAmount
FROM PurchaseOrder po
JOIN Bid b
    ON po.BidID = b.BidID
JOIN Supplier s
    ON b.SupplierID = s.SupplierID
LEFT JOIN Payment p
    ON po.OrderID = p.OrderID;
```

### Retrieve Deliveries Still Pending

```sql
SELECT
    d.DeliveryID,
    po.OrderID,
    s.Name AS SupplierName,
    d.Status
FROM Delivery d
JOIN PurchaseOrder po
    ON d.OrderID = po.OrderID
JOIN Bid b
    ON po.BidID = b.BidID
JOIN Supplier s
    ON b.SupplierID = s.SupplierID
WHERE d.Status IN ('Pending', 'In Transit');
```

## 15. Important Examination Notes

1. Foreign keys connect suppliers, bids, requests, and orders.
2. UNIQUE constraints enforce one-to-one relationships.
3. CHECK constraints validate financial and delivery values.
4. JOIN retrieves supplier information associated with bids.
5. DATEDIFF() calculates actual delivery duration.
6. AVG() calculates average delivery time.
7. SUM() calculates procurement expenditure.
8. A VIEW provides a reusable supplier cost report.
9. An AFTER INSERT trigger updates bid status after order creation.
10. An AFTER UPDATE trigger updates supplier ratings after successful delivery.
11. LEAST() prevents a rating from exceeding its maximum value.

**Important distinction:** Promised delivery days are not necessarily actual delivery days. Actual supplier performance should be calculated using the order date and confirmed delivery date.

---


# STUDENT 35 – National E-Voting and Election Monitoring System

## 1. System Overview

The National E-Voting and Election Monitoring System manages voters, constituencies, political parties, candidates, ballots, and election results.

It supports:
- Voter registration.
- Constituency management.
- Political party and candidate registration.
- Recording ballots.
- Preventing duplicate voting.
- Vote tallying.
- Identifying winning candidates.
- Generating election reports by party and region.

**Important design consideration:** The supplied database does not include an Election table. This implementation assumes one election cycle. A production system supporting multiple elections should introduce an Election table and include ElectionID in the ballot and result records. Otherwise, the UNIQUE constraint preventing duplicate votes would prevent a voter from participating in a later election.

## 2. Database Creation

```sql
CREATE DATABASE EVotingDB;
USE EVotingDB;
```

## 3. Table Creation

### Constituency

```sql
CREATE TABLE Constituency (
    ConstituencyID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(120) NOT NULL,
    Region VARCHAR(100) NOT NULL,
    RegisteredVoters INT NOT NULL DEFAULT 0,

    UNIQUE (Name, Region),

    CHECK (RegisteredVoters >= 0)
);
```

### Voter

```sql
CREATE TABLE Voter (
    VoterID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(120) NOT NULL,
    NationalID VARCHAR(30) NOT NULL UNIQUE,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    ConstituencyID INT NOT NULL,
    Status ENUM(
        'Registered',
        'Voted',
        'Suspended',
        'Inactive'
    ) NOT NULL DEFAULT 'Registered',

    FOREIGN KEY (ConstituencyID)
        REFERENCES Constituency(ConstituencyID)
);
```

### Party

```sql
CREATE TABLE Party (
    PartyID INT AUTO_INCREMENT PRIMARY KEY,
    PartyName VARCHAR(120) NOT NULL UNIQUE,
    Leader VARCHAR(120) NOT NULL,
    Symbol VARCHAR(50) NOT NULL,
    Headquarters VARCHAR(150) NOT NULL
);
```

### Candidate

```sql
CREATE TABLE Candidate (
    CandidateID INT AUTO_INCREMENT PRIMARY KEY,
    PartyID INT NOT NULL,
    ConstituencyID INT NOT NULL,
    FullName VARCHAR(120) NOT NULL,
    Manifesto TEXT,

    FOREIGN KEY (PartyID)
        REFERENCES Party(PartyID),

    FOREIGN KEY (ConstituencyID)
        REFERENCES Constituency(ConstituencyID),

    UNIQUE (PartyID, ConstituencyID, FullName)
);
```

### Ballot

```sql
CREATE TABLE Ballot (
    BallotID INT AUTO_INCREMENT PRIMARY KEY,
    VoterID INT NOT NULL UNIQUE,
    CandidateID INT NOT NULL,
    VoteDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Validity ENUM('Valid', 'Invalid') NOT NULL DEFAULT 'Valid',

    FOREIGN KEY (VoterID)
        REFERENCES Voter(VoterID),

    FOREIGN KEY (CandidateID)
        REFERENCES Candidate(CandidateID)
);
```

The UNIQUE constraint on VoterID prevents the same voter from submitting more than one ballot in this election.

### Result

```sql
CREATE TABLE Result (
    ResultID INT AUTO_INCREMENT PRIMARY KEY,
    CandidateID INT NOT NULL UNIQUE,
    TotalVotes INT NOT NULL DEFAULT 0,
    DeclaredDate DATETIME NULL,

    CHECK (TotalVotes >= 0),

    FOREIGN KEY (CandidateID)
        REFERENCES Candidate(CandidateID)
);
```

The UNIQUE constraint on CandidateID enforces the one-to-one relationship between Candidate and Result.

## 4. Relationships

| Relationship | Cardinality |
|---|---|
| Constituency → Voter | One-to-Many |
| Party → Candidate | One-to-Many |
| Constituency → Candidate | One-to-Many |
| Candidate → Ballot | One-to-Many |
| Candidate → Result | One-to-One |

## 5. Insert Sample Data

### Insert Two Constituencies

```sql
INSERT INTO Constituency
(Name, Region, RegisteredVoters)
VALUES
('Gasabo', 'Kigali City', 5),
('Huye', 'Southern Province', 5);
```

### Insert Three Political Parties

```sql
INSERT INTO Party
(PartyName, Leader, Symbol, Headquarters)
VALUES
('National Development Party', 'John Niyonzima', 'Sun', 'Kigali'),
('Unity and Progress Party', 'Mary Uwase', 'Tree', 'Huye'),
('People First Party', 'Peter Habimana', 'Star', 'Musanze');
```

### Insert Candidates

```sql
INSERT INTO Candidate
(PartyID, ConstituencyID, FullName, Manifesto)
VALUES
(1, 1, 'Eric Mugisha', 'Focus on infrastructure and employment.'),
(2, 1, 'Grace Uwamahoro', 'Improve education and healthcare.'),
(3, 1, 'Samuel Mugisha', 'Support local businesses and innovation.'),
(1, 2, 'Diane Ingabire', 'Improve agricultural productivity.'),
(2, 2, 'Patrick Ndayisenga', 'Expand public services and education.'),
(3, 2, 'Olive Mukamana', 'Promote youth employment and development.');
```

### Insert Ten Voters

```sql
INSERT INTO Voter
(FullName, NationalID, Gender, ConstituencyID, Status)
VALUES
('Alice Uwimana', 'NID001', 'Female', 1, 'Registered'),
('David Karemera', 'NID002', 'Male', 1, 'Registered'),
('Kevin Nshimiyimana', 'NID003', 'Male', 1, 'Registered'),
('Beatrice Nyirahabimana', 'NID004', 'Female', 1, 'Registered'),
('Emmanuel Rukundo', 'NID005', 'Male', 1, 'Registered'),

('Claudine Mukamana', 'NID006', 'Female', 2, 'Registered'),
('Patrick Habimana', 'NID007', 'Male', 2, 'Registered'),
('Olive Uwamahoro', 'NID008', 'Female', 2, 'Registered'),
('Jean Pierre Niyonsenga', 'NID009', 'Male', 2, 'Registered'),
('Diane Mukamana', 'NID010', 'Female', 2, 'Registered');
```

### Insert Ballots

```sql
INSERT INTO Ballot
(VoterID, CandidateID, VoteDate, Validity)
VALUES
(1, 1, '2026-12-01 08:00:00', 'Valid'),
(2, 1, '2026-12-01 08:15:00', 'Valid'),
(3, 2, '2026-12-01 08:30:00', 'Valid'),
(4, 1, '2026-12-01 08:45:00', 'Valid'),
(5, 3, '2026-12-01 09:00:00', 'Valid'),

(6, 4, '2026-12-01 09:15:00', 'Valid'),
(7, 5, '2026-12-01 09:30:00', 'Valid'),
(8, 4, '2026-12-01 09:45:00', 'Valid'),
(9, 6, '2026-12-01 10:00:00', 'Valid'),
(10, 4, '2026-12-01 10:15:00', 'Valid');
```

### Insert Initial Result Records

```sql
INSERT INTO Result
(CandidateID, TotalVotes)
SELECT
    CandidateID,
    0
FROM Candidate;
```

The result records are initialized to zero before the tally is performed.

## 6. Task 1 – Build the Schema with Primary Keys, Foreign Keys, and Domain Constraints

The schema implements:
- Primary keys for all six tables.
- Foreign keys connecting voters, constituencies, parties, candidates, ballots, and results.
- UNIQUE constraints for national IDs, party names, one ballot per voter, and one result per candidate.
- CHECK constraints for nonnegative registered voters and vote totals.
- ENUM constraints for voter gender, voter status, and ballot validity.
- NOT NULL constraints for required information.

## 7. Task 2 – Apply CASCADE DELETE from Candidate to Ballot

The assignment requires deleting associated ballots when a candidate is deleted.

Modify the Ballot foreign key as follows:

```sql
-- This ALTER TABLE example assumes the original FK
-- was created with the name fk_ballot_candidate.

ALTER TABLE Ballot
DROP FOREIGN KEY fk_ballot_candidate;

ALTER TABLE Ballot
ADD CONSTRAINT fk_ballot_candidate
FOREIGN KEY (CandidateID)
REFERENCES Candidate(CandidateID)
ON DELETE CASCADE;
```

Alternatively, define the Ballot table with this foreign key from the beginning:

```sql
FOREIGN KEY (CandidateID)
REFERENCES Candidate(CandidateID)
ON DELETE CASCADE
```

Test:

```sql
DELETE FROM Candidate
WHERE CandidateID = 3;
```

Verify:

```sql
SELECT *
FROM Ballot
WHERE CandidateID = 3;
```

All ballots associated with the deleted candidate are automatically removed.

**Important practical consideration:** Election records are legally and institutionally sensitive. A real election system should not physically delete candidates or ballots after voting begins. Candidate withdrawal should be represented by a status change, while ballots and audit records should remain preserved. CASCADE DELETE is implemented here to satisfy the assignment.

## 8. Task 3 – Insert Mock Data for Three Parties and Two Constituencies

The sample dataset contains:
- 3 political parties.
- 2 constituencies.
- 6 candidates.
- 10 registered voters.
- 10 ballot records.
- 6 initial result records.

Verify:

```sql
SELECT COUNT(*) AS TotalParties FROM Party;
SELECT COUNT(*) AS TotalConstituencies FROM Constituency;
SELECT COUNT(*) AS TotalCandidates FROM Candidate;
SELECT COUNT(*) AS TotalVoters FROM Voter;
SELECT COUNT(*) AS TotalBallots FROM Ballot;
SELECT COUNT(*) AS TotalResults FROM Result;
```

## 9. Task 4 – Retrieve Total Votes per Candidate per Constituency

```sql
SELECT
    c.ConstituencyID,
    c.Name AS ConstituencyName,
    c.Region,
    ca.CandidateID,
    ca.FullName AS CandidateName,
    p.PartyName,
    COUNT(
        CASE
            WHEN b.Validity = 'Valid' THEN b.BallotID
        END
    ) AS TotalValidVotes
FROM Candidate ca
JOIN Constituency c
    ON ca.ConstituencyID = c.ConstituencyID
JOIN Party p
    ON ca.PartyID = p.PartyID
LEFT JOIN Ballot b
    ON ca.CandidateID = b.CandidateID
GROUP BY
    c.ConstituencyID,
    c.Name,
    c.Region,
    ca.CandidateID,
    ca.FullName,
    p.PartyName
ORDER BY
    c.Name,
    TotalValidVotes DESC;
```

Explanation:

- JOIN connects candidates to their constituencies and political parties.
- LEFT JOIN includes candidates with no votes.
- COUNT calculates valid votes.
- GROUP BY produces a result for each candidate in each constituency.
- ORDER BY ranks candidates by vote totals.

## 10. Task 5 – Update Declared Results After Tally Completion

After voting closes, calculate the valid vote count for each candidate and update the Result table.

```sql
UPDATE Result r
JOIN Candidate c
    ON r.CandidateID = c.CandidateID
LEFT JOIN (
    SELECT
        CandidateID,
        COUNT(*) AS ValidVotes
    FROM Ballot
    WHERE Validity = 'Valid'
    GROUP BY CandidateID
) tally
    ON c.CandidateID = tally.CandidateID

SET
    r.TotalVotes = COALESCE(tally.ValidVotes, 0),
    r.DeclaredDate = NOW();
```

Verify:

```sql
SELECT
    ca.FullName AS CandidateName,
    p.PartyName,
    c.Name AS Constituency,
    r.TotalVotes,
    r.DeclaredDate
FROM Result r
JOIN Candidate ca
    ON r.CandidateID = ca.CandidateID
JOIN Party p
    ON ca.PartyID = p.PartyID
JOIN Constituency c
    ON ca.ConstituencyID = c.ConstituencyID
ORDER BY c.Name, r.TotalVotes DESC;
```

**Important:** The update should be executed only after voting has officially closed and the ballot records have been validated. The database should not declare preliminary totals as final results.

## 11. Task 6 – Identify Winning Candidates per Region

```sql
SELECT
    Region,
    ConstituencyName,
    CandidateName,
    PartyName,
    TotalVotes
FROM (
    SELECT
        c.Region,
        c.Name AS ConstituencyName,
        ca.FullName AS CandidateName,
        p.PartyName,
        r.TotalVotes,

        RANK() OVER (
            PARTITION BY c.Region, c.ConstituencyID
            ORDER BY r.TotalVotes DESC
        ) AS VoteRank

    FROM Result r
    JOIN Candidate ca
        ON r.CandidateID = ca.CandidateID
    JOIN Constituency c
        ON ca.ConstituencyID = c.ConstituencyID
    JOIN Party p
        ON ca.PartyID = p.PartyID
) ranked_candidates
WHERE VoteRank = 1
ORDER BY Region, ConstituencyName;
```

Explanation:

- RANK() ranks candidates according to total votes.
- PARTITION BY separates the ranking for each constituency within a region.
- VoteRank = 1 selects the candidate or candidates with the highest vote total.
- Tied candidates are both returned.

**Important distinction:** This query identifies the winner in each constituency. If the election system uses one winner per entire region, the ranking should partition only by Region, not by both Region and ConstituencyID.

## 12. Task 7 – Create a View Summarizing Total Votes per Party

```sql
CREATE VIEW vw_total_votes_per_party AS
SELECT
    p.PartyID,
    p.PartyName,
    COUNT(
        CASE
            WHEN b.Validity = 'Valid' THEN b.BallotID
        END
    ) AS TotalValidVotes,
    COUNT(DISTINCT ca.CandidateID) AS TotalCandidates
FROM Party p
LEFT JOIN Candidate ca
    ON p.PartyID = ca.PartyID
LEFT JOIN Ballot b
    ON ca.CandidateID = b.CandidateID
GROUP BY
    p.PartyID,
    p.PartyName;
```

Retrieve the report:

```sql
SELECT *
FROM vw_total_votes_per_party
ORDER BY TotalValidVotes DESC;
```

The view summarizes valid votes received by candidates affiliated with each party.

## 13. Task 8 – Implement a Trigger Preventing Multiple Votes from the Same Voter

The UNIQUE constraint on Ballot.VoterID already provides the strongest database-level protection against duplicate voter records in this one-election model.

An additional trigger can validate the voter before accepting a ballot.

### Create the Trigger

```sql
DELIMITER //

CREATE TRIGGER trg_prevent_duplicate_vote
BEFORE INSERT ON Ballot
FOR EACH ROW
BEGIN

    DECLARE existing_votes INT DEFAULT 0;
    DECLARE voter_status VARCHAR(20);
    DECLARE voter_constituency INT;
    DECLARE candidate_constituency INT;

    SELECT COUNT(*)
    INTO existing_votes
    FROM Ballot
    WHERE VoterID = NEW.VoterID;

    IF existing_votes > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Voting rejected: this voter has already submitted a ballot';
    END IF;

    SELECT Status, ConstituencyID
    INTO voter_status, voter_constituency
    FROM Voter
    WHERE VoterID = NEW.VoterID;

    IF voter_status <> 'Registered' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Voting rejected: voter is not eligible to vote';
    END IF;

    SELECT ConstituencyID
    INTO candidate_constituency
    FROM Candidate
    WHERE CandidateID = NEW.CandidateID;

    IF voter_constituency <> candidate_constituency THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Voting rejected: candidate belongs to another constituency';
    END IF;

END //

DELIMITER ;
```

This trigger performs three checks:

1. The voter has not already submitted a ballot.
2. The voter has Registered status.
3. The candidate belongs to the voter's constituency.

### Update Voter Status After Voting

Create a second trigger:

```sql
DELIMITER //

CREATE TRIGGER trg_update_voter_status
AFTER INSERT ON Ballot
FOR EACH ROW
BEGIN

    UPDATE Voter
    SET Status = 'Voted'
    WHERE VoterID = NEW.VoterID;

END //

DELIMITER ;
```

This automatically changes the voter's status to Voted after a ballot is inserted.

### Test the Trigger

Attempt to insert a second ballot for a voter who has already voted:

```sql
INSERT INTO Ballot
(VoterID, CandidateID, VoteDate, Validity)
VALUES
(1, 2, NOW(), 'Valid');
```

Expected result:

```text
Voting rejected: this voter has already submitted a ballot
```

The INSERT operation is rejected.

Verify voter status:

```sql
SELECT
    VoterID,
    FullName,
    Status
FROM Voter
ORDER BY VoterID;
```

Voters who have submitted ballots should have Status = Voted.

**Note:** The UNIQUE constraint is essential even when the trigger exists. A trigger check by itself can be vulnerable to concurrent transactions attempting to insert ballots for the same voter. The UNIQUE constraint provides database-level enforcement.

## 14. Additional Examination Queries

### Retrieve All Voters Who Have Not Voted

```sql
SELECT
    VoterID,
    FullName,
    NationalID,
    Status
FROM Voter
WHERE Status = 'Registered';
```

### Calculate Voter Turnout by Constituency

```sql
SELECT
    c.Name AS Constituency,
    c.Region,
    c.RegisteredVoters,
    COUNT(
        CASE
            WHEN b.Validity = 'Valid' THEN b.BallotID
        END
    ) AS ValidVotesCast,

    ROUND(
        COUNT(
            CASE
                WHEN b.Validity = 'Valid' THEN b.BallotID
            END
        ) / NULLIF(c.RegisteredVoters, 0) * 100,
        2
    ) AS TurnoutPercentage

FROM Constituency c
LEFT JOIN Voter v
    ON c.ConstituencyID = v.ConstituencyID
LEFT JOIN Ballot b
    ON v.VoterID = b.VoterID
GROUP BY
    c.ConstituencyID,
    c.Name,
    c.Region,
    c.RegisteredVoters;
```

### Retrieve Candidates with No Votes

```sql
SELECT
    ca.CandidateID,
    ca.FullName,
    p.PartyName,
    c.Name AS Constituency
FROM Candidate ca
JOIN Party p
    ON ca.PartyID = p.PartyID
JOIN Constituency c
    ON ca.ConstituencyID = c.ConstituencyID
LEFT JOIN Ballot b
    ON ca.CandidateID = b.CandidateID
   AND b.Validity = 'Valid'
WHERE b.BallotID IS NULL;
```

### Retrieve the Overall Party Ranking

```sql
SELECT
    PartyName,
    TotalValidVotes,
    RANK() OVER (
        ORDER BY TotalValidVotes DESC
    ) AS PartyRank
FROM vw_total_votes_per_party;
```

### Calculate Total Valid and Invalid Ballots

```sql
SELECT
    Validity,
    COUNT(*) AS TotalBallots
FROM Ballot
GROUP BY Validity;
```

## 15. Important Examination Notes

1. Primary keys uniquely identify voters, candidates, parties, and ballots.
2. Foreign keys maintain referential integrity.
3. UNIQUE constraints prevent duplicate national IDs and multiple ballots per voter.
4. CHECK constraints enforce valid numeric values.
5. ENUM restricts voter status and ballot validity.
6. COUNT() calculates votes per candidate.
7. GROUP BY aggregates votes by constituency and party.
8. RANK() identifies winning candidates.
9. A VIEW provides reusable party vote summaries.
10. An UPDATE statement recalculates declared results.
11. A BEFORE INSERT trigger validates a ballot before insertion.
12. An AFTER INSERT trigger updates voter status.
13. SIGNAL SQLSTATE '45000' raises a custom database error.

**Important distinction:** This is an academic database model, not a production-ready national voting platform. A real e-voting system requires independently verifiable election procedures, ballot secrecy, voter authentication, tamper-evident audit records, secure key management, access controls, and independent security testing. The direct Voter-to-Ballot-to-Candidate relationship used here is suitable for demonstrating relational database constraints but does not provide ballot secrecy.

---


