
# DATABASE SYSTEMS — COMPLETE EXAM STUDY GUIDE

**Programme:** MSc Information Technology  
**Module:** Advanced Database Design and Management  
**Institution:** University of Kigali  
**Lecturer:** Dr. James Rwigema  
**Preparation:** Examination Revision

---

# TABLE OF CONTENTS

1. Introduction to Database Systems
2. File-Based Systems
3. Database Management Systems (DBMS)
4. Database Architecture
5. Data Modelling Concepts
6. Entity Relationship Diagrams (ERD)
7. Relational Model and Database Keys
8. Functional Dependencies
9. Database Normalization
10. Database Languages (SQL)
11. Database Implementation
12. Database Administration
13. Database Security
14. Database Application Development
15. Database Transactions and Recovery
16. Two-Tier and Three-Tier Architecture
17. Systems Analysis and Design
18. Important SQL Syntax Reference
19. Important Comparisons
20. Advanced Database CAT Examination Guide
21. Model Answers to CAT Questions
22. Examination Priorities and Memory Tips

---

# PART 1: INTRODUCTION TO DATABASE SYSTEMS

## 1.1 What is Data?

Data refers to raw facts and figures that have not yet been processed into meaningful information.

Examples:
- Student name: John
- Age: 23
- Marks: 85
- District: Musanze

## 1.2 What is Information?

Information is processed, organized and meaningful data that helps people understand something or make decisions.

Example:

Raw data:
- John: 85
- Mary: 90
- Peter: 70

Information:
- Mary achieved the highest mark.
- The average examination score is 81.67.

**Remember:**
- Data = Raw facts.
- Information = Processed and meaningful data.

## 1.3 What is a Database?

A database is an organized collection of related data that can be easily accessed, managed, retrieved and updated.

Example: A university database stores:
- Students
- Lecturers
- Courses
- Departments
- Enrolments
- Examination results

The information is stored in related tables.

## 1.4 Why Do We Use Databases?

Databases are used because they:

1. Reduce data redundancy: Minimize unnecessary duplication.
2. Reduce data inconsistency: Keep information accurate across the system.
3. Support data sharing: Allow multiple authorized users to access data.
4. Enforce standards: Apply consistent formats and rules.
5. Improve security: Restrict unauthorized access.
6. Maintain integrity: Ensure data remains accurate and valid.
7. Provide data independence: Separate data structures from application programs.
8. Support backup and recovery: Restore data after failures.
9. Support concurrent access: Allow multiple users to work simultaneously.
10. Improve reporting: Retrieve useful information for decision-making.

**Exam point:** Be able to explain at least five advantages of databases.

## 1.5 Characteristics of a Good Database

| Characteristic | Explanation |
|---|---|
| Organized | Data is logically structured. |
| Shared | Multiple authorized users can access data. |
| Persistent | Data remains stored after a program closes. |
| Accurate | Data represents real-world facts correctly. |
| Secure | Unauthorized users cannot access protected information. |
| Consistent | Related data does not contradict itself. |
| Non-redundant | Unnecessary duplication is minimized. |
| Independent | Changes to storage should not unnecessarily affect applications. |
| Accessible | Data can be retrieved when needed. |
| Recoverable | Data can be restored after failure. |
| Flexible | The database can be modified as requirements change. |

---

# PART 2: FILE-BASED SYSTEMS

## 2.1 Definition

A file-based system is a traditional data-processing approach in which individual application programs create, manage and maintain their own data files.

Example:

- HR department maintains employee files.
- Accounts department maintains salary files.
- Production department maintains production files.

The departments may store the same employee information separately.

## 2.2 How File-Based Systems Work

Each department maintains its own files.

There is no central database controlling all information.

When employee information changes, each department may need to update its own copy.

This creates problems.

## 2.3 Advantages of File-Based Systems

1. Relatively inexpensive for small applications.
2. Simple to implement.
3. Does not require a sophisticated DBMS.
4. Can provide fast processing for simple, isolated operations.

## 2.4 Disadvantages of File-Based Systems

| Problem | Explanation |
|---|---|
| Data redundancy | Same information is stored in multiple files. |
| Data inconsistency | Different files may contain different values for the same information. |
| Data isolation | Information is stored separately, making retrieval difficult. |
| Data dependence | File structures are tied to application programs. |
| Poor security | Access control may be weak. |
| Incompatible formats | Different programs may use different file formats. |
| Poor data sharing | Applications cannot easily share information. |
| Program maintenance | Changes to file structures require application modifications. |
| Lack of flexibility | Complex queries and reports are difficult to produce. |

### Data Redundancy vs Data Inconsistency

**Redundancy:** Duplicate copies of the same data exist.

Example: A student's phone number is stored in three different departmental files.

**Inconsistency:** The copies contain different values.

Example:
- HR: 0788000000
- Finance: 0788111111

The same student's phone number is different in the two files.

### Data Dependence

Data dependence occurs when the structure of data files is closely connected to the application program that uses them.

If a field changes from 20 characters to 50 characters, the application may also need modification.

### Data Atomicity

Atomicity means an operation should either be completed entirely or not completed at all.

Example: When transferring money, the money should not be deducted from one account without being credited to the other.

## 2.5 Solution to File-Based Problems

Use a Database Management System.

A DBMS provides centralized data management, integrity, security, backup, recovery and controlled sharing.

---

# PART 3: DATABASE MANAGEMENT SYSTEM (DBMS)

## 3.1 Definition

A Database Management System (DBMS) is software used to create, define, store, manipulate, retrieve and manage databases.

Examples:
- MySQL
- Oracle Database
- Microsoft SQL Server
- PostgreSQL
- Microsoft Access

## 3.2 Main Functions of a DBMS

1. Data definition: Creates tables and database structures.
2. Data manipulation: Inserts, updates and deletes records.
3. Data retrieval: Retrieves required information.
4. Security management: Controls user access.
5. Integrity management: Enforces database rules.
6. Concurrency control: Manages simultaneous transactions.
7. Backup and recovery: Restores data after failure.
8. Redundancy control: Reduces unnecessary duplication.
9. Query optimization: Improves query execution efficiency.
10. Transaction management: Maintains reliable operations.

## 3.3 Components of a Database System

The module notes identify the following major components:

| Component | Function |
|---|---|
| Hardware | Physical computers, servers, storage and networking devices. |
| Software | DBMS, operating system, network software and applications. |
| Data | Facts and records stored in the database. |
| Procedures | Rules and instructions for database operation and maintenance. |
| People | Users, programmers, database administrators and designers. |
| Database access language | Language used to communicate with the database, commonly SQL. |

### Main People in a Database Environment

**1. Data Administrator (DA)**

Responsible for:
- Data policies and standards.
- Organizational data requirements.
- Data models.
- Data governance.
- Data access policies.

**2. Database Administrator (DBA)**

Responsible for:
- Database installation and maintenance.
- User accounts and permissions.
- Database security.
- Backup and recovery.
- Performance monitoring.
- Capacity planning.

**3. Database Designer**

Responsible for:
- Identifying entities and attributes.
- Designing database tables.
- Defining relationships.
- Selecting primary and foreign keys.
- Normalizing the database.

**4. Application Programmer**

Responsible for:
- Developing database applications.
- Writing queries and application code.
- Testing database applications.
- Maintaining application functionality.

**5. End Users**

People who interact with the database.

Two categories:

- Naive users: Use predefined interfaces without needing technical database knowledge.
- Sophisticated users: Understand database structures and can write queries or perform advanced operations.

## 3.4 Advantages of a DBMS

- Reduced data duplication.
- Better data consistency.
- Improved security.
- Easier data sharing.
- Better backup and recovery.
- Data independence.
- Improved data integrity.
- Faster development of data-driven applications.
- Better reporting.

## 3.5 Disadvantages of a DBMS

- High initial cost.
- Complexity.
- Requires trained personnel.
- Hardware and infrastructure costs.
- Training and migration costs.
- Database failures can affect many applications simultaneously.
- Maintenance and administration overhead.

## 3.6 Database Views

A view is a virtual table created from a SELECT query.

It presents data from one or more underlying tables.

A conventional view stores its query definition rather than a separate copy of the result data.

### Example

```sql
CREATE VIEW StudentView AS
SELECT StudentID, FullName, Email
FROM Student;
```

Retrieve data:

```sql
SELECT * FROM StudentView;
```

### Benefits of Views

1. Security: Hide confidential columns.
2. Simplicity: Hide complicated joins.
3. Reusability: Reuse common queries.
4. Reporting: Provide simplified reporting structures.
5. Space: Ordinary views do not store a separate copy of the result set.

### Disadvantages

- Complex views can be slow.
- Not every view supports INSERT, UPDATE or DELETE.
- Changes to underlying tables can affect views.

---

# PART 4: DATABASE ARCHITECTURE

## 4.1 What is Database Architecture?

Database architecture describes how a database system is organized and how users, applications and storage components interact.

Two important architectural concepts are:

1. ANSI-SPARC three-level database architecture.
2. Client-server architecture (one-tier, two-tier and three-tier).

## 4.2 ANSI-SPARC Three-Level Architecture

The purpose is to separate user views, logical database structure and physical storage.

It provides:
- Data independence.
- Security.
- Multiple customized user views.
- Easier database maintenance.

### Level 1: External Level

Also called the View Level.

It describes how individual users see the database.

Example:
- HR sees employee names, addresses and salaries.
- Finance sees employee names and payment details.
- Students see their own examination results.

Each user sees only relevant information.

### Level 2: Conceptual Level

Also called the Logical Level.

It describes the complete logical structure of the database.

It includes:
- Entities.
- Attributes.
- Relationships.
- Constraints.

It does not describe the exact physical storage method.

Example: A university database contains Student, Course, Lecturer and Department entities.

### Level 3: Internal Level

Also called the Physical Level.

It describes how data is physically stored.

It includes:
- Files.
- Indexes.
- Storage structures.
- Record organization.
- Access paths.

### Easy Memory Tip

**External = What users see.**

**Conceptual = What the database contains and how it is related.**

**Internal = How data is physically stored.**

## 4.3 Data Independence

Data independence means changing one database level without requiring unnecessary changes to another level.

Two types:

### Physical Data Independence

Ability to change physical storage without changing the conceptual schema or user applications.

Example:
- Add an index.
- Change file organization.
- Move database storage.

The logical tables remain the same.

### Logical Data Independence

Ability to change the conceptual schema without requiring changes to all external views or applications.

Example:
- Add a new optional attribute to an employee table.
- Add a new entity while preserving existing user views.

**Remember:** Physical independence is generally easier to achieve than logical independence.

## 4.4 Database Dependencies

A dependency exists when one attribute determines another attribute.

Example:

`StudentID → StudentName`

This means that knowing the StudentID determines the student's name.

The left side is the determinant.

The right side is the dependent attribute.

