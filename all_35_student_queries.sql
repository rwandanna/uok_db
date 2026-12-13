-- ============================================================================
-- ADVANCED DATABASE PROJECT-II: ALL 35 STUDENT CASE STUDIES (MYSQL)
-- ============================================================================

-- ============================================================================
-- STUDENT 1 - Smart Hospital Patient Flow & Prescription System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student1_hospital;
USE student1_hospital;

CREATE TABLE Department (
    DeptID INT PRIMARY KEY AUTO_INCREMENT,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100) NOT NULL
);

CREATE TABLE Doctor (
    DoctorID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Specialty VARCHAR(100) NOT NULL,
    DeptID INT NOT NULL,
    Phone VARCHAR(20) NOT NULL UNIQUE,
    Email VARCHAR(100) NOT NULL UNIQUE,
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Patient (
    PatientID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    DOB DATE NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Address VARCHAR(200) NOT NULL
);

CREATE TABLE Appointment (
    AppointmentID INT PRIMARY KEY AUTO_INCREMENT,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATETIME NOT NULL,
    Diagnosis VARCHAR(255) NOT NULL,
    Status ENUM('Scheduled', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Scheduled',
    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID)
);

CREATE TABLE Prescription (
    PrescriptionID INT PRIMARY KEY AUTO_INCREMENT,
    AppointmentID INT NOT NULL UNIQUE,
    Notes TEXT,
    DateIssued DATE NOT NULL,
    FOREIGN KEY (AppointmentID) REFERENCES Appointment(AppointmentID) ON DELETE CASCADE
);

CREATE TABLE Medication (
    MedID INT PRIMARY KEY AUTO_INCREMENT,
    PrescriptionID INT NOT NULL,
    DrugName VARCHAR(100) NOT NULL,
    Dosage VARCHAR(50) NOT NULL,
    Duration VARCHAR(50) NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    FOREIGN KEY (PrescriptionID) REFERENCES Prescription(PrescriptionID) ON DELETE CASCADE
);

CREATE TABLE PrescriptionLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    PrescriptionID INT NOT NULL,
    AppointmentID INT NOT NULL,
    LoggedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Message VARCHAR(255)
);

-- Task 8: Trigger to record a log whenever a new prescription is created
DELIMITER //
CREATE TRIGGER trg_after_prescription_insert
AFTER INSERT ON Prescription
FOR EACH ROW
BEGIN
    INSERT INTO PrescriptionLog (PrescriptionID, AppointmentID, Message)
    VALUES (NEW.PrescriptionID, NEW.AppointmentID, CONCAT('New prescription issued for Appointment #', NEW.AppointmentID));
END //
DELIMITER ;

-- Task 3: Sample Data (3+ departments, 5+ doctors, 10+ patients)
INSERT INTO Department (DeptName, Location) VALUES
('Cardiology', 'Block A, Floor 2'),
('Pediatrics', 'Block B, Floor 1'),
('General Medicine', 'Block A, Floor 1');

INSERT INTO Doctor (FullName, Specialty, DeptID, Phone, Email) VALUES
('Dr. Alice Uwase', 'Cardiologist', 1, '0788111001', 'alice.uwase@hospital.rw'),
('Dr. Jean Mugisha', 'Cardiac Surgeon', 1, '0788111002', 'jean.mugisha@hospital.rw'),
('Dr. Claire Mukamana', 'Pediatrician', 2, '0788111003', 'claire.mukamana@hospital.rw'),
('Dr. Eric Niyonzima', 'General Practitioner', 3, '0788111004', 'eric.niyonzima@hospital.rw'),
('Dr. Grace Mutoni', 'Internal Medicine', 3, '0788111005', 'grace.mutoni@hospital.rw');

INSERT INTO Patient (FullName, Gender, DOB, Contact, Address) VALUES
('John Habimana', 'Male', '1985-03-12', '0788200001', 'Gasabo, Kigali'),
('Marie Irakoze', 'Female', '1992-07-24', '0788200002', 'Kicukiro, Kigali'),
('Paul Kagame', 'Male', '1978-11-05', '0788200003', 'Nyarugenge, Kigali'),
('Sarah Uwimana', 'Female', '2018-02-14', '0788200004', 'Remera, Kigali'),
('David Tuyishime', 'Male', '1995-09-30', '0788200005', 'Kimironko, Kigali'),
('Esther Nyirahabimana', 'Female', '1965-05-19', '0788200006', 'Gikondo, Kigali'),
('Samuel Bizimana', 'Male', '2001-12-01', '0788200007', 'Kacyiru, Kigali'),
('Diane Ingabire', 'Female', '1989-08-17', '0788200008', 'Nyamirambo, Kigali'),
('Peter Nkurunziza', 'Male', '2015-04-22', '0788200009', 'Kanombe, Kigali'),
('Ruth Mukandayisenga', 'Female', '1999-01-10', '0788200010', 'Gisozi, Kigali');

INSERT INTO Appointment (PatientID, DoctorID, VisitDate, Diagnosis, Status) VALUES
(1, 1, '2026-10-05 09:00:00', 'Mild Hypertension', 'Completed'),
(2, 4, '2026-10-06 10:30:00', 'Seasonal Flu', 'Completed'),
(4, 3, '2026-10-10 11:00:00', 'Acute Bronchitis', 'Completed'),
(6, 2, '2026-11-02 14:00:00', 'Arrhythmia Follow-up', 'Scheduled'),
(9, 3, '2026-11-12 09:30:00', 'Routine Pediatric Checkup', 'Completed');

INSERT INTO Prescription (AppointmentID, Notes, DateIssued) VALUES
(1, 'Monitor blood pressure daily.', '2026-10-05'),
(2, 'Rest and hydrate.', '2026-10-06'),
(3, 'Complete antibiotic course.', '2026-10-10'),
(5, 'Vitamin supplements recommended.', '2026-11-12');

INSERT INTO Medication (PrescriptionID, DrugName, Dosage, Duration, Quantity) VALUES
(1, 'Amlodipine', '5mg once daily', '30 days', 30),
(2, 'Paracetamol', '500mg three times daily', '5 days', 15),
(3, 'Amoxicillin Syrup', '5ml twice daily', '7 days', 1),
(4, 'Multivitamin Drops', '1ml daily', '30 days', 1);

-- Task 4: Retrieve all appointments showing doctor name, patient name, and diagnosis
SELECT a.AppointmentID, d.FullName AS DoctorName, p.FullName AS PatientName, a.VisitDate, a.Diagnosis, a.Status
FROM Appointment a
JOIN Doctor d ON a.DoctorID = d.DoctorID
JOIN Patient p ON a.PatientID = p.PatientID;

-- Task 5: Update prescription notes after an appointment is marked Completed
UPDATE Prescription pr
JOIN Appointment a ON pr.AppointmentID = a.AppointmentID
SET pr.Notes = CONCAT(IFNULL(pr.Notes, ''), ' [Verified upon Completed Visit]')
WHERE a.Status = 'Completed' AND a.AppointmentID = 1;

-- Task 6: Identify the number of medications issued per department
SELECT dept.DeptName, COUNT(m.MedID) AS TotalMedicationLines, COALESCE(SUM(m.Quantity), 0) AS TotalUnitsIssued
FROM Department dept
LEFT JOIN Doctor doc ON dept.DeptID = doc.DeptID
LEFT JOIN Appointment a ON doc.DoctorID = a.DoctorID
LEFT JOIN Prescription pr ON a.AppointmentID = pr.AppointmentID
LEFT JOIN Medication m ON pr.PrescriptionID = m.PrescriptionID
GROUP BY dept.DeptID, dept.DeptName;

-- Task 7: View summarizing total visits per doctor per month
CREATE VIEW vw_DoctorMonthlyVisits AS
SELECT d.DoctorID, d.FullName AS DoctorName, DATE_FORMAT(a.VisitDate, '%Y-%m') AS VisitMonth, COUNT(a.AppointmentID) AS TotalVisits
FROM Doctor d
LEFT JOIN Appointment a ON d.DoctorID = a.DoctorID
GROUP BY d.DoctorID, d.FullName, DATE_FORMAT(a.VisitDate, '%Y-%m');


-- ============================================================================
-- STUDENT 2 - University Course Enrollment & Assessment Tracking System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student2_university;
USE student2_university;

CREATE TABLE Department (
    DeptID INT PRIMARY KEY AUTO_INCREMENT,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    Faculty VARCHAR(100) NOT NULL
);

CREATE TABLE Instructor (
    InstructorID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    DeptID INT NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20) NOT NULL,
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Course (
    CourseID INT PRIMARY KEY AUTO_INCREMENT,
    Title VARCHAR(150) NOT NULL,
    CreditHours INT NOT NULL CHECK (CreditHours BETWEEN 1 AND 6),
    DeptID INT NOT NULL,
    InstructorID INT NOT NULL,
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID),
    FOREIGN KEY (InstructorID) REFERENCES Instructor(InstructorID) ON UPDATE CASCADE
);

CREATE TABLE Student (
    StudentID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    YearOfStudy INT NOT NULL CHECK (YearOfStudy BETWEEN 1 AND 6),
    CumulativeGPA DECIMAL(3,2) DEFAULT 0.00
);

CREATE TABLE Enrollment (
    EnrollID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    Semester VARCHAR(20) NOT NULL,
    Status ENUM('Enrolled', 'Completed', 'Dropped') NOT NULL DEFAULT 'Enrolled',
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

CREATE TABLE Assessment (
    AssessID INT PRIMARY KEY AUTO_INCREMENT,
    EnrollID INT NOT NULL,
    AssessmentType VARCHAR(50) NOT NULL,
    Score DECIMAL(5,2) NOT NULL CHECK (Score BETWEEN 0 AND 100),
    Weight DECIMAL(5,2) NOT NULL CHECK (Weight > 0 AND Weight <= 100),
    FOREIGN KEY (EnrollID) REFERENCES Enrollment(EnrollID) ON DELETE CASCADE
);

-- Task 8: Trigger that recalculates GPA when an assessment is updated
DELIMITER //
CREATE TRIGGER trg_after_assessment_update
AFTER UPDATE ON Assessment
FOR EACH ROW
BEGIN
    DECLARE v_student_id INT;
    SELECT StudentID INTO v_student_id FROM Enrollment WHERE EnrollID = NEW.EnrollID;

    UPDATE Student s
    SET s.CumulativeGPA = (
        SELECT ROUND(COALESCE(SUM(course_pct * c.CreditHours) / NULLIF(SUM(c.CreditHours), 0) / 25.0, 0), 2)
        FROM (
            SELECT e.StudentID, e.CourseID, SUM(a.Score * a.Weight / 100.0) AS course_pct
            FROM Enrollment e
            JOIN Assessment a ON e.EnrollID = a.EnrollID
            WHERE e.StudentID = v_student_id
            GROUP BY e.EnrollID, e.StudentID, e.CourseID
        ) sub
        JOIN Course c ON sub.CourseID = c.CourseID
    )
    WHERE s.StudentID = v_student_id;
END //
DELIMITER ;

-- Task 3: Sample Data (5+ courses, 10+ students, 3+ instructors)
INSERT INTO Department (DeptName, Faculty) VALUES
('Information Technology', 'Computing & Engineering'),
('Computer Science', 'Computing & Engineering'),
('Business Administration', 'Management');

INSERT INTO Instructor (FullName, DeptID, Email, Phone) VALUES
('Prof. Emmanuel Habineza', 1, 'e.habineza@univ.ac.rw', '0788300001'),
('Dr. Nadine Uwera', 2, 'n.uwera@univ.ac.rw', '0788300002'),
('Dr. Patrick Gasana', 3, 'p.gasana@univ.ac.rw', '0788300003');

INSERT INTO Course (Title, CreditHours, DeptID, InstructorID) VALUES
('Advanced Database Systems', 4, 1, 1),
('Distributed Computing', 4, 1, 1),
('Algorithms & Data Structures', 4, 2, 2),
('Machine Learning', 3, 2, 2),
('Project Management', 3, 3, 3);

INSERT INTO Student (FullName, Gender, Email, YearOfStudy) VALUES
('Alice Mutesi', 'Female', 'alice.m@student.ac.rw', 2),
('Brian Kayitare', 'Male', 'brian.k@student.ac.rw', 2),
('Cynthia Umutesi', 'Female', 'cynthia.u@student.ac.rw', 1),
('Daniel Rukundo', 'Male', 'daniel.r@student.ac.rw', 3),
('Evelyne Mukeshimana', 'Female', 'evelyne.m@student.ac.rw', 2),
('Frank Nshimiyimana', 'Male', 'frank.n@student.ac.rw', 1),
('Gloria Uwase', 'Female', 'gloria.u@student.ac.rw', 3),
('Henry Mugabo', 'Male', 'henry.m@student.ac.rw', 2),
('Irene Iradukunda', 'Female', 'irene.i@student.ac.rw', 1),
('Jean-Luc Manzi', 'Male', 'jeanluc.m@student.ac.rw', 2);

INSERT INTO Enrollment (StudentID, CourseID, Semester, Status) VALUES
(1, 1, '2026-S1', 'Completed'), (1, 3, '2026-S1', 'Completed'),
(2, 1, '2026-S1', 'Completed'), (2, 2, '2026-S1', 'Completed'), (2, 3, '2026-S1', 'Completed'),
(3, 4, '2026-S1', 'Enrolled'), (4, 5, '2026-S1', 'Completed');

INSERT INTO Assessment (EnrollID, AssessmentType, Score, Weight) VALUES
(1, 'Midterm', 82.00, 40.00), (1, 'Final', 88.00, 60.00),
(2, 'Final', 76.00, 100.00),
(3, 'Final', 42.00, 100.00),
(4, 'Final', 38.00, 100.00),
(5, 'Final', 45.00, 100.00);

-- Task 4: Retrieve each student's grades by course title and semester
SELECT s.StudentID, s.FullName, c.Title AS CourseTitle, e.Semester,
       ROUND(SUM(a.Score * a.Weight / 100.0), 2) AS FinalGrade
FROM Student s
JOIN Enrollment e ON s.StudentID = e.StudentID
JOIN Course c ON e.CourseID = c.CourseID
JOIN Assessment a ON e.EnrollID = a.EnrollID
GROUP BY s.StudentID, s.FullName, c.Title, e.Semester;

-- Task 5: Update course instructor details and observe propagation
UPDATE Instructor SET Email = 'emmanuel.habineza@univ.ac.rw', Phone = '0788300999' WHERE InstructorID = 1;

-- Task 6: Generate a list of students failing more than two courses (< 50%)
SELECT s.StudentID, s.FullName, COUNT(*) AS FailedCourses
FROM Student s
JOIN Enrollment e ON s.StudentID = e.StudentID
JOIN (
    SELECT EnrollID, SUM(Score * Weight / 100.0) AS FinalScore
    FROM Assessment
    GROUP BY EnrollID
    HAVING FinalScore < 50
) failed ON e.EnrollID = failed.EnrollID
GROUP BY s.StudentID, s.FullName
HAVING COUNT(*) > 2;

-- Task 7: View summarizing average grades per department
CREATE VIEW vw_DeptAverageGrades AS
SELECT d.DeptID, d.DeptName, ROUND(AVG(course_scores.FinalScore), 2) AS AvgDepartmentGrade
FROM Department d
JOIN Course c ON d.DeptID = c.DeptID
JOIN Enrollment e ON c.CourseID = e.CourseID
JOIN (
    SELECT EnrollID, SUM(Score * Weight / 100.0) AS FinalScore
    FROM Assessment
    GROUP BY EnrollID
) course_scores ON e.EnrollID = course_scores.EnrollID
GROUP BY d.DeptID, d.DeptName;


-- ============================================================================
-- STUDENT 3 - Retail Inventory & Sales Management System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student3_retail;
USE student3_retail;

CREATE TABLE Supplier (
    SupplierID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    City VARCHAR(80) NOT NULL
);

CREATE TABLE Category (
    CategoryID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryName VARCHAR(80) NOT NULL UNIQUE,
    Description VARCHAR(255)
);

CREATE TABLE Product (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice > 0),
    StockLevel INT NOT NULL CHECK (StockLevel >= 0),
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID),
    FOREIGN KEY (SupplierID) REFERENCES Supplier(SupplierID) ON DELETE CASCADE
);

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20) NOT NULL,
    City VARCHAR(80) NOT NULL
);

CREATE TABLE OrderInfo (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL,
    TotalAmount DECIMAL(12,2) NOT NULL DEFAULT 0.00 CHECK (TotalAmount >= 0),
    Status ENUM('Pending', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE OrderDetail (
    DetailID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    SubTotal DECIMAL(12,2) NOT NULL CHECK (SubTotal >= 0),
    FOREIGN KEY (OrderID) REFERENCES OrderInfo(OrderID) ON DELETE CASCADE,
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

-- Task 8: Trigger that prevents selling products with zero stock (or insufficient stock)
DELIMITER //
CREATE TRIGGER trg_before_orderdetail_insert
BEFORE INSERT ON OrderDetail
FOR EACH ROW
BEGIN
    DECLARE current_stock INT;
    SELECT StockLevel INTO current_stock FROM Product WHERE ProductID = NEW.ProductID;
    IF current_stock <= 0 OR current_stock < NEW.Quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot sell product: out of stock or insufficient inventory.';
    END IF;
END //
DELIMITER ;

-- Task 3: Populate with 10 products and 3 suppliers
INSERT INTO Supplier (Name, Contact, Email, City) VALUES
('Kigali Tech Distributors', '0788400001', 'sales@kigalitech.rw', 'Kigali'),
('Rwanda Fresh Goods Ltd', '0788400002', 'orders@rwandafresh.rw', 'Musanze'),
('EastAfrica Hardware Co', '0788400003', 'info@eahardware.rw', 'Rubavu');

INSERT INTO Category (CategoryName, Description) VALUES
('Electronics', 'Consumer electronics and accessories'),
('Groceries', 'Packaged food and beverages'),
('Hardware', 'Home improvement and tools');

INSERT INTO Product (ProductName, CategoryID, SupplierID, UnitPrice, StockLevel) VALUES
('Wireless Mouse', 1, 1, 15000.00, 40),
('Mechanical Keyboard', 1, 1, 45000.00, 25),
('USB-C Hub', 1, 1, 22000.00, 30),
('27-inch Monitor', 1, 1, 280000.00, 10),
('Specialty Coffee Beans 1kg', 2, 2, 12000.00, 60),
('Organic Honey 500g', 2, 2, 8500.00, 50),
('Green Tea Pack', 2, 2, 4500.00, 80),
('Cordless Drill', 3, 3, 95000.00, 15),
('LED Floodlight 50W', 3, 3, 18000.00, 35),
('Precision Screwdriver Set', 3, 3, 11000.00, 0);

INSERT INTO Customer (FullName, Email, Phone, City) VALUES
('Jean Bosco', 'jbosco@gmail.com', '0788500001', 'Kigali'),
('Chantal Uwamahoro', 'chantal.u@gmail.com', '0788500002', 'Huye'),
('Patrick Niyomugabo', 'patrick.n@gmail.com', '0788500003', 'Kigali');

INSERT INTO OrderInfo (CustomerID, OrderDate, TotalAmount, Status) VALUES
(1, '2026-11-01', 60000.00, 'Completed'),
(2, '2026-11-03', 24000.00, 'Completed');

INSERT INTO OrderDetail (OrderID, ProductID, Quantity, SubTotal) VALUES
(1, 1, 1, 15000.00),
(1, 2, 1, 45000.00),
(2, 5, 2, 24000.00);

-- Task 4: Retrieve all orders with customer names and total values
SELECT o.OrderID, c.FullName AS CustomerName, o.OrderDate, o.TotalAmount, o.Status
FROM OrderInfo o
JOIN Customer c ON o.CustomerID = c.CustomerID;

-- Task 5: Identify the most frequently purchased products
SELECT p.ProductID, p.ProductName, SUM(od.Quantity) AS TotalUnitsSold
FROM Product p
JOIN OrderDetail od ON p.ProductID = od.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalUnitsSold DESC;

-- Task 6: Update stock levels after a product sale
UPDATE Product p
JOIN OrderDetail od ON p.ProductID = od.ProductID
SET p.StockLevel = p.StockLevel - od.Quantity
WHERE od.OrderID = 1;

-- Task 7: View showing total sales per supplier
CREATE VIEW vw_SupplierTotalSales AS
SELECT s.SupplierID, s.Name AS SupplierName, COALESCE(SUM(od.SubTotal), 0) AS TotalSalesAmount
FROM Supplier s
LEFT JOIN Product p ON s.SupplierID = p.SupplierID
LEFT JOIN OrderDetail od ON p.ProductID = od.ProductID
GROUP BY s.SupplierID, s.Name;


-- ============================================================================
-- STUDENT 4 - Hotel Booking, Services & Payment Management
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student4_hotel;
USE student4_hotel;

CREATE TABLE RoomType (
    RoomTypeID INT PRIMARY KEY AUTO_INCREMENT,
    TypeName VARCHAR(50) NOT NULL UNIQUE,
    PricePerNight DECIMAL(10,2) NOT NULL CHECK (PricePerNight > 0),
    Capacity INT NOT NULL CHECK (Capacity > 0)
);

CREATE TABLE Room (
    RoomID INT PRIMARY KEY AUTO_INCREMENT,
    RoomTypeID INT NOT NULL,
    Status ENUM('Available', 'Occupied', 'Maintenance') NOT NULL DEFAULT 'Available',
    Floor INT NOT NULL,
    Description VARCHAR(200),
    FOREIGN KEY (RoomTypeID) REFERENCES RoomType(RoomTypeID)
);

CREATE TABLE Guest (
    GuestID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    NationalID VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE Booking (
    BookingID INT PRIMARY KEY AUTO_INCREMENT,
    GuestID INT NOT NULL,
    RoomID INT NOT NULL,
    CheckInDate DATE NOT NULL,
    CheckOutDate DATE NOT NULL,
    Status ENUM('Confirmed', 'CheckedIn', 'CheckedOut', 'Cancelled') NOT NULL DEFAULT 'Confirmed',
    CHECK (CheckOutDate > CheckInDate),
    FOREIGN KEY (GuestID) REFERENCES Guest(GuestID),
    FOREIGN KEY (RoomID) REFERENCES Room(RoomID)
);

CREATE TABLE Service (
    ServiceID INT PRIMARY KEY AUTO_INCREMENT,
    BookingID INT NOT NULL,
    Description VARCHAR(150) NOT NULL,
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost >= 0),
    StaffID INT NOT NULL,
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID) ON DELETE CASCADE
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    BookingID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method ENUM('Cash', 'Card', 'MobileMoney', 'BankTransfer') NOT NULL,
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID) ON DELETE CASCADE
);

-- Task 8: Trigger that prevents overlapping bookings for the same room
DELIMITER //
CREATE TRIGGER trg_prevent_double_booking
BEFORE INSERT ON Booking
FOR EACH ROW
BEGIN
    DECLARE overlap_count INT;
    SELECT COUNT(*) INTO overlap_count
    FROM Booking
    WHERE RoomID = NEW.RoomID
      AND Status IN ('Confirmed', 'CheckedIn')
      AND NEW.CheckInDate < CheckOutDate
      AND NEW.CheckOutDate > CheckInDate;

    IF overlap_count > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is already booked for the selected date range.';
    END IF;
END //
DELIMITER ;

-- Task 3: Sample Data (5+ guests, 10+ rooms)
INSERT INTO RoomType (TypeName, PricePerNight, Capacity) VALUES
('Standard Single', 60.00, 1),
('Deluxe Double', 110.00, 2),
('Executive Suite', 220.00, 4);

INSERT INTO Room (RoomTypeID, Status, Floor, Description) VALUES
(1, 'Available', 1, 'Garden view single'), (1, 'Available', 1, 'Courtyard single'),
(1, 'Occupied', 1, 'City view single'), (1, 'Available', 2, 'Quiet corner single'),
(2, 'Available', 2, 'Pool view double'), (2, 'Occupied', 2, 'Balcony double'),
(2, 'Available', 2, 'Twin deluxe'), (2, 'Available', 3, 'Panoramic double'),
(3, 'Available', 3, 'Royal suite'), (3, 'Available', 3, 'Presidential suite');

INSERT INTO Guest (FullName, Phone, Email, NationalID) VALUES
('Michael Karake', '0788600001', 'm.karake@mail.com', '1198580011223344'),
('Sophia Mukamana', '0788600002', 's.mukamana@mail.com', '1199070022334455'),
('Daniel Habimana', '0788600003', 'd.habimana@mail.com', '1198880033445566'),
('Claire Uwase', '0788600004', 'c.uwase@mail.com', '1199570044556677'),
('Robert Mugisha', '0788600005', 'r.mugisha@mail.com', '1198280055667788');

INSERT INTO Booking (GuestID, RoomID, CheckInDate, CheckOutDate, Status) VALUES
(1, 3, '2026-11-01', '2026-11-04', 'CheckedOut'),
(2, 6, '2026-11-05', '2026-11-08', 'CheckedIn');

INSERT INTO Service (BookingID, Description, Cost, StaffID) VALUES
(1, 'Airport Shuttle & Dinner', 85.00, 101),
(2, 'Spa Package & Laundry', 140.00, 102);

INSERT INTO Payment (BookingID, Amount, PaymentDate, Method) VALUES
(1, 265.00, '2026-11-04', 'Card'),
(2, 470.00, '2026-11-08', 'MobileMoney');

-- Task 4: Retrieve booking details with guest name, room type, and total cost
SELECT b.BookingID, g.FullName AS GuestName, rt.TypeName AS RoomType,
       (DATEDIFF(b.CheckOutDate, b.CheckInDate) * rt.PricePerNight + COALESCE(SUM(s.Cost), 0)) AS TotalCalculatedCost
FROM Booking b
JOIN Guest g ON b.GuestID = g.GuestID
JOIN Room r ON b.RoomID = r.RoomID
JOIN RoomType rt ON r.RoomTypeID = rt.RoomTypeID
LEFT JOIN Service s ON b.BookingID = s.BookingID
GROUP BY b.BookingID, g.FullName, rt.TypeName, b.CheckInDate, b.CheckOutDate, rt.PricePerNight;

-- Task 5: Update room availability after checkout
UPDATE Room r
JOIN Booking b ON r.RoomID = b.RoomID
SET r.Status = 'Available'
WHERE b.Status = 'CheckedOut' AND b.BookingID = 1;

-- Task 6: List guests who purchased extra services above a defined cost threshold (e.g., > 100)
SELECT g.GuestID, g.FullName, SUM(s.Cost) AS TotalServiceSpend
FROM Guest g
JOIN Booking b ON g.GuestID = b.GuestID
JOIN Service s ON b.BookingID = s.BookingID
GROUP BY g.GuestID, g.FullName
HAVING SUM(s.Cost) > 100.00;

-- Task 7: View summarizing hotel revenue per month
CREATE VIEW vw_HotelMonthlyRevenue AS
SELECT DATE_FORMAT(PaymentDate, '%Y-%m') AS RevenueMonth, SUM(Amount) AS TotalRevenue
FROM Payment
GROUP BY DATE_FORMAT(PaymentDate, '%Y-%m');


-- ============================================================================
-- STUDENT 5 - Vehicle Rental & Maintenance Tracking System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student5_vehicle_rental;
USE student5_vehicle_rental;

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    LicenseNo VARCHAR(50) NOT NULL UNIQUE,
    Contact VARCHAR(20) NOT NULL,
    Address VARCHAR(200) NOT NULL
);

CREATE TABLE Vehicle (
    VehicleID INT PRIMARY KEY AUTO_INCREMENT,
    Model VARCHAR(80) NOT NULL,
    Make VARCHAR(80) NOT NULL,
    Type VARCHAR(50) NOT NULL,
    DailyRate DECIMAL(10,2) NOT NULL CHECK (DailyRate > 0),
    Status ENUM('Available', 'Unavailable', 'Maintenance') NOT NULL DEFAULT 'Available'
);

CREATE TABLE Staff (
    StaffID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Phone VARCHAR(20) NOT NULL
);

CREATE TABLE Rental (
    RentalID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    VehicleID INT NOT NULL,
    StaffID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    TotalCost DECIMAL(12,2) NOT NULL CHECK (TotalCost >= 0),
    CHECK (EndDate >= StartDate),
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (VehicleID) REFERENCES Vehicle(VehicleID),
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    RentalID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (RentalID) REFERENCES Rental(RentalID) ON DELETE CASCADE
);

CREATE TABLE Maintenance (
    MaintenanceID INT PRIMARY KEY AUTO_INCREMENT,
    VehicleID INT NOT NULL,
    StaffID INT NOT NULL,
    Date DATE NOT NULL,
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost >= 0),
    Description VARCHAR(255) NOT NULL,
    FOREIGN KEY (VehicleID) REFERENCES Vehicle(VehicleID) ON DELETE CASCADE,
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);

-- Task 8: Trigger that flags vehicles as "Unavailable" during active rentals
DELIMITER //
CREATE TRIGGER trg_vehicle_unavailable_on_rental
AFTER INSERT ON Rental
FOR EACH ROW
BEGIN
    IF CURDATE() BETWEEN NEW.StartDate AND NEW.EndDate THEN
        UPDATE Vehicle SET Status = 'Unavailable' WHERE VehicleID = NEW.VehicleID;
    END IF;
END //
DELIMITER ;

-- Task 3: Populate data for 10 rentals and 3 staff members
INSERT INTO Customer (FullName, LicenseNo, Contact, Address) VALUES
('Eric Kamanzi', 'RW-DL-1001', '0788700001', 'Kigali'),
('Aline Mukamana', 'RW-DL-1002', '0788700002', 'Huye'),
('Claude Niyonzima', 'RW-DL-1003', '0788700003', 'Musanze'),
('Grace Uwase', 'RW-DL-1004', '0788700004', 'Rubavu');

INSERT INTO Vehicle (Model, Make, Type, DailyRate, Status) VALUES
('RAV4', 'Toyota', 'SUV', 75.00, 'Available'),
('Land Cruiser Prado', 'Toyota', 'SUV', 140.00, 'Available'),
('Corolla', 'Toyota', 'Sedan', 50.00, 'Available'),
('Hilux', 'Toyota', 'Pickup', 95.00, 'Available');

INSERT INTO Staff (FullName, Role, Phone) VALUES
('Jean Pierre', 'Fleet Manager', '0788711001'),
('Beatrice Umutoni', 'Rental Agent', '0788711002'),
('Samuel Habimana', 'Lead Mechanic', '0788711003');

INSERT INTO Rental (CustomerID, VehicleID, StaffID, StartDate, EndDate, TotalCost) VALUES
(1, 1, 2, '2026-10-01', '2026-10-03', 150.00),
(2, 2, 2, '2026-10-05', '2026-10-08', 420.00),
(3, 3, 1, '2026-10-10', '2026-10-12', 100.00),
(4, 4, 2, '2026-10-15', '2026-10-18', 285.00),
(1, 3, 2, '2026-10-20', '2026-10-22', 100.00),
(2, 1, 1, '2026-11-01', '2026-11-04', 225.00),
(3, 2, 2, '2026-11-05', '2026-11-07', 280.00),
(4, 1, 2, '2026-11-10', '2026-11-12', 150.00),
(1, 4, 1, '2026-11-15', '2026-11-17', 190.00),
(2, 3, 2, '2026-11-20', '2026-11-23', 150.00);

INSERT INTO Maintenance (VehicleID, StaffID, Date, Cost, Description) VALUES
(1, 3, '2026-10-25', 120.00, 'Oil change and brake pads'),
(2, 3, '2026-11-09', 310.00, 'Suspension service');

-- Task 4: Retrieve vehicle utilization rates and total revenue by vehicle type
SELECT v.Type,
       COUNT(r.RentalID) AS TotalRentals,
       COALESCE(SUM(DATEDIFF(r.EndDate, r.StartDate) + 1), 0) AS TotalDaysRented,
       COALESCE(SUM(r.TotalCost), 0) AS TotalRevenue
FROM Vehicle v
LEFT JOIN Rental r ON v.VehicleID = r.VehicleID
GROUP BY v.Type;

-- Task 5: Update a maintenance record and check its effect on vehicle availability
UPDATE Maintenance SET Cost = 340.00, Description = 'Full suspension & alignment' WHERE MaintenanceID = 2;
UPDATE Vehicle SET Status = 'Available' WHERE VehicleID = 2;

-- Task 6: Identify the staff who managed the highest total maintenance cost
SELECT s.StaffID, s.FullName, SUM(m.Cost) AS TotalMaintenanceManaged
FROM Staff s
JOIN Maintenance m ON s.StaffID = m.StaffID
GROUP BY s.StaffID, s.FullName
ORDER BY TotalMaintenanceManaged DESC
LIMIT 1;

-- Task 7: View summarizing revenue and maintenance costs per vehicle
CREATE VIEW vw_VehicleFinancialSummary AS
SELECT v.VehicleID, v.Make, v.Model,
       COALESCE((SELECT SUM(TotalCost) FROM Rental r WHERE r.VehicleID = v.VehicleID), 0) AS TotalRevenue,
       COALESCE((SELECT SUM(Cost) FROM Maintenance m WHERE m.VehicleID = v.VehicleID), 0) AS TotalMaintenanceCost
FROM Vehicle v;


-- ============================================================================
-- STUDENT 6 - Hospital Equipment Maintenance and Procurement Tracking System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student6_hospital_equipment;
USE student6_hospital_equipment;

CREATE TABLE Department (
    DeptID INT PRIMARY KEY AUTO_INCREMENT,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100) NOT NULL,
    Head VARCHAR(100) NOT NULL
);

CREATE TABLE Equipment (
    EquipID INT PRIMARY KEY AUTO_INCREMENT,
    DeptID INT NOT NULL,
    EquipName VARCHAR(100) NOT NULL,
    Model VARCHAR(80) NOT NULL,
    PurchaseDate DATE NOT NULL,
    Status ENUM('Operational', 'UnderMaintenance', 'OverdueService', 'Retired') NOT NULL DEFAULT 'Operational',
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Supplier (
    SupplierID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    City VARCHAR(80) NOT NULL
);

CREATE TABLE ServiceContract (
    ContractID INT PRIMARY KEY AUTO_INCREMENT,
    SupplierID INT NOT NULL,
    EquipID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Cost DECIMAL(12,2) NOT NULL CHECK (Cost >= 0),
    CHECK (EndDate >= StartDate),
    FOREIGN KEY (SupplierID) REFERENCES Supplier(SupplierID),
    FOREIGN KEY (EquipID) REFERENCES Equipment(EquipID)
);

CREATE TABLE Technician (
    TechID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Specialty VARCHAR(80) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Shift ENUM('Morning', 'Evening', 'Night') NOT NULL
);

CREATE TABLE Maintenance (
    MaintID INT PRIMARY KEY AUTO_INCREMENT,
    EquipID INT NOT NULL,
    TechID INT NOT NULL,
    DateServiced DATE NOT NULL,
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost >= 0),
    Remarks VARCHAR(255),
    FOREIGN KEY (EquipID) REFERENCES Equipment(EquipID) ON DELETE CASCADE,
    FOREIGN KEY (TechID) REFERENCES Technician(TechID)
);

-- Task 8: Trigger to flag overdue maintenance schedules (if last service > 180 days ago upon log/update)
DELIMITER //
CREATE TRIGGER trg_flag_overdue_maintenance
AFTER INSERT ON Maintenance
FOR EACH ROW
BEGIN
    IF DATEDIFF(CURDATE(), NEW.DateServiced) > 180 THEN
        UPDATE Equipment SET Status = 'OverdueService' WHERE EquipID = NEW.EquipID;
    END IF;
END //
DELIMITER ;

-- Task 3: Insert at least 5 suppliers and 10 pieces of equipment
INSERT INTO Department (DeptName, Location, Head) VALUES
('Radiology', 'Wing A', 'Dr. Kabera'),
('ICU', 'Wing B', 'Dr. Mutoni'),
('Laboratory', 'Wing C', 'Dr. Niyonsaba');

INSERT INTO Supplier (Name, Contact, Email, City) VALUES
('MedTech Africa', '0788800001', 'info@medtechafrica.com', 'Kigali'),
('BioCare Solutions', '0788800002', 'support@biocare.rw', 'Kigali'),
('Siemens Healthineers EA', '0788800003', 'ea@siemens-health.com', 'Nairobi'),
('GE Healthcare Partner', '0788800004', 'sales@gepartner.rw', 'Kigali'),
('LabEquip Rwanda', '0788800005', 'orders@labequip.rw', 'Huye');

INSERT INTO Equipment (DeptID, EquipName, Model, PurchaseDate, Status) VALUES
(1, 'X-Ray Machine', 'XR-500', '2024-01-15', 'Operational'),
(1, 'Ultrasound Scanner', 'US-Pro', '2024-03-10', 'Operational'),
(1, 'CT Scanner', 'Somatom-64', '2023-06-20', 'Operational'),
(2, 'Ventilator A', 'Respira-X', '2025-01-10', 'Operational'),
(2, 'Ventilator B', 'Respira-X', '2025-01-10', 'UnderMaintenance'),
(2, 'Patient Monitor', 'VitalSign-9', '2024-08-05', 'Operational'),
(2, 'Defibrillator', 'ShockSafe-2', '2024-09-12', 'Operational'),
(3, 'Hematology Analyzer', 'HemaCount-3', '2024-02-18', 'Operational'),
(3, 'Centrifuge', 'SpinMax-4000', '2023-11-30', 'Operational'),
(3, 'PCR Thermal Cycler', 'GeneAmp-96', '2025-02-01', 'Operational');

INSERT INTO Technician (FullName, Specialty, Contact, Shift) VALUES
('Alex Tuyisenge', 'Imaging Systems', '0788811001', 'Morning'),
('Grace Uwimana', 'Life Support Devices', '0788811002', 'Evening');

INSERT INTO ServiceContract (SupplierID, EquipID, StartDate, EndDate, Cost) VALUES
(1, 1, '2026-01-01', '2027-01-01', 4500.00),
(1, 4, '2026-01-01', '2027-01-01', 3200.00),
(2, 8, '2026-02-01', '2027-02-01', 2100.00);

INSERT INTO Maintenance (EquipID, TechID, DateServiced, Cost, Remarks) VALUES
(1, 1, '2026-10-12', 450.00, 'Calibration completed'),
(5, 2, '2026-11-01', 600.00, 'Replaced oxygen sensor');

-- Task 4: Retrieve maintenance cost per department
SELECT d.DeptName, COALESCE(SUM(m.Cost), 0) AS TotalMaintenanceCost
FROM Department d
LEFT JOIN Equipment e ON d.DeptID = e.DeptID
LEFT JOIN Maintenance m ON e.EquipID = m.EquipID
GROUP BY d.DeptID, d.DeptName;

-- Task 5: Update equipment status after maintenance completion
UPDATE Equipment SET Status = 'Operational' WHERE EquipID = 5;

-- Task 6: Identify suppliers providing service for multiple departments
SELECT s.SupplierID, s.Name, COUNT(DISTINCT e.DeptID) AS DepartmentsServed
FROM Supplier s
JOIN ServiceContract sc ON s.SupplierID = sc.SupplierID
JOIN Equipment e ON sc.EquipID = e.EquipID
GROUP BY s.SupplierID, s.Name
HAVING COUNT(DISTINCT e.DeptID) > 1;

-- Task 7: View summarizing equipment under active warranty/service contracts
CREATE VIEW vw_EquipmentUnderWarranty AS
SELECT e.EquipID, e.EquipName, e.Model, d.DeptName, s.Name AS SupplierName, sc.StartDate, sc.EndDate
FROM Equipment e
JOIN Department d ON e.DeptID = d.DeptID
JOIN ServiceContract sc ON e.EquipID = sc.EquipID
JOIN Supplier s ON sc.SupplierID = s.SupplierID
WHERE CURDATE() BETWEEN sc.StartDate AND sc.EndDate;


-- ============================================================================
-- STUDENT 7 - University Hostel Allocation and Fee Management System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student7_hostel;
USE student7_hostel;

CREATE TABLE Hostel (
    HostelID INT PRIMARY KEY AUTO_INCREMENT,
    HostelName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100) NOT NULL,
    Capacity INT NOT NULL CHECK (Capacity > 0),
    GenderType ENUM('Male', 'Female', 'Mixed') NOT NULL
);

CREATE TABLE Room (
    RoomID INT PRIMARY KEY AUTO_INCREMENT,
    HostelID INT NOT NULL,
    RoomNo VARCHAR(20) NOT NULL,
    Type ENUM('Single', 'Double', 'Quad') NOT NULL,
    Status ENUM('Available', 'Occupied', 'Maintenance') NOT NULL DEFAULT 'Available',
    Rent DECIMAL(10,2) NOT NULL CHECK (Rent > 0),
    UNIQUE (HostelID, RoomNo),
    FOREIGN KEY (HostelID) REFERENCES Hostel(HostelID)
);

CREATE TABLE Student (
    StudentID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female') NOT NULL,
    Program VARCHAR(100) NOT NULL,
    Year INT NOT NULL CHECK (Year BETWEEN 1 AND 6),
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Warden (
    WardenID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    HostelID INT NOT NULL,
    Shift ENUM('Day', 'Night') NOT NULL,
    FOREIGN KEY (HostelID) REFERENCES Hostel(HostelID)
);

CREATE TABLE Maintenance (
    MaintID INT PRIMARY KEY AUTO_INCREMENT,
    RoomID INT NOT NULL,
    WardenID INT NOT NULL,
    Issue VARCHAR(255) NOT NULL,
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost >= 0),
    Status ENUM('Pending', 'InProgress', 'Resolved') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (RoomID) REFERENCES Room(RoomID) ON DELETE CASCADE,
    FOREIGN KEY (WardenID) REFERENCES Warden(WardenID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID INT NOT NULL,
    RoomID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (RoomID) REFERENCES Room(RoomID)
);

-- Task 8: Trigger to prevent double allocation of the same room
DELIMITER //
CREATE TRIGGER trg_prevent_double_room_allocation
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE room_stat VARCHAR(20);
    SELECT Status INTO room_stat FROM Room WHERE RoomID = NEW.RoomID;
    IF room_stat = 'Occupied' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is already occupied and cannot be double-allocated.';
    END IF;
    UPDATE Room SET Status = 'Occupied' WHERE RoomID = NEW.RoomID;
END //
DELIMITER ;

-- Task 3: Insert 3 hostels and 10 students
INSERT INTO Hostel (HostelName, Location, Capacity, GenderType) VALUES
('Kigali Hall', 'North Campus', 120, 'Male'),
('Muhabura Residence', 'East Campus', 150, 'Female'),
('Karisimbi Suites', 'West Campus', 80, 'Mixed');

INSERT INTO Room (HostelID, RoomNo, Type, Status, Rent) VALUES
(1, 'K101', 'Single', 'Available', 150.00),
(1, 'K102', 'Double', 'Available', 100.00),
(2, 'M201', 'Single', 'Available', 150.00),
(2, 'M202', 'Double', 'Available', 100.00),
(3, 'S301', 'Single', 'Available', 180.00);

INSERT INTO Student (FullName, Gender, Program, Year, Contact) VALUES
('Eric Ndayishimiye', 'Male', 'Computer Science', 1, '0788900001'),
('Kevin Mugisha', 'Male', 'Civil Engineering', 2, '0788900002'),
('Claudine Uwase', 'Female', 'Information Technology', 1, '0788900003'),
('Annette Mukamana', 'Female', 'Finance', 3, '0788900004'),
('Patrick Habimana', 'Male', 'Economics', 2, '0788900005'),
('Sarah Irakoze', 'Female', 'Law', 1, '0788900006'),
('David Tuyishime', 'Male', 'Medicine', 4, '0788900007'),
('Grace Mutoni', 'Female', 'Nursing', 2, '0788900008'),
('Samuel Bizimana', 'Male', 'Architecture', 3, '0788900009'),
('Diane Ingabire', 'Female', 'Accounting', 1, '0788900010');

INSERT INTO Warden (FullName, Contact, HostelID, Shift) VALUES
('Joseph Karekezi', '0788911001', 1, 'Day'),
('Marie Mukandayisenga', '0788911002', 2, 'Night');

INSERT INTO Payment (StudentID, RoomID, Amount, PaymentDate, Method) VALUES
(1, 1, 150.00, '2026-09-01', 'BankTransfer'),
(3, 3, 150.00, '2026-09-02', 'MobileMoney');

INSERT INTO Maintenance (RoomID, WardenID, Issue, Cost, Status) VALUES
(1, 1, 'Leaking tap', 25.00, 'Resolved'),
(1, 1, 'Broken window latch', 15.00, 'Pending');

-- Task 4: Retrieve list of occupied rooms with payment status
SELECT h.HostelName, r.RoomNo, s.FullName AS Occupant, p.Amount AS PaidAmount,
       CASE WHEN p.Amount >= r.Rent THEN 'Fully Paid' ELSE 'Partial/Unpaid' END AS PaymentStatus
FROM Room r
JOIN Hostel h ON r.HostelID = h.HostelID
LEFT JOIN Payment p ON r.RoomID = p.RoomID
LEFT JOIN Student s ON p.StudentID = s.StudentID
WHERE r.Status = 'Occupied';

-- Task 5: Update room status after student checkout
UPDATE Room SET Status = 'Available' WHERE RoomID = 1;

-- Task 6: Identify rooms with repeated maintenance issues (> 1 issue)
SELECT r.RoomID, h.HostelName, r.RoomNo, COUNT(m.MaintID) AS IssueCount
FROM Room r
JOIN Hostel h ON r.HostelID = h.HostelID
JOIN Maintenance m ON r.RoomID = m.RoomID
GROUP BY r.RoomID, h.HostelName, r.RoomNo
HAVING COUNT(m.MaintID) > 1;

-- Task 7: View summarizing hostel revenue per month
CREATE VIEW vw_HostelMonthlyRevenue AS
SELECT h.HostelName, DATE_FORMAT(p.PaymentDate, '%Y-%m') AS RevenueMonth, SUM(p.Amount) AS TotalRevenue
FROM Hostel h
JOIN Room r ON h.HostelID = r.HostelID
JOIN Payment p ON r.RoomID = p.RoomID
GROUP BY h.HostelName, DATE_FORMAT(p.PaymentDate, '%Y-%m');


-- ============================================================================
-- STUDENT 8 - Agricultural Farm Production and Supply Management System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student8_farm;
USE student8_farm;

CREATE TABLE Field (
    FieldID INT PRIMARY KEY AUTO_INCREMENT,
    FieldName VARCHAR(80) NOT NULL UNIQUE,
    SizeHectares DECIMAL(8,2) NOT NULL CHECK (SizeHectares > 0),
    Location VARCHAR(100) NOT NULL,
    SoilType VARCHAR(50) NOT NULL
);

CREATE TABLE Crop (
    CropID INT PRIMARY KEY AUTO_INCREMENT,
    FieldID INT NOT NULL,
    CropName VARCHAR(80) NOT NULL,
    PlantingDate DATE NOT NULL,
    HarvestDate DATE,
    Status ENUM('Planted', 'Growing', 'Harvested', 'Sold') NOT NULL DEFAULT 'Planted',
    FOREIGN KEY (FieldID) REFERENCES Field(FieldID)
);

CREATE TABLE Fertilizer (
    FertilizerID INT PRIMARY KEY AUTO_INCREMENT,
    CropID INT NOT NULL,
    Name VARCHAR(80) NOT NULL,
    QuantityUsed DECIMAL(10,2) NOT NULL CHECK (QuantityUsed > 0),
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost >= 0),
    DateApplied DATE NOT NULL,
    FOREIGN KEY (CropID) REFERENCES Crop(CropID)
);

CREATE TABLE Worker (
    WorkerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(60) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    DailyWage DECIMAL(10,2) NOT NULL CHECK (DailyWage > 0)
);

CREATE TABLE Harvest (
    HarvestID INT PRIMARY KEY AUTO_INCREMENT,
    CropID INT NOT NULL,
    WorkerID INT NOT NULL,
    QuantityKG DECIMAL(12,2) NOT NULL CHECK (QuantityKG > 0),
    DateCollected DATE NOT NULL,
    Grade ENUM('A', 'B', 'C') NOT NULL,
    Buyer VARCHAR(100),
    FOREIGN KEY (CropID) REFERENCES Crop(CropID) ON DELETE CASCADE,
    FOREIGN KEY (WorkerID) REFERENCES Worker(WorkerID)
);

CREATE TABLE Sale (
    SaleID INT PRIMARY KEY AUTO_INCREMENT,
    HarvestID INT NOT NULL,
    Buyer VARCHAR(100) NOT NULL,
    QuantitySold DECIMAL(12,2) NOT NULL CHECK (QuantitySold > 0),
    PricePerKG DECIMAL(10,2) NOT NULL CHECK (PricePerKG > 0),
    SaleDate DATE NOT NULL,
    FOREIGN KEY (HarvestID) REFERENCES Harvest(HarvestID) ON DELETE CASCADE
);

-- Task 8: Trigger preventing fertilizer application before planting date
DELIMITER //
CREATE TRIGGER trg_check_fertilizer_date
BEFORE INSERT ON Fertilizer
FOR EACH ROW
BEGIN
    DECLARE plant_dt DATE;
    SELECT PlantingDate INTO plant_dt FROM Crop WHERE CropID = NEW.CropID;
    IF NEW.DateApplied < plant_dt THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fertilizer cannot be applied before the crop planting date.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert 3 fields, 5 crops, and 5 workers
INSERT INTO Field (FieldName, SizeHectares, Location, SoilType) VALUES
('North Valley Plot', 12.50, 'Nyagatare', 'Loamy'),
('Riverbank Sector', 8.00, 'Bugesera', 'Alluvial'),
('Highland Terrace', 6.20, 'Musanze', 'Volcanic');

INSERT INTO Crop (FieldID, CropName, PlantingDate, HarvestDate, Status) VALUES
(1, 'Maize', '2026-03-01', '2026-07-15', 'Harvested'),
(1, 'Soybeans', '2026-03-10', '2026-07-20', 'Harvested'),
(2, 'Rice', '2026-02-15', '2026-07-01', 'Sold'),
(3, 'Irish Potatoes', '2026-04-01', '2026-08-10', 'Harvested'),
(3, 'Climbing Beans', '2026-04-05', NULL, 'Growing');

INSERT INTO Worker (FullName, Role, Contact, DailyWage) VALUES
('Jean Damascene', 'Agronomist', '0788101001', 15000.00),
('Vestine Mukamana', 'Field Supervisor', '0788101002', 8000.00),
('Emmanuel Niyonzima', 'Harvester', '0788101003', 5000.00),
('Claudine Uwimana', 'Harvester', '0788101004', 5000.00),
('Patrick Habimana', 'Tractor Operator', '0788101005', 10000.00);

INSERT INTO Fertilizer (CropID, Name, QuantityUsed, Cost, DateApplied) VALUES
(1, 'NPK 17-17-17', 250.00, 180000.00, '2026-03-20'),
(3, 'Urea', 200.00, 140000.00, '2026-03-10'),
(4, 'DAP', 180.00, 150000.00, '2026-04-18');

INSERT INTO Harvest (CropID, WorkerID, QuantityKG, DateCollected, Grade, Buyer) VALUES
(1, 3, 18500.00, '2026-07-15', 'A', 'Rwanda Grains Co'),
(3, 4, 22000.00, '2026-07-01', 'A', 'Kigali Millers'),
(4, 3, 15000.00, '2026-08-10', 'A', 'FreshMarket Ltd');

INSERT INTO Sale (HarvestID, Buyer, QuantitySold, PricePerKG, SaleDate) VALUES
(1, 'Rwanda Grains Co', 18500.00, 450.00, '2026-07-20'),
(2, 'Kigali Millers', 22000.00, 650.00, '2026-07-05'),
(3, 'FreshMarket Ltd', 15000.00, 400.00, '2026-08-15');

-- Task 4: Retrieve harvest yield per field
SELECT f.FieldName, SUM(h.QuantityKG) AS TotalYieldKG
FROM Field f
JOIN Crop c ON f.FieldID = c.FieldID
JOIN Harvest h ON c.CropID = h.CropID
GROUP BY f.FieldID, f.FieldName;

-- Task 5: Update crop status after sale completion
UPDATE Crop SET Status = 'Sold' WHERE CropID = 1;

-- Task 6: Identify the most profitable crop of the season (Revenue - Fertilizer Cost)
SELECT c.CropName,
       COALESCE(SUM(s.QuantitySold * s.PricePerKG), 0) - COALESCE((SELECT SUM(Cost) FROM Fertilizer ft WHERE ft.CropID = c.CropID), 0) AS NetProfit
FROM Crop c
LEFT JOIN Harvest h ON c.CropID = h.CropID
LEFT JOIN Sale s ON h.HarvestID = s.HarvestID
GROUP BY c.CropID, c.CropName
ORDER BY NetProfit DESC
LIMIT 1;