Types of functional dependencies are covered in Part 8.

---

# PART 5: DATA MODELLING CONCEPTS

## 5.1 What is a Data Model?

A data model is a logical representation of database structure, entities, attributes, relationships and constraints.

It explains how information should be organized.

## 5.2 Categories of Data Models

### 1. Hierarchical Model

Data is organized in a tree structure.

- One parent can have many children.
- Each child has only one parent.

Example:

```text
University
   |
 Department
   |
 Student
```

Advantages:
- Simple structure.
- Easy to understand.
- Efficient for predictable hierarchical access.

Disadvantages:
- Difficult to represent many-to-many relationships.
- Rigid structure.
- Navigation can be complex.
- Changes can affect dependent records.

### 2. Network Model

Data is organized as a graph.

A record can have multiple parent records.

Example:

A student can belong to several projects, and a project can contain several students.

Advantages:
- Supports complex relationships.
- More flexible than the hierarchical model.

Disadvantages:
- Complex structure.
- Difficult to maintain.
- Navigation requires understanding relationships.

### 3. Relational Model

Data is stored in related tables consisting of rows and columns.

Example:

Student table:

| StudentID | Name | DepartmentID |
|---|---|---|
| 1 | John | 10 |
| 2 | Mary | 20 |

Department table:

| DepartmentID | DepartmentName |
|---|---|
| 10 | ICT |
| 20 | Business |

The DepartmentID connects the tables.

Advantages:
- Simple and widely used.
- Supports SQL.
- Provides data integrity.
- Supports joins.
- Supports normalization.

### 4. Object-Oriented Model

Data is represented as objects, similar to object-oriented programming.

Objects can contain:
- Attributes.
- Methods.
- Relationships.

It is useful when working with complex object structures.

### 5. Entity-Relationship Model

The ER model represents real-world entities and the relationships between them.

It is commonly used during database design.

---

# PART 6: ENTITY RELATIONSHIP DIAGRAMS (ERD)

## 6.1 What is an ERD?

An Entity Relationship Diagram is a visual representation of entities, their attributes and relationships.

It helps designers understand the data requirements before creating database tables.

## 6.2 Entity

An entity is a real-world object or concept about which data is stored.

Examples:
- Student
- Lecturer
- Course
- Department
- Employee
- Customer
- Product

## 6.3 Entity Set

An entity set is a collection of entities of the same type.

Example:

All students registered at a university form the Student entity set.

## 6.4 Attributes

Attributes are properties that describe an entity.

Example:

Student:
- StudentID
- FullName
- DateOfBirth
- Email
- Phone

### Types of Attributes

| Type | Meaning | Example |
|---|---|---|
| Simple | Cannot be meaningfully divided. | Age |
| Composite | Can be divided into smaller parts. | FullName |
| Single-valued | Has one value per entity. | NationalID |
| Multi-valued | Can have several values. | PhoneNumbers |
| Derived | Calculated from other attributes. | Age from DateOfBirth |

### ERD Symbols (Chen Notation)

| Symbol | Meaning |
|---|---|
| Rectangle | Entity |
| Oval | Attribute |
| Diamond | Relationship |
| Underlined attribute | Primary key |
| Double oval | Multivalued attribute |
| Dashed oval | Derived attribute |
| Double rectangle | Weak entity |
| Double diamond | Identifying relationship |

### Crow's Foot Notation

Common relationship symbols:

- `|` = One
- `O` = Optional / Zero
- Crow's foot = Many

Examples:

- `||` = Exactly one.
- `O|` = Zero or one.
- `|<` = One or many.
- `O<` = Zero or many.

## 6.5 Relationship

A relationship describes an association between entities.

Example:

A student enrols in a course.

Student — Enrols — Course.

## 6.6 Types of Relationships

### One-to-One (1:1)

One record in Entity A relates to at most one record in Entity B, and vice versa.

Example:
- Person → Passport.

Implementation: Put a foreign key in one table and enforce UNIQUE.

```sql
CREATE TABLE Passport (
    PassportID INT PRIMARY KEY AUTO_INCREMENT,
    PersonID INT NOT NULL UNIQUE,
    PassportNumber VARCHAR(30) UNIQUE,
    FOREIGN KEY (PersonID)
        REFERENCES Person(PersonID)
);
```

### One-to-Many (1:N)

One record in Entity A relates to many records in Entity B.

Example:
- Department → Employees.

Implementation: Place the foreign key on the many side.

```sql
CREATE TABLE Employee (
    EmployeeID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100),
    DepartmentID INT,
    FOREIGN KEY (DepartmentID)
        REFERENCES Department(DepartmentID)
);
```

### Many-to-One (N:1)

Many records in Entity A relate to one record in Entity B.

Example:
- Many employees work in one department.

It is the same relationship viewed from the opposite direction.

### Many-to-Many (M:N)

Many records in Entity A relate to many records in Entity B.

Example:
- Students enrol in many courses.
- Each course has many students.

A junction table is required.

```sql
CREATE TABLE StudentCourse (
    StudentID INT,
    CourseID INT,
    EnrolmentDate DATE,
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID)
        REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID)
        REFERENCES Course(CourseID)
);
```

**Important examination rule:** Never implement a relational many-to-many relationship using a simple foreign key on only one of the two original tables. Create a junction table.

## 6.7 Weak Entity

A weak entity cannot be uniquely identified using its own attributes alone.

It depends on an owner entity.

Example:

Employee and EmployeeDependent.

A dependent may be identified by:

`EmployeeID + DependentName`

The EmployeeID is part of the dependent's identifying key.

## 6.8 Aggregation

Aggregation is an ER modelling concept used when a relationship itself needs to participate in another relationship.

Example:

A university assigns a professor to supervise a student's work on a project.

The supervision relationship can be treated as a higher-level object in another relationship.

Do not confuse aggregation with SQL aggregate functions such as SUM and COUNT.

---

# PART 7: RELATIONAL MODEL AND DATABASE KEYS

## 7.1 Relational Model Terms

| Term | Meaning |
|---|---|
| Relation | Table |
| Tuple | Row / Record |
| Attribute | Column |
| Domain | Permitted values for an attribute |
| Degree | Number of columns |
| Cardinality | Number of rows |
| Schema | Structure or definition of a relation |

## 7.2 Primary Key (PK)

A primary key uniquely identifies every row in a table.

Properties:
- Must be unique.
- Cannot be NULL.
- A table has one primary key constraint.
- It can consist of one or multiple columns.

Example:

```sql
CREATE TABLE Student (
    StudentID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100)
);
```

## 7.3 Foreign Key (FK)

A foreign key is a column or group of columns that references a key in another table.

It maintains referential integrity.

Example:

```sql
CREATE TABLE Department (
    DepartmentID INT PRIMARY KEY,
    DepartmentName VARCHAR(100)
);

CREATE TABLE Employee (
    EmployeeID INT PRIMARY KEY,
    FullName VARCHAR(100),
    DepartmentID INT,
    FOREIGN KEY (DepartmentID)
        REFERENCES Department(DepartmentID)
);
```

A DepartmentID in Employee must refer to an existing DepartmentID unless the FK is nullable and the value is NULL.

## 7.4 Candidate Key

A candidate key is a minimal set of attributes that uniquely identifies a row.

Example:

A Student table may have:
- StudentID
- NationalID
- Email

If each is unique and non-null, each could qualify as a candidate key.

One candidate key is selected as the primary key.

## 7.5 Super Key

A super key is any set of attributes that uniquely identifies a row.

It may contain unnecessary attributes.

Example:
- StudentID
- StudentID + StudentName

Both may uniquely identify a student, but StudentID alone is minimal.

## 7.6 Composite Key

A composite key uses two or more columns together to uniquely identify a record.

Example:

```sql
PRIMARY KEY (StudentID, CourseID)
```

## 7.7 Compound Key

In the module notes, a compound key is described as a key formed by combining attributes that individually are not sufficient to uniquely identify a record.

## 7.8 Surrogate Key

A surrogate key is an artificial, system-generated identifier.

Example:

```sql
StudentID INT AUTO_INCREMENT PRIMARY KEY
```

It has no necessary business meaning.

## 7.9 Alternate Key

A candidate key that was not selected as the primary key.

## 7.10 Referential Integrity

Referential integrity ensures that relationships between tables remain valid.

Example:

An employee cannot reference a DepartmentID that does not exist.

### Foreign Key Actions

| Action | Meaning |
|---|---|
| ON DELETE CASCADE | Delete dependent rows when the parent is deleted. |
| ON DELETE RESTRICT | Prevent parent deletion when dependent records exist. |
| ON DELETE SET NULL | Set child FK to NULL when the parent is deleted. |
| ON UPDATE CASCADE | Update child FK when the referenced key changes. |
| ON UPDATE RESTRICT | Prevent referenced key changes when dependent rows exist. |

Use CASCADE carefully. Deleting a customer should not automatically delete important financial or audit history unless that is the intended business rule.

---

# PART 8: FUNCTIONAL DEPENDENCIES

## 8.1 Definition

A functional dependency describes a relationship where one attribute or group of attributes determines another attribute or group.

It is written:

`X → Y`

Meaning: X determines Y.

Example:

`StudentID → StudentName`

Knowing StudentID uniquely determines StudentName.

## 8.2 Determinant and Dependent

For:

`StudentID → StudentName`

- Determinant = StudentID.
- Dependent = StudentName.

## 8.3 Types of Functional Dependencies

### 1. Trivial Functional Dependency

Y is a subset of X.

Example:

`{StudentID, CourseID} → StudentID`

### 2. Non-Trivial Functional Dependency

Y is not a subset of X.

Example:

`StudentID → StudentName`

### 3. Completely Non-Trivial Dependency

The determinant and dependent attributes have no attributes in common.

### 4. Full Functional Dependency

An attribute depends on the entire candidate key, not a proper subset.

Example:

`(StudentID, CourseID) → Grade`

If neither StudentID alone nor CourseID alone determines Grade, Grade is fully dependent on the combined key.

### 5. Partial Dependency

A non-key attribute depends on only part of a composite candidate key.

Example:

Primary key = `(StudentID, CourseID)`

Dependencies:
- StudentID → StudentName
- CourseID → CourseName

StudentName depends only on StudentID, not the entire composite key.

This violates 2NF.

### 6. Transitive Dependency

A non-key attribute depends indirectly on a key through another non-key attribute.

Example:

- StudentID → DepartmentID
- DepartmentID → DepartmentName

Therefore:

StudentID → DepartmentName

This is a transitive dependency.

It violates 3NF when the relevant attributes are non-key attributes.

## 8.4 How to Identify Functional Dependencies in an Exam

1. Identify the candidate key.
2. Determine what each key uniquely identifies.
3. Check whether a non-key attribute depends on the entire key.
4. Check whether part of a composite key determines another attribute.
5. Check whether one non-key attribute determines another non-key attribute.