-- Task 7: View summarizing total fertilizer cost per crop
CREATE VIEW vw_CropFertilizerCost AS
SELECT c.CropID, c.CropName, COALESCE(SUM(f.Cost), 0) AS TotalFertilizerCost
FROM Crop c
LEFT JOIN Fertilizer f ON c.CropID = f.CropID
GROUP BY c.CropID, c.CropName;


-- ============================================================================
-- STUDENT 9 - Digital Health Insurance and Claim Settlement System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student9_health_insurance;
USE student9_health_insurance;

CREATE TABLE PolicyHolder (
    HolderID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    NationalID VARCHAR(30) NOT NULL UNIQUE,
    PlanType ENUM('Basic', 'Silver', 'Gold') NOT NULL,
    JoinDate DATE NOT NULL
);

CREATE TABLE Hospital (
    HospitalID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(120) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Type ENUM('Public', 'Private', 'Referral') NOT NULL
);

CREATE TABLE Claim (
    ClaimID INT PRIMARY KEY AUTO_INCREMENT,
    HolderID INT NOT NULL,
    HospitalID INT NOT NULL,
    DateFiled DATE NOT NULL,
    AmountClaimed DECIMAL(12,2) NOT NULL CHECK (AmountClaimed > 0),
    Status ENUM('Pending', 'Approved', 'Rejected', 'Paid') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (HolderID) REFERENCES PolicyHolder(HolderID),
    FOREIGN KEY (HospitalID) REFERENCES Hospital(HospitalID)
);

CREATE TABLE Service (
    ServiceID INT PRIMARY KEY AUTO_INCREMENT,
    ClaimID INT NOT NULL,
    Description VARCHAR(150) NOT NULL,
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost > 0),
    ServiceDate DATE NOT NULL,
    FOREIGN KEY (ClaimID) REFERENCES Claim(ClaimID) ON DELETE CASCADE
);

CREATE TABLE Assessor (
    AssessorID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Department VARCHAR(80) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Region VARCHAR(80) NOT NULL
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    ClaimID INT NOT NULL UNIQUE,
    AssessorID INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (ClaimID) REFERENCES Claim(ClaimID),
    FOREIGN KEY (AssessorID) REFERENCES Assessor(AssessorID)
);

-- Task 8: Trigger that rejects claim insertion if amount exceeds plan limit
DELIMITER //
CREATE TRIGGER trg_validate_claim_limit
BEFORE INSERT ON Claim
FOR EACH ROW
BEGIN
    DECLARE v_plan VARCHAR(20);
    DECLARE v_limit DECIMAL(12,2);
    SELECT PlanType INTO v_plan FROM PolicyHolder WHERE HolderID = NEW.HolderID;
    SET v_limit = CASE v_plan
        WHEN 'Basic' THEN 500000.00
        WHEN 'Silver' THEN 2000000.00
        WHEN 'Gold' THEN 10000000.00
    END;
    IF NEW.AmountClaimed > v_limit THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Claim rejected: Amount claimed exceeds policyholder plan limit.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert 5 hospitals, 10 policyholders, and 10 claims
INSERT INTO Hospital (Name, Address, Contact, Type) VALUES
('King Faisal Hospital', 'Kacyiru, Kigali', '0788112201', 'Referral'),
('CHUK', 'Nyarugenge, Kigali', '0788112202', 'Referral'),
('Legacy Clinics', 'Kicukiro, Kigali', '0788112203', 'Private'),
('Kibagabaga Hospital', 'Gasabo, Kigali', '0788112204', 'Public'),
('Bahati Polyclinic', 'Remera, Kigali', '0788112205', 'Private');

INSERT INTO PolicyHolder (FullName, Contact, NationalID, PlanType, JoinDate) VALUES
('Holder 1', '0788000101', 'NID1001', 'Gold', '2025-01-10'),
('Holder 2', '0788000102', 'NID1002', 'Silver', '2025-02-12'),
('Holder 3', '0788000103', 'NID1003', 'Basic', '2025-03-15'),
('Holder 4', '0788000104', 'NID1004', 'Gold', '2025-04-18'),
('Holder 5', '0788000105', 'NID1005', 'Silver', '2025-05-20'),
('Holder 6', '0788000106', 'NID1006', 'Basic', '2025-06-22'),
('Holder 7', '0788000107', 'NID1007', 'Gold', '2025-07-25'),
('Holder 8', '0788000108', 'NID1008', 'Silver', '2025-08-11'),
('Holder 9', '0788000109', 'NID1009', 'Basic', '2025-09-14'),
('Holder 10', '0788000110', 'NID1010', 'Gold', '2025-10-01');

INSERT INTO Assessor (FullName, Department, Contact, Region) VALUES
('Dr. Alice Mutoni', 'Medical Audit', '0788223301', 'Kigali'),
('Dr. Jean Claude', 'Claims Review', '0788223302', 'South');

INSERT INTO Claim (HolderID, HospitalID, DateFiled, AmountClaimed, Status) VALUES
(1, 1, '2026-10-01', 450000.00, 'Approved'),
(2, 1, '2026-10-03', 320000.00, 'Approved'),
(3, 4, '2026-10-05', 85000.00, 'Paid'),
(4, 3, '2026-10-08', 600000.00, 'Approved'),
(5, 2, '2026-10-10', 150000.00, 'Pending'),
(6, 5, '2026-10-12', 45000.00, 'Approved'),
(7, 1, '2026-10-15', 900000.00, 'Approved'),
(8, 3, '2026-10-18', 210000.00, 'Rejected'),
(9, 4, '2026-10-20', 70000.00, 'Approved'),
(10, 1, '2026-10-25', 520000.00, 'Pending');

INSERT INTO Payment (ClaimID, AssessorID, Amount, PaymentDate, Method) VALUES
(3, 1, 85000.00, '2026-10-07', 'BankTransfer');

-- Task 4: Retrieve total approved claim amounts per hospital
SELECT h.Name AS HospitalName, COALESCE(SUM(c.AmountClaimed), 0) AS TotalApprovedAmount
FROM Hospital h
LEFT JOIN Claim c ON h.HospitalID = c.HospitalID AND c.Status IN ('Approved', 'Paid')
GROUP BY h.HospitalID, h.Name;

-- Task 5: Update payment records after approval
INSERT INTO Payment (ClaimID, AssessorID, Amount, PaymentDate, Method)
SELECT ClaimID, 1, AmountClaimed, CURDATE(), 'BankTransfer'
FROM Claim WHERE ClaimID = 1 AND Status = 'Approved';
UPDATE Claim SET Status = 'Paid' WHERE ClaimID = 1;

-- Task 6: Identify hospitals with the highest claim frequency
SELECT h.HospitalID, h.Name, COUNT(c.ClaimID) AS ClaimCount
FROM Hospital h
JOIN Claim c ON h.HospitalID = c.HospitalID
GROUP BY h.HospitalID, h.Name
ORDER BY ClaimCount DESC;

-- Task 7: View summarizing claim settlements by assessor
CREATE VIEW vw_AssessorSettlements AS
SELECT a.AssessorID, a.FullName, COUNT(p.PaymentID) AS ClaimsSettled, COALESCE(SUM(p.Amount), 0) AS TotalSettledAmount
FROM Assessor a
LEFT JOIN Payment p ON a.AssessorID = p.AssessorID
GROUP BY a.AssessorID, a.FullName;


-- ============================================================================
-- STUDENT 10 - Municipal Water Billing and Consumption Tracking System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student10_water_utility;
USE student10_water_utility;

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Type ENUM('Residential', 'Commercial', 'Industrial') NOT NULL,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Meter (
    MeterID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    InstallationDate DATE NOT NULL,
    Status ENUM('Active', 'Faulty', 'Disconnected') NOT NULL DEFAULT 'Active',
    LastReading DECIMAL(12,2) NOT NULL DEFAULT 0.00 CHECK (LastReading >= 0),
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Reading (
    ReadingID INT PRIMARY KEY AUTO_INCREMENT,
    MeterID INT NOT NULL,
    ReadingDate DATE NOT NULL,
    CurrentReading DECIMAL(12,2) NOT NULL CHECK (CurrentReading >= 0),
    Consumption DECIMAL(12,2) NOT NULL CHECK (Consumption >= 0),
    FOREIGN KEY (MeterID) REFERENCES Meter(MeterID)
);

CREATE TABLE Bill (
    BillID INT PRIMARY KEY AUTO_INCREMENT,
    ReadingID INT NOT NULL UNIQUE,
    AmountDue DECIMAL(12,2) NOT NULL CHECK (AmountDue >= 0),
    DueDate DATE NOT NULL,
    Status ENUM('Unpaid', 'Paid', 'Overdue') NOT NULL DEFAULT 'Unpaid',
    FOREIGN KEY (ReadingID) REFERENCES Reading(ReadingID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    BillID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (BillID) REFERENCES Bill(BillID) ON DELETE CASCADE
);

CREATE TABLE Maintenance (
    MaintID INT PRIMARY KEY AUTO_INCREMENT,
    MeterID INT NOT NULL,
    Issue VARCHAR(255) NOT NULL,
    Technician VARCHAR(100) NOT NULL,
    DateFixed DATE,
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost >= 0),
    FOREIGN KEY (MeterID) REFERENCES Meter(MeterID)
);

-- Task 8: Trigger that calculates bill automatically after new reading entry (850 RWF per m3)
DELIMITER //
CREATE TRIGGER trg_auto_generate_bill
AFTER INSERT ON Reading
FOR EACH ROW
BEGIN
    INSERT INTO Bill (ReadingID, AmountDue, DueDate, Status)
    VALUES (NEW.ReadingID, NEW.Consumption * 850.00, DATE_ADD(NEW.ReadingDate, INTERVAL 15 DAY), 'Unpaid');
END //
DELIMITER ;

-- Task 3: Insert 10 customers and 10 readings
INSERT INTO Customer (FullName, Address, Type, Contact) VALUES
('Cust 1', 'Kacyiru', 'Residential', '0788301001'),
('Cust 2', 'Remera', 'Commercial', '0788301002'),
('Cust 3', 'Kimihurura', 'Residential', '0788301003'),
('Cust 4', 'Gikondo', 'Industrial', '0788301004'),
('Cust 5', 'Nyamirambo', 'Residential', '0788301005'),
('Cust 6', 'Kibagabaga', 'Residential', '0788301006'),
('Cust 7', 'Kanombe', 'Commercial', '0788301007'),
('Cust 8', 'Gisozi', 'Residential', '0788301008'),
('Cust 9', 'Kicukiro', 'Residential', '0788301009'),
('Cust 10', 'Nyarutarama', 'Residential', '0788301010');

INSERT INTO Meter (CustomerID, InstallationDate, Status, LastReading) VALUES
(1, '2025-01-01', 'Active', 100.00), (2, '2025-01-01', 'Active', 500.00),
(3, '2025-01-01', 'Active', 80.00), (4, '2025-01-01', 'Active', 1200.00),
(5, '2025-01-01', 'Active', 60.00), (6, '2025-01-01', 'Active', 95.00),
(7, '2025-01-01', 'Active', 410.00), (8, '2025-01-01', 'Active', 70.00),
(9, '2025-01-01', 'Active', 110.00), (10, '2025-01-01', 'Active', 150.00);

INSERT INTO Reading (MeterID, ReadingDate, CurrentReading, Consumption) VALUES
(1, '2026-11-01', 118.00, 18.00), (2, '2026-11-01', 595.00, 95.00),
(3, '2026-11-01', 92.00, 12.00), (4, '2026-11-01', 1520.00, 320.00),
(5, '2026-11-01', 74.00, 14.00), (6, '2026-11-01', 110.00, 15.00),
(7, '2026-11-01', 485.00, 75.00), (8, '2026-11-01', 85.00, 15.00),
(9, '2026-11-01', 130.00, 20.00), (10, '2026-11-01', 178.00, 28.00);

INSERT INTO Payment (BillID, Amount, PaymentDate, Method) VALUES
(1, 15300.00, '2026-11-05', 'MobileMoney');
UPDATE Bill SET Status = 'Paid' WHERE BillID = 1;

-- Task 4: Retrieve unpaid bills per customer
SELECT c.CustomerID, c.FullName, b.BillID, b.AmountDue, b.DueDate
FROM Customer c
JOIN Meter m ON c.CustomerID = m.CustomerID
JOIN Reading r ON m.MeterID = r.MeterID
JOIN Bill b ON r.ReadingID = b.ReadingID
WHERE b.Status = 'Unpaid';

-- Task 5: Update meter's last reading after billing
UPDATE Meter m
JOIN Reading r ON m.MeterID = r.MeterID
SET m.LastReading = r.CurrentReading
WHERE r.ReadingID = 1;

-- Task 6: Identify high-consumption customers (Consumption > 50 m3)
SELECT c.CustomerID, c.FullName, c.Type, SUM(r.Consumption) AS TotalConsumption
FROM Customer c
JOIN Meter m ON c.CustomerID = m.CustomerID
JOIN Reading r ON m.MeterID = r.MeterID
GROUP BY c.CustomerID, c.FullName, c.Type
HAVING SUM(r.Consumption) > 50;

-- Task 7: View summarizing total payments per month
CREATE VIEW vw_MonthlyWaterPayments AS
SELECT DATE_FORMAT(PaymentDate, '%Y-%m') AS PaymentMonth, SUM(Amount) AS TotalCollected
FROM Payment
GROUP BY DATE_FORMAT(PaymentDate, '%Y-%m');


-- ============================================================================
-- STUDENT 11 - Film Production and Crew Management System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student11_film_production;
USE student11_film_production;

CREATE TABLE Project (
    ProjectID INT PRIMARY KEY AUTO_INCREMENT,
    Title VARCHAR(150) NOT NULL,
    Director VARCHAR(100) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Budget DECIMAL(14,2) NOT NULL CHECK (Budget >= 0)
);

CREATE TABLE Crew (
    CrewID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(80) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    ExperienceYears INT NOT NULL CHECK (ExperienceYears >= 0)
);

CREATE TABLE Assignment (
    AssignID INT PRIMARY KEY AUTO_INCREMENT,
    ProjectID INT NOT NULL,
    CrewID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    DailyRate DECIMAL(10,2) NOT NULL CHECK (DailyRate > 0),
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID),
    FOREIGN KEY (CrewID) REFERENCES Crew(CrewID)
);

CREATE TABLE Schedule (
    ScheduleID INT PRIMARY KEY AUTO_INCREMENT,
    ProjectID INT NOT NULL,
    Scene VARCHAR(100) NOT NULL,
    Location VARCHAR(100) NOT NULL,
    ShootDate DATE NOT NULL,
    Status ENUM('Planned', 'Shot', 'Delayed') NOT NULL DEFAULT 'Planned',
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID)
);

CREATE TABLE Expense (
    ExpenseID INT PRIMARY KEY AUTO_INCREMENT,
    ProjectID INT NOT NULL,
    Description VARCHAR(200) NOT NULL,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    DateIncurred DATE NOT NULL,
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    AssignID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (AssignID) REFERENCES Assignment(AssignID) ON DELETE CASCADE
);

-- Task 8: Trigger preventing payment if project budget exceeded
DELIMITER //
CREATE TRIGGER trg_prevent_payment_over_budget
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_proj_id INT;
    DECLARE v_budget DECIMAL(14,2);
    DECLARE v_spent DECIMAL(14,2);
    SELECT ProjectID INTO v_proj_id FROM Assignment WHERE AssignID = NEW.AssignID;
    SELECT Budget INTO v_budget FROM Project WHERE ProjectID = v_proj_id;
    SELECT COALESCE(SUM(Amount), 0) INTO v_spent FROM Expense WHERE ProjectID = v_proj_id;
    IF (v_spent + NEW.Amount) > v_budget THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment blocked: Total costs exceed project budget.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert 3 film projects and 10 crew members
INSERT INTO Project (Title, Director, StartDate, EndDate, Budget) VALUES
('Echoes of the Hills', 'Joel Karekezi', '2026-05-01', '2026-08-30', 150000.00),
('Lake Kivu Mystery', 'Mutiganda Wa Nkunda', '2026-06-15', '2026-09-30', 95000.00),
('Kigali Midnight', 'Clementine Dusabejambo', '2026-07-01', '2026-10-15', 120000.00);

INSERT INTO Crew (FullName, Role, Contact, ExperienceYears) VALUES
('Crew 1', 'Cinematographer', '0788411001', 8),
('Crew 2', 'Sound Engineer', '0788411002', 6),
('Crew 3', 'Lighting Technician', '0788411003', 5),
('Crew 4', 'Production Designer', '0788411004', 7),
('Crew 5', 'Makeup Artist', '0788411005', 4),
('Crew 6', 'Editor', '0788411006', 9),
('Crew 7', 'Gaffer', '0788411007', 5),
('Crew 8', 'Script Supervisor', '0788411008', 6),
('Crew 9', 'Stunt Coordinator', '0788411009', 10),
('Crew 10', 'Drone Operator', '0788411010', 4);

INSERT INTO Assignment (ProjectID, CrewID, StartDate, EndDate, DailyRate) VALUES
(1, 1, '2026-05-01', '2026-05-20', 300.00),
(2, 1, '2026-06-15', '2026-07-05', 320.00),
(1, 2, '2026-05-01', '2026-05-15', 220.00);

INSERT INTO Expense (ProjectID, Description, Amount, DateIncurred) VALUES
(1, 'Camera Lens Rental', 8500.00, '2026-05-03'),
(2, 'Boat Charter on Lake Kivu', 4200.00, '2026-06-20');

-- Task 4: Retrieve total expenses per film project
SELECT p.ProjectID, p.Title, COALESCE(SUM(e.Amount), 0) AS TotalExpenses
FROM Project p
LEFT JOIN Expense e ON p.ProjectID = e.ProjectID
GROUP BY p.ProjectID, p.Title;

-- Task 5: Update project budget after each expense
UPDATE Project p
SET p.Budget = p.Budget - (SELECT Amount FROM Expense WHERE ExpenseID = 1)
WHERE p.ProjectID = 1;

-- Task 6: Identify crew members who worked on multiple projects
SELECT c.CrewID, c.FullName, COUNT(DISTINCT a.ProjectID) AS ProjectsCount
FROM Crew c
JOIN Assignment a ON c.CrewID = a.CrewID
GROUP BY c.CrewID, c.FullName
HAVING COUNT(DISTINCT a.ProjectID) > 1;

-- Task 7: View showing cost breakdown by film
CREATE VIEW vw_FilmCostBreakdown AS
SELECT p.ProjectID, p.Title,
       COALESCE((SELECT SUM(Amount) FROM Expense e WHERE e.ProjectID = p.ProjectID), 0) AS ProductionExpenses,
       COALESCE((SELECT SUM(pay.Amount) FROM Payment pay JOIN Assignment a ON pay.AssignID = a.AssignID WHERE a.ProjectID = p.ProjectID), 0) AS CrewPayments
FROM Project p;


-- ============================================================================
-- STUDENT 12 - Emergency Response and Dispatch Management System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student12_emergency_dispatch;
USE student12_emergency_dispatch;

CREATE TABLE DispatchCenter (
    CenterID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Location VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    District VARCHAR(60) NOT NULL
);

CREATE TABLE Incident (
    IncidentID INT PRIMARY KEY AUTO_INCREMENT,
    CenterID INT NOT NULL,
    Type VARCHAR(80) NOT NULL,
    Location VARCHAR(150) NOT NULL,
    DateReported DATETIME NOT NULL,
    Severity ENUM('Low', 'Medium', 'High', 'Critical') NOT NULL,
    FOREIGN KEY (CenterID) REFERENCES DispatchCenter(CenterID)
);

CREATE TABLE Responder (
    ResponderID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(60) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Availability ENUM('Available', 'Busy', 'OffDuty') NOT NULL DEFAULT 'Available'
);

CREATE TABLE Vehicle (
    VehicleID INT PRIMARY KEY AUTO_INCREMENT,
    Type ENUM('Ambulance', 'FireTruck', 'PatrolCar', 'RescueVan') NOT NULL,
    PlateNo VARCHAR(20) NOT NULL UNIQUE,
    Status ENUM('Available', 'Dispatched', 'Maintenance') NOT NULL DEFAULT 'Available',
    CenterID INT NOT NULL,
    FOREIGN KEY (CenterID) REFERENCES DispatchCenter(CenterID)
);

CREATE TABLE Assignment (
    AssignID INT PRIMARY KEY AUTO_INCREMENT,
    IncidentID INT NOT NULL,
    ResponderID INT NOT NULL,
    VehicleID INT NOT NULL,
    DispatchTime DATETIME NOT NULL,
    ArrivalTime DATETIME,
    FOREIGN KEY (IncidentID) REFERENCES Incident(IncidentID),
    FOREIGN KEY (ResponderID) REFERENCES Responder(ResponderID),
    FOREIGN KEY (VehicleID) REFERENCES Vehicle(VehicleID)
);

CREATE TABLE Report (
    ReportID INT PRIMARY KEY AUTO_INCREMENT,
    AssignID INT NOT NULL UNIQUE,
    Resolution VARCHAR(255) NOT NULL,
    Duration INT NOT NULL CHECK (Duration >= 0),
    Remarks TEXT,
    FOREIGN KEY (AssignID) REFERENCES Assignment(AssignID) ON DELETE CASCADE
);

-- Task 8: Trigger alerting when a responder is double-booked for overlapping times
DELIMITER //
CREATE TRIGGER trg_prevent_responder_double_booking
BEFORE INSERT ON Assignment
FOR EACH ROW
BEGIN
    DECLARE busy_count INT;
    SELECT COUNT(*) INTO busy_count
    FROM Assignment
    WHERE ResponderID = NEW.ResponderID
      AND (ArrivalTime IS NULL OR NEW.DispatchTime BETWEEN DispatchTime AND ArrivalTime);
    IF busy_count > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Alert: Responder is already assigned to an active/overlapping incident.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert data for 3 dispatch centers and 10 responders
INSERT INTO DispatchCenter (Name, Location, Contact, District) VALUES
('Gasabo Central Command', 'Kimironko', '112', 'Gasabo'),
('Kicukiro Rapid Unit', 'Sonatubes', '113', 'Kicukiro'),
('Nyarugenge Metro Hub', 'Downtown', '114', 'Nyarugenge');

INSERT INTO Responder (FullName, Role, Contact, Availability) VALUES
('Resp 1', 'Paramedic', '0788511001', 'Available'),
('Resp 2', 'Firefighter', '0788511002', 'Available'),
('Resp 3', 'EMT', '0788511003', 'Available'),
('Resp 4', 'Rescue Specialist', '0788511004', 'Available'),
('Resp 5', 'Paramedic', '0788511005', 'Available'),
('Resp 6', 'Fire Captain', '0788511006', 'Available'),
('Resp 7', 'Driver/EMT', '0788511007', 'Available'),
('Resp 8', 'Traffic Officer', '0788511008', 'Available'),
('Resp 9', 'Paramedic', '0788511009', 'Available'),
('Resp 10', 'Firefighter', '0788511010', 'Available');

INSERT INTO Vehicle (Type, PlateNo, Status, CenterID) VALUES
('Ambulance', 'GR-001-A', 'Available', 1),
('FireTruck', 'GR-002-F', 'Available', 2);

INSERT INTO Incident (CenterID, Type, Location, DateReported, Severity) VALUES
(1, 'Road Accident', 'Kacyiru Roundabout', '2026-11-10 08:15:00', 'High'),
(2, 'Electrical Fire', 'Gikondo Industrial', '2026-11-11 14:20:00', 'Critical');

INSERT INTO Assignment (IncidentID, ResponderID, VehicleID, DispatchTime, ArrivalTime) VALUES
(1, 1, 1, '2026-11-10 08:17:00', '2026-11-10 08:25:00'),
(2, 2, 2, '2026-11-11 14:22:00', '2026-11-11 14:34:00');

-- Task 4: Retrieve total incidents handled per district
SELECT dc.District, COUNT(i.IncidentID) AS TotalIncidents
FROM DispatchCenter dc
LEFT JOIN Incident i ON dc.CenterID = i.CenterID
GROUP BY dc.District;

-- Task 5: Update vehicle status after incident completion
UPDATE Vehicle SET Status = 'Available' WHERE VehicleID = 1;

-- Task 6: Identify responders with fastest response times (minutes)
SELECT r.ResponderID, r.FullName, ROUND(AVG(TIMESTAMPDIFF(MINUTE, a.DispatchTime, a.ArrivalTime)), 2) AS AvgResponseMinutes
FROM Responder r
JOIN Assignment a ON r.ResponderID = a.ResponderID
WHERE a.ArrivalTime IS NOT NULL
GROUP BY r.ResponderID, r.FullName
ORDER BY AvgResponseMinutes ASC;

-- Task 7: View summarizing incidents by severity level
CREATE VIEW vw_IncidentsBySeverity AS
SELECT Severity, COUNT(*) AS IncidentCount
FROM Incident
GROUP BY Severity;


-- ============================================================================
-- STUDENT 13 - Restaurant Order and Billing Management System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student13_restaurant;
USE student13_restaurant;

CREATE TABLE Menu (
    MenuID INT PRIMARY KEY AUTO_INCREMENT,
    ItemName VARCHAR(100) NOT NULL UNIQUE,
    Category VARCHAR(50) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice > 0),
    Availability ENUM('Available', 'OutOfStock') NOT NULL DEFAULT 'Available'
);

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Email VARCHAR(100),
    Gender ENUM('Male', 'Female', 'Other')
);

CREATE TABLE TableInfo (
    TableID INT PRIMARY KEY AUTO_INCREMENT,
    TableNo VARCHAR(10) NOT NULL UNIQUE,
    Capacity INT NOT NULL CHECK (Capacity > 0),
    Status ENUM('Available', 'Occupied', 'Reserved') NOT NULL DEFAULT 'Available'
);

CREATE TABLE Staff (
    StaffID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Shift ENUM('Morning', 'Evening') NOT NULL
);

CREATE TABLE OrderInfo (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    StaffID INT NOT NULL,
    TableID INT NOT NULL,
    OrderDate DATETIME NOT NULL,
    Status ENUM('Open', 'Served', 'Paid', 'Cancelled') NOT NULL DEFAULT 'Open',
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID),
    FOREIGN KEY (TableID) REFERENCES TableInfo(TableID)
);