---

# PART 9: DATABASE NORMALIZATION

## 9.1 Definition

Normalization is the systematic process of organizing database tables to reduce unnecessary duplication and prevent insertion, update and deletion anomalies.

The goal is to improve data consistency and integrity.

## 9.2 Why Normalize a Database?

To:
- Reduce redundancy.
- Improve consistency.
- Prevent anomalies.
- Make relationships clearer.
- Improve database maintenance.

## 9.3 Database Anomalies

There are three main anomalies.

### 1. Insertion Anomaly

Occurs when information cannot be inserted without inserting unrelated information.

Example:

You cannot register a new course unless at least one student enrols in it because course and student information are stored in the same table.

### 2. Update Anomaly

Occurs when the same information must be updated in multiple rows.

Example:

A lecturer's phone number appears in ten rows. Updating only eight creates inconsistent information.

### 3. Deletion Anomaly

Occurs when deleting one record unintentionally removes other useful information.

Example:

Deleting the last student enrolled in a course also removes the only stored information about that course.

**Memory tip:** I-U-D:
- Insertion
- Update
- Deletion

## 9.4 First Normal Form (1NF)

A table is in 1NF when:
1. Every cell contains one atomic value.
2. There are no repeating groups.
3. Each row can be uniquely identified.

Example of a table NOT in 1NF:

| StudentID | Name | PhoneNumbers |
|---|---|---|
| 1 | John | 0781, 0782 |

The PhoneNumbers column contains multiple values.

Convert it into separate rows:

| StudentID | Name | Phone |
|---|---|---|
| 1 | John | 0781 |
| 1 | John | 0782 |

Alternatively, create a separate StudentPhone table.

## 9.5 Second Normal Form (2NF)

A table is in 2NF when:
1. It is already in 1NF.
2. Every non-key attribute is fully functionally dependent on every candidate key.

In simple terms: Remove partial dependencies.

Example:

Unnormalized design:

`StudentCourse(StudentID, CourseID, StudentName, CourseName, Grade)`

Primary key:

`(StudentID, CourseID)`

Dependencies:
- StudentID → StudentName
- CourseID → CourseName
- (StudentID, CourseID) → Grade

StudentName and CourseName depend on only part of the composite key.

Decompose into:

**Student**

`StudentID, StudentName`

**Course**

`CourseID, CourseName`

**StudentCourse**

`StudentID, CourseID, Grade`

Now the non-key attributes depend on the entire key of their respective tables.

## 9.6 Third Normal Form (3NF)

A table is in 3NF when:
1. It is in 2NF.
2. No non-key attribute is transitively dependent on a candidate key.

In simple terms: Remove transitive dependencies.

Example:

`Employee(EmployeeID, DepartmentID, DepartmentName)`

Dependencies:
- EmployeeID → DepartmentID
- DepartmentID → DepartmentName

DepartmentName depends on EmployeeID indirectly through DepartmentID.

Decompose into:

**Employee**

`EmployeeID, DepartmentID`

**Department**

`DepartmentID, DepartmentName`

## 9.7 Boyce-Codd Normal Form (BCNF)

BCNF is a stronger version of 3NF.

A relation is in BCNF when, for every non-trivial functional dependency:

`X → Y`

X must be a super key.

In simple terms:

Every determinant must be a candidate key or super key.

BCNF addresses certain anomalies that can remain in 3NF.

## 9.8 Fourth Normal Form (4NF)

A table is in 4NF when:
- It is in BCNF.
- It contains no non-trivial multivalued dependency unless the determinant is a super key.

Example:

A lecturer can have multiple independent research interests and multiple independent languages.

Storing all combinations in one table causes unnecessary duplication.

Separate:
- LecturerResearchInterest
- LecturerLanguage

## 9.9 Fifth Normal Form (5NF)

A table is in 5NF when it has no non-trivial join dependency that cannot be explained by candidate keys.

It addresses cases where a relation can be decomposed into smaller relations and reconstructed without generating incorrect combinations.

It is mainly relevant to complex database designs.

## 9.10 Summary of Normal Forms

| Normal Form | Main Rule | Removes |
|---|---|---|
| 1NF | Atomic values; no repeating groups. | Multivalued fields. |
| 2NF | 1NF + no partial dependency. | Partial dependencies. |
| 3NF | 2NF + no transitive non-key dependency. | Transitive dependencies. |
| BCNF | Every determinant is a super key. | Certain remaining FD anomalies. |
| 4NF | No problematic multivalued dependencies. | Independent multivalued facts. |
| 5NF | No problematic join dependencies. | Join-related redundancy. |

### Normalization Memory Trick

- 1NF: One value per cell.
- 2NF: Whole key.
- 3NF: Nothing but the key.
- BCNF: Every determinant is a super key.
- 4NF: No independent multivalued dependencies.
- 5NF: No problematic join dependencies.

---

# PART 10: DATABASE LANGUAGES (SQL)

## 10.1 What is SQL?

SQL stands for Structured Query Language.

It is used to create, retrieve, manipulate and control data in relational databases.

## 10.2 Four Main SQL Language Categories

| Language | Full Name | Purpose | Commands |
|---|---|---|---|
| DDL | Data Definition Language | Defines database structures. | CREATE, ALTER, DROP, TRUNCATE |
| DML | Data Manipulation Language | Modifies data. | INSERT, UPDATE, DELETE |
| DQL | Data Query Language | Retrieves data. | SELECT |
| DCL | Data Control Language | Controls permissions. | GRANT, REVOKE |
| TCL | Transaction Control Language | Controls transactions. | COMMIT, ROLLBACK, SAVEPOINT |

Some textbooks classify SELECT under DML rather than treating DQL separately. For examination purposes, explain the distinction and use the classification taught in your module where required.

## 10.3 DDL — Data Definition Language

DDL creates or changes database objects.

### CREATE DATABASE

```sql
CREATE DATABASE UniversityDB;
```

### USE DATABASE

```sql
USE UniversityDB;
```

### CREATE TABLE

```sql
CREATE TABLE Student (
    StudentID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Age INT CHECK (Age >= 16),
    Status VARCHAR(20) DEFAULT 'Active'
);
```

### ALTER TABLE

Add a column:

```sql
ALTER TABLE Student
ADD Phone VARCHAR(20);
```

Modify a column:

```sql
ALTER TABLE Student
MODIFY FullName VARCHAR(150) NOT NULL;
```

Drop a column:

```sql
ALTER TABLE Student
DROP COLUMN Phone;
```

Add a foreign key:

```sql
ALTER TABLE Student
ADD DepartmentID INT;
```

```sql
ALTER TABLE Student
ADD CONSTRAINT fk_student_department
FOREIGN KEY (DepartmentID)
REFERENCES Department(DepartmentID);
```

### DROP TABLE

```sql
DROP TABLE Student;
```

Removes the table structure and its data.

### TRUNCATE TABLE

```sql
TRUNCATE TABLE Student;
```

Removes all rows while retaining the table structure.

## 10.4 DML — Data Manipulation Language

### INSERT

```sql
INSERT INTO Student
(FullName, Email, Age)
VALUES
('John Doe', 'john@example.com', 23);
```

Insert multiple records:

```sql
INSERT INTO Student (FullName, Age)
VALUES
('Mary', 22),
('Peter', 24),
('Alice', 21);
```

### UPDATE

```sql
UPDATE Student
SET Age = 25
WHERE StudentID = 1;
```

**Warning:** Without WHERE, every row may be updated.

### DELETE

```sql
DELETE FROM Student
WHERE StudentID = 1;
```

**Warning:** Without WHERE, all rows may be deleted.

## 10.5 DQL — SELECT

Retrieve all records:

```sql
SELECT * FROM Student;
```

Retrieve selected columns:

```sql
SELECT FullName, Email
FROM Student;
```

Use WHERE:

```sql
SELECT *
FROM Student
WHERE Age >= 20;
```

Use DISTINCT:

```sql
SELECT DISTINCT DepartmentID
FROM Student;
```

Use BETWEEN:

```sql
SELECT *
FROM Student
WHERE Age BETWEEN 20 AND 25;
```

Use IN:

```sql
SELECT *
FROM Student
WHERE DepartmentID IN (1, 2, 3);
```

Use LIKE:

```sql
SELECT *
FROM Student
WHERE FullName LIKE 'J%';
```

Wildcards:
- `%` = Zero or more characters.
- `_` = Exactly one character.

Examples:
- `'J%'` starts with J.
- `'%son'` ends with son.
- `'%an%'` contains an.
- `'J_hn'` matches a five-character name with J, any character, hn.

Use IS NULL:

```sql
SELECT *
FROM Student
WHERE Email IS NULL;
```

Do not write `Email = NULL`.

## 10.6 ORDER BY

Ascending:

```sql
SELECT *
FROM Student
ORDER BY FullName ASC;
```

Descending:

```sql
SELECT *
FROM Student
ORDER BY Age DESC;
```

## 10.7 Aggregate Functions

| Function | Purpose |
|---|---|
| COUNT() | Counts rows or non-NULL values. |
| SUM() | Calculates total. |
| AVG() | Calculates average. |
| MIN() | Finds minimum. |
| MAX() | Finds maximum. |

Examples:

```sql
SELECT COUNT(*) AS TotalStudents
FROM Student;
```

```sql
SELECT AVG(Age) AS AverageAge
FROM Student;
```

```sql
SELECT MAX(Age) AS OldestStudent
FROM Student;
```

## 10.8 GROUP BY

GROUP BY groups records with the same value.

Example: Number of students per department.

```sql
SELECT DepartmentID, COUNT(*) AS TotalStudents
FROM Student
GROUP BY DepartmentID;
```

## 10.9 HAVING

HAVING filters groups after aggregation.

Example: Departments with more than five students.

```sql
SELECT DepartmentID, COUNT(*) AS TotalStudents
FROM Student
GROUP BY DepartmentID
HAVING COUNT(*) > 5;
```

**Difference:**
- WHERE filters rows before grouping.
- HAVING filters groups after grouping.

## 10.10 SQL JOINs

JOIN combines records from related tables.

Assume:

Student(StudentID, FullName, DepartmentID)

Department(DepartmentID, DepartmentName)

### INNER JOIN

Returns matching records in both tables.

```sql
SELECT s.FullName, d.DepartmentName
FROM Student s
INNER JOIN Department d
ON s.DepartmentID = d.DepartmentID;
```

### LEFT JOIN

Returns all records from the left table and matching records from the right table.

```sql
SELECT s.FullName, d.DepartmentName
FROM Student s
LEFT JOIN Department d
ON s.DepartmentID = d.DepartmentID;
```

Students without a matching department are still returned.

### RIGHT JOIN

Returns all records from the right table and matching records from the left table.

```sql
SELECT s.FullName, d.DepartmentName
FROM Student s
RIGHT JOIN Department d
ON s.DepartmentID = d.DepartmentID;
```

Departments without students are still returned.

### CROSS JOIN

Returns every possible combination of rows.

```sql
SELECT s.FullName, d.DepartmentName
FROM Student s
CROSS JOIN Department d;
```

### SELF JOIN

A table is joined to itself.

Example: Employees and their managers.

```sql
SELECT
    e.FullName AS Employee,
    m.FullName AS Manager
FROM Employee e
LEFT JOIN Employee m
ON e.ManagerID = m.EmployeeID;
```

## 10.11 Subqueries

A subquery is a query nested inside another SQL query.

Example: Find students older than the average age.

```sql
SELECT *
FROM Student
WHERE Age > (
    SELECT AVG(Age)
    FROM Student
);
```

Example: Find students enrolled in a particular department.

```sql
SELECT *
FROM Student
WHERE DepartmentID IN (
    SELECT DepartmentID
    FROM Department
    WHERE DepartmentName = 'ICT'
);
```

## 10.12 EXISTS

EXISTS checks whether a subquery returns at least one row.

```sql
SELECT *
FROM Department d
WHERE EXISTS (
    SELECT 1
    FROM Student s
    WHERE s.DepartmentID = d.DepartmentID
);
```

## 10.13 UNION

Combines the results of two SELECT statements.

```sql
SELECT FullName FROM Student
UNION
SELECT FullName FROM Lecturer;
```

UNION removes duplicate rows.

UNION ALL retains duplicates.

Both SELECT statements must have compatible numbers and types of columns.

## 10.14 CASE Statement

```sql
SELECT
    FullName,
    Age,
    CASE
        WHEN Age >= 25 THEN 'Senior'
        WHEN Age >= 18 THEN 'Adult'
        ELSE 'Minor'
    END AS AgeCategory
FROM Student;
```

---

# PART 11: DATABASE IMPLEMENTATION

## 11.1 What is Database Implementation?

Database implementation is the process of converting a logical database design into a working database.

It includes:
- Creating databases.
- Creating tables.
- Defining columns and data types.
- Defining primary keys.
- Defining foreign keys.
- Applying constraints.
- Creating views.
- Creating triggers and procedures.

## 11.2 Data Types in MySQL

| Data Type | Purpose | Example |
|---|---|---|
| INT | Whole numbers. | 100 |
| BIGINT | Large whole numbers. | 9000000000 |
| DECIMAL(10,2) | Exact monetary values. | 1500.50 |
| FLOAT | Approximate floating-point numbers. | 12.5 |
| DOUBLE | Larger approximate floating-point numbers. | 12345.678 |
| VARCHAR(100) | Variable-length text. | John |
| CHAR(10) | Fixed-length text. | ABC123 |
| TEXT | Long text. | Description |
| DATE | Date only. | 2026-12-12 |
| TIME | Time only. | 09:30:00 |
| DATETIME | Date and time. | 2026-12-12 09:30:00 |
| TIMESTAMP | Timestamp value. | Current timestamp |
| BOOLEAN | Logical value (MySQL alias for TINYINT). | TRUE |

### Choosing Data Types

- Names: VARCHAR.
- Descriptions: TEXT.
- Money: DECIMAL, not FLOAT.
- Dates: DATE.
- Date and time: DATETIME.
- Identifiers: INT or BIGINT.

## 11.3 Constraints

Constraints enforce rules on table data.

### PRIMARY KEY

```sql
StudentID INT PRIMARY KEY
```

### FOREIGN KEY

```sql
FOREIGN KEY (DepartmentID)
REFERENCES Department(DepartmentID)
```

### NOT NULL

```sql
FullName VARCHAR(100) NOT NULL
```

### UNIQUE

```sql
Email VARCHAR(100) UNIQUE
```

### DEFAULT

```sql
Status VARCHAR(20) DEFAULT 'Active'
```

### CHECK

```sql
Age INT CHECK (Age >= 18)
```

### AUTO_INCREMENT

```sql
StudentID INT AUTO_INCREMENT PRIMARY KEY
```

**Important:** In MySQL, CHECK constraints are enforced in modern MySQL versions from 8.0.16 onwards.

## 11.4 Creating Related Tables in the Correct Order

Create parent tables first.

Example:

```sql
CREATE DATABASE UniversityDB;
USE UniversityDB;

CREATE TABLE Department (
    DepartmentID INT AUTO_INCREMENT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL
);

CREATE TABLE Student (
    StudentID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    DepartmentID INT,
    FOREIGN KEY (DepartmentID)
        REFERENCES Department(DepartmentID)
);
```

Department must exist before Student because Student references it.

## 11.5 Views

```sql
CREATE OR REPLACE VIEW DepartmentStudentCount AS
SELECT
    d.DepartmentName,
    COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s
ON d.DepartmentID = s.DepartmentID
GROUP BY d.DepartmentID, d.DepartmentName;
```

Use:

```sql
SELECT * FROM DepartmentStudentCount;
```

## 11.6 Stored Procedures

A stored procedure is a reusable group of SQL statements stored in the database.

Example:

```sql
DELIMITER //

CREATE PROCEDURE GetStudents()
BEGIN
    SELECT * FROM Student;
END //

DELIMITER ;
```

Execute:

```sql
CALL GetStudents();
```

Procedure with a parameter:

```sql
DELIMITER //

CREATE PROCEDURE GetStudentByID(IN p_ID INT)
BEGIN
    SELECT *
    FROM Student
    WHERE StudentID = p_ID;
END //

DELIMITER ;
```

Execute:

```sql
CALL GetStudentByID(1);
```

Parameter modes:
- IN: Receives a value.
- OUT: Returns a value.
- INOUT: Receives and returns a value.

## 11.7 Triggers

A trigger is a database program that automatically executes when a specified event occurs on a table.

Common events:
- BEFORE INSERT
- AFTER INSERT
- BEFORE UPDATE
- AFTER UPDATE
- BEFORE DELETE
- AFTER DELETE

Example: Prevent a negative payment.

```sql
DELIMITER //

CREATE TRIGGER CheckPayment
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    IF NEW.Amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment must be greater than zero';
    END IF;
END //

DELIMITER ;
```

Important trigger keywords:

- NEW.column: New value being inserted or updated.
- OLD.column: Existing value before an update or deletion.
- SIGNAL: Raises an error.
- FOR EACH ROW: Trigger executes for each affected row.

Example: Audit an inserted payment.

```sql
CREATE TABLE PaymentLog (
    LogID INT AUTO_INCREMENT PRIMARY KEY,
    PaymentID INT,
    ActionDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

```sql
DELIMITER //

CREATE TRIGGER LogPayment
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    INSERT INTO PaymentLog(PaymentID)
    VALUES (NEW.PaymentID);
END //

DELIMITER ;
```

## 11.8 Cursors

A cursor processes query results one row at a time.

It is useful when procedural logic must be applied individually to records.

Typical cursor steps:
1. Declare the cursor.
2. Declare a NOT FOUND handler.
3. Open the cursor.
4. Fetch rows.
5. Process each row.
6. Close the cursor.

Example:

```sql
DELIMITER //

CREATE PROCEDURE ProcessStudents()
BEGIN
    DECLARE finished INT DEFAULT 0;
    DECLARE v_name VARCHAR(100);

    DECLARE student_cursor CURSOR FOR
        SELECT FullName FROM Student;

    DECLARE CONTINUE HANDLER
    FOR NOT FOUND SET finished = 1;

    OPEN student_cursor;

    read_loop: LOOP
        FETCH student_cursor INTO v_name;

        IF finished = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT v_name;
    END LOOP;

    CLOSE student_cursor;
END //

DELIMITER ;
```

A cursor is generally less efficient than a set-based SQL query when the task can be accomplished using ordinary SQL.

## 11.9 Indexes

An index is a data structure that improves the speed of retrieving records.

Example:

```sql
CREATE INDEX idx_student_name
ON Student(FullName);
```

Benefits:
- Faster searches.
- Faster joins in suitable cases.
- Improved sorting and filtering.

Disadvantages:
- Requires additional storage.
- Slows some INSERT, UPDATE and DELETE operations because indexes must be maintained.

## 11.10 Sequences

A sequence generates a series of unique numeric values.

MySQL commonly uses AUTO_INCREMENT for automatically generated numeric identifiers.

```sql
StudentID INT AUTO_INCREMENT PRIMARY KEY
```

Do not confuse MySQL AUTO_INCREMENT with Oracle's CREATE SEQUENCE syntax.

---

# PART 12: DATABASE ADMINISTRATION

## 12.1 Definition

Database administration is the process of managing, securing, maintaining and monitoring a database system.

## 12.2 Main DBA Responsibilities

1. Install and configure database software.
2. Create and manage user accounts.
3. Grant and revoke privileges.
4. Monitor performance.
5. Perform backups.
6. Restore databases.
7. Maintain database security.
8. Manage storage.
9. Monitor database availability.
10. Plan future capacity.

## 12.3 Creating a User

Example:

```sql
CREATE USER 'student_user'@'localhost'
IDENTIFIED BY 'StrongPassword123!';
```

## 12.4 GRANT

GRANT provides permissions.

```sql
GRANT SELECT, INSERT
ON UniversityDB.*
TO 'student_user'@'localhost';
```

## 12.5 REVOKE

REVOKE removes permissions.

```sql
REVOKE INSERT
ON UniversityDB.*
FROM 'student_user'@'localhost';
```

## 12.6 Backup

A logical backup can be performed using:

```bash
mysqldump -u root -p UniversityDB > university_backup.sql
```

## 12.7 Restore

```bash
mysql -u root -p UniversityDB < university_backup.sql
```

These commands are executed in a system terminal, not as ordinary SQL statements inside a MySQL query editor.

---

# PART 13: DATABASE SECURITY

## 13.1 Definition

Database security refers to policies, procedures and technologies used to protect databases from unauthorized access, modification, disclosure, destruction and misuse.

## 13.2 Main Security Objectives: CIA Triad

### 1. Confidentiality

Only authorized people can access information.

Example: Students cannot access another student's private records.

### 2. Integrity

Data must remain accurate and must not be modified without authorization.

Example: A student cannot change their examination marks.

### 3. Availability

Authorized users should access data when required.

Example: A university registration system should remain available during registration.

Memory tip: CIA = Confidentiality, Integrity, Availability.

## 13.3 Database Security Measures

### Authentication

Verifies user identity.

Examples:
- Username and password.
- Multi-factor authentication.
- Digital certificates.

### Authorization

Determines what an authenticated user can do.

Example:
- Lecturer can enter marks.
- Student can view marks.
- DBA can administer the database.

### Encryption

Converts readable information into an unreadable form using cryptographic algorithms and keys.

Two important types:

**Encryption at rest:** Protects stored database files, disks and backups.

**Encryption in transit:** Protects information moving between client and server, commonly using TLS.

### Auditing

Records database activities.

Example:
- Who accessed a table?
- Who changed a record?
- When did the operation occur?

### Access Control

Restricts access based on permissions and roles.

### Backup and Recovery

Protects against data loss and helps restore database availability.

## 13.4 Types of Firewalls

A firewall controls network traffic according to predefined security rules.

### 1. Packet-Filtering Firewall

Examines network packets using:
- Source IP address.
- Destination IP address.
- Port number.
- Protocol.

It permits or blocks traffic according to rules.

### 2. Stateful Inspection Firewall

Tracks the state of network connections.

It can determine whether a packet belongs to an established connection.

### 3. Application-Level Firewall / Proxy Firewall

Acts as an intermediary between clients and services.

It can inspect application-level traffic such as HTTP requests.

### 4. Next-Generation Firewall (NGFW)

Provides more advanced inspection and security capabilities, such as:
- Application awareness.
- Intrusion prevention.
- Deep packet inspection.
- Threat detection.

### 5. Web Application Firewall (WAF)

Protects web applications by inspecting HTTP and HTTPS traffic.

It can help block:
- SQL injection.
- Cross-site scripting.
- Malicious HTTP requests.

### Simple Illustration

```text
Internet
   |
   v