CREATE TABLE OrderDetail (
    DetailID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL,
    MenuID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    SubTotal DECIMAL(10,2) NOT NULL CHECK (SubTotal >= 0),
    FOREIGN KEY (OrderID) REFERENCES OrderInfo(OrderID) ON DELETE CASCADE,
    FOREIGN KEY (MenuID) REFERENCES Menu(MenuID)
);

-- Task 8: Trigger to automatically update table status to 'Occupied' when an order starts
DELIMITER //
CREATE TRIGGER trg_occupy_table_on_order
AFTER INSERT ON OrderInfo
FOR EACH ROW
BEGIN
    UPDATE TableInfo SET Status = 'Occupied' WHERE TableID = NEW.TableID;
END //
DELIMITER ;

-- Task 3: Insert at least 10 menu items, 5 staff members, and 5 customers
INSERT INTO Menu (ItemName, Category, UnitPrice, Availability) VALUES
('Grilled Tilapia', 'Main Course', 9500.00, 'Available'),
('Beef Brochettes', 'Main Course', 6000.00, 'Available'),
('Chicken Curry', 'Main Course', 8500.00, 'Available'),
('Margherita Pizza', 'Main Course', 7500.00, 'Available'),
('Sambusa Platter', 'Starter', 3000.00, 'Available'),
('Avocado Salad', 'Starter', 3500.00, 'Available'),
('Passion Fruit Juice', 'Beverage', 2500.00, 'Available'),
('Rwandan Espresso', 'Beverage', 2000.00, 'Available'),
('Chocolate Lava Cake', 'Dessert', 4500.00, 'Available'),
('Fruit Salad', 'Dessert', 3000.00, 'Available');

INSERT INTO Staff (FullName, Role, Contact, Shift) VALUES
('Waiter 1', 'Waiter', '0788611001', 'Morning'),
('Waiter 2', 'Waiter', '0788611002', 'Evening'),
('Waiter 3', 'Waiter', '0788611003', 'Morning'),
('Chef 1', 'Head Chef', '0788611004', 'Morning'),
('Manager 1', 'Floor Manager', '0788611005', 'Evening');

INSERT INTO Customer (FullName, Contact, Email, Gender) VALUES
('Alice U.', '0788622001', 'alice@mail.com', 'Female'),
('Bob K.', '0788622002', 'bob@mail.com', 'Male'),
('Claire M.', '0788622003', 'claire@mail.com', 'Female'),
('David N.', '0788622004', 'david@mail.com', 'Male'),
('Esther T.', '0788622005', 'esther@mail.com', 'Female');

INSERT INTO TableInfo (TableNo, Capacity, Status) VALUES
('T1', 2, 'Available'), ('T2', 4, 'Available'), ('T3', 6, 'Available');

INSERT INTO OrderInfo (CustomerID, StaffID, TableID, OrderDate, Status) VALUES
(1, 1, 1, '2026-11-15 13:00:00', 'Open'),
(2, 2, 2, '2026-11-15 19:30:00', 'Paid');

INSERT INTO OrderDetail (OrderID, MenuID, Quantity, SubTotal) VALUES
(1, 1, 2, 19000.00), (1, 7, 2, 5000.00),
(2, 2, 3, 18000.00), (2, 1, 1, 9500.00);

-- Task 4: Retrieve top 3 most frequently ordered menu items
SELECT m.ItemName, SUM(od.Quantity) AS TotalOrdered
FROM Menu m
JOIN OrderDetail od ON m.MenuID = od.MenuID
GROUP BY m.MenuID, m.ItemName
ORDER BY TotalOrdered DESC
LIMIT 3;

-- Task 5: Update an order's status after payment is received
UPDATE OrderInfo SET Status = 'Paid' WHERE OrderID = 1;

-- Task 6: Generate total daily sales report per staff member
SELECT DATE(o.OrderDate) AS SaleDate, s.FullName AS StaffName, SUM(od.SubTotal) AS DailySales
FROM OrderInfo o
JOIN Staff s ON o.StaffID = s.StaffID
JOIN OrderDetail od ON o.OrderID = od.OrderID
WHERE o.Status = 'Paid'
GROUP BY DATE(o.OrderDate), s.StaffID, s.FullName;

-- Task 7: View showing total revenue per category
CREATE VIEW vw_CategoryRevenue AS
SELECT m.Category, COALESCE(SUM(od.SubTotal), 0) AS TotalRevenue
FROM Menu m
LEFT JOIN OrderDetail od ON m.MenuID = od.MenuID
GROUP BY m.Category;


-- ============================================================================
-- STUDENT 14 - Library Management and Fine System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student14_library;
USE student14_library;

CREATE TABLE Author (
    AuthorID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Nationality VARCHAR(60) NOT NULL,
    BirthYear INT
);

CREATE TABLE Book (
    BookID INT PRIMARY KEY AUTO_INCREMENT,
    Title VARCHAR(150) NOT NULL,
    AuthorID INT NOT NULL,
    Genre VARCHAR(50) NOT NULL,
    PublicationYear INT NOT NULL,
    Status ENUM('Available', 'Borrowed', 'Lost') NOT NULL DEFAULT 'Available',
    FOREIGN KEY (AuthorID) REFERENCES Author(AuthorID)
);

CREATE TABLE Member (
    MemberID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Staff (
    StaffID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Shift ENUM('Morning', 'Afternoon') NOT NULL
);

CREATE TABLE Borrow (
    BorrowID INT PRIMARY KEY AUTO_INCREMENT,
    BookID INT NOT NULL,
    MemberID INT NOT NULL,
    StaffID INT NOT NULL,
    BorrowDate DATE NOT NULL,
    DueDate DATE NOT NULL,
    ReturnDate DATE,
    FOREIGN KEY (BookID) REFERENCES Book(BookID),
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID),
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);

CREATE TABLE Fine (
    FineID INT PRIMARY KEY AUTO_INCREMENT,
    BorrowID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
    PaymentDate DATE,
    Status ENUM('Unpaid', 'Paid') NOT NULL DEFAULT 'Unpaid',
    FOREIGN KEY (BorrowID) REFERENCES Borrow(BorrowID) ON DELETE CASCADE
);

-- Task 8: Trigger to mark a book as 'Available' upon return
DELIMITER //
CREATE TRIGGER trg_book_available_on_return
AFTER UPDATE ON Borrow
FOR EACH ROW
BEGIN
    IF OLD.ReturnDate IS NULL AND NEW.ReturnDate IS NOT NULL THEN
        UPDATE Book SET Status = 'Available' WHERE BookID = NEW.BookID;
    END IF;
END //
DELIMITER ;

-- Task 3: Insert sample data for 5 authors, 10 books, and 10 members
INSERT INTO Author (FullName, Nationality, BirthYear) VALUES
('Chinua Achebe', 'Nigerian', 1930),
('Ngugi wa Thiong'o', 'Kenyan', 1938),
('Scholastique Mukasonga', 'Rwandan', 1956),
('Chimamanda Ngozi Adichie', 'Nigerian', 1977),
('George Orwell', 'British', 1903);

INSERT INTO Book (Title, AuthorID, Genre, PublicationYear, Status) VALUES
('Things Fall Apart', 1, 'Fiction', 1958, 'Borrowed'),
('No Longer at Ease', 1, 'Fiction', 1960, 'Available'),
('Weep Not, Child', 2, 'Fiction', 1964, 'Borrowed'),
('Petals of Blood', 2, 'Fiction', 1977, 'Available'),
('Our Lady of the Nile', 3, 'Historical Fiction', 2012, 'Available'),
('The Barefoot Woman', 3, 'Memoir', 2008, 'Available'),
('Half of a Yellow Sun', 4, 'Fiction', 2006, 'Available'),
('Americanah', 4, 'Fiction', 2013, 'Available'),
('1984', 5, 'Dystopian', 1949, 'Available'),
('Animal Farm', 5, 'Satire', 1945, 'Available');

INSERT INTO Member (FullName, Contact, Address, Email) VALUES
('Member 1', '0788710001', 'Kigali', 'm1@lib.rw'),
('Member 2', '0788710002', 'Kigali', 'm2@lib.rw'),
('Member 3', '0788710003', 'Kigali', 'm3@lib.rw'),
('Member 4', '0788710004', 'Kigali', 'm4@lib.rw'),
('Member 5', '0788710005', 'Kigali', 'm5@lib.rw'),
('Member 6', '0788710006', 'Kigali', 'm6@lib.rw'),
('Member 7', '0788710007', 'Kigali', 'm7@lib.rw'),
('Member 8', '0788710008', 'Kigali', 'm8@lib.rw'),
('Member 9', '0788710009', 'Kigali', 'm9@lib.rw'),
('Member 10', '0788710010', 'Kigali', 'm10@lib.rw');

INSERT INTO Staff (FullName, Role, Phone, Shift) VALUES
('Librarian A', 'Senior Librarian', '0788799001', 'Morning');

INSERT INTO Borrow (BookID, MemberID, StaffID, BorrowDate, DueDate, ReturnDate) VALUES
(1, 1, 1, '2026-10-01', '2026-10-15', NULL),
(3, 2, 1, '2026-11-20', '2026-12-04', NULL);

INSERT INTO Fine (BorrowID, Amount, PaymentDate, Status) VALUES
(1, 5000.00, NULL, 'Unpaid');

-- Task 4: Retrieve all books currently borrowed and their due dates
SELECT b.BookID, b.Title, m.FullName AS Borrower, br.BorrowDate, br.DueDate
FROM Book b
JOIN Borrow br ON b.BookID = br.BookID
JOIN Member m ON br.MemberID = m.MemberID
WHERE br.ReturnDate IS NULL;

-- Task 5: Update a fine record when payment is received
UPDATE Fine SET Status = 'Paid', PaymentDate = CURDATE() WHERE FineID = 1;

-- Task 6: List members with overdue returns beyond 7 days
SELECT m.MemberID, m.FullName, b.Title, br.DueDate, DATEDIFF(CURDATE(), br.DueDate) AS DaysOverdue
FROM Member m
JOIN Borrow br ON m.MemberID = br.MemberID
JOIN Book b ON br.BookID = b.BookID
WHERE br.ReturnDate IS NULL AND DATEDIFF(CURDATE(), br.DueDate) > 7;

-- Task 7: View summarizing fines collected by month
CREATE VIEW vw_MonthlyFinesCollected AS
SELECT DATE_FORMAT(PaymentDate, '%Y-%m') AS CollectionMonth, SUM(Amount) AS TotalFinesCollected
FROM Fine
WHERE Status = 'Paid'
GROUP BY DATE_FORMAT(PaymentDate, '%Y-%m');


-- ============================================================================
-- STUDENT 15 - Gym Membership and Attendance Tracking System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student15_gym;
USE student15_gym;

CREATE TABLE Member (
    MemberID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    JoinDate DATE NOT NULL
);

CREATE TABLE Trainer (
    TrainerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Specialty VARCHAR(80) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Salary DECIMAL(10,2) NOT NULL CHECK (Salary > 0)
);

CREATE TABLE Subscription (
    SubscriptionID INT PRIMARY KEY AUTO_INCREMENT,
    MemberID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    PlanType ENUM('Monthly', 'Quarterly', 'Annual') NOT NULL,
    Status ENUM('Active', 'Expired', 'Cancelled') NOT NULL DEFAULT 'Active',
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID)
);

CREATE TABLE Session (
    SessionID INT PRIMARY KEY AUTO_INCREMENT,
    TrainerID INT NOT NULL,
    MemberID INT NOT NULL,
    SessionDate DATE NOT NULL,
    Duration INT NOT NULL CHECK (Duration > 0),
    Type VARCHAR(60) NOT NULL,
    FOREIGN KEY (TrainerID) REFERENCES Trainer(TrainerID),
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID)
);

CREATE TABLE Attendance (
    AttendanceID INT PRIMARY KEY AUTO_INCREMENT,
    SessionID INT NOT NULL,
    Status ENUM('Present', 'Absent', 'Late') NOT NULL,
    CheckInTime TIME,
    CheckOutTime TIME,
    FOREIGN KEY (SessionID) REFERENCES Session(SessionID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    SubscriptionID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (SubscriptionID) REFERENCES Subscription(SubscriptionID)
);

CREATE TABLE PaymentReminder (
    ReminderID INT PRIMARY KEY AUTO_INCREMENT,
    MemberID INT NOT NULL,
    SubscriptionID INT NOT NULL,
    ReminderText VARCHAR(255),
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Task 8: Trigger to record payment reminder when due date approaches (<= 7 days left)
DELIMITER //
CREATE TRIGGER trg_subscription_due_reminder
AFTER INSERT ON Subscription
FOR EACH ROW
BEGIN
    IF DATEDIFF(NEW.EndDate, CURDATE()) <= 7 THEN
        INSERT INTO PaymentReminder (MemberID, SubscriptionID, ReminderText)
        VALUES (NEW.MemberID, NEW.SubscriptionID, CONCAT('Subscription #', NEW.SubscriptionID, ' expires soon on ', NEW.EndDate));
    END IF;
END //
DELIMITER ;

-- Task 3: Insert at least 5 trainers and 10 members
INSERT INTO Trainer (FullName, Specialty, Contact, Salary) VALUES
('Trainer 1', 'Strength & Conditioning', '0788820001', 450000.00),
('Trainer 2', 'Cardio & HIIT', '0788820002', 400000.00),
('Trainer 3', 'Yoga & Flexibility', '0788820003', 380000.00),
('Trainer 4', 'CrossFit', '0788820004', 470000.00),
('Trainer 5', 'Weight Loss', '0788820005', 420000.00);

INSERT INTO Member (FullName, Gender, Phone, Email, JoinDate) VALUES
('GymMember 1', 'Male', '0788830001', 'gm1@gym.rw', '2026-01-10'),
('GymMember 2', 'Female', '0788830002', 'gm2@gym.rw', '2026-01-15'),
('GymMember 3', 'Male', '0788830003', 'gm3@gym.rw', '2026-02-01'),
('GymMember 4', 'Female', '0788830004', 'gm4@gym.rw', '2026-02-10'),
('GymMember 5', 'Male', '0788830005', 'gm5@gym.rw', '2026-03-05'),
('GymMember 6', 'Female', '0788830006', 'gm6@gym.rw', '2026-03-12'),
('GymMember 7', 'Male', '0788830007', 'gm7@gym.rw', '2026-04-01'),
('GymMember 8', 'Female', '0788830008', 'gm8@gym.rw', '2026-04-18'),
('GymMember 9', 'Male', '0788830009', 'gm9@gym.rw', '2026-05-02'),
('GymMember 10', 'Female', '0788830010', 'gm10@gym.rw', '2026-05-20');

INSERT INTO Subscription (MemberID, StartDate, EndDate, PlanType, Status) VALUES
(1, '2026-10-01', '2026-11-01', 'Monthly', 'Active'),
(2, '2026-11-01', '2027-02-01', 'Quarterly', 'Active');

INSERT INTO Payment (SubscriptionID, Amount, PaymentDate, Method) VALUES
(1, 35000.00, '2026-10-01', 'MobileMoney'),
(2, 95000.00, '2026-11-01', 'Card');

INSERT INTO Session (TrainerID, MemberID, SessionDate, Duration, Type) VALUES
(1, 1, '2026-11-05', 60, 'Weight Training'),
(1, 2, '2026-11-06', 45, 'Strength');

INSERT INTO Attendance (SessionID, Status, CheckInTime, CheckOutTime) VALUES
(1, 'Present', '08:00:00', '09:00:00'),
(2, 'Present', '10:00:00', '10:45:00');

-- Task 4: Retrieve total sessions conducted by each trainer
SELECT t.TrainerID, t.FullName, COUNT(s.SessionID) AS SessionsConducted
FROM Trainer t
LEFT JOIN Session s ON t.TrainerID = s.TrainerID
GROUP BY t.TrainerID, t.FullName;

-- Task 5: Update subscription status after expiration
UPDATE Subscription SET Status = 'Expired' WHERE EndDate < CURDATE() AND Status = 'Active';

-- Task 6: Calculate monthly revenue collected from memberships
SELECT DATE_FORMAT(PaymentDate, '%Y-%m') AS RevenueMonth, SUM(Amount) AS MonthlyRevenue
FROM Payment
GROUP BY DATE_FORMAT(PaymentDate, '%Y-%m');

-- Task 7: View listing most active members based on attendance
CREATE VIEW vw_MostActiveMembers AS
SELECT m.MemberID, m.FullName, COUNT(a.AttendanceID) AS SessionsAttended
FROM Member m
JOIN Session s ON m.MemberID = s.MemberID
JOIN Attendance a ON s.SessionID = a.SessionID
WHERE a.Status = 'Present'
GROUP BY m.MemberID, m.FullName
ORDER BY SessionsAttended DESC;


-- ============================================================================
-- STUDENT 16 - Event Booking and Ticketing Platform
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student16_events;
USE student16_events;

CREATE TABLE Venue (
    VenueID INT PRIMARY KEY AUTO_INCREMENT,
    VenueName VARCHAR(100) NOT NULL,
    Location VARCHAR(150) NOT NULL,
    Capacity INT NOT NULL CHECK (Capacity > 0),
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Organizer (
    OrganizerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Company VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20) NOT NULL
);

CREATE TABLE Event (
    EventID INT PRIMARY KEY AUTO_INCREMENT,
    OrganizerID INT NOT NULL,
    VenueID INT NOT NULL,
    Title VARCHAR(150) NOT NULL,
    EventDate DATE NOT NULL,
    Category VARCHAR(60) NOT NULL,
    FOREIGN KEY (OrganizerID) REFERENCES Organizer(OrganizerID),
    FOREIGN KEY (VenueID) REFERENCES Venue(VenueID)
);

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    City VARCHAR(80) NOT NULL
);

CREATE TABLE Ticket (
    TicketID INT PRIMARY KEY AUTO_INCREMENT,
    EventID INT NOT NULL,
    CustomerID INT NOT NULL,
    SeatNo VARCHAR(20) NOT NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price >= 0),
    Status ENUM('Booked', 'CheckedIn', 'Cancelled') NOT NULL DEFAULT 'Booked',
    FOREIGN KEY (EventID) REFERENCES Event(EventID) ON DELETE CASCADE,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    TicketID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (TicketID) REFERENCES Ticket(TicketID)
);

-- Task 8: Trigger that blocks ticket purchases if venue capacity is exceeded
DELIMITER //
CREATE TRIGGER trg_block_ticket_over_capacity
BEFORE INSERT ON Ticket
FOR EACH ROW
BEGIN
    DECLARE v_cap INT;
    DECLARE v_sold INT;
    SELECT v.Capacity INTO v_cap
    FROM Event e JOIN Venue v ON e.VenueID = v.VenueID
    WHERE e.EventID = NEW.EventID;

    SELECT COUNT(*) INTO v_sold
    FROM Ticket
    WHERE EventID = NEW.EventID AND Status != 'Cancelled';

    IF v_sold >= v_cap THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ticket purchase blocked: Venue capacity reached.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert 5 events and 10 customers
INSERT INTO Venue (VenueName, Location, Capacity, Contact) VALUES
('Kigali Convention Centre', 'Kimihurura', 2500, '0788901001'),
('BK Arena', 'Remera', 10000, '0788901002');

INSERT INTO Organizer (FullName, Company, Email, Phone) VALUES
('Org 1', 'Rwanda Events Ltd', 'org1@events.rw', '0788902001'),
('Org 2', 'Kigali Live', 'org2@kigalilive.rw', '0788902002');

INSERT INTO Event (OrganizerID, VenueID, Title, EventDate, Category) VALUES
(1, 1, 'Africa Tech Summit', '2026-11-20', 'Conference'),
(2, 2, 'Kigali Jazz Junction', '2026-12-05', 'Music'),
(1, 1, 'East Africa FinTech Expo', '2026-12-12', 'Conference'),
(2, 2, 'New Year Concert', '2026-12-31', 'Music'),
(1, 1, 'Startup Pitch Night', '2027-01-15', 'Business');

INSERT INTO Customer (FullName, Contact, Email, City) VALUES
('Cust 1', '0788903001', 'ec1@mail.com', 'Kigali'),
('Cust 2', '0788903002', 'ec2@mail.com', 'Kigali'),
('Cust 3', '0788903003', 'ec3@mail.com', 'Huye'),
('Cust 4', '0788903004', 'ec4@mail.com', 'Musanze'),
('Cust 5', '0788903005', 'ec5@mail.com', 'Kigali'),
('Cust 6', '0788903006', 'ec6@mail.com', 'Rubavu'),
('Cust 7', '0788903007', 'ec7@mail.com', 'Kigali'),
('Cust 8', '0788903008', 'ec8@mail.com', 'Kigali'),
('Cust 9', '0788903009', 'ec9@mail.com', 'Kigali'),
('Cust 10', '0788903010', 'ec10@mail.com', 'Kigali');

INSERT INTO Ticket (EventID, CustomerID, SeatNo, Price, Status) VALUES
(1, 1, 'A1', 50000.00, 'Booked'),
(1, 2, 'A2', 50000.00, 'Booked'),
(2, 3, 'VIP-1', 30000.00, 'Booked');

INSERT INTO Payment (TicketID, Amount, PaymentDate, Method) VALUES
(1, 50000.00, '2026-11-01', 'Card'),
(2, 50000.00, '2026-11-02', 'MobileMoney'),
(3, 30000.00, '2026-11-05', 'MobileMoney');

-- Task 4: Retrieve tickets sold per event with revenue totals
SELECT e.EventID, e.Title, COUNT(t.TicketID) AS TicketsSold, COALESCE(SUM(t.Price), 0) AS TotalRevenue
FROM Event e
LEFT JOIN Ticket t ON e.EventID = t.EventID AND t.Status != 'Cancelled'
GROUP BY e.EventID, e.Title;

-- Task 5: Update event venue capacity after ticket sale
UPDATE Venue v
JOIN Event e ON v.VenueID = e.VenueID
SET v.Capacity = v.Capacity - 1
WHERE e.EventID = 1;

-- Task 6: Identify most attended events by category
SELECT e.Category, e.Title, COUNT(t.TicketID) AS Attendees
FROM Event e
JOIN Ticket t ON e.EventID = t.EventID
GROUP BY e.Category, e.EventID, e.Title
ORDER BY Attendees DESC;

-- Task 7: View summarizing total payments by organizer
CREATE VIEW vw_OrganizerTotalPayments AS
SELECT o.OrganizerID, o.FullName, o.Company, COALESCE(SUM(p.Amount), 0) AS TotalPayments
FROM Organizer o
LEFT JOIN Event e ON o.OrganizerID = e.OrganizerID
LEFT JOIN Ticket t ON e.EventID = t.EventID
LEFT JOIN Payment p ON t.TicketID = p.TicketID
GROUP BY o.OrganizerID, o.FullName, o.Company;


-- ============================================================================
-- STUDENT 17 - NGO Project Funding and Expenditure Tracking
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student17_ngo;
USE student17_ngo;

CREATE TABLE Donor (
    DonorID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Organization VARCHAR(120) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Project (
    ProjectID INT PRIMARY KEY AUTO_INCREMENT,
    DonorID INT NOT NULL,
    Title VARCHAR(150) NOT NULL,
    Budget DECIMAL(14,2) NOT NULL CHECK (Budget > 0),
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status ENUM('Active', 'Completed', 'Closed') NOT NULL DEFAULT 'Active',
    FOREIGN KEY (DonorID) REFERENCES Donor(DonorID)
);

CREATE TABLE Expense (
    ExpenseID INT PRIMARY KEY AUTO_INCREMENT,
    ProjectID INT NOT NULL,
    Description VARCHAR(200) NOT NULL,
    Cost DECIMAL(12,2) NOT NULL CHECK (Cost > 0),
    DateIncurred DATE NOT NULL,
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID) ON DELETE CASCADE
);

CREATE TABLE Staff (
    StaffID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(60) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    ProjectID INT NOT NULL,
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID)
);

CREATE TABLE Activity (
    ActivityID INT PRIMARY KEY AUTO_INCREMENT,
    ProjectID INT NOT NULL,
    Title VARCHAR(150) NOT NULL,
    ScheduleDate DATE NOT NULL,
    Status ENUM('Planned', 'Completed') NOT NULL DEFAULT 'Planned',
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID)
);

CREATE TABLE Report (
    ReportID INT PRIMARY KEY AUTO_INCREMENT,
    ProjectID INT NOT NULL,
    SubmittedBy VARCHAR(100) NOT NULL,
    DateSubmitted DATE NOT NULL,
    Summary TEXT NOT NULL,
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID) ON DELETE CASCADE
);

-- Task 8: Trigger to prevent expenses exceeding project budget
DELIMITER //
CREATE TRIGGER trg_prevent_ngo_overbudget
BEFORE INSERT ON Expense
FOR EACH ROW
BEGIN
    DECLARE v_budget DECIMAL(14,2);
    DECLARE v_spent DECIMAL(14,2);
    SELECT Budget INTO v_budget FROM Project WHERE ProjectID = NEW.ProjectID;
    SELECT COALESCE(SUM(Cost), 0) INTO v_spent FROM Expense WHERE ProjectID = NEW.ProjectID;
    IF (v_spent + NEW.Cost) > v_budget THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Expense rejected: Exceeds allocated project budget.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert at least 3 donors and 5 projects
INSERT INTO Donor (FullName, Organization, Contact, Email) VALUES
('Sarah Jenkins', 'Global Health Fund', '0788950001', 's.jenkins@ghf.org'),
('Marc Dupont', 'EU Development Aid', '0788950002', 'm.dupont@euaid.eu'),
('Amina Mohammed', 'Africa Youth Initiative', '0788950003', 'amina@ayi.org');

INSERT INTO Project (DonorID, Title, Budget, StartDate, EndDate, Status) VALUES
(1, 'Rural Maternal Health', 80000.00, '2026-01-01', '2026-12-31', 'Active'),
(1, 'Clean Water Wells', 60000.00, '2026-03-01', '2026-11-30', 'Active'),
(2, 'Digital Literacy for Girls', 95000.00, '2026-02-01', '2026-12-15', 'Active'),
(2, 'Sustainable Agriculture', 110000.00, '2026-04-01', '2027-03-31', 'Active'),
(3, 'Youth Coding Bootcamps', 50000.00, '2026-05-01', '2026-10-31', 'Active');

INSERT INTO Expense (ProjectID, Description, Cost, DateIncurred) VALUES
(1, 'Medical Kits Procurement', 22000.00, '2026-06-10'),
(3, 'Laptops for Training Hub', 35000.00, '2026-07-05');

INSERT INTO Report (ProjectID, SubmittedBy, DateSubmitted, Summary) VALUES
(5, 'Project Lead Alice', '2026-11-02', 'All bootcamp cohorts graduated successfully.');