Firewall
   |
   v
Application Server
   |
   v
Database Server
```

A WAF is commonly placed in front of the web application, while network firewalls can control traffic between network zones.

**Important:** A firewall is not a replacement for database authentication, authorization, encryption or secure coding.

## 13.5 SQL Injection

SQL injection occurs when an attacker manipulates application input to change the meaning of a SQL query.

Example of unsafe code:

```sql
SELECT *
FROM Users
WHERE Username = 'input'
AND Password = 'input';
```

If user input is concatenated directly into SQL, an attacker may inject SQL instructions.

Prevention:
- Prepared statements.
- Parameterized queries.
- Input validation.
- Least-privilege database accounts.
- Secure error handling.

---

# PART 14: DATABASE APPLICATION DEVELOPMENT

Database application development connects a database to a user-facing application.

It includes:
1. Database connectivity.
2. Forms.
3. Reports.
4. Menus.
5. Application security.
6. Testing.
7. Packaging and deployment.

## 14.1 Database Connectivity

An application communicates with a DBMS using connectivity technologies such as:
- JDBC for Java.
- ODBC for supported programming environments.
- Database-specific drivers.
- Application framework database libraries.

## 14.2 Forms

Forms allow users to:
- Enter information.
- Update records.
- Search records.
- Submit information.

## 14.3 Reports

Reports present information in a structured format.

Examples:
- Monthly sales report.
- Student performance report.
- Employee payroll report.

## 14.4 Application Security

Protect the application through:
- Authentication.
- Authorization.
- Input validation.
- Parameterized queries.
- Secure sessions.
- Encrypted communication.

---

# PART 15: DATABASE TRANSACTIONS AND RECOVERY

## 15.1 Transaction

A transaction is a logical unit of database work consisting of one or more operations.

Example: Money transfer.

1. Deduct money from Account A.
2. Add money to Account B.

Both operations must succeed together.

## 15.2 ACID Properties

### A — Atomicity

All operations succeed, or none do.

### C — Consistency

A transaction moves the database from one valid state to another valid state.

### I — Isolation

Concurrent transactions should not interfere in a way that violates correctness.

### D — Durability

Once committed, changes survive system failure, subject to the database's durability configuration.

Memory trick:

- A = All or nothing.
- C = Correct state.
- I = Independent execution.
- D = Data survives commit.

## 15.3 TCL Commands

### START TRANSACTION

```sql
START TRANSACTION;
```

### COMMIT

Saves the transaction permanently.

```sql
COMMIT;
```

### ROLLBACK

Undoes uncommitted transactional changes.

```sql
ROLLBACK;
```

### SAVEPOINT

Creates a point to which a transaction can roll back.

```sql
START TRANSACTION;

UPDATE Account
SET Balance = Balance - 100
WHERE AccountID = 1;

SAVEPOINT AfterDebit;

UPDATE Account
SET Balance = Balance + 100
WHERE AccountID = 2;

COMMIT;
```

Rollback to savepoint:

```sql
ROLLBACK TO SAVEPOINT AfterDebit;
```

## 15.4 Transaction Example: Bank Transfer

```sql
START TRANSACTION;

UPDATE Account
SET Balance = Balance - 500
WHERE AccountID = 1
AND Balance >= 500;

UPDATE Account
SET Balance = Balance + 500
WHERE AccountID = 2;

COMMIT;
```

In a real application, verify that the debit and credit affected the expected number of rows. Roll back if either operation fails. Locking and transaction isolation should also be considered.

## 15.5 Concurrency Control

Concurrency control manages multiple transactions executing simultaneously.

It prevents problems such as:
- Lost updates.
- Dirty reads.
- Non-repeatable reads.
- Phantom reads.

### Lost Update

Two transactions read the same value and overwrite each other's changes.

### Dirty Read

A transaction reads data changed by another transaction that has not yet committed.

### Non-Repeatable Read

The same row returns different values when read twice within one transaction because another transaction committed an update.

### Phantom Read

Repeating a query returns additional or missing rows because another transaction inserted or deleted matching records.

## 15.6 Database Recovery

Recovery restores a database to a consistent state after failure.

Common mechanisms:
- Transaction logs.
- Checkpoints.
- Backups.
- Redo operations.
- Undo operations.

**Redo:** Reapply committed changes where necessary.

**Undo:** Reverse incomplete or uncommitted changes.

The CAT specifically emphasizes transaction isolation and crash recovery. Understand how logs help restore consistency after failure.

---

# PART 16: TWO-TIER AND THREE-TIER ARCHITECTURE

## 16.1 One-Tier Architecture

All components run on the same machine.

Example:
- User interface.
- Application logic.
- Database.

This is common in local or standalone systems.

## 16.2 Two-Tier Architecture

A two-tier system contains:

1. Client.
2. Database server.

The client communicates directly with the database server.

```text
+------------------------+
|     CLIENT TIER        |
| User Interface         |
| Application Logic      |
+------------------------+
            |
            | SQL / Database Driver
            v
+------------------------+
|    DATABASE SERVER     |
| DBMS                   |
| Database               |
+------------------------+
```

Advantages:
- Simple architecture.
- Easy to develop for small applications.
- Direct communication with database.

Disadvantages:
- Limited scalability.
- Database may be exposed to many clients.
- Business logic may be duplicated across clients.
- Difficult to maintain large applications.

## 16.3 Three-Tier Architecture

A three-tier system separates the application into:

1. Presentation tier.
2. Application / business logic tier.
3. Data tier.

```text
+--------------------------+
| PRESENTATION TIER        |
| Web Browser / Mobile App |
+--------------------------+
             |
             v
+--------------------------+
| APPLICATION TIER         |
| Business Logic           |
| Validation               |
| Authentication           |
| API                      |
+--------------------------+
             |
             v
+--------------------------+
| DATA TIER                |
| DBMS                     |
| Database                 |
+--------------------------+
```

### Presentation Tier

Displays information and receives user input.

Example: A student registration web page.

### Application Tier

Processes business rules.

Example:
- Validates registration.
- Checks prerequisites.
- Calculates fees.
- Verifies permissions.

### Data Tier

Stores and retrieves information.

Example: MySQL database.

### Advantages

- Better scalability.
- Better security boundaries.
- Easier maintenance.
- Separation of concerns.
- Reusable application logic.
- Better support for multiple clients.

### Disadvantages

- More complex deployment.
- Additional infrastructure.
- More components to monitor.

**Exam tip:** If asked to illustrate information flow, draw arrows in both directions:

Client → Application Server → Database Server.

Database Server → Application Server → Client.

---

# PART 17: SYSTEMS ANALYSIS AND DESIGN

The later portion of the uploaded module slides also covers systems analysis and design.

## 17.1 Definition

Systems analysis and design is a structured process used to understand organizational problems and develop or improve information systems.

The objective is to improve organizational efficiency through appropriate technology and procedures.

## 17.2 What is a System?

A system is an interrelated set of components or procedures working together to achieve a common purpose.

The nine characteristics listed in the slides are:

1. Components.
2. Interrelated components.
3. Boundary.
4. Purpose.
5. Environment.
6. Interfaces.
7. Constraints.
8. Input.
9. Output.

## 17.3 Important System Concepts

**Decomposition:** Breaking a complex system into smaller, manageable subsystems.

**Modularity:** Dividing a system into relatively independent modules.

**Coupling:** The degree of dependency between modules. Lower coupling is generally preferred.

**Cohesion:** How strongly the elements of a module relate to its single responsibility. Higher cohesion is generally preferred.

## 17.4 Data and Processes

Three important components:

- Data: Raw facts.
- Data flows: Movement of data between system components.
- Processing logic: Rules and operations that transform data.

## 17.5 Process-Oriented vs Data-Oriented Approach

| Process-Oriented | Data-Oriented |
|---|---|
| Focuses on data movement and transformation. | Focuses on data structure and relationships. |
| Uses process diagrams and DFDs. | Uses data models and ERDs. |
| Tracks data through processes. | Defines the organization's data requirements. |
| Data may be tied to individual applications. | Encourages application-independent data design. |

## 17.6 Data Flow Diagram (DFD)

A DFD illustrates how data moves through an information system.

Main elements:

1. External entity: Source or destination of data.
2. Process: Transforms input into output.
3. Data flow: Shows movement of data.
4. Data store: Stores data.

Example:

```text
Customer
   |
   | Order Details
   v
[Process Order]
   |
   | Validated Order
   v
|| Orders Database ||
   |
   | Order Confirmation
   v