-- Task 4: Retrieve all projects and their total expenses
SELECT p.ProjectID, p.Title, p.Budget, COALESCE(SUM(e.Cost), 0) AS TotalExpenses
FROM Project p
LEFT JOIN Expense e ON p.ProjectID = e.ProjectID
GROUP BY p.ProjectID, p.Title, p.Budget;

-- Task 5: Update project status after final report submission
UPDATE Project p
JOIN Report r ON p.ProjectID = r.ProjectID
SET p.Status = 'Completed'
WHERE p.ProjectID = 5;

-- Task 6: Identify donors funding more than one project
SELECT d.DonorID, d.FullName, d.Organization, COUNT(p.ProjectID) AS ProjectsFunded
FROM Donor d
JOIN Project p ON d.DonorID = p.DonorID
GROUP BY d.DonorID, d.FullName, d.Organization
HAVING COUNT(p.ProjectID) > 1;

-- Task 7: View showing total spending per project
CREATE VIEW vw_ProjectTotalSpending AS
SELECT p.ProjectID, p.Title, p.Budget, COALESCE(SUM(e.Cost), 0) AS TotalSpent, (p.Budget - COALESCE(SUM(e.Cost), 0)) AS RemainingBalance
FROM Project p
LEFT JOIN Expense e ON p.ProjectID = e.ProjectID
GROUP BY p.ProjectID, p.Title, p.Budget;


-- ============================================================================
-- STUDENT 18 - Courier Delivery and Logistics System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student18_courier;
USE student18_courier;

CREATE TABLE Sender (
    SenderID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    City VARCHAR(80) NOT NULL
);

CREATE TABLE Receiver (
    ReceiverID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    City VARCHAR(80) NOT NULL,
    Phone VARCHAR(20) NOT NULL
);

CREATE TABLE DeliveryAgent (
    AgentID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Region VARCHAR(80) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    VehicleNo VARCHAR(30) NOT NULL
);

CREATE TABLE Package (
    PackageID INT PRIMARY KEY AUTO_INCREMENT,
    SenderID INT NOT NULL,
    ReceiverID INT NOT NULL,
    Weight DECIMAL(8,2) NOT NULL CHECK (Weight > 0),
    Status ENUM('Pending', 'InTransit', 'Delivered') NOT NULL DEFAULT 'Pending',
    AgentID INT NOT NULL,
    FOREIGN KEY (SenderID) REFERENCES Sender(SenderID),
    FOREIGN KEY (ReceiverID) REFERENCES Receiver(ReceiverID),
    FOREIGN KEY (AgentID) REFERENCES DeliveryAgent(AgentID)
);

CREATE TABLE Route (
    RouteID INT PRIMARY KEY AUTO_INCREMENT,
    AgentID INT NOT NULL,
    StartPoint VARCHAR(100) NOT NULL,
    EndPoint VARCHAR(100) NOT NULL,
    DistanceKM DECIMAL(8,2) NOT NULL CHECK (DistanceKM > 0),
    FOREIGN KEY (AgentID) REFERENCES DeliveryAgent(AgentID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    PackageID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    Method VARCHAR(30) NOT NULL,
    PaymentDate DATE NOT NULL,
    FOREIGN KEY (PackageID) REFERENCES Package(PackageID) ON DELETE CASCADE
);

-- Task 8: Trigger to block assignment if agent has more than 5 pending deliveries
DELIMITER //
CREATE TRIGGER trg_limit_agent_pending_packages
BEFORE INSERT ON Package
FOR EACH ROW
BEGIN
    DECLARE pending_cnt INT;
    SELECT COUNT(*) INTO pending_cnt
    FROM Package
    WHERE AgentID = NEW.AgentID AND Status IN ('Pending', 'InTransit');
    IF pending_cnt > 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Assignment blocked: Agent already has more than 5 pending deliveries.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert sample records for agents and packages
INSERT INTO Sender (FullName, Address, Contact, City) VALUES
('Sender A', 'Kiyovu', '0788960001', 'Kigali'),
('Sender B', 'Town Center', '0788960002', 'Huye');

INSERT INTO Receiver (FullName, Address, City, Phone) VALUES
('Receiver X', 'Sector 4', 'Musanze', '0788961001'),
('Receiver Y', 'Remera', 'Kigali', '0788961002');

INSERT INTO DeliveryAgent (FullName, Region, Phone, VehicleNo) VALUES
('Agent Bosco', 'North', '0788962001', 'RAD-101-A'),
('Agent Claire', 'Central', '0788962002', 'RAD-202-B');

INSERT INTO Package (SenderID, ReceiverID, Weight, Status, AgentID) VALUES
(1, 1, 4.50, 'Delivered', 1),
(2, 2, 1.20, 'InTransit', 2);

INSERT INTO Route (AgentID, StartPoint, EndPoint, DistanceKM) VALUES
(1, 'Kigali', 'Musanze', 95.00),
(1, 'Musanze', 'Rubavu', 62.00),
(2, 'Huye', 'Kigali', 135.00);

INSERT INTO Payment (PackageID, Amount, Method, PaymentDate) VALUES
(1, 6000.00, 'MobileMoney', '2026-11-10');

-- Task 4: Retrieve all delivered packages with sender and receiver details
SELECT p.PackageID, s.FullName AS SenderName, r.FullName AS ReceiverName, r.City AS DestinationCity, p.Weight
FROM Package p
JOIN Sender s ON p.SenderID = s.SenderID
JOIN Receiver r ON p.ReceiverID = r.ReceiverID
WHERE p.Status = 'Delivered';

-- Task 5: Update package status to 'Delivered'
UPDATE Package SET Status = 'Delivered' WHERE PackageID = 2;

-- Task 6: Identify busiest delivery agent by route count
SELECT da.AgentID, da.FullName, COUNT(rt.RouteID) AS RouteCount
FROM DeliveryAgent da
JOIN Route rt ON da.AgentID = rt.AgentID
GROUP BY da.AgentID, da.FullName
ORDER BY RouteCount DESC
LIMIT 1;

-- Task 7: View showing total deliveries per city
CREATE VIEW vw_DeliveriesPerCity AS
SELECT r.City, COUNT(p.PackageID) AS TotalDeliveries
FROM Receiver r
JOIN Package p ON r.ReceiverID = p.ReceiverID
WHERE p.Status = 'Delivered'
GROUP BY r.City;


-- ============================================================================
-- STUDENT 19 - Blood Bank and Donor Tracking System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student19_blood_bank;
USE student19_blood_bank;

CREATE TABLE Donor (
    DonorID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female') NOT NULL,
    BloodGroup ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    City VARCHAR(80) NOT NULL
);

CREATE TABLE Donation (
    DonationID INT PRIMARY KEY AUTO_INCREMENT,
    DonorID INT NOT NULL,
    DateDonated DATE NOT NULL,
    VolumeML INT NOT NULL CHECK (VolumeML BETWEEN 200 AND 550),
    Tested BOOLEAN NOT NULL DEFAULT TRUE,
    Status ENUM('Accepted', 'Rejected') NOT NULL DEFAULT 'Accepted',
    FOREIGN KEY (DonorID) REFERENCES Donor(DonorID)
);

CREATE TABLE BloodUnit (
    UnitID INT PRIMARY KEY AUTO_INCREMENT,
    DonationID INT NOT NULL,
    Type ENUM('WholeBlood', 'Plasma', 'Platelets') NOT NULL,
    ExpiryDate DATE NOT NULL,
    Availability ENUM('Available', 'Transfused', 'Expired') NOT NULL DEFAULT 'Available',
    FOREIGN KEY (DonationID) REFERENCES Donation(DonationID) ON DELETE CASCADE
);

CREATE TABLE Recipient (
    RecipientID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    BloodGroup ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    Hospital VARCHAR(120) NOT NULL,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Staff (
    StaffID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(60) NOT NULL,
    Department VARCHAR(60) NOT NULL,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Transfusion (
    TransfusionID INT PRIMARY KEY AUTO_INCREMENT,
    UnitID INT NOT NULL UNIQUE,
    RecipientID INT NOT NULL,
    DateTransfused DATE NOT NULL,
    StaffID INT NOT NULL,
    FOREIGN KEY (UnitID) REFERENCES BloodUnit(UnitID),
    FOREIGN KEY (RecipientID) REFERENCES Recipient(RecipientID),
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);

-- Task 8: Trigger to mark expired blood units automatically upon insert/update check
DELIMITER //
CREATE TRIGGER trg_mark_expired_blood_unit
BEFORE UPDATE ON BloodUnit
FOR EACH ROW
BEGIN
    IF NEW.ExpiryDate < CURDATE() AND NEW.Availability = 'Available' THEN
        SET NEW.Availability = 'Expired';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert data for at least 10 donors and 10 blood units
INSERT INTO Donor (FullName, Gender, BloodGroup, Contact, City) VALUES
('Donor 1', 'Male', 'O+', '0788970001', 'Kigali'),
('Donor 2', 'Female', 'A+', '0788970002', 'Kigali'),
('Donor 3', 'Male', 'B+', '0788970003', 'Huye'),
('Donor 4', 'Female', 'O-', '0788970004', 'Musanze'),
('Donor 5', 'Male', 'AB+', '0788970005', 'Kigali'),
('Donor 6', 'Female', 'O+', '0788970006', 'Rubavu'),
('Donor 7', 'Male', 'A-', '0788970007', 'Kigali'),
('Donor 8', 'Female', 'B-', '0788970008', 'Kigali'),
('Donor 9', 'Male', 'O+', '0788970009', 'Kigali'),
('Donor 10', 'Female', 'A+', '0788970010', 'Kigali');

INSERT INTO Donation (DonorID, DateDonated, VolumeML, Tested, Status) VALUES
(1, '2026-11-01', 450, TRUE, 'Accepted'), (2, '2026-11-02', 450, TRUE, 'Accepted'),
(3, '2026-11-03', 450, TRUE, 'Accepted'), (4, '2026-11-04', 450, TRUE, 'Accepted'),
(5, '2026-11-05', 450, TRUE, 'Accepted'), (6, '2026-11-06', 450, TRUE, 'Accepted'),
(7, '2026-11-07', 450, TRUE, 'Accepted'), (8, '2026-11-08', 450, TRUE, 'Accepted'),
(9, '2026-11-09', 450, TRUE, 'Accepted'), (10, '2026-11-10', 450, TRUE, 'Accepted');

INSERT INTO BloodUnit (DonationID, Type, ExpiryDate, Availability) VALUES
(1, 'WholeBlood', '2026-12-15', 'Available'), (2, 'WholeBlood', '2026-12-16', 'Available'),
(3, 'Plasma', '2027-05-01', 'Available'), (4, 'WholeBlood', '2026-12-18', 'Available'),
(5, 'Platelets', '2026-12-20', 'Available'), (6, 'WholeBlood', '2026-12-21', 'Available'),
(7, 'WholeBlood', '2026-12-22', 'Available'), (8, 'Plasma', '2027-05-05', 'Available'),
(9, 'WholeBlood', '2026-12-24', 'Available'), (10, 'WholeBlood', '2026-12-25', 'Available');

INSERT INTO Recipient (FullName, BloodGroup, Hospital, Contact) VALUES
('Patient Alpha', 'O+', 'King Faisal Hospital', '0788975001');

INSERT INTO Staff (FullName, Role, Department, Contact) VALUES
('Nurse Diane', 'Transfusion Specialist', 'Hematology', '0788976001');

INSERT INTO Transfusion (UnitID, RecipientID, DateTransfused, StaffID) VALUES
(1, 1, '2026-11-15', 1);

-- Task 4: Retrieve total available blood per group
SELECT d.BloodGroup, COUNT(bu.UnitID) AS AvailableUnits
FROM Donor d
JOIN Donation dn ON d.DonorID = dn.DonorID
JOIN BloodUnit bu ON dn.DonationID = bu.DonationID
WHERE bu.Availability = 'Available'
GROUP BY d.BloodGroup;

-- Task 5: Update unit status after transfusion
UPDATE BloodUnit SET Availability = 'Transfused' WHERE UnitID = 1;

-- Task 6: Identify staff who performed the most transfusions
SELECT s.StaffID, s.FullName, COUNT(t.TransfusionID) AS TotalTransfusions
FROM Staff s
JOIN Transfusion t ON s.StaffID = t.StaffID
GROUP BY s.StaffID, s.FullName
ORDER BY TotalTransfusions DESC;

-- Task 7: View summarizing transfusions by hospital
CREATE VIEW vw_TransfusionsByHospital AS
SELECT r.Hospital, COUNT(t.TransfusionID) AS TotalTransfusions
FROM Recipient r
JOIN Transfusion t ON r.RecipientID = t.RecipientID
GROUP BY r.Hospital;


-- ============================================================================
-- STUDENT 20 - Logistics Fleet and Maintenance Monitoring System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student20_logistics_fleet;
USE student20_logistics_fleet;

CREATE TABLE Vehicle (
    VehicleID INT PRIMARY KEY AUTO_INCREMENT,
    Model VARCHAR(80) NOT NULL,
    PlateNo VARCHAR(20) NOT NULL UNIQUE,
    Type ENUM('Truck', 'Van', 'Trailer') NOT NULL,
    Status ENUM('Available', 'InTransit', 'Maintenance') NOT NULL DEFAULT 'Available',
    Capacity DECIMAL(10,2) NOT NULL CHECK (Capacity > 0)
);

CREATE TABLE Driver (
    DriverID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    LicenseNo VARCHAR(50) NOT NULL UNIQUE,
    Contact VARCHAR(20) NOT NULL,
    ExperienceYears INT NOT NULL CHECK (ExperienceYears >= 0)
);

CREATE TABLE Route (
    RouteID INT PRIMARY KEY AUTO_INCREMENT,
    StartLocation VARCHAR(100) NOT NULL,
    EndLocation VARCHAR(100) NOT NULL,
    DistanceKM DECIMAL(10,2) NOT NULL CHECK (DistanceKM > 0),
    Type ENUM('Domestic', 'CrossBorder') NOT NULL
);

CREATE TABLE Shipment (
    ShipmentID INT PRIMARY KEY AUTO_INCREMENT,
    VehicleID INT NOT NULL,
    DriverID INT NOT NULL,
    RouteID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    Status ENUM('Scheduled', 'InTransit', 'Completed') NOT NULL DEFAULT 'Scheduled',
    FOREIGN KEY (VehicleID) REFERENCES Vehicle(VehicleID),
    FOREIGN KEY (DriverID) REFERENCES Driver(DriverID),
    FOREIGN KEY (RouteID) REFERENCES Route(RouteID)
);

CREATE TABLE Maintenance (
    MaintenanceID INT PRIMARY KEY AUTO_INCREMENT,
    VehicleID INT NOT NULL,
    Date DATE NOT NULL,
    Cost DECIMAL(12,2) NOT NULL CHECK (Cost >= 0),
    Description VARCHAR(255) NOT NULL,
    FOREIGN KEY (VehicleID) REFERENCES Vehicle(VehicleID) ON DELETE CASCADE
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    ShipmentID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    Method VARCHAR(30) NOT NULL,
    PaymentDate DATE NOT NULL,
    FOREIGN KEY (ShipmentID) REFERENCES Shipment(ShipmentID)
);

-- Task 8: Trigger that marks vehicles unavailable ('Maintenance') during maintenance
DELIMITER //
CREATE TRIGGER trg_vehicle_maintenance_status
AFTER INSERT ON Maintenance
FOR EACH ROW
BEGIN
    UPDATE Vehicle SET Status = 'Maintenance' WHERE VehicleID = NEW.VehicleID;
END //
DELIMITER ;

-- Task 3: Insert at least 5 vehicles and 3 drivers
INSERT INTO Vehicle (Model, PlateNo, Type, Status, Capacity) VALUES
('Mercedes Actros', 'RAE-001-A', 'Trailer', 'Available', 30000.00),
('Isuzu NPR', 'RAE-002-B', 'Truck', 'Available', 8000.00),
('Fuso Fighter', 'RAE-003-C', 'Truck', 'Available', 12000.00),
('Toyota HiAce Cargo', 'RAE-004-D', 'Van', 'Available', 2000.00),
('Scania R450', 'RAE-005-E', 'Trailer', 'Available', 32000.00);

INSERT INTO Driver (FullName, LicenseNo, Contact, ExperienceYears) VALUES
('Driver Jean', 'CDL-001', '0788980001', 12),
('Driver Peter', 'CDL-002', '0788980002', 8),
('Driver Eric', 'CDL-003', '0788980003', 5);

INSERT INTO Route (StartLocation, EndLocation, DistanceKM, Type) VALUES
('Mombasa', 'Kigali', 1450.00, 'CrossBorder'),
('Kigali', 'Rubavu', 160.00, 'Domestic');

INSERT INTO Shipment (VehicleID, DriverID, RouteID, StartDate, EndDate, Status) VALUES
(1, 1, 1, '2026-10-01', '2026-10-05', 'Completed'),
(2, 2, 2, '2026-10-10', '2026-10-10', 'Completed');

INSERT INTO Payment (ShipmentID, Amount, Method, PaymentDate) VALUES
(1, 4500.00, 'BankTransfer', '2026-10-06'),
(2, 600.00, 'MobileMoney', '2026-10-11');

INSERT INTO Maintenance (VehicleID, Date, Cost, Description) VALUES
(1, '2026-10-08', 950.00, 'Engine oil and tire replacement');

-- Task 4: Retrieve total revenue per vehicle type
SELECT v.Type, COALESCE(SUM(p.Amount), 0) AS TotalRevenue
FROM Vehicle v
LEFT JOIN Shipment s ON v.VehicleID = s.VehicleID
LEFT JOIN Payment p ON s.ShipmentID = p.ShipmentID
GROUP BY v.Type;

-- Task 5: Update maintenance cost and restore vehicle status after completion
UPDATE Maintenance SET Cost = 1050.00 WHERE MaintenanceID = 1;
UPDATE Vehicle SET Status = 'Available' WHERE VehicleID = 1;

-- Task 6: Identify most efficient driver by completed shipments
SELECT d.DriverID, d.FullName, COUNT(s.ShipmentID) AS CompletedShipments
FROM Driver d
JOIN Shipment s ON d.DriverID = s.DriverID
WHERE s.Status = 'Completed'
GROUP BY d.DriverID, d.FullName
ORDER BY CompletedShipments DESC;

-- Task 7: View summarizing cost and income balance per vehicle
CREATE VIEW vw_VehicleProfitLoss AS
SELECT v.VehicleID, v.PlateNo, v.Model,
       COALESCE((SELECT SUM(p.Amount) FROM Payment p JOIN Shipment s ON p.ShipmentID = s.ShipmentID WHERE s.VehicleID = v.VehicleID), 0) AS TotalIncome,
       COALESCE((SELECT SUM(m.Cost) FROM Maintenance m WHERE m.VehicleID = v.VehicleID), 0) AS TotalMaintenanceCost
FROM Vehicle v;


-- ============================================================================
-- STUDENT 21 - Manufacturing Production Control and Quality Assurance System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student21_manufacturing;
USE student21_manufacturing;

CREATE TABLE Supplier (
    SupplierID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Rating DECIMAL(2,1) CHECK (Rating BETWEEN 1.0 AND 5.0)
);

CREATE TABLE RawMaterial (
    MaterialID INT PRIMARY KEY AUTO_INCREMENT,
    SupplierID INT NOT NULL,
    MaterialName VARCHAR(100) NOT NULL,
    UnitCost DECIMAL(10,2) NOT NULL CHECK (UnitCost > 0),
    StockLevel INT NOT NULL CHECK (StockLevel >= 0),
    Status ENUM('Sufficient', 'Low', 'OutOfStock') NOT NULL DEFAULT 'Sufficient',
    FOREIGN KEY (SupplierID) REFERENCES Supplier(SupplierID)
);

CREATE TABLE Machine (
    MachineID INT PRIMARY KEY AUTO_INCREMENT,
    Model VARCHAR(80) NOT NULL,
    Type VARCHAR(60) NOT NULL,
    Status ENUM('Running', 'Idle', 'Maintenance') NOT NULL DEFAULT 'Idle',
    Location VARCHAR(100) NOT NULL
);

CREATE TABLE ProductionOrder (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    MaterialID INT NOT NULL,
    MachineID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE,
    QuantityProduced INT NOT NULL CHECK (QuantityProduced > 0),
    FOREIGN KEY (MaterialID) REFERENCES RawMaterial(MaterialID),
    FOREIGN KEY (MachineID) REFERENCES Machine(MachineID)
);

CREATE TABLE Product (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL,
    ProductName VARCHAR(100) NOT NULL,
    BatchNo VARCHAR(50) NOT NULL UNIQUE,
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice > 0),
    StockQuantity INT NOT NULL CHECK (StockQuantity >= 0),
    FOREIGN KEY (OrderID) REFERENCES ProductionOrder(OrderID) ON DELETE CASCADE
);

CREATE TABLE QualityCheck (
    CheckID INT PRIMARY KEY AUTO_INCREMENT,
    ProductID INT NOT NULL,
    Inspector VARCHAR(100) NOT NULL,
    DateChecked DATE NOT NULL,
    Result ENUM('Passed', 'Defective', 'Reinspect') NOT NULL,
    Remarks VARCHAR(255),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID) ON DELETE CASCADE
);

-- Task 8: Trigger to mark material status "Low" when stock falls below threshold (< 100)
DELIMITER //
CREATE TRIGGER trg_raw_material_low_stock
BEFORE UPDATE ON RawMaterial
FOR EACH ROW
BEGIN
    IF NEW.StockLevel = 0 THEN
        SET NEW.Status = 'OutOfStock';
    ELSEIF NEW.StockLevel < 100 THEN
        SET NEW.Status = 'Low';
    ELSE
        SET NEW.Status = 'Sufficient';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert sample data for suppliers, machines, and materials
INSERT INTO Supplier (Name, Contact, Address, Rating) VALUES
('SteelWorks Rwanda', '0788990001', 'Special Economic Zone, Kigali', 4.8),
('PolyPlast Ltd', '0788990002', 'Gikondo, Kigali', 3.9);

INSERT INTO RawMaterial (SupplierID, MaterialName, UnitCost, StockLevel, Status) VALUES
(1, 'Galvanized Steel Sheet', 15.00, 500, 'Sufficient'),
(2, 'HDPE Pellets', 2.50, 80, 'Low');

INSERT INTO Machine (Model, Type, Status, Location) VALUES
('CNC-Laser-3000', 'Cutting', 'Running', 'Bay 1'),
('InjMold-500', 'Molding', 'Idle', 'Bay 2');

INSERT INTO ProductionOrder (MaterialID, MachineID, StartDate, EndDate, QuantityProduced) VALUES
(1, 1, '2026-11-01', '2026-11-02', 200),
(2, 2, '2026-11-03', '2026-11-04', 1000);

INSERT INTO Product (OrderID, ProductName, BatchNo, UnitPrice, StockQuantity) VALUES
(1, 'Metal Enclosure', 'BATCH-2026-01', 45.00, 200),
(2, 'Industrial Crate', 'BATCH-2026-02', 12.00, 1000);

INSERT INTO QualityCheck (ProductID, Inspector, DateChecked, Result, Remarks) VALUES
(1, 'Inspector Alice', '2026-11-02', 'Passed', 'Meets ISO specs'),
(2, 'Inspector Bob', '2026-11-04', 'Defective', 'Warping detected');

-- Task 4: Retrieve all production orders and their quality inspection outcomes
SELECT po.OrderID, p.ProductName, p.BatchNo, qc.Result, qc.Inspector, qc.Remarks
FROM ProductionOrder po
JOIN Product p ON po.OrderID = p.OrderID
LEFT JOIN QualityCheck qc ON p.ProductID = qc.ProductID;

-- Task 5: Update a product batch result after quality reinspection
UPDATE QualityCheck SET Result = 'Passed', Remarks = 'Passed after thermal recalibration' WHERE CheckID = 2;

-- Task 6: Identify suppliers associated with defective product batches
SELECT DISTINCT s.SupplierID, s.Name
FROM Supplier s
JOIN RawMaterial rm ON s.SupplierID = rm.SupplierID
JOIN ProductionOrder po ON rm.MaterialID = po.MaterialID
JOIN Product p ON po.OrderID = p.OrderID
JOIN QualityCheck qc ON p.ProductID = qc.ProductID
WHERE qc.Result = 'Defective';

-- Task 7: View showing daily production totals per machine
CREATE VIEW vw_DailyMachineProduction AS
SELECT m.MachineID, m.Model, po.EndDate AS ProductionDate, SUM(po.QuantityProduced) AS TotalUnitsProduced
FROM Machine m
JOIN ProductionOrder po ON m.MachineID = po.MachineID
GROUP BY m.MachineID, m.Model, po.EndDate;


-- ============================================================================
-- STUDENT 22 - University Staff Information and Payroll Portal
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student22_staff_payroll;
USE student22_staff_payroll;

CREATE TABLE Department (
    DeptID INT PRIMARY KEY AUTO_INCREMENT,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100) NOT NULL,
    Head VARCHAR(100) NOT NULL
);

CREATE TABLE Staff (
    StaffID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    DeptID INT NOT NULL,
    Role VARCHAR(80) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    HireDate DATE NOT NULL,
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Salary (
    SalaryID INT PRIMARY KEY AUTO_INCREMENT,
    StaffID INT NOT NULL,
    BasePay DECIMAL(12,2) NOT NULL CHECK (BasePay > 0),
    Allowances DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (Allowances >= 0),
    Deductions DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (Deductions >= 0),
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);

CREATE TABLE Payroll (
    PayrollID INT PRIMARY KEY AUTO_INCREMENT,
    SalaryID INT NOT NULL,
    PeriodStart DATE NOT NULL,
    PeriodEnd DATE NOT NULL,
    NetPay DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (SalaryID) REFERENCES Salary(SalaryID)
);

CREATE TABLE LeaveRecord (
    LeaveID INT PRIMARY KEY AUTO_INCREMENT,
    StaffID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Type ENUM('Annual', 'Sick', 'Maternity', 'Unpaid') NOT NULL,
    Status ENUM('Pending', 'Approved', 'Rejected') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID) ON DELETE CASCADE
);

CREATE TABLE Attendance (
    AttendanceID INT PRIMARY KEY AUTO_INCREMENT,
    StaffID INT NOT NULL,
    Date DATE NOT NULL,
    Status ENUM('Present', 'Absent', 'Late') NOT NULL,
    HoursWorked DECIMAL(4,2) NOT NULL CHECK (HoursWorked >= 0),
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID) ON DELETE CASCADE
);

-- Task 8: Trigger recalculating payroll NetPay when salary changes
DELIMITER //
CREATE TRIGGER trg_recalculate_payroll_on_salary_update
AFTER UPDATE ON Salary
FOR EACH ROW
BEGIN
    UPDATE Payroll
    SET NetPay = (NEW.BasePay + NEW.Allowances - NEW.Deductions)
    WHERE SalaryID = NEW.SalaryID;
END //
DELIMITER ;

-- Task 3: Insert data for 5 departments and 10 staff members
INSERT INTO Department (DeptName, Location, Head) VALUES
('IT & Computing', 'Block A', 'Dr. Mugisha'),
('Finance', 'Admin Building', 'CPA Uwase'),
('Human Resources', 'Admin Building', 'Ms. Mutoni'),
('Engineering', 'Block C', 'Eng. Habimana'),
('Library Services', 'Main Library', 'Mr. Karekezi');

INSERT INTO Staff (FullName, DeptID, Role, Email, HireDate) VALUES
('Staff 1', 1, 'Lecturer', 's1@univ.rw', '2022-01-10'),
('Staff 2', 1, 'Senior Lecturer', 's2@univ.rw', '2021-03-15'),
('Staff 3', 2, 'Accountant', 's3@univ.rw', '2023-05-01'),
('Staff 4', 2, 'Auditor', 's4@univ.rw', '2022-08-20'),
('Staff 5', 3, 'HR Officer', 's5@univ.rw', '2021-11-11'),
('Staff 6', 3, 'Recruiter', 's6@univ.rw', '2024-02-01'),
('Staff 7', 4, 'Lab Technician', 's7@univ.rw', '2023-09-01'),
('Staff 8', 4, 'Professor', 's8@univ.rw', '2019-06-12'),
('Staff 9', 5, 'Librarian', 's9@univ.rw', '2022-04-18'),
('Staff 10', 5, 'Archivist', 's10@univ.rw', '2023-07-22');

INSERT INTO Salary (StaffID, BasePay, Allowances, Deductions) VALUES
(1, 1200000.00, 200000.00, 150000.00),
(2, 1500000.00, 250000.00, 200000.00);

INSERT INTO Payroll (SalaryID, PeriodStart, PeriodEnd, NetPay) VALUES
(1, '2026-11-01', '2026-11-30', 1250000.00),
(2, '2026-11-01', '2026-11-30', 1550000.00);

INSERT INTO LeaveRecord (StaffID, StartDate, EndDate, Type, Status) VALUES
(1, '2026-12-10', '2026-12-20', 'Annual', 'Pending');

INSERT INTO Attendance (StaffID, Date, Status, HoursWorked) VALUES
(3, '2026-11-01', 'Absent', 0.00),
(3, '2026-11-02', 'Absent', 0.00),
(3, '2026-11-03', 'Absent', 0.00);

-- Task 4: Retrieve payroll reports per department
SELECT d.DeptName, st.FullName, p.PeriodStart, p.PeriodEnd, p.NetPay
FROM Department d
JOIN Staff st ON d.DeptID = st.DeptID
JOIN Salary sal ON st.StaffID = sal.StaffID
JOIN Payroll p ON sal.SalaryID = p.SalaryID;

-- Task 5: Update leave status when approved by HR
UPDATE LeaveRecord SET Status = 'Approved' WHERE LeaveID = 1;

-- Task 6: Identify staff with repeated absence in attendance records (> 2 absences)
SELECT st.StaffID, st.FullName, COUNT(a.AttendanceID) AS AbsenceCount
FROM Staff st
JOIN Attendance a ON st.StaffID = a.StaffID
WHERE a.Status = 'Absent'
GROUP BY st.StaffID, st.FullName
HAVING COUNT(a.AttendanceID) > 2;

-- Task 7: View summarizing payroll costs per department
CREATE VIEW vw_DeptPayrollCosts AS
SELECT d.DeptID, d.DeptName, COALESCE(SUM(p.NetPay), 0) AS TotalNetPayroll
FROM Department d
LEFT JOIN Staff st ON d.DeptID = st.DeptID
LEFT JOIN Salary sal ON st.StaffID = sal.StaffID
LEFT JOIN Payroll p ON sal.SalaryID = p.SalaryID
GROUP BY d.DeptID, d.DeptName;


-- ============================================================================
-- STUDENT 23 - School Examination and Result Management System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student23_school_exams;
USE student23_school_exams;

CREATE TABLE Teacher (
    TeacherID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Subject VARCHAR(80) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Class (
    ClassID INT PRIMARY KEY AUTO_INCREMENT,
    ClassName VARCHAR(50) NOT NULL,
    Year INT NOT NULL,
    TeacherID INT NOT NULL,
    FOREIGN KEY (TeacherID) REFERENCES Teacher(TeacherID)
);

CREATE TABLE Student (
    StudentID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female') NOT NULL,
    ClassID INT NOT NULL,
    DOB DATE NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    FOREIGN KEY (ClassID) REFERENCES Class(ClassID)
);

CREATE TABLE Subject (
    SubjectID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(80) NOT NULL,
    Credits INT NOT NULL CHECK (Credits > 0),
    TeacherID INT NOT NULL,
    FOREIGN KEY (TeacherID) REFERENCES Teacher(TeacherID)
);

CREATE TABLE Exam (
    ExamID INT PRIMARY KEY AUTO_INCREMENT,
    SubjectID INT NOT NULL,
    ExamDate DATE NOT NULL,
    Term VARCHAR(20) NOT NULL,
    Type ENUM('Midterm', 'Final', 'Quiz') NOT NULL,
    FOREIGN KEY (SubjectID) REFERENCES Subject(SubjectID)
);

CREATE TABLE Result (
    ResultID INT PRIMARY KEY AUTO_INCREMENT,
    ExamID INT NOT NULL,
    StudentID INT NOT NULL,
    Marks DECIMAL(5,2) NOT NULL CHECK (Marks BETWEEN 0 AND 100),
    Grade CHAR(2),
    FOREIGN KEY (ExamID) REFERENCES Exam(ExamID) ON DELETE CASCADE,
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID)
);

-- Task 8: Trigger automatically assigning/updating letter grade distribution when marks are inserted
DELIMITER //
CREATE TRIGGER trg_auto_grade_result
BEFORE INSERT ON Result
FOR EACH ROW
BEGIN
    SET NEW.Grade = CASE
        WHEN NEW.Marks >= 80 THEN 'A'
        WHEN NEW.Marks >= 70 THEN 'B'
        WHEN NEW.Marks >= 60 THEN 'C'
        WHEN NEW.Marks >= 50 THEN 'D'
        ELSE 'F'
    END;
END //
DELIMITER ;

-- Task 3: Insert sample data for classes, teachers, and students
INSERT INTO Teacher (FullName, Subject, Email, Contact) VALUES
('Mr. Alphonse', 'Mathematics', 'alphonse@school.rw', '0788121001'),
('Ms. Beatrice', 'Physics', 'beatrice@school.rw', '0788121002');

INSERT INTO Class (ClassName, Year, TeacherID) VALUES
('Senior 5 Science', 2026, 1),
('Senior 6 Science', 2026, 2);

INSERT INTO Student (FullName, Gender, ClassID, DOB, Contact) VALUES
('Alice K.', 'Female', 1, '2008-05-12', '0788122001'),
('Brian M.', 'Male', 1, '2008-08-20', '0788122002'),
('Claire U.', 'Female', 1, '2008-02-14', '0788122003'),
('David N.', 'Male', 1, '2008-11-03', '0788122004');

INSERT INTO Subject (Name, Credits, TeacherID) VALUES
('Mathematics', 5, 1),
('Physics', 5, 2);

INSERT INTO Exam (SubjectID, ExamDate, Term, Type) VALUES
(1, '2026-11-10', 'Term 3', 'Final'),
(2, '2026-11-12', 'Term 3', 'Final');

INSERT INTO Result (ExamID, StudentID, Marks) VALUES
(1, 1, 92.00), (1, 2, 85.00), (1, 3, 78.00), (1, 4, 64.00);

-- Task 4: Retrieve top 3 performing students per class
SELECT ClassName, FullName, AvgMarks
FROM (
    SELECT c.ClassName, s.FullName, ROUND(AVG(r.Marks), 2) AS AvgMarks,
           RANK() OVER (PARTITION BY c.ClassID ORDER BY AVG(r.Marks) DESC) AS rnk
    FROM Class c
    JOIN Student s ON c.ClassID = s.ClassID
    JOIN Result r ON s.StudentID = r.StudentID
    GROUP BY c.ClassID, c.ClassName, s.StudentID, s.FullName
) ranked
WHERE rnk <= 3;

-- Task 5: Update result grade thresholds based on revised policy (e.g., A >= 85)
UPDATE Result
SET Grade = CASE
    WHEN Marks >= 85 THEN 'A'
    WHEN Marks >= 75 THEN 'B'
    WHEN Marks >= 65 THEN 'C'
    WHEN Marks >= 50 THEN 'D'
    ELSE 'F'
END;

-- Task 6: Identify teachers whose subjects have the lowest class average
SELECT t.TeacherID, t.FullName, sub.Name AS SubjectName, ROUND(AVG(r.Marks), 2) AS ClassAverage
FROM Teacher t
JOIN Subject sub ON t.TeacherID = sub.TeacherID
JOIN Exam e ON sub.SubjectID = e.SubjectID
JOIN Result r ON e.ExamID = r.ExamID
GROUP BY t.TeacherID, t.FullName, sub.SubjectID, sub.Name
ORDER BY ClassAverage ASC;

-- Task 7: View summarizing exam statistics per term
CREATE VIEW vw_TermExamStats AS
SELECT e.Term, COUNT(r.ResultID) AS TotalPapers, ROUND(AVG(r.Marks), 2) AS AverageScore, MAX(r.Marks) AS HighestScore, MIN(r.Marks) AS LowestScore
FROM Exam e
JOIN Result r ON e.ExamID = r.ExamID
GROUP BY e.Term;


-- ============================================================================
-- STUDENT 24 - Hospital Laboratory Reporting and Diagnostics System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student24_hospital_lab;
USE student24_hospital_lab;

CREATE TABLE Patient (
    PatientID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    DOB DATE NOT NULL,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Doctor (
    DoctorID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Specialty VARCHAR(80) NOT NULL,
    Department VARCHAR(80) NOT NULL,
    Phone VARCHAR(20) NOT NULL
);

CREATE TABLE LabTest (
    TestID INT PRIMARY KEY AUTO_INCREMENT,
    TestName VARCHAR(100) NOT NULL UNIQUE,
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost > 0),
    Unit VARCHAR(30) NOT NULL,
    NormalRange VARCHAR(60) NOT NULL
);

CREATE TABLE TestOrder (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    TestID INT NOT NULL,
    OrderDate DATE NOT NULL,
    Status ENUM('Pending', 'InLab', 'Completed') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID),
    FOREIGN KEY (TestID) REFERENCES LabTest(TestID)
);

CREATE TABLE Technician (
    TechnicianID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Qualification VARCHAR(80) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Shift ENUM('Day', 'Night') NOT NULL
);

CREATE TABLE TestResult (
    ResultID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL UNIQUE,
    TechnicianID INT NOT NULL,
    ResultValue VARCHAR(50) NOT NULL,
    DateIssued DATE NOT NULL,
    Interpretation ENUM('Normal', 'Abnormal', 'Critical') NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES TestOrder(OrderID) ON DELETE CASCADE,
    FOREIGN KEY (TechnicianID) REFERENCES Technician(TechnicianID)
);

-- Task 8: Trigger preventing duplicate test orders for the same patient on the same day
DELIMITER //
CREATE TRIGGER trg_prevent_duplicate_lab_order
BEFORE INSERT ON TestOrder
FOR EACH ROW
BEGIN
    DECLARE dup_cnt INT;
    SELECT COUNT(*) INTO dup_cnt
    FROM TestOrder
    WHERE PatientID = NEW.PatientID AND TestID = NEW.TestID AND OrderDate = NEW.OrderDate;
    IF dup_cnt > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Duplicate test order for the same patient on the same day is not allowed.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert sample data for patients, doctors, and tests
INSERT INTO Patient (FullName, Gender, DOB, Contact) VALUES
('Patient 1', 'Male', '1990-04-12', '0788131001'),
('Patient 2', 'Female', '1985-09-22', '0788131002');

INSERT INTO Doctor (FullName, Specialty, Department, Phone) VALUES
('Dr. Mutoni', 'Internal Medicine', 'OPD', '0788132001'),
('Dr. Kagabo', 'Endocrinology', 'Specialty Clinic', '0788132002');

INSERT INTO LabTest (TestName, Cost, Unit, NormalRange) VALUES
('Complete Blood Count (CBC)', 8000.00, 'cells/mcL', '4500-11000'),
('Fasting Blood Glucose', 5000.00, 'mg/dL', '70-99');

INSERT INTO Technician (FullName, Qualification, Contact, Shift) VALUES
('Tech Jean', 'BSc Biomedical Lab', '0788133001', 'Day');

INSERT INTO TestOrder (PatientID, DoctorID, TestID, OrderDate, Status) VALUES
(1, 1, 1, '2026-11-15', 'Pending'),
(2, 2, 2, '2026-11-15', 'Completed');

INSERT INTO TestResult (OrderID, TechnicianID, ResultValue, DateIssued, Interpretation) VALUES
(2, 1, '94', '2026-11-15', 'Normal');

-- Task 4: Retrieve all completed test results per doctor
SELECT d.FullName AS DoctorName, p.FullName AS PatientName, lt.TestName, tr.ResultValue, tr.Interpretation
FROM Doctor d
JOIN TestOrder tor ON d.DoctorID = tor.DoctorID
JOIN Patient p ON tor.PatientID = p.PatientID
JOIN LabTest lt ON tor.TestID = lt.TestID
JOIN TestResult tr ON tor.OrderID = tr.OrderID
WHERE tor.Status = 'Completed';

-- Task 5: Update test order status after issuing results
UPDATE TestOrder SET Status = 'Completed' WHERE OrderID = 1;

-- Task 6: Identify technicians who handled the most tests
SELECT t.TechnicianID, t.FullName, COUNT(tr.ResultID) AS TestsHandled
FROM Technician t
JOIN TestResult tr ON t.TechnicianID = tr.TechnicianID
GROUP BY t.TechnicianID, t.FullName
ORDER BY TestsHandled DESC;

-- Task 7: View summarizing test revenue per month
CREATE VIEW vw_MonthlyLabRevenue AS
SELECT DATE_FORMAT(tor.OrderDate, '%Y-%m') AS RevenueMonth, SUM(lt.Cost) AS TotalLabRevenue
FROM TestOrder tor
JOIN LabTest lt ON tor.TestID = lt.TestID
WHERE tor.Status = 'Completed'
GROUP BY DATE_FORMAT(tor.OrderDate, '%Y-%m');


-- ============================================================================
-- STUDENT 25 - Construction Project Cost and Resource Management
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student25_construction;
USE student25_construction;

CREATE TABLE Contractor (
    ContractorID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Company VARCHAR(120) NOT NULL,
    ExperienceYears INT NOT NULL CHECK (ExperienceYears >= 0)
);

CREATE TABLE Project (
    ProjectID INT PRIMARY KEY AUTO_INCREMENT,
    ContractorID INT NOT NULL,
    Name VARCHAR(150) NOT NULL,
    Location VARCHAR(100) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Budget DECIMAL(15,2) NOT NULL CHECK (Budget > 0),
    FOREIGN KEY (ContractorID) REFERENCES Contractor(ContractorID)
);

CREATE TABLE Material (
    MaterialID INT PRIMARY KEY AUTO_INCREMENT,
    ProjectID INT NOT NULL,
    MaterialName VARCHAR(100) NOT NULL,
    Cost DECIMAL(12,2) NOT NULL CHECK (Cost > 0),
    Quantity DECIMAL(10,2) NOT NULL CHECK (Quantity > 0),
    Supplier VARCHAR(100) NOT NULL,
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID) ON DELETE CASCADE
);

CREATE TABLE Equipment (
    EquipmentID INT PRIMARY KEY AUTO_INCREMENT,
    ProjectID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    CostPerDay DECIMAL(10,2) NOT NULL CHECK (CostPerDay > 0),
    Status ENUM('Operational', 'UnderRepair', 'Idle') NOT NULL DEFAULT 'Operational',
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID)
);

CREATE TABLE Expense (
    ExpenseID INT PRIMARY KEY AUTO_INCREMENT,
    ProjectID INT NOT NULL,
    Description VARCHAR(200) NOT NULL,
    Amount DECIMAL(14,2) NOT NULL CHECK (Amount > 0),
    Date DATE NOT NULL,
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID) ON DELETE CASCADE
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    ContractorID INT NOT NULL,
    ProjectID INT NOT NULL,
    Amount DECIMAL(14,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (ContractorID) REFERENCES Contractor(ContractorID),
    FOREIGN KEY (ProjectID) REFERENCES Project(ProjectID)
);

-- Task 8: Trigger that prevents new expenses if total exceeds project budget
DELIMITER //
CREATE TRIGGER trg_prevent_construction_overbudget
BEFORE INSERT ON Expense
FOR EACH ROW
BEGIN
    DECLARE v_budget DECIMAL(15,2);
    DECLARE v_spent DECIMAL(15,2);
    SELECT Budget INTO v_budget FROM Project WHERE ProjectID = NEW.ProjectID;
    SELECT COALESCE(SUM(Amount), 0) INTO v_spent FROM Expense WHERE ProjectID = NEW.ProjectID;
    IF (v_spent + NEW.Amount) > v_budget THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Expense rejected: Total project expenses would exceed budget.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert records for 3 contractors and 5 projects
INSERT INTO Contractor (Name, Contact, Company, ExperienceYears) VALUES
('Eng. Paul K.', '0788141001', 'Horizon Builders Ltd', 15),
('Eng. Marie U.', '0788141002', 'Rwanda Civil Works', 11),
('Eng. John M.', '0788141003', 'Apex Infrastructure', 9);

INSERT INTO Project (ContractorID, Name, Location, StartDate, EndDate, Budget) VALUES
(1, 'Kigali Innovation Hub', 'Gasabo', '2026-01-15', '2026-12-20', 500000.00),
(1, 'Nyabarongo Bridge Upgrade', 'Nyarugenge', '2026-03-01', '2027-02-28', 800000.00),
(2, 'Huye Stadium Renovation', 'Huye', '2026-02-10', '2026-11-30', 350000.00),
(2, 'Musanze Eco-Lodge', 'Musanze', '2026-04-01', '2026-10-30', 220000.00),
(3, 'Rubavu Waterfront Promenade', 'Rubavu', '2026-05-01', '2026-12-15', 410000.00);

INSERT INTO Expense (ProjectID, Description, Amount, Date) VALUES
(1, 'Foundation Concrete & Rebar', 420000.00, '2026-06-15'),
(3, 'Roofing Steel Trusses', 180000.00, '2026-07-10');

INSERT INTO Equipment (ProjectID, Name, CostPerDay, Status) VALUES
(1, 'Excavator CAT-320', 350.00, 'UnderRepair');

INSERT INTO Payment (ContractorID, ProjectID, Amount, PaymentDate, Method) VALUES
(1, 1, 250000.00, '2026-07-01', 'BankTransfer');

-- Task 4: Retrieve all expenses per project
SELECT p.ProjectID, p.Name AS ProjectName, e.Description, e.Amount, e.Date
FROM Project p
LEFT JOIN Expense e ON p.ProjectID = e.ProjectID;

-- Task 5: Update equipment status after repair
UPDATE Equipment SET Status = 'Operational' WHERE EquipmentID = 1;

-- Task 6: Identify projects exceeding 80% of their budget
SELECT p.ProjectID, p.Name, p.Budget, SUM(e.Amount) AS TotalSpent,
       ROUND((SUM(e.Amount) / p.Budget) * 100, 2) AS BudgetUsedPct
FROM Project p
JOIN Expense e ON p.ProjectID = e.ProjectID
GROUP BY p.ProjectID, p.Name, p.Budget
HAVING SUM(e.Amount) > (0.80 * p.Budget);

-- Task 7: View showing total payments by contractor
CREATE VIEW vw_ContractorPayments AS
SELECT c.ContractorID, c.Name, c.Company, COALESCE(SUM(pay.Amount), 0) AS TotalPaid
FROM Contractor c
LEFT JOIN Payment pay ON c.ContractorID = pay.ContractorID
GROUP BY c.ContractorID, c.Name, c.Company;


-- ============================================================================
-- STUDENT 26 - Insurance Claim and Policy Management System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student26_insurance;
USE student26_insurance;

CREATE TABLE Agent (
    AgentID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Branch VARCHAR(80) NOT NULL,
    Experience INT NOT NULL CHECK (Experience >= 0)
);

CREATE TABLE Client (
    ClientID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL
);

CREATE TABLE Policy (
    PolicyID INT PRIMARY KEY AUTO_INCREMENT,
    ClientID INT NOT NULL,
    AgentID INT NOT NULL,
    Type ENUM('Auto', 'Home', 'Life', 'Health') NOT NULL,
    Premium DECIMAL(12,2) NOT NULL CHECK (Premium > 0),
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status ENUM('Active', 'Expired', 'Closed') NOT NULL DEFAULT 'Active',
    FOREIGN KEY (ClientID) REFERENCES Client(ClientID),
    FOREIGN KEY (AgentID) REFERENCES Agent(AgentID)
);

CREATE TABLE Claim (
    ClaimID INT PRIMARY KEY AUTO_INCREMENT,
    PolicyID INT NOT NULL,
    DateFiled DATE NOT NULL,
    Type VARCHAR(80) NOT NULL,
    Status ENUM('Submitted', 'Approved', 'Rejected', 'Settled') NOT NULL DEFAULT 'Submitted',
    ClaimedAmount DECIMAL(12,2) NOT NULL CHECK (ClaimedAmount > 0),
    FOREIGN KEY (PolicyID) REFERENCES Policy(PolicyID)
);