Customer
```

DFD focuses on the movement and processing of information, not the detailed physical database schema.

## 17.7 Three Types of Data Models

### Conceptual Data Model

High-level representation.

Includes:
- Main entities.
- Relationships.

Does not normally include:
- Detailed attributes.
- Primary keys.
- Foreign keys.
- Physical data types.

### Logical Data Model

Detailed logical representation.

Includes:
- Entities.
- Attributes.
- Relationships.
- Primary keys.
- Foreign keys.
- Normalization.

It is independent of a particular DBMS implementation.

### Physical Data Model

Implementation-level representation.

Includes:
- Table names.
- Column names.
- Data types.
- Constraints.
- Primary keys.
- Foreign keys.
- Indexes.
- Physical implementation details.

### Comparison

| Feature | Conceptual | Logical | Physical |
|---|---|---|---|
| Entities | Yes | Yes | Tables |
| Relationships | Yes | Yes | Foreign keys |
| Attributes | Usually no | Yes | Columns |
| Primary keys | No | Yes | Yes |
| Foreign keys | No | Yes | Yes |
| Data types | No | Usually DBMS-independent | Yes |
| Indexes | No | Usually no | Yes |

Memory tip:

- Conceptual = What exists?
- Logical = How is it related?
- Physical = How is it implemented?

## 17.8 Systems Development Life Cycle (SDLC)

The slides present a seven-stage SDLC:

1. Planning.
2. Requirements.
3. Design.
4. Development.
5. Testing.
6. Deployment.
7. Maintenance.

The slides also present a four-phase grouping:

1. Planning and Selection.
2. Analysis.
3. Design.
4. Implementation and Operation.

Both descriptions are compatible: the seven-stage view gives more detailed steps.

### Phase 1: Planning and Selection

- Identify the problem.
- Determine system objectives.
- Define scope.
- Evaluate feasibility.
- Estimate resources.

### Phase 2: Analysis

- Study the existing system.
- Gather user requirements.
- Identify weaknesses.
- Develop alternatives.

### Phase 3: Design

- Design the database.
- Design system architecture.
- Design interfaces.
- Define technical specifications.

### Phase 4: Implementation and Operation

- Install software and hardware.
- Develop and deploy applications.
- Train users.
- Prepare documentation.
- Maintain the system.

## 17.9 Alternative Development Approaches

### Prototyping

Building a simplified working version of a system to clarify requirements.

Advantages:
- Users participate in design.
- Requirements become clearer.
- Feedback is obtained early.

### Rapid Application Development (RAD)

Uses rapid development and prototyping to deliver applications faster.

### Joint Application Design (JAD)

A structured approach where users, managers and analysts work together to define system requirements.

## 17.10 Types of Information Systems

| System | Purpose |
|---|---|
| TPS | Processes routine business transactions. |
| MIS | Produces useful management information. |
| DSS | Supports complex decision-making. |
| Expert System | Uses expert knowledge to recommend or make decisions. |

Examples:

- TPS: Processing university fee payments.
- MIS: Monthly financial performance report.
- DSS: Comparing alternative investment decisions.
- Expert System: Medical diagnostic decision support.

---

# PART 18: IMPORTANT SQL SYNTAX REFERENCE

## 18.1 Complete Database Creation Example

```sql
CREATE DATABASE UniversityDB;

USE UniversityDB;

CREATE TABLE Department (
    DepartmentID INT AUTO_INCREMENT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Student (
    StudentID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Age INT CHECK (Age >= 16),
    DepartmentID INT,
    Status VARCHAR(20) DEFAULT 'Active',

    CONSTRAINT fk_student_department
    FOREIGN KEY (DepartmentID)
    REFERENCES Department(DepartmentID)
    ON UPDATE CASCADE
    ON DELETE SET NULL
);

INSERT INTO Department (DepartmentName)
VALUES
('ICT'),
('Business');

INSERT INTO Student
(FullName, Email, Age, DepartmentID)
VALUES
('John', 'john@example.com', 23, 1),
('Mary', 'mary@example.com', 22, 2);

SELECT
    s.StudentID,
    s.FullName,
    d.DepartmentName
FROM Student s
LEFT JOIN Department d
ON s.DepartmentID = d.DepartmentID;
```

## 18.2 Important SQL Query Patterns

### Total Records

```sql
SELECT COUNT(*) AS Total
FROM Student;
```

### Total Amount

```sql
SELECT SUM(Amount) AS TotalAmount
FROM Payment;
```

### Average Amount

```sql
SELECT AVG(Amount) AS AverageAmount
FROM Payment;
```

### Highest Amount

```sql
SELECT MAX(Amount) AS HighestAmount
FROM Payment;
```

### Lowest Amount

```sql
SELECT MIN(Amount) AS LowestAmount
FROM Payment;
```

### Group Records

```sql
SELECT DepartmentID, COUNT(*) AS TotalStudents
FROM Student
GROUP BY DepartmentID;
```

### Filter Groups

```sql
SELECT DepartmentID, COUNT(*) AS TotalStudents
FROM Student
GROUP BY DepartmentID
HAVING COUNT(*) >= 5;
```

### Sort Records

```sql
SELECT *
FROM Student
ORDER BY FullName ASC;
```

### Join Three Tables

```sql
SELECT
    s.FullName,
    e.EnrolmentDate,
    c.CourseName
FROM Student s
JOIN Enrolment e
    ON s.StudentID = e.StudentID
JOIN Course c
    ON e.CourseID = c.CourseID;
```

### Find Duplicate Values

```sql
SELECT Email, COUNT(*) AS Occurrences
FROM Student
GROUP BY Email
HAVING COUNT(*) > 1;
```

### Find Records Without Matching Child Rows

```sql
SELECT d.*
FROM Department d
LEFT JOIN Student s
    ON d.DepartmentID = s.DepartmentID
WHERE s.StudentID IS NULL;
```

### Monthly Revenue

```sql
SELECT
    DATE_FORMAT(PaymentDate, '%Y-%m') AS PaymentMonth,
    SUM(Amount) AS TotalRevenue
FROM Payment
GROUP BY DATE_FORMAT(PaymentDate, '%Y-%m')
ORDER BY PaymentMonth;
```

### Top Three Records

```sql
SELECT *
FROM Student
ORDER BY Age DESC
LIMIT 3;
```

---

# PART 19: IMPORTANT COMPARISONS

## 19.1 PRIMARY KEY vs FOREIGN KEY

| Primary Key | Foreign Key |
|---|---|
| Uniquely identifies a row. | References a key in another table. |
| Cannot contain NULL. | May contain NULL if permitted. |
| Must be unique. | May contain repeated values. |
| Enforces entity integrity. | Enforces referential integrity. |
| One primary key constraint per table. | Multiple foreign keys can exist in a table. |

## 19.2 DELETE vs TRUNCATE vs DROP

| DELETE | TRUNCATE | DROP |
|---|---|---|
| Removes selected rows. | Removes all rows. | Removes the entire table. |
| Supports WHERE. | Does not support WHERE. | No WHERE. |
| Table remains. | Table remains. | Table is removed. |
| DML statement. | DDL statement in MySQL. | DDL statement. |
| Can delete selected records. | Empties the table. | Deletes structure and data. |
| InnoDB DELETE can be rolled back in a transaction. | MySQL TRUNCATE causes an implicit commit. | MySQL DROP causes an implicit commit. |

Examples:

```sql
DELETE FROM Student
WHERE StudentID = 1;
```

```sql
TRUNCATE TABLE Student;
```

```sql
DROP TABLE Student;
```

**Memory tip:**
- DELETE = Remove rows.
- TRUNCATE = Empty table.
- DROP = Remove table.

## 19.3 WHERE vs HAVING

| WHERE | HAVING |
|---|---|
| Filters individual rows. | Filters groups. |
| Used before GROUP BY. | Used after GROUP BY. |
| Normally does not directly filter aggregate results. | Commonly filters aggregate results. |

## 19.4 UNION vs JOIN

| UNION | JOIN |
|---|---|
| Combines rows vertically. | Combines columns horizontally. |
| SELECT statements must have compatible columns. | Tables are combined through a join condition or cross product. |
| Removes duplicates by default. | Does not automatically remove duplicates. |

## 19.5 DBMS vs Database

| Database | DBMS |
|---|---|
| Collection of related data. | Software used to manage that data. |
| Contains stored records. | Creates, modifies and retrieves records. |
| Example: UniversityDB. | Example: MySQL. |

## 19.6 Two-Tier vs Three-Tier Architecture

| Two-Tier | Three-Tier |
|---|---|
| Client communicates directly with DBMS. | Client communicates through application server. |
| Two layers. | Three layers. |
| Simpler. | More scalable and maintainable. |
| Business logic may reside in client. | Business logic is separated. |
| Database can be exposed to clients. | Database can be isolated behind application server. |

## 19.7 Conceptual vs Logical vs Physical Model

| Conceptual | Logical | Physical |
|---|---|---|
| High-level. | Detailed logical structure. | Actual implementation. |
| Entities and relationships. | Attributes, PKs and FKs. | Tables, columns, types and constraints. |
| No detailed attributes. | DBMS-independent design. | DBMS-specific. |

## 19.8 View vs Table

| Table | View |
|---|---|
| Stores data. | Stores a query definition in a conventional view. |
| Physically contains rows. | Presents derived data from source tables. |
| Can be indexed. | Ordinary views are not independently indexed in MySQL. |
| Main storage structure. | Simplified access interface. |

## 19.9 Stored Procedure vs Trigger

| Stored Procedure | Trigger |
|---|---|
| Called explicitly. | Runs automatically on a specified table event. |
| Can accept parameters. | Uses OLD and NEW row values. |
| Used for reusable operations. | Used for automatic event-driven logic. |
| Executed with CALL. | Activated by INSERT, UPDATE or DELETE events. |

## 19.10 Normalization vs Denormalization

| Normalization | Denormalization |
|---|---|
| Reduces redundancy. | Intentionally introduces redundancy. |
| Improves consistency. | May improve read performance. |
| Separates related facts. | Combines or duplicates selected data. |
| Common in transactional systems. | Sometimes used in analytical systems. |

---

# PART 20: ADVANCED DATABASE CAT — EXAMINATION GUIDE

**Source:** CAT of Advanced Database by Dr. James, University of Kigali, 17 November 2024.

The paper has five questions:

- Section A: Question 1 is compulsory (50 marks).
- Section B: Answer any two of Questions 2–5 (50 marks).

The paper totals 100 marks and is scaled to 30 marks.

## 20.1 Topics Tested

| Question | Main Topics | Marks |
|---|---|---:|
| Q1 | Database systems, advantages, transactions, concurrency, recovery, firewalls, DBMS components, ER terminology. | 50 |
| Q2 | University ER modelling, relationships, constraints and SQL implementation. | 25 |
| Q3 | Company ER modelling, recursive relationships, weak entities and SQL. | 25 |
| Q4 | Encryption, normalization, database proxies, three-tier architecture. | 25 |
| Q5 | Two-tier and three-tier architecture, entity sets, keys and SQL languages. | 25 |

### High-Priority Topics

1. Database advantages and DBMS components.
2. ERD design and relationship cardinality.
3. Primary, foreign, candidate and composite keys.
4. SQL table creation and constraints.
5. Normalization from 1NF to 5NF.
6. Three-tier architecture.
7. Encryption and database security.
8. DDL, DML, DCL and TCL.
9. Transaction isolation and recovery.

---

# PART 21: CAT MODEL ANSWERS AND SOLUTION APPROACHES

## QUESTION 1 — DATABASE SYSTEMS (50 MARKS)

### Q1(a). Why choose a database system instead of operating-system files? (5 marks)

A database system is preferable because it:

1. Reduces duplication of information.
2. Maintains consistency across applications.
3. Supports secure, controlled access.
4. Allows multiple users to share data.
5. Provides integrity, backup and recovery.

A file-based system stores information separately in application files, making sharing and maintenance difficult.

### Q1(b). Discuss the importance and advantages of databases. (10 marks)

**1. Reduced redundancy**

Data is stored in a structured and integrated manner, reducing unnecessary duplication.

**2. Improved consistency**

A controlled update avoids conflicting versions of the same information.

**3. Data sharing**

Authorized users can access shared information.

**4. Security**

Authentication and authorization protect confidential information.

**5. Data integrity**

Constraints ensure valid and accurate records.

**6. Data independence**

Changes to physical storage need not affect user applications.

**7. Backup and recovery**

Information can be restored after failure.

**8. Concurrent access**

Multiple users can work on the database simultaneously.

**9. Centralized management**

The organization can manage data consistently.

**10. Better decision-making**

Queries and reports produce meaningful information.

### Q1(c). Concurrent access and crash recovery

Concurrent access allows several transactions to execute at the same time.

A DBMS uses transaction management, locking, scheduling or other concurrency-control mechanisms to prevent conflicting operations.

Example:

Two users attempt to update the same bank account.

Without concurrency control, one update may overwrite the other.

Crash recovery ensures that the database returns to a consistent state after a system failure.

A DBMS uses transaction logs and recovery operations:

- UNDO: Reverses incomplete transactions.
- REDO: Reapplies committed changes when necessary.

Transactions follow ACID principles.

**Key point:** The database must preserve committed transactions and avoid retaining incomplete operations as if they were successfully completed.

### Q1(d). Types of firewalls used in database security (15 marks)

**1. Packet-Filtering Firewall**

Examines packets using IP addresses, protocols and port numbers.

Example: Allow database connections only from an approved application-server IP.

**2. Stateful Inspection Firewall**

Monitors active connections and allows packets belonging to legitimate sessions.

**3. Application-Level / Proxy Firewall**

Acts as an intermediary and inspects application-layer traffic.

It can apply rules to application requests before they reach a protected service.

**4. Next-Generation Firewall**

Provides advanced inspection, application awareness and intrusion prevention.

**5. Web Application Firewall**

Protects web applications by inspecting HTTP/HTTPS requests.

It can help block SQL injection and malicious web requests.

Illustration:

```text
External Users
      |
      v
+------------------+
| Network Firewall |
+------------------+
      |
      v
+------------------+
| Web Application  |
| / WAF            |
+------------------+
      |
      v
+------------------+
| Application      |
| Server           |
+------------------+
      |
      v
+------------------+
| Database Server  |
+------------------+
```

**Conclusion:** Firewalls reduce exposure to network and application attacks, but they must be combined with encryption, authentication, authorization and secure coding.

### Q1(e). Five major parts of a database system (10 marks)

The five major components commonly discussed in database-system descriptions are:

1. Hardware: Physical devices and storage.
2. Software: DBMS, operating system and application software.
3. Data: Stored records and database metadata.
4. Procedures: Instructions and policies for using and maintaining the database.
5. People: DBAs, designers, programmers and end users.

The uploaded module also separately identifies database access language as a component of the DBMS environment.

### Q1(f). Explain the following terms (10 marks)

**Attribute:** A property describing an entity. Example: StudentName.

**Domain:** The permitted set of values for an attribute. Example: Age must be a positive integer.

**Entity:** A real-world object about which data is stored. Example: Student.

**Relationship:** An association between entities. Example: Student enrols in Course.

**Entity set:** A collection of entities of the same type. Example: All students.

**Relationship set:** A collection of similar associations between entity sets.

**One-to-many:** One entity is associated with many entities of another type. Example: One department has many employees.

**Many-to-many:** Many entities on both sides can be associated. Example: Students and Courses.

**Aggregation:** Treating a relationship as a higher-level object so it can participate in another relationship.

**Weak entity set:** An entity set whose entities depend on an owner entity for identification.

---

## QUESTION 2 — UNIVERSITY DATABASE DESIGN

### What the question tests

- Entity identification.
- ERD design.
- One-to-many and many-to-many relationships.
- Relationship participation.
- Recursive relationships.
- Composite keys.
- SQL implementation.

### Step 1: Identify Entities

The question provides:

1. Professor.
2. Project.
3. GraduateStudent.
4. Department.

### Step 2: Identify Attributes

**Professor**

- SSN
- Name
- Age
- Rank
- ResearchSpecialty

**Project**

- ProjectNumber
- SponsorName
- StartDate
- EndDate
- Budget

**GraduateStudent**

- SSN
- Name
- Age
- DegreeProgram

**Department**

- DepartmentNumber
- DepartmentName
- MainOffice

### Step 3: Identify Relationships

| Relationship | Cardinality | Explanation |
|---|---|---|
| Professor manages Project | 1:N | One professor can manage multiple projects. Each project has one manager. |
| Professor works on Project | M:N | Professors can work on multiple projects. |
| GraduateStudent works on Project | M:N | Students can work on multiple projects. |
| Professor supervises GraduateStudent on Project | Relationship involving project participation | Supervisor may differ by project. |
| Department employs Professor | 1:N | A professor can work in multiple departments. |
| Department has Chairman | 1:1 or 1:N depending on participation rules | Each department has one chairman. A professor may chair a department. |
| Department contains GraduateStudent | 1:N | Each graduate student has one major department. |
| GraduateStudent advises GraduateStudent | Recursive 1:N | One senior student may advise several junior students. |

**Important modelling observation:** Professor–Department employment is M:N because professors may work in multiple departments. Store the time percentage in a junction table.

### Step 4: SQL Implementation

```sql
CREATE DATABASE UniversityResearchDB;
USE UniversityResearchDB;

CREATE TABLE Professor (
    ProfessorSSN VARCHAR(20) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Age INT CHECK (Age > 0),
    ProfessorRank VARCHAR(50),
    ResearchSpecialty VARCHAR(100)
);

CREATE TABLE Department (
    DepartmentNo INT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL UNIQUE,
    MainOffice VARCHAR(100)
);

CREATE TABLE GraduateStudent (
    StudentSSN VARCHAR(20) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Age INT CHECK (Age > 0),
    DegreeProgram VARCHAR(50),
    MajorDepartmentNo INT NOT NULL,
    AdvisorSSN VARCHAR(20),

    FOREIGN KEY (MajorDepartmentNo)
        REFERENCES Department(DepartmentNo),

    FOREIGN KEY (AdvisorSSN)
        REFERENCES GraduateStudent(StudentSSN)
);

CREATE TABLE Project (
    ProjectNumber INT PRIMARY KEY,
    SponsorName VARCHAR(100),
    StartDate DATE,
    EndDate DATE,
    Budget DECIMAL(14,2) CHECK (Budget >= 0),
    PrincipalInvestigatorSSN VARCHAR(20) NOT NULL,

    FOREIGN KEY (PrincipalInvestigatorSSN)
        REFERENCES Professor(ProfessorSSN),

    CHECK (EndDate IS NULL OR StartDate IS NULL
           OR EndDate >= StartDate)
);

CREATE TABLE ProfessorProject (
    ProfessorSSN VARCHAR(20),
    ProjectNumber INT,
    Role VARCHAR(30) DEFAULT 'Co-Investigator',

    PRIMARY KEY (ProfessorSSN, ProjectNumber),

    FOREIGN KEY (ProfessorSSN)
        REFERENCES Professor(ProfessorSSN),

    FOREIGN KEY (ProjectNumber)
        REFERENCES Project(ProjectNumber)
);

CREATE TABLE StudentProject (
    StudentSSN VARCHAR(20),
    ProjectNumber INT,
    SupervisorSSN VARCHAR(20) NOT NULL,

    PRIMARY KEY (StudentSSN, ProjectNumber),

    FOREIGN KEY (StudentSSN)
        REFERENCES GraduateStudent(StudentSSN),

    FOREIGN KEY (ProjectNumber)
        REFERENCES Project(ProjectNumber),

    FOREIGN KEY (SupervisorSSN)
        REFERENCES Professor(ProfessorSSN)
);

CREATE TABLE ProfessorDepartment (
    ProfessorSSN VARCHAR(20),
    DepartmentNo INT,
    TimePercentage DECIMAL(5,2)
        CHECK (TimePercentage > 0 AND TimePercentage <= 100),

    PRIMARY KEY (ProfessorSSN, DepartmentNo),

    FOREIGN KEY (ProfessorSSN)
        REFERENCES Professor(ProfessorSSN),

    FOREIGN KEY (DepartmentNo)
        REFERENCES Department(DepartmentNo)
);

CREATE TABLE DepartmentChair (
    DepartmentNo INT PRIMARY KEY,
    ProfessorSSN VARCHAR(20) NOT NULL UNIQUE,

    FOREIGN KEY (DepartmentNo)
        REFERENCES Department(DepartmentNo),

    FOREIGN KEY (ProfessorSSN)
        REFERENCES Professor(ProfessorSSN)
);
```

**Why this design?**

- Project stores the principal investigator's SSN.
- ProfessorProject handles the M:N professor-project relationship.
- StudentProject stores project participation and the project-specific supervisor.
- ProfessorDepartment stores the employment relationship and time percentage.
- DepartmentChair enforces one chairman per department and one department per professor in this design.
- GraduateStudent.AdvisorSSN implements the recursive advisor relationship.

**Modelling limitation:** Some participation constraints, such as requiring every project to have at least one co-investigator and one graduate research assistant, cannot be enforced by these simple foreign keys alone. Additional application logic, transactions or triggers may be required.

---

## QUESTION 3 — COMPANY DATABASE DESIGN

### What the question tests

- ER modelling.
- Employee and Department entities.
- Recursive relationships.
- Weak entities.
- Primary and foreign keys.
- Referential constraints.

### Step 1: Identify Entities

**Employee**

- SSN
- Salary
- Phone

**Department**

- DepartmentNumber
- DepartmentName
- Budget

**Child**

- Name
- Age

### Step 2: Relationships

1. Employees work in departments: M:N.
2. Each department is managed by an employee: 1:1 in the stated assumption.
3. Each child belongs to one parent employee.
4. A child is identified uniquely by Name when combined with the parent's identity.
5. An employee can have multiple children.

### Step 3: SQL Implementation

```sql
CREATE DATABASE CompanyDB;
USE CompanyDB;

CREATE TABLE Employee (
    SSN VARCHAR(20) PRIMARY KEY,
    Salary DECIMAL(12,2) CHECK (Salary >= 0),
    Phone VARCHAR(20)
);

CREATE TABLE Department (
    DepartmentNo INT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL UNIQUE,
    Budget DECIMAL(14,2) CHECK (Budget >= 0),
    ManagerSSN VARCHAR(20) NOT NULL UNIQUE,

    FOREIGN KEY (ManagerSSN)
        REFERENCES Employee(SSN)
);

CREATE TABLE WorksIn (
    SSN VARCHAR(20),
    DepartmentNo INT,
    TimePercentage DECIMAL(5,2)
        CHECK (TimePercentage > 0 AND TimePercentage <= 100),

    PRIMARY KEY (SSN, DepartmentNo),

    FOREIGN KEY (SSN)
        REFERENCES Employee(SSN),

    FOREIGN KEY (DepartmentNo)
        REFERENCES Department(DepartmentNo)
);

CREATE TABLE EmployeeChild (
    ParentSSN VARCHAR(20),
    ChildName VARCHAR(100),
    Age INT CHECK (Age >= 0),

    PRIMARY KEY (ParentSSN, ChildName),

    FOREIGN KEY (ParentSSN)
        REFERENCES Employee(SSN)
        ON DELETE CASCADE
);
```

### Explanation

- Employee is identified by SSN.
- Department is identified by DepartmentNo.
- ManagerSSN is unique because the stated assumption says an employee manages each department and only one department is managed by that employee.
- WorksIn resolves the many-to-many relationship.
- TimePercentage stores the proportion of working time spent in each department.
- EmployeeChild is a weak-entity implementation.
- The child is identified by ParentSSN + ChildName.

**Important:** The child does not need an independent primary key because the assignment states that the child is identified by name when the parent is known.

---

## QUESTION 4 — DATABASE SECURITY, ENCRYPTION AND ARCHITECTURE

### Q4(a). Discuss encryption in DBMS security and illustrate its process. (8 marks)

Encryption is the process of transforming readable information (plaintext) into unreadable information (ciphertext) using an algorithm and cryptographic key.

It protects confidential information from unauthorized access.

### Types

**Symmetric Encryption**

Uses the same secret key to encrypt and decrypt information.

Advantages:
- Fast.
- Suitable for large amounts of data.

Disadvantage:
- The secret key must be distributed and protected securely.

**Asymmetric Encryption**

Uses a pair of keys:
- Public key.
- Private key.

Data encrypted with the recipient's public key can be decrypted using the corresponding private key.

Advantages:
- Supports secure key exchange.
- Supports digital signatures.

Disadvantage:
- More computationally expensive than symmetric encryption.

### Encryption Process

```text
Original Data
(Plaintext)
      |
      v
Encryption Algorithm
      |
      | Secret/Public Key
      v
Encrypted Data
(Ciphertext)
      |
      v
Secure Storage / Transmission
      |
      v
Decryption Algorithm
      |
      | Correct Decryption Key
      v
Original Data
(Plaintext)
```

Examples:
- AES for symmetric encryption.
- RSA for asymmetric encryption.
- TLS for securing data in transit.

### Q4(b)(i). Mention at least five levels of normalization. (5 marks)

1. First Normal Form (1NF): Atomic values and no repeating groups.
2. Second Normal Form (2NF): No partial dependency.
3. Third Normal Form (3NF): No transitive non-key dependency.
4. Boyce-Codd Normal Form (BCNF): Every determinant is a super key.
5. Fourth Normal Form (4NF): No problematic multivalued dependencies.
6. Fifth Normal Form (5NF): No problematic join dependencies.

### Q4(b)(ii). Mention five functions of a database proxy server. (5 marks)

A database proxy acts as an intermediary between applications and database servers.

Functions:

1. Connection pooling: Reuses database connections.
2. Load balancing: Distributes requests across database servers.
3. Query routing: Sends requests to suitable database instances.
4. Security enforcement: Restricts and controls database connections.
5. Monitoring: Records traffic and connection activity.

Other possible functions include failover management, connection multiplexing, caching and query inspection.

### Q4(b)(iii). Illustrate information flow in a three-tier architecture. (7 marks)

```text
+---------------------------+
| PRESENTATION TIER         |
| Web Browser / Mobile App  |
|                           |
| User interface            |
+---------------------------+
              |
              | HTTP / HTTPS Request
              v
+---------------------------+
| APPLICATION TIER          |
|                           |
| Business logic            |
| Validation                |
| Authentication            |
| Application APIs          |
+---------------------------+
              |
              | SQL / Database Driver
              v
+---------------------------+
| DATA TIER                 |
|                           |
| DBMS                      |
| Database Tables           |
+---------------------------+
```

Information flows from the presentation tier to the application tier, then to the data tier.

The response travels back in the opposite direction.

Advantages:
- Scalability.
- Better security.
- Easier maintenance.
- Separation of responsibilities.

---

## QUESTION 5 — DATABASE ARCHITECTURE, ENTITY SETS, KEYS AND SQL

### Q5(a). Explain two-tier and three-tier server architecture. (9 marks)

**Two-tier architecture**

Contains:
1. Client.
2. Database server.

The client communicates directly with the database server.

```text
Client Application
       |
       v
Database Server
```

Advantages:
- Simple.
- Lower implementation complexity.
- Suitable for small applications.

Disadvantages:
- Limited scalability.
- Client may contain too much business logic.
- Database access is exposed to client machines.

**Three-tier architecture**

Contains:
1. Presentation layer.
2. Application layer.
3. Database layer.

```text
Presentation
     |
     v
Application Server
     |
     v
Database Server
```

Advantages:
- Improved scalability.
- Better security.
- Centralized business logic.
- Easier maintenance.
- Supports multiple types of clients.

### Q5(b). Discuss entity sets and keys used in database systems. (8 marks)

**Entity set:** A collection of similar entities.

Example: All employees in an organization.

**Primary key:** Uniquely identifies each record.

**Foreign key:** References a key in another table.

**Candidate key:** Minimal attribute set that uniquely identifies a record.

**Super key:** Any attribute set that uniquely identifies a record.

**Composite key:** A key formed from multiple attributes.

**Surrogate key:** An artificial system-generated identifier.

**Alternate key:** A candidate key not selected as the primary key.

### Q5(c). Write SQL statements for DML, DDL, DCL and TCL. (8 marks)

**DDL**

```sql
CREATE TABLE Student (
    StudentID INT PRIMARY KEY,
    FullName VARCHAR(100)
);
```

**DML**

```sql
INSERT INTO Student
VALUES (1, 'John');

UPDATE Student
SET FullName = 'John Doe'
WHERE StudentID = 1;

DELETE FROM Student
WHERE StudentID = 1;
```

**DCL**

```sql
GRANT SELECT
ON UniversityDB.Student
TO 'student_user'@'localhost';
```

```sql
REVOKE SELECT
ON UniversityDB.Student
FROM 'student_user'@'localhost';
```

**TCL**

```sql
START TRANSACTION;

UPDATE Student
SET FullName = 'Mary'
WHERE StudentID = 1;

COMMIT;
```

Alternative:

```sql
ROLLBACK;
```

---

# PART 22: EXAMINATION PRIORITIES AND MEMORY TIPS

## 22.1 What to Prioritize

### Priority 1 — Must Understand

- Database and DBMS definitions.
- Advantages of databases.
- Database components.
- File-based system limitations.
- Three-level architecture.
- Data independence.
- ER diagrams.
- Entity and attribute concepts.
- One-to-one, one-to-many and many-to-many.
- Primary and foreign keys.
- SQL CREATE TABLE.
- Normalization from 1NF to 3NF.
- DDL, DML, DCL and TCL.

### Priority 2 — Must Be Able to Explain

- BCNF, 4NF and 5NF.
- Functional dependencies.
- Weak entities.
- Recursive relationships.
- Database security.
- Encryption.
- Firewall types.
- Two-tier and three-tier architecture.
- Transactions and ACID.
- Views, stored procedures and triggers.

### Priority 3 — Practical SQL Skills

Be able to write:

1. CREATE DATABASE.
2. CREATE TABLE.
3. PRIMARY KEY and FOREIGN KEY.
4. INSERT.
5. SELECT.
6. WHERE.
7. UPDATE.
8. DELETE.
9. INNER JOIN.
10. LEFT JOIN.
11. GROUP BY.
12. HAVING.
13. ORDER BY.
14. Subqueries.
15. CREATE VIEW.
16. CREATE PROCEDURE.
17. CREATE TRIGGER.
18. GRANT and REVOKE.
19. COMMIT and ROLLBACK.

## 22.2 Common Examination Mistakes

1. Confusing primary keys with foreign keys.
2. Forgetting that foreign keys reference existing parent records.
3. Putting foreign keys on the wrong side of a 1:N relationship.
4. Implementing M:N relationships without a junction table.
5. Confusing WHERE with HAVING.
6. Using DELETE when DROP is required.
7. Forgetting WHERE in UPDATE and DELETE.
8. Confusing 2NF partial dependency with 3NF transitive dependency.
9. Assuming every view is automatically updatable.
10. Confusing logical and physical data independence.
11. Drawing an ERD without indicating cardinality.
12. Forgetting that a weak entity depends on an owner entity.
13. Forgetting transaction rollback when an operation fails.
14. Using FLOAT for financial values instead of DECIMAL.
15. Forgetting to create parent tables before child tables.

## 22.3 Fast Memory Revision

| Question | Remember |
|---|---|
| What is a database? | Organized collection of related data. |
| What is a DBMS? | Software that manages databases. |
| What is SQL? | Structured Query Language. |
| What is a PK? | Unique identifier. |
| What is an FK? | Reference to another table's key. |
| What is 1NF? | Atomic values. |
| What is 2NF? | No partial dependency. |
| What is 3NF? | No transitive non-key dependency. |
| What is BCNF? | Every determinant is a super key. |
| What is an ERD? | Visual representation of entities and relationships. |
| What is a view? | Virtual table based on a query. |
| What is a trigger? | Automatically executed database event logic. |
| What is a procedure? | Stored reusable SQL program. |
| What is ACID? | Atomicity, Consistency, Isolation, Durability. |
| What is a firewall? | Controls network traffic. |
| What is encryption? | Converts plaintext into ciphertext. |
| What is a transaction? | Logical unit of database work. |
| What is a junction table? | Resolves M:N relationships. |

## 22.4 Final Examination Strategy

For theory questions:
1. Begin with a definition.
2. Explain the concept.
3. Give an example.
4. Include a diagram where relevant.
5. State advantages or limitations if requested.

For ERD questions:
1. Identify entities.
2. List attributes.
3. Underline primary keys.
4. Identify relationships.
5. Determine cardinalities.
6. Identify participation constraints.
7. Resolve M:N relationships.
8. Identify weak entities and recursive relationships.

For SQL questions:
1. Identify the required tables.
2. Identify primary keys.
3. Create parent tables first.
4. Create child tables.
5. Add foreign keys and constraints.
6. Insert parent records first.
7. Write queries using correct joins.
8. Test aggregate queries.
9. Check the result logically.

**FINAL REMINDER**

Do not memorize SQL commands without understanding what they do. The examination tests whether you can translate a business scenario into entities, relationships, constraints and valid SQL.

The most valuable skill is being able to move from:

**Business Scenario → ER Diagram → Relational Tables → SQL Implementation → Query Results.**