CREATE TABLE ClaimAssessment (
    AssessmentID INT PRIMARY KEY AUTO_INCREMENT,
    ClaimID INT NOT NULL UNIQUE,
    Officer VARCHAR(100) NOT NULL,
    AssessmentDate DATE NOT NULL,
    ApprovedAmount DECIMAL(12,2) NOT NULL CHECK (ApprovedAmount >= 0),
    Decision ENUM('Approved', 'Rejected') NOT NULL,
    FOREIGN KEY (ClaimID) REFERENCES Claim(ClaimID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    ClaimID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (ClaimID) REFERENCES Claim(ClaimID) ON DELETE CASCADE
);

-- Task 8: Trigger auto-updating claim status to 'Settled' after payment completion
DELIMITER //
CREATE TRIGGER trg_settle_claim_after_payment
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    UPDATE Claim SET Status = 'Settled' WHERE ClaimID = NEW.ClaimID;
END //
DELIMITER ;

-- Task 3: Insert data for 5 clients, 3 agents, and 5 policies
INSERT INTO Agent (FullName, Contact, Branch, Experience) VALUES
('Agent 1', '0788151001', 'Kigali Main', 7),
('Agent 2', '0788151002', 'Remera', 4),
('Agent 3', '0788151003', 'Huye', 6);

INSERT INTO Client (FullName, Contact, Email, Gender) VALUES
('Client 1', '0788152001', 'c1@ins.rw', 'Male'),
('Client 2', '0788152002', 'c2@ins.rw', 'Female'),
('Client 3', '0788152003', 'c3@ins.rw', 'Male'),
('Client 4', '0788152004', 'c4@ins.rw', 'Female'),
('Client 5', '0788152005', 'c5@ins.rw', 'Male');

INSERT INTO Policy (ClientID, AgentID, Type, Premium, StartDate, EndDate, Status) VALUES
(1, 1, 'Auto', 350000.00, '2026-01-01', '2026-12-31', 'Active'),
(2, 1, 'Home', 500000.00, '2026-02-01', '2027-01-31', 'Active'),
(3, 2, 'Life', 420000.00, '2026-03-01', '2027-02-28', 'Active'),
(4, 3, 'Auto', 280000.00, '2026-04-01', '2027-03-31', 'Active'),
(5, 1, 'Health', 600000.00, '2026-05-01', '2027-04-30', 'Active');

INSERT INTO Claim (PolicyID, DateFiled, Type, Status, ClaimedAmount) VALUES
(1, '2026-10-10', 'Collision', 'Approved', 1200000.00),
(2, '2026-10-15', 'Storm Damage', 'Rejected', 800000.00);

INSERT INTO ClaimAssessment (ClaimID, Officer, AssessmentDate, ApprovedAmount, Decision) VALUES
(1, 'Officer Diane', '2026-10-12', 1100000.00, 'Approved'),
(2, 'Officer Diane', '2026-10-18', 0.00, 'Rejected');

INSERT INTO Payment (ClaimID, Amount, PaymentDate, Method) VALUES
(1, 1100000.00, '2026-10-20', 'BankTransfer');

-- Task 4: Retrieve all approved/settled claims with payment amounts
SELECT c.ClaimID, cl.FullName AS ClientName, c.Type, p.Amount AS PaidAmount, p.PaymentDate
FROM Claim c
JOIN Policy pol ON c.PolicyID = pol.PolicyID
JOIN Client cl ON pol.ClientID = cl.ClientID
JOIN Payment p ON c.ClaimID = p.ClaimID;

-- Task 5: Update policy status after claim closure
UPDATE Policy p
JOIN Claim c ON p.PolicyID = c.PolicyID
SET p.Status = 'Closed'
WHERE c.ClaimID = 1 AND c.Status = 'Settled';

-- Task 6: Identify agent with the highest total policy value
SELECT a.AgentID, a.FullName, SUM(p.Premium) AS TotalPolicyValue
FROM Agent a
JOIN Policy p ON a.AgentID = p.AgentID
GROUP BY a.AgentID, a.FullName
ORDER BY TotalPolicyValue DESC
LIMIT 1;

-- Task 7: View showing claims by approval rate
CREATE VIEW vw_ClaimApprovalRate AS
SELECT Decision, COUNT(*) AS TotalDecisions,
       ROUND((COUNT(*) * 100.0) / (SELECT COUNT(*) FROM ClaimAssessment), 2) AS Percentage
FROM ClaimAssessment
GROUP BY Decision;


-- ============================================================================
-- STUDENT 27 - Waste Recycling and Collection Monitoring System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student27_waste_recycling;
USE student27_waste_recycling;

CREATE TABLE Collector (
    CollectorID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Zone VARCHAR(80) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    VehicleNo VARCHAR(30) NOT NULL
);

CREATE TABLE Client (
    ClientID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    City VARCHAR(80) NOT NULL,
    Category ENUM('Household', 'Commercial', 'Industrial') NOT NULL
);

CREATE TABLE WasteType (
    TypeID INT PRIMARY KEY AUTO_INCREMENT,
    TypeName VARCHAR(80) NOT NULL UNIQUE,
    DisposalMethod VARCHAR(100) NOT NULL,
    Recyclable BOOLEAN NOT NULL,
    UnitCost DECIMAL(10,2) NOT NULL CHECK (UnitCost >= 0)
);

CREATE TABLE Collection (
    CollectionID INT PRIMARY KEY AUTO_INCREMENT,
    CollectorID INT NOT NULL,
    ClientID INT NOT NULL,
    TypeID INT NOT NULL,
    DateCollected DATE NOT NULL,
    Weight DECIMAL(10,2) NOT NULL CHECK (Weight > 0),
    FOREIGN KEY (CollectorID) REFERENCES Collector(CollectorID),
    FOREIGN KEY (ClientID) REFERENCES Client(ClientID),
    FOREIGN KEY (TypeID) REFERENCES WasteType(TypeID)
);

CREATE TABLE ProcessingPlant (
    PlantID INT PRIMARY KEY AUTO_INCREMENT,
    Location VARCHAR(120) NOT NULL,
    Capacity DECIMAL(12,2) NOT NULL CHECK (Capacity >= 0),
    Supervisor VARCHAR(100) NOT NULL
);

CREATE TABLE Disposal (
    DisposalID INT PRIMARY KEY AUTO_INCREMENT,
    CollectionID INT NOT NULL,
    PlantID INT NOT NULL,
    DateProcessed DATE NOT NULL,
    Output DECIMAL(10,2) NOT NULL CHECK (Output >= 0),
    Status ENUM('Queued', 'Processed') NOT NULL DEFAULT 'Queued',
    FOREIGN KEY (CollectionID) REFERENCES Collection(CollectionID) ON DELETE CASCADE,
    FOREIGN KEY (PlantID) REFERENCES ProcessingPlant(PlantID)
);

-- Task 8: Trigger blocking collection entries above vehicle capacity (5000 kg limit)
DELIMITER //
CREATE TRIGGER trg_block_collection_over_vehicle_cap
BEFORE INSERT ON Collection
FOR EACH ROW
BEGIN
    IF NEW.Weight > 5000.00 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Collection blocked: Weight exceeds 5000 kg truck capacity.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert data for collectors, clients, and waste types
INSERT INTO Collector (FullName, Zone, Contact, VehicleNo) VALUES
('Collector 1', 'Gasabo North', '0788161001', 'RAC-501-W'),
('Collector 2', 'Kicukiro South', '0788161002', 'RAC-502-W');

INSERT INTO Client (Name, Address, City, Category) VALUES
('Kigali Heights', 'Kimihurura', 'Kigali', 'Commercial'),
('Green Valley Estate', 'Kibagabaga', 'Kigali', 'Household'),
('Huye Market Co-op', 'Central', 'Huye', 'Commercial');

INSERT INTO WasteType (TypeName, DisposalMethod, Recyclable, UnitCost) VALUES
('PET Plastics', 'Shredding & Pelletizing', TRUE, 150.00),
('Organic Compost', 'Anaerobic Digestion', TRUE, 50.00),
('E-Waste', 'Specialized Dismantling', TRUE, 500.00);

INSERT INTO ProcessingPlant (Location, Capacity, Supervisor) VALUES
('Nduba Recycling Center', 100000.00, 'Eng. Kabera');

INSERT INTO Collection (CollectorID, ClientID, TypeID, DateCollected, Weight) VALUES
(1, 1, 1, '2026-11-10', 1200.00),
(2, 2, 2, '2026-11-11', 2500.00);

INSERT INTO Disposal (CollectionID, PlantID, DateProcessed, Output, Status) VALUES
(1, 1, '2026-11-12', 1100.00, 'Processed');

-- Task 4: Retrieve total waste collected by city
SELECT cl.City, SUM(col.Weight) AS TotalWeightKG
FROM Client cl
JOIN Collection col ON cl.ClientID = col.ClientID
GROUP BY cl.City;

-- Task 5: Update processing plant remaining capacity after new disposal
UPDATE ProcessingPlant pp
JOIN Disposal d ON pp.PlantID = d.PlantID
SET pp.Capacity = pp.Capacity - d.Output
WHERE d.DisposalID = 1;

-- Task 6: Identify collectors with highest recycling output
SELECT c.CollectorID, c.FullName, SUM(d.Output) AS TotalRecycledOutputKG
FROM Collector c
JOIN Collection col ON c.CollectorID = col.CollectorID
JOIN WasteType wt ON col.TypeID = wt.TypeID
JOIN Disposal d ON col.CollectionID = d.CollectionID
WHERE wt.Recyclable = TRUE
GROUP BY c.CollectorID, c.FullName
ORDER BY TotalRecycledOutputKG DESC;

-- Task 7: View summarizing processed waste per plant
CREATE VIEW vw_PlantProcessedWaste AS
SELECT pp.PlantID, pp.Location, COALESCE(SUM(d.Output), 0) AS TotalProcessedKG
FROM ProcessingPlant pp
LEFT JOIN Disposal d ON pp.PlantID = d.PlantID
WHERE d.Status = 'Processed'
GROUP BY pp.PlantID, pp.Location;


-- ============================================================================
-- STUDENT 28 - Beverage Factory Distribution and Sales Database
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student28_beverage_factory;
USE student28_beverage_factory;

CREATE TABLE Product (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100) NOT NULL UNIQUE,
    Category VARCHAR(60) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice > 0),
    VolumeML INT NOT NULL CHECK (VolumeML > 0),
    Status ENUM('Active', 'Discontinued') NOT NULL DEFAULT 'Active'
);

CREATE TABLE Batch (
    BatchID INT PRIMARY KEY AUTO_INCREMENT,
    ProductID INT NOT NULL,
    ProductionDate DATE NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    ExpiryDate DATE NOT NULL,
    Status ENUM('Fresh', 'Expired') NOT NULL DEFAULT 'Fresh',
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

CREATE TABLE Distributor (
    DistributorID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Region VARCHAR(80) NOT NULL,
    LicenseNo VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Delivery (
    DeliveryID INT PRIMARY KEY AUTO_INCREMENT,
    BatchID INT NOT NULL,
    DistributorID INT NOT NULL,
    DateDelivered DATE NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    FOREIGN KEY (BatchID) REFERENCES Batch(BatchID),
    FOREIGN KEY (DistributorID) REFERENCES Distributor(DistributorID)
);

CREATE TABLE Invoice (
    InvoiceID INT PRIMARY KEY AUTO_INCREMENT,
    DeliveryID INT NOT NULL UNIQUE,
    TotalAmount DECIMAL(12,2) NOT NULL CHECK (TotalAmount > 0),
    DueDate DATE NOT NULL,
    Status ENUM('Unpaid', 'Paid', 'Overdue') NOT NULL DEFAULT 'Unpaid',
    FOREIGN KEY (DeliveryID) REFERENCES Delivery(DeliveryID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    InvoiceID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (InvoiceID) REFERENCES Invoice(InvoiceID) ON DELETE CASCADE
);

-- Task 8: Trigger marking batches expired if expiry date has passed on insert/update
DELIMITER //
CREATE TRIGGER trg_check_batch_expiry
BEFORE UPDATE ON Batch
FOR EACH ROW
BEGIN
    IF NEW.ExpiryDate < CURDATE() THEN
        SET NEW.Status = 'Expired';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert 5 products, 3 distributors, and 10 deliveries
INSERT INTO Product (ProductName, Category, UnitPrice, VolumeML, Status) VALUES
('Virunga Sparkling Water', 'Water', 500.00, 500, 'Active'),
('Akagera Mango Juice', 'Juice', 1200.00, 1000, 'Active'),
('Kivu Passion Soda', 'Carbonated', 800.00, 330, 'Active'),
('Nyungwe Ginger Ale', 'Carbonated', 900.00, 330, 'Active'),
('Muhabura Energy Drink', 'Energy', 1500.00, 250, 'Active');

INSERT INTO Batch (ProductID, ProductionDate, Quantity, ExpiryDate) VALUES
(1, '2026-10-01', 10000, '2027-10-01'),
(2, '2026-10-05', 8000, '2027-04-05'),
(3, '2026-10-10', 12000, '2027-06-10');

INSERT INTO Distributor (Name, Contact, Region, LicenseNo) VALUES
('Kigali Bev Dist', '0788171001', 'Kigali', 'DIST-001'),
('Northern Traders', '0788171002', 'North', 'DIST-002'),
('Southern Logistics', '0788171003', 'South', 'DIST-003');

INSERT INTO Delivery (BatchID, DistributorID, DateDelivered, Quantity) VALUES
(1, 1, '2026-10-12', 1000), (2, 1, '2026-10-14', 800),
(3, 2, '2026-10-15', 1500), (1, 2, '2026-10-18', 1200),
(2, 3, '2026-10-20', 900), (3, 3, '2026-10-22', 1100),
(1, 1, '2026-11-01', 2000), (2, 2, '2026-11-03', 1000),
(3, 1, '2026-11-05', 1800), (1, 3, '2026-11-08', 1400);

INSERT INTO Invoice (DeliveryID, TotalAmount, DueDate, Status) VALUES
(1, 500000.00, '2026-10-27', 'Paid'),
(2, 960000.00, '2026-10-29', 'Overdue');

INSERT INTO Payment (InvoiceID, Amount, PaymentDate, Method) VALUES
(1, 500000.00, '2026-10-25', 'BankTransfer');

-- Task 4: Retrieve total sales per region
SELECT dist.Region, COALESCE(SUM(inv.TotalAmount), 0) AS TotalRegionalSales
FROM Distributor dist
LEFT JOIN Delivery del ON dist.DistributorID = del.DistributorID
LEFT JOIN Invoice inv ON del.DeliveryID = inv.DeliveryID
GROUP BY dist.Region;

-- Task 5: Update invoice status after payment completion
UPDATE Invoice SET Status = 'Paid' WHERE InvoiceID = 1;

-- Task 6: Identify distributors with overdue invoices
SELECT DISTINCT dist.DistributorID, dist.Name, inv.InvoiceID, inv.TotalAmount, inv.DueDate
FROM Distributor dist
JOIN Delivery del ON dist.DistributorID = del.DistributorID
JOIN Invoice inv ON del.DeliveryID = inv.DeliveryID
WHERE inv.Status = 'Overdue' OR (inv.Status = 'Unpaid' AND inv.DueDate < CURDATE());

-- Task 7: View showing total revenue per product
CREATE VIEW vw_ProductRevenue AS
SELECT p.ProductID, p.ProductName, COALESCE(SUM(del.Quantity * p.UnitPrice), 0) AS GrossRevenue
FROM Product p
LEFT JOIN Batch b ON p.ProductID = b.ProductID
LEFT JOIN Delivery del ON b.BatchID = del.BatchID
GROUP BY p.ProductID, p.ProductName;


-- ============================================================================
-- STUDENT 29 - Banking Transaction and Customer Service Database
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student29_banking;
USE student29_banking;

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20) NOT NULL,
    City VARCHAR(80) NOT NULL
);

CREATE TABLE Account (
    AccountID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    AccountType ENUM('Savings', 'Checking', 'Business') NOT NULL,
    Balance DECIMAL(15,2) NOT NULL DEFAULT 0.00 CHECK (Balance >= 0),
    DateOpened DATE NOT NULL,
    Status ENUM('Active', 'Frozen', 'Closed') NOT NULL DEFAULT 'Active',
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Teller (
    TellerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Branch VARCHAR(80) NOT NULL,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Transaction (
    TransID INT PRIMARY KEY AUTO_INCREMENT,
    AccountID INT NOT NULL,
    TellerID INT NOT NULL,
    Amount DECIMAL(15,2) NOT NULL CHECK (Amount > 0),
    Type ENUM('Deposit', 'Withdrawal') NOT NULL,
    DatePerformed DATETIME NOT NULL,
    FOREIGN KEY (AccountID) REFERENCES Account(AccountID),
    FOREIGN KEY (TellerID) REFERENCES Teller(TellerID)
);

CREATE TABLE Loan (
    LoanID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    Amount DECIMAL(15,2) NOT NULL CHECK (Amount > 0),
    InterestRate DECIMAL(5,2) NOT NULL CHECK (InterestRate >= 0),
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status ENUM('Active', 'PaidOff', 'Defaulted') NOT NULL DEFAULT 'Active',
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    LoanID INT NOT NULL,
    Amount DECIMAL(15,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Mode VARCHAR(30) NOT NULL,
    FOREIGN KEY (LoanID) REFERENCES Loan(LoanID) ON DELETE CASCADE
);

-- Task 8: Trigger blocking withdrawals exceeding current account balance
DELIMITER //
CREATE TRIGGER trg_block_overdraft_withdrawal
BEFORE INSERT ON Transaction
FOR EACH ROW
BEGIN
    DECLARE curr_bal DECIMAL(15,2);
    IF NEW.Type = 'Withdrawal' THEN
        SELECT Balance INTO curr_bal FROM Account WHERE AccountID = NEW.AccountID;
        IF NEW.Amount > curr_bal THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Withdrawal blocked: Insufficient account balance.';
        END IF;
    END IF;
END //
DELIMITER ;

-- Task 3: Insert 5 customers and 10 transactions
INSERT INTO Customer (FullName, Email, Phone, City) VALUES
('BankCust 1', 'bc1@bank.rw', '0788181001', 'Kigali'),
('BankCust 2', 'bc2@bank.rw', '0788181002', 'Kigali'),
('BankCust 3', 'bc3@bank.rw', '0788181003', 'Huye'),
('BankCust 4', 'bc4@bank.rw', '0788181004', 'Musanze'),
('BankCust 5', 'bc5@bank.rw', '0788181005', 'Rubavu');

INSERT INTO Account (CustomerID, AccountType, Balance, DateOpened, Status) VALUES
(1, 'Business', 25000000.00, '2024-01-10', 'Active'),
(2, 'Savings', 8500000.00, '2024-05-15', 'Active'),
(3, 'Checking', 1200000.00, '2025-02-20', 'Active'),
(4, 'Savings', 4300000.00, '2025-06-01', 'Active'),
(5, 'Business', 19000000.00, '2025-08-12', 'Active');

INSERT INTO Teller (FullName, Branch, Contact) VALUES
('Teller Alice', 'Kigali HQ', '0788182001'),
('Teller Eric', 'Remera Branch', '0788182002');

INSERT INTO Transaction (AccountID, TellerID, Amount, Type, DatePerformed) VALUES
(1, 1, 1000000.00, 'Deposit', '2026-11-01 09:30:00'),
(1, 1, 500000.00, 'Withdrawal', '2026-11-02 11:00:00'),
(2, 2, 300000.00, 'Deposit', '2026-11-03 10:15:00'),
(3, 1, 150000.00, 'Withdrawal', '2026-11-04 14:20:00'),
(4, 2, 700000.00, 'Deposit', '2026-11-05 15:00:00'),
(5, 1, 2000000.00, 'Deposit', '2026-11-06 09:45:00'),
(2, 1, 200000.00, 'Withdrawal', '2026-11-07 12:30:00'),
(3, 2, 400000.00, 'Deposit', '2026-11-08 16:00:00'),
(4, 1, 100000.00, 'Withdrawal', '2026-11-09 10:05:00'),
(5, 2, 1500000.00, 'Withdrawal', '2026-11-10 13:50:00');

INSERT INTO Loan (CustomerID, Amount, InterestRate, StartDate, EndDate, Status) VALUES
(1, 10000000.00, 14.50, '2026-01-01', '2027-12-31', 'Active');

INSERT INTO Payment (LoanID, Amount, PaymentDate, Mode) VALUES
(1, 550000.00, '2026-11-01', 'AutoDebit');

-- Task 4: Retrieve customers with highest account balances
SELECT c.CustomerID, c.FullName, SUM(a.Balance) AS TotalBalance
FROM Customer c
JOIN Account a ON c.CustomerID = a.CustomerID
GROUP BY c.CustomerID, c.FullName
ORDER BY TotalBalance DESC;

-- Task 5: Update account balance after transaction
UPDATE Account a
JOIN Transaction t ON a.AccountID = t.AccountID
SET a.Balance = CASE WHEN t.Type = 'Deposit' THEN a.Balance + t.Amount ELSE a.Balance - t.Amount END
WHERE t.TransID = 1;

-- Task 6: Identify tellers handling most transactions
SELECT tl.TellerID, tl.FullName, tl.Branch, COUNT(t.TransID) AS TransactionCount
FROM Teller tl
JOIN Transaction t ON tl.TellerID = t.TellerID
GROUP BY tl.TellerID, tl.FullName, tl.Branch
ORDER BY TransactionCount DESC;

-- Task 7: View showing total loan repayments per month
CREATE VIEW vw_MonthlyLoanRepayments AS
SELECT DATE_FORMAT(PaymentDate, '%Y-%m') AS RepaymentMonth, SUM(Amount) AS TotalRepaid
FROM Payment
GROUP BY DATE_FORMAT(PaymentDate, '%Y-%m');


-- ============================================================================
-- STUDENT 30 - Online Learning Feedback and Course Evaluation System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student30_course_evaluation;
USE student30_course_evaluation;

CREATE TABLE Department (
    DeptID INT PRIMARY KEY AUTO_INCREMENT,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    FacultyHead VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Instructor (
    InstructorID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    DeptID INT NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Experience INT NOT NULL CHECK (Experience >= 0),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Course (
    CourseID INT PRIMARY KEY AUTO_INCREMENT,
    InstructorID INT NOT NULL,
    DeptID INT NOT NULL,
    Title VARCHAR(150) NOT NULL,
    CreditHours INT NOT NULL CHECK (CreditHours > 0),
    Level VARCHAR(30) NOT NULL,
    FOREIGN KEY (InstructorID) REFERENCES Instructor(InstructorID),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Student (
    StudentID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female', 'Other') NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    YearOfStudy INT NOT NULL CHECK (YearOfStudy BETWEEN 1 AND 6)
);

CREATE TABLE Feedback (
    FeedbackID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment TEXT,
    DateSubmitted DATE NOT NULL,
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID) ON DELETE CASCADE
);

CREATE TABLE EvaluationSummary (
    SummaryID INT PRIMARY KEY AUTO_INCREMENT,
    CourseID INT NOT NULL UNIQUE,
    AvgRating DECIMAL(3,2) NOT NULL DEFAULT 0.00,
    TotalResponses INT NOT NULL DEFAULT 0,
    EvaluationDate DATE NOT NULL,
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Task 8: Trigger recalculating average rating in EvaluationSummary when feedback is added
DELIMITER //
CREATE TRIGGER trg_update_eval_summary
AFTER INSERT ON Feedback
FOR EACH ROW
BEGIN
    INSERT INTO EvaluationSummary (CourseID, AvgRating, TotalResponses, EvaluationDate)
    SELECT NEW.CourseID, ROUND(AVG(Rating), 2), COUNT(*), CURDATE()
    FROM Feedback WHERE CourseID = NEW.CourseID
    ON DUPLICATE KEY UPDATE
        AvgRating = VALUES(AvgRating),
        TotalResponses = VALUES(TotalResponses),
        EvaluationDate = CURDATE();
END //
DELIMITER ;

-- Task 3: Insert at least 5 instructors and 10 students
INSERT INTO Department (DeptName, FacultyHead, Contact) VALUES
('Software Engineering', 'Dr. Niyonzima', '0788191001'),
('Data Science', 'Prof. Mukamana', '0788191002');

INSERT INTO Instructor (FullName, DeptID, Email, Experience) VALUES
('Inst 1', 1, 'i1@edu.rw', 10),
('Inst 2', 1, 'i2@edu.rw', 6),
('Inst 3', 2, 'i3@edu.rw', 8),
('Inst 4', 2, 'i4@edu.rw', 4),
('Inst 5', 1, 'i5@edu.rw', 12);

INSERT INTO Course (InstructorID, DeptID, Title, CreditHours, Level) VALUES
(1, 1, 'Cloud Native Architecture', 4, 'Masters'),
(2, 1, 'Mobile App Development', 3, 'Undergraduate'),
(3, 2, 'Big Data Analytics', 4, 'Masters');

INSERT INTO Student (FullName, Gender, Email, YearOfStudy) VALUES
('Std 1', 'Female', 's1@edu.rw', 1), ('Std 2', 'Male', 's2@edu.rw', 2),
('Std 3', 'Female', 's3@edu.rw', 1), ('Std 4', 'Male', 's4@edu.rw', 3),
('Std 5', 'Female', 's5@edu.rw', 2), ('Std 6', 'Male', 's6@edu.rw', 1),
('Std 7', 'Female', 's7@edu.rw', 4), ('Std 8', 'Male', 's8@edu.rw', 2),
('Std 9', 'Female', 's9@edu.rw', 3), ('Std 10', 'Male', 's10@edu.rw', 1);

INSERT INTO Feedback (StudentID, CourseID, Rating, Comment, DateSubmitted) VALUES
(1, 1, 5, 'Very practical labs', '2026-11-10'),
(2, 1, 4, 'Great pacing', '2026-11-11'),
(3, 2, 2, 'Needs updated examples', '2026-11-12');

-- Task 4: Retrieve the average feedback rating per course
SELECT c.CourseID, c.Title, ROUND(AVG(f.Rating), 2) AS AverageRating
FROM Course c
LEFT JOIN Feedback f ON c.CourseID = f.CourseID
GROUP BY c.CourseID, c.Title;

-- Task 5: Manual sync/update of EvaluationSummary table after new feedback
UPDATE EvaluationSummary es
SET AvgRating = (SELECT ROUND(AVG(Rating), 2) FROM Feedback f WHERE f.CourseID = es.CourseID),
    TotalResponses = (SELECT COUNT(*) FROM Feedback f WHERE f.CourseID = es.CourseID),
    EvaluationDate = CURDATE();

-- Task 6: Identify instructors with lowest-rated courses
SELECT i.InstructorID, i.FullName, c.Title, ROUND(AVG(f.Rating), 2) AS AvgCourseRating
FROM Instructor i
JOIN Course c ON i.InstructorID = c.InstructorID
JOIN Feedback f ON c.CourseID = f.CourseID
GROUP BY i.InstructorID, i.FullName, c.CourseID, c.Title
ORDER BY AvgCourseRating ASC;

-- Task 7: View showing top-rated courses per department
CREATE VIEW vw_TopCoursesByDept AS
SELECT d.DeptName, c.Title, ROUND(AVG(f.Rating), 2) AS AvgRating
FROM Department d
JOIN Course c ON d.DeptID = c.DeptID
JOIN Feedback f ON c.CourseID = f.CourseID
GROUP BY d.DeptName, c.CourseID, c.Title
HAVING AVG(f.Rating) >= 4.0;


-- ============================================================================
-- STUDENT 31 - SACCO Insurance and Member Extension System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student31_sacco_insurance;
USE student31_sacco_insurance;

CREATE TABLE Member (
    MemberID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Gender ENUM('Male', 'Female') NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    JoinDate DATE NOT NULL
);

CREATE TABLE Officer (
    OfficerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Branch VARCHAR(80) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Role VARCHAR(60) NOT NULL
);

CREATE TABLE LoanAccount (
    LoanID INT PRIMARY KEY AUTO_INCREMENT,
    MemberID INT NOT NULL,
    OfficerID INT NOT NULL,
    Amount DECIMAL(14,2) NOT NULL CHECK (Amount > 0),
    InterestRate DECIMAL(5,2) NOT NULL CHECK (InterestRate >= 0),
    StartDate DATE NOT NULL,
    Status ENUM('Active', 'Cleared', 'Overdue') NOT NULL DEFAULT 'Active',
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID),
    FOREIGN KEY (OfficerID) REFERENCES Officer(OfficerID)
);

CREATE TABLE InsurancePolicy (
    PolicyID INT PRIMARY KEY AUTO_INCREMENT,
    MemberID INT NOT NULL,
    Type ENUM('LoanProtection', 'Crop', 'Livestock', 'Health') NOT NULL,
    Premium DECIMAL(10,2) NOT NULL CHECK (Premium > 0),
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status ENUM('Active', 'Closed', 'Expired') NOT NULL DEFAULT 'Active',
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID)
);

CREATE TABLE Claim (
    ClaimID INT PRIMARY KEY AUTO_INCREMENT,
    PolicyID INT NOT NULL,
    DateFiled DATE NOT NULL,
    AmountClaimed DECIMAL(12,2) NOT NULL CHECK (AmountClaimed > 0),
    Status ENUM('Pending', 'Approved', 'Settled') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (PolicyID) REFERENCES InsurancePolicy(PolicyID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    ClaimID INT NOT NULL UNIQUE,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (ClaimID) REFERENCES Claim(ClaimID) ON DELETE CASCADE
);

-- Task 8: Trigger that automatically closes policy if end date has passed upon update
DELIMITER //
CREATE TRIGGER trg_auto_close_expired_policy
BEFORE UPDATE ON InsurancePolicy
FOR EACH ROW
BEGIN
    IF NEW.EndDate < CURDATE() AND NEW.Status = 'Active' THEN
        SET NEW.Status = 'Closed';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert data for 5 members and 3+ policies
INSERT INTO Member (FullName, Gender, Contact, Address, JoinDate) VALUES
('SACCO Mem 1', 'Female', '0788201001', 'Rwamagana', '2024-01-10'),
('SACCO Mem 2', 'Male', '0788201002', 'Kayonza', '2024-03-15'),
('SACCO Mem 3', 'Female', '0788201003', 'Bugesera', '2024-06-20'),
('SACCO Mem 4', 'Male', '0788201004', 'Nyagatare', '2025-01-05'),
('SACCO Mem 5', 'Female', '0788201005', 'Gatsibo', '2025-04-12');

INSERT INTO Officer (FullName, Branch, Contact, Role) VALUES
('Officer Jean', 'Rwamagana Branch', '0788202001', 'Credit & Insurance Officer');

INSERT INTO InsurancePolicy (MemberID, Type, Premium, StartDate, EndDate, Status) VALUES
(1, 'LoanProtection', 45000.00, '2026-01-01', '2027-01-01', 'Active'),
(1, 'Crop', 60000.00, '2026-03-01', '2026-12-31', 'Active'),
(2, 'Livestock', 55000.00, '2026-05-01', '2027-05-01', 'Active');

INSERT INTO Claim (PolicyID, DateFiled, AmountClaimed, Status) VALUES
(2, '2026-10-15', 300000.00, 'Approved');

INSERT INTO Payment (ClaimID, Amount, PaymentDate, Method) VALUES
(1, 300000.00, '2026-10-25', 'SACCOAccountTransfer');

-- Task 4: Retrieve all active insurance policies
SELECT ip.PolicyID, m.FullName AS MemberName, ip.Type, ip.Premium, ip.StartDate, ip.EndDate
FROM InsurancePolicy ip
JOIN Member m ON ip.MemberID = m.MemberID
WHERE ip.Status = 'Active';

-- Task 5: Update claim status after settlement
UPDATE Claim SET Status = 'Settled' WHERE ClaimID = 1;

-- Task 6: Identify members with multiple insurance policies
SELECT m.MemberID, m.FullName, COUNT(ip.PolicyID) AS PolicyCount
FROM Member m
JOIN InsurancePolicy ip ON m.MemberID = ip.MemberID
GROUP BY m.MemberID, m.FullName
HAVING COUNT(ip.PolicyID) > 1;

-- Task 7: View showing total premiums collected per month
CREATE VIEW vw_MonthlySaccoPremiums AS
SELECT DATE_FORMAT(StartDate, '%Y-%m') AS BillingMonth, SUM(Premium) AS TotalPremiums
FROM InsurancePolicy
GROUP BY DATE_FORMAT(StartDate, '%Y-%m');


-- ============================================================================
-- STUDENT 32 - Smart Traffic Violation Monitoring System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student32_traffic_violations;
USE student32_traffic_violations;

CREATE TABLE Officer (
    OfficerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Station VARCHAR(100) NOT NULL,
    BadgeNo VARCHAR(30) NOT NULL UNIQUE,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Driver (
    DriverID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    LicenseNo VARCHAR(50) NOT NULL UNIQUE,
    Contact VARCHAR(20) NOT NULL,
    City VARCHAR(80) NOT NULL,
    LicenseStatus ENUM('Valid', 'Warning', 'Suspended') NOT NULL DEFAULT 'Valid'
);

CREATE TABLE Vehicle (
    VehicleID INT PRIMARY KEY AUTO_INCREMENT,
    DriverID INT NOT NULL,
    PlateNo VARCHAR(20) NOT NULL UNIQUE,
    Type VARCHAR(50) NOT NULL,
    Status ENUM('Active', 'Impounded') NOT NULL DEFAULT 'Active',
    FOREIGN KEY (DriverID) REFERENCES Driver(DriverID)
);

CREATE TABLE Violation (
    ViolationID INT PRIMARY KEY AUTO_INCREMENT,
    VehicleID INT NOT NULL,
    OfficerID INT NOT NULL,
    Date DATETIME NOT NULL,
    Type VARCHAR(100) NOT NULL,
    Penalty DECIMAL(10,2) NOT NULL CHECK (Penalty > 0),
    Status ENUM('Open', 'Resolved') NOT NULL DEFAULT 'Open',
    FOREIGN KEY (VehicleID) REFERENCES Vehicle(VehicleID),
    FOREIGN KEY (OfficerID) REFERENCES Officer(OfficerID)
);

CREATE TABLE Fine (
    FineID INT PRIMARY KEY AUTO_INCREMENT,
    ViolationID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    Status ENUM('Unpaid', 'Paid') NOT NULL DEFAULT 'Unpaid',
    DueDate DATE NOT NULL,
    FOREIGN KEY (ViolationID) REFERENCES Violation(ViolationID) ON DELETE CASCADE
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    FineID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (FineID) REFERENCES Fine(FineID)
);

-- Task 8: Trigger automatically updating driver record ('Suspended') after multiple offenses (>= 3)
DELIMITER //
CREATE TRIGGER trg_suspend_repeat_offender
AFTER INSERT ON Violation
FOR EACH ROW
BEGIN
    DECLARE v_driver_id INT;
    DECLARE v_offenses INT;
    SELECT DriverID INTO v_driver_id FROM Vehicle WHERE VehicleID = NEW.VehicleID;
    SELECT COUNT(*) INTO v_offenses
    FROM Violation v JOIN Vehicle veh ON v.VehicleID = veh.VehicleID
    WHERE veh.DriverID = v_driver_id;

    IF v_offenses >= 3 THEN
        UPDATE Driver SET LicenseStatus = 'Suspended' WHERE DriverID = v_driver_id;
    ELSEIF v_offenses = 2 THEN
        UPDATE Driver SET LicenseStatus = 'Warning' WHERE DriverID = v_driver_id;
    END IF;
END //
DELIMITER ;

-- Task 3: Insert sample violations and fines
INSERT INTO Officer (FullName, Station, BadgeNo, Contact) VALUES
('Insp. Habimana', 'Kigali Traffic HQ', 'TP-101', '0788211001'),
('Sgt. Uwimana', 'Remera Post', 'TP-102', '0788211002');

INSERT INTO Driver (FullName, LicenseNo, Contact, City) VALUES
('Driver A', 'DL-9001', '0788212001', 'Kigali'),
('Driver B', 'DL-9002', '0788212002', 'Huye');

INSERT INTO Vehicle (DriverID, PlateNo, Type, Status) VALUES
(1, 'RAF-111-A', 'Sedan', 'Active'),
(2, 'RAF-222-B', 'SUV', 'Active');

INSERT INTO Violation (VehicleID, OfficerID, Date, Type, Penalty, Status) VALUES
(1, 1, '2026-11-01 08:40:00', 'Speeding', 25000.00, 'Open'),
(1, 2, '2026-11-05 17:15:00', 'Red Light Jump', 50000.00, 'Open'),
(2, 1, '2026-11-08 12:00:00', 'Illegal Parking', 10000.00, 'Resolved');

INSERT INTO Fine (ViolationID, Amount, Status, DueDate) VALUES
(1, 25000.00, 'Unpaid', '2026-11-15'),
(2, 50000.00, 'Unpaid', '2026-11-19'),
(3, 10000.00, 'Paid', '2026-11-22');

INSERT INTO Payment (FineID, Amount, PaymentDate, Method) VALUES
(3, 10000.00, '2026-11-09', 'IremboPay');

-- Task 4: Retrieve total unpaid fines by driver
SELECT d.DriverID, d.FullName, COALESCE(SUM(f.Amount), 0) AS TotalUnpaidFines
FROM Driver d
JOIN Vehicle veh ON d.DriverID = veh.DriverID
JOIN Violation v ON veh.VehicleID = v.VehicleID
JOIN Fine f ON v.ViolationID = f.ViolationID
WHERE f.Status = 'Unpaid'
GROUP BY d.DriverID, d.FullName;

-- Task 5: Update violation status after payment
UPDATE Violation v
JOIN Fine f ON v.ViolationID = f.ViolationID
SET v.Status = 'Resolved'
WHERE f.Status = 'Paid';

-- Task 6: Identify officers issuing most fines
SELECT o.OfficerID, o.FullName, COUNT(f.FineID) AS FinesIssued
FROM Officer o
JOIN Violation v ON o.OfficerID = v.OfficerID
JOIN Fine f ON v.ViolationID = f.ViolationID
GROUP BY o.OfficerID, o.FullName
ORDER BY FinesIssued DESC;

-- Task 7: View summarizing penalties by city
CREATE VIEW vw_PenaltiesByCity AS
SELECT d.City, COUNT(v.ViolationID) AS TotalViolations, COALESCE(SUM(v.Penalty), 0) AS TotalPenalties
FROM Driver d
JOIN Vehicle veh ON d.DriverID = veh.DriverID
JOIN Violation v ON veh.VehicleID = v.VehicleID
GROUP BY d.City;


-- ============================================================================
-- STUDENT 33 - Smart Parking Management and Ticketing System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student33_smart_parking;
USE student33_smart_parking;

CREATE TABLE ParkingLot (
    LotID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Location VARCHAR(150) NOT NULL,
    Capacity INT NOT NULL CHECK (Capacity > 0),
    Status ENUM('Open', 'Full', 'Closed') NOT NULL DEFAULT 'Open'
);

CREATE TABLE Space (
    SpaceID INT PRIMARY KEY AUTO_INCREMENT,
    LotID INT NOT NULL,
    SpaceNo VARCHAR(20) NOT NULL,
    Status ENUM('Available', 'Occupied', 'Reserved') NOT NULL DEFAULT 'Available',
    Type ENUM('Standard', 'VIP', 'EV') NOT NULL DEFAULT 'Standard',
    UNIQUE (LotID, SpaceNo),
    FOREIGN KEY (LotID) REFERENCES ParkingLot(LotID)
);

CREATE TABLE Vehicle (
    VehicleID INT PRIMARY KEY AUTO_INCREMENT,
    PlateNo VARCHAR(20) NOT NULL UNIQUE,
    Type VARCHAR(40) NOT NULL,
    OwnerName VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL
);

CREATE TABLE Staff (
    StaffID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Shift ENUM('Day', 'Night') NOT NULL
);

CREATE TABLE Ticket (
    TicketID INT PRIMARY KEY AUTO_INCREMENT,
    SpaceID INT NOT NULL,
    VehicleID INT NOT NULL,
    StaffID INT NOT NULL,
    EntryTime DATETIME NOT NULL,
    ExitTime DATETIME,
    Status ENUM('Active', 'Completed') NOT NULL DEFAULT 'Active',
    FOREIGN KEY (SpaceID) REFERENCES Space(SpaceID),
    FOREIGN KEY (VehicleID) REFERENCES Vehicle(VehicleID),
    FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    TicketID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATETIME NOT NULL,
    Method VARCHAR(30) NOT NULL,
    Status ENUM('Pending', 'Completed') NOT NULL DEFAULT 'Completed',
    FOREIGN KEY (TicketID) REFERENCES Ticket(TicketID) ON DELETE CASCADE
);

-- Task 8: Trigger to mark space as 'Available' after payment completion
DELIMITER //
CREATE TRIGGER trg_free_space_after_payment
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    IF NEW.Status = 'Completed' THEN
        UPDATE Space s
        JOIN Ticket t ON s.SpaceID = t.SpaceID
        SET s.Status = 'Available'
        WHERE t.TicketID = NEW.TicketID;
    END IF;
END //
DELIMITER ;

-- Task 3: Insert 5 lots and 10 vehicles
INSERT INTO ParkingLot (Name, Location, Capacity, Status) VALUES
('CHIC Basement', 'Nyarugenge', 300, 'Open'),
('Kigali Heights Lot', 'Kimihurura', 200, 'Open'),
('M.Peace Plaza', 'CBD', 250, 'Open'),
('Airport VIP Lot', 'Kanombe', 100, 'Open'),
('Remera Corner Park', 'Remera', 80, 'Open');

INSERT INTO Space (LotID, SpaceNo, Status, Type) VALUES
(1, 'B1-01', 'Occupied', 'Standard'),
(1, 'B1-02', 'Available', 'VIP'),
(2, 'KH-01', 'Occupied', 'EV');

INSERT INTO Vehicle (PlateNo, Type, OwnerName, Contact) VALUES
('RAG-001-A', 'Sedan', 'Owner 1', '0788221001'), ('RAG-002-B', 'SUV', 'Owner 2', '0788221002'),
('RAG-003-C', 'Pickup', 'Owner 3', '0788221003'), ('RAG-004-D', 'Sedan', 'Owner 4', '0788221004'),
('RAG-005-E', 'EV', 'Owner 5', '0788221005'), ('RAG-006-F', 'SUV', 'Owner 6', '0788221006'),
('RAG-007-G', 'Van', 'Owner 7', '0788221007'), ('RAG-008-H', 'Sedan', 'Owner 8', '0788221008'),
('RAG-009-I', 'SUV', 'Owner 9', '0788221009'), ('RAG-010-J', 'Sedan', 'Owner 10', '0788221010');

INSERT INTO Staff (FullName, Role, Contact, Shift) VALUES
('Attendant Paul', 'Gate Officer', '0788222001', 'Day');

INSERT INTO Ticket (SpaceID, VehicleID, StaffID, EntryTime, ExitTime, Status) VALUES
(1, 1, 1, '2026-11-15 08:00:00', NULL, 'Active'),
(3, 5, 1, '2026-11-15 09:30:00', '2026-11-15 11:30:00', 'Completed');

INSERT INTO Payment (TicketID, Amount, PaymentDate, Method, Status) VALUES
(2, 2000.00, '2026-11-15 11:30:00', 'MobileMoney', 'Completed');

-- Task 4: Retrieve all occupied spaces with vehicle details
SELECT pl.Name AS LotName, s.SpaceNo, v.PlateNo, v.OwnerName, t.EntryTime
FROM Space s
JOIN ParkingLot pl ON s.LotID = pl.LotID
JOIN Ticket t ON s.SpaceID = t.SpaceID AND t.Status = 'Active'
JOIN Vehicle v ON t.VehicleID = v.VehicleID
WHERE s.Status = 'Occupied';

-- Task 5: Update ticket & payment status upon vehicle exit
UPDATE Ticket SET ExitTime = NOW(), Status = 'Completed' WHERE TicketID = 1;

-- Task 6: Identify parking lots nearing full capacity (>= 80% occupied spaces)
SELECT pl.LotID, pl.Name, pl.Capacity, COUNT(s.SpaceID) AS OccupiedSpaces
FROM ParkingLot pl
JOIN Space s ON pl.LotID = s.LotID
WHERE s.Status = 'Occupied'
GROUP BY pl.LotID, pl.Name, pl.Capacity
HAVING COUNT(s.SpaceID) >= (0.80 * pl.Capacity);

-- Task 7: View showing total revenue per lot
CREATE VIEW vw_RevenuePerParkingLot AS
SELECT pl.LotID, pl.Name, COALESCE(SUM(p.Amount), 0) AS TotalRevenue
FROM ParkingLot pl
LEFT JOIN Space s ON pl.LotID = s.LotID
LEFT JOIN Ticket t ON s.SpaceID = t.SpaceID
LEFT JOIN Payment p ON t.TicketID = p.TicketID
GROUP BY pl.LotID, pl.Name;


-- ============================================================================
-- STUDENT 34 - E-Procurement and Supplier Management System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student34_eprocurement;
USE student34_eprocurement;

CREATE TABLE Supplier (
    SupplierID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Contact VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Rating DECIMAL(2,1) DEFAULT 3.0 CHECK (Rating BETWEEN 1.0 AND 5.0)
);

CREATE TABLE PurchaseRequest (
    RequestID INT PRIMARY KEY AUTO_INCREMENT,
    Department VARCHAR(80) NOT NULL,
    RequestedBy VARCHAR(100) NOT NULL,
    DateRequested DATE NOT NULL,
    Status ENUM('Open', 'Awarded', 'Closed') NOT NULL DEFAULT 'Open'
);

CREATE TABLE Bid (
    BidID INT PRIMARY KEY AUTO_INCREMENT,
    SupplierID INT NOT NULL,
    RequestID INT NOT NULL,
    Amount DECIMAL(14,2) NOT NULL CHECK (Amount > 0),
    DeliveryDays INT NOT NULL CHECK (DeliveryDays > 0),
    Decision ENUM('Pending', 'Approved', 'Rejected', 'Ordered') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (SupplierID) REFERENCES Supplier(SupplierID),
    FOREIGN KEY (RequestID) REFERENCES PurchaseRequest(RequestID)
);

CREATE TABLE PurchaseOrder (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    BidID INT NOT NULL UNIQUE,
    OrderDate DATE NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    TotalAmount DECIMAL(14,2) NOT NULL CHECK (TotalAmount > 0),
    FOREIGN KEY (BidID) REFERENCES Bid(BidID)
);

CREATE TABLE Delivery (
    DeliveryID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL UNIQUE,
    DeliveryDate DATE NOT NULL,
    Status ENUM('InTransit', 'Delivered', 'Rejected') NOT NULL DEFAULT 'InTransit',
    ReceivedBy VARCHAR(100) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES PurchaseOrder(OrderID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL UNIQUE,
    Amount DECIMAL(14,2) NOT NULL CHECK (Amount > 0),
    PaymentDate DATE NOT NULL,
    Method VARCHAR(30) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES PurchaseOrder(OrderID) ON DELETE CASCADE
);

-- Task 8: Trigger updating supplier rating (+0.1 up to 5.0) after each successful delivery
DELIMITER //
CREATE TRIGGER trg_boost_supplier_rating_on_delivery
AFTER UPDATE ON Delivery
FOR EACH ROW
BEGIN
    IF OLD.Status != 'Delivered' AND NEW.Status = 'Delivered' THEN
        UPDATE Supplier s
        JOIN Bid b ON s.SupplierID = b.SupplierID
        JOIN PurchaseOrder po ON b.BidID = po.BidID
        SET s.Rating = LEAST(5.0, s.Rating + 0.1)
        WHERE po.OrderID = NEW.OrderID;
    END IF;
END //
DELIMITER ;

-- Task 3: Insert 3 suppliers and 5 purchase requests
INSERT INTO Supplier (Name, Contact, Email, Rating) VALUES
('OfficeMax Rwanda', '0788231001', 'sales@officemax.rw', 4.5),
('TechSupply Africa', '0788231002', 'bids@techsupply.rw', 4.2),
('Kigali Furniture Co', '0788231003', 'info@kigalifurniture.rw', 4.0);

INSERT INTO PurchaseRequest (Department, RequestedBy, DateRequested, Status) VALUES
('IT', 'Elisa D.', '2026-10-01', 'Awarded'),
('HR', 'Grace M.', '2026-10-05', 'Open'),
('Finance', 'Paul K.', '2026-10-10', 'Open'),
('Operations', 'Alice U.', '2026-10-12', 'Open'),
('Marketing', 'David N.', '2026-10-15', 'Open');

INSERT INTO Bid (SupplierID, RequestID, Amount, DeliveryDays, Decision) VALUES
(2, 1, 15000000.00, 5, 'Approved'),
(1, 1, 16200000.00, 7, 'Rejected');

INSERT INTO PurchaseOrder (BidID, OrderDate, Quantity, TotalAmount) VALUES
(1, '2026-10-04', 15, 15000000.00);

INSERT INTO Delivery (OrderID, DeliveryDate, Status, ReceivedBy) VALUES
(1, '2026-10-08', 'InTransit', 'Storekeeper Jean');

INSERT INTO Payment (OrderID, Amount, PaymentDate, Method) VALUES
(1, 15000000.00, '2026-10-12', 'BankTransfer');

-- Task 4: Retrieve all approved bids with supplier information
SELECT b.BidID, pr.Department, s.Name AS SupplierName, s.Email, b.Amount, b.DeliveryDays
FROM Bid b
JOIN Supplier s ON b.SupplierID = s.SupplierID
JOIN PurchaseRequest pr ON b.RequestID = pr.RequestID
WHERE b.Decision = 'Approved';

-- Task 5: Update bid status after purchase order creation
UPDATE Bid b
JOIN PurchaseOrder po ON b.BidID = po.BidID
SET b.Decision = 'Ordered'
WHERE po.OrderID = 1;

-- Task 6: Identify suppliers with fastest average delivery record (days)
SELECT s.SupplierID, s.Name, ROUND(AVG(b.DeliveryDays), 1) AS AvgPromisedDays
FROM Supplier s
JOIN Bid b ON s.SupplierID = b.SupplierID
GROUP BY s.SupplierID, s.Name
ORDER BY AvgPromisedDays ASC;

-- Task 7: View summarizing total procurement cost per supplier
CREATE VIEW vw_SupplierProcurementCost AS
SELECT s.SupplierID, s.Name, COALESCE(SUM(po.TotalAmount), 0) AS TotalProcurementSpend
FROM Supplier s
LEFT JOIN Bid b ON s.SupplierID = b.SupplierID
LEFT JOIN PurchaseOrder po ON b.BidID = po.BidID
GROUP BY s.SupplierID, s.Name;


-- ============================================================================
-- STUDENT 35 - National E-Voting and Election Monitoring System
-- ============================================================================
CREATE DATABASE IF NOT EXISTS student35_evoting;
USE student35_evoting;

CREATE TABLE Constituency (
    ConstituencyID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL UNIQUE,
    Region VARCHAR(80) NOT NULL,
    RegisteredVoters INT NOT NULL CHECK (RegisteredVoters > 0)
);

CREATE TABLE Voter (
    VoterID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    NationalID VARCHAR(30) NOT NULL UNIQUE,
    Gender ENUM('Male', 'Female') NOT NULL,
    ConstituencyID INT NOT NULL,
    Status ENUM('Eligible', 'Voted', 'Suspended') NOT NULL DEFAULT 'Eligible',
    FOREIGN KEY (ConstituencyID) REFERENCES Constituency(ConstituencyID)
);

CREATE TABLE Party (
    PartyID INT PRIMARY KEY AUTO_INCREMENT,
    PartyName VARCHAR(100) NOT NULL UNIQUE,
    Leader VARCHAR(100) NOT NULL,
    Symbol VARCHAR(50) NOT NULL,
    Headquarters VARCHAR(100) NOT NULL
);

CREATE TABLE Candidate (
    CandidateID INT PRIMARY KEY AUTO_INCREMENT,
    PartyID INT NOT NULL,
    ConstituencyID INT NOT NULL,
    FullName VARCHAR(100) NOT NULL,
    Manifesto TEXT,
    FOREIGN KEY (PartyID) REFERENCES Party(PartyID),
    FOREIGN KEY (ConstituencyID) REFERENCES Constituency(ConstituencyID)
);

CREATE TABLE Ballot (
    BallotID INT PRIMARY KEY AUTO_INCREMENT,
    VoterID INT NOT NULL,
    CandidateID INT NOT NULL,
    VoteDate DATETIME NOT NULL,
    Validity ENUM('Valid', 'Spoilt') NOT NULL DEFAULT 'Valid',
    FOREIGN KEY (VoterID) REFERENCES Voter(VoterID),
    FOREIGN KEY (CandidateID) REFERENCES Candidate(CandidateID) ON DELETE CASCADE
);

CREATE TABLE Result (
    ResultID INT PRIMARY KEY AUTO_INCREMENT,
    CandidateID INT NOT NULL UNIQUE,
    TotalVotes INT NOT NULL DEFAULT 0 CHECK (TotalVotes >= 0),
    DeclaredDate DATE,
    FOREIGN KEY (CandidateID) REFERENCES Candidate(CandidateID)
);

-- Task 8: Trigger preventing multiple votes from the same voter
DELIMITER //
CREATE TRIGGER trg_prevent_multiple_voting
BEFORE INSERT ON Ballot
FOR EACH ROW
BEGIN
    DECLARE v_votes INT;
    SELECT COUNT(*) INTO v_votes FROM Ballot WHERE VoterID = NEW.VoterID;
    IF v_votes > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vote rejected: Voter has already cast a ballot.';
    END IF;
END //
DELIMITER ;

-- Task 3: Insert mock data for 3 parties and 2 constituencies
INSERT INTO Constituency (Name, Region, RegisteredVoters) VALUES
('Gasabo Central', 'Kigali City', 120000),
('Huye Urban', 'Southern Province', 85000);

INSERT INTO Party (PartyName, Leader, Symbol, Headquarters) VALUES
('Unity & Progress Party', 'Jean Baptiste', 'Rising Sun', 'Kigali'),
('Green Future Alliance', 'Claire Mukamana', 'Acacia Tree', 'Huye'),
('Citizens Democratic Front', 'Patrick Habimana', 'Open Book', 'Musanze');

INSERT INTO Candidate (PartyID, ConstituencyID, FullName, Manifesto) VALUES
(1, 1, 'Candidate Alice', 'Digital infrastructure and job creation'),
(2, 1, 'Candidate Bob', 'Green urban transit and clean energy'),
(3, 2, 'Candidate Grace', 'Agro-processing and university research');

INSERT INTO Voter (FullName, NationalID, Gender, ConstituencyID, Status) VALUES
('Voter 1', '1199080011111111', 'Female', 1, 'Eligible'),
('Voter 2', '1198880022222222', 'Male', 1, 'Eligible'),
('Voter 3', '1199270033333333', 'Female', 2, 'Eligible');

INSERT INTO Ballot (VoterID, CandidateID, VoteDate, Validity) VALUES
(1, 1, '2026-08-04 08:15:00', 'Valid'),
(2, 1, '2026-08-04 09:05:00', 'Valid'),
(3, 3, '2026-08-04 10:20:00', 'Valid');

INSERT INTO Result (CandidateID, TotalVotes, DeclaredDate) VALUES
(1, 0, NULL), (2, 0, NULL), (3, 0, NULL);

-- Task 4: Retrieve total votes per candidate per constituency
SELECT co.Name AS Constituency, ca.FullName AS CandidateName, p.PartyName, COUNT(b.BallotID) AS ValidVotes
FROM Candidate ca
JOIN Constituency co ON ca.ConstituencyID = co.ConstituencyID
JOIN Party p ON ca.PartyID = p.PartyID
LEFT JOIN Ballot b ON ca.CandidateID = b.CandidateID AND b.Validity = 'Valid'
GROUP BY co.Name, ca.CandidateID, ca.FullName, p.PartyName;

-- Task 5: Update declared results after tally completion
UPDATE Result r
SET r.TotalVotes = (SELECT COUNT(*) FROM Ballot b WHERE b.CandidateID = r.CandidateID AND b.Validity = 'Valid'),
    r.DeclaredDate = CURDATE();

-- Task 6: Identify winning candidate per region
SELECT Region, CandidateName, PartyName, TotalVotes
FROM (
    SELECT co.Region, ca.FullName AS CandidateName, p.PartyName, r.TotalVotes,
           RANK() OVER (PARTITION BY co.Region ORDER BY r.TotalVotes DESC) AS rnk
    FROM Result r
    JOIN Candidate ca ON r.CandidateID = ca.CandidateID
    JOIN Constituency co ON ca.ConstituencyID = co.ConstituencyID
    JOIN Party p ON ca.PartyID = p.PartyID
) ranked
WHERE rnk = 1;

-- Task 7: View summarizing total votes per party
CREATE VIEW vw_TotalVotesPerParty AS
SELECT p.PartyID, p.PartyName, COALESCE(SUM(r.TotalVotes), 0) AS PartyTotalVotes
FROM Party p
LEFT JOIN Candidate ca ON p.PartyID = ca.PartyID
LEFT JOIN Result r ON ca.CandidateID = r.CandidateID
GROUP BY p.PartyID, p.PartyName;
