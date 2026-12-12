
# MSCIT9112 – Advanced Database Design and Management
## CAT Revision Notes and Question-by-Question Guide

**Purpose:** These notes explain what each question is testing, the key concepts to understand, and what to include in an exam answer. They are revision notes, not full model answers.

---

# SECTION A – QUESTION ONE (COMPULSORY)

## 1(a) Why use a DBMS instead of ordinary operating-system files? (5 marks)

A Database Management System (DBMS) is software used to create, store, manage, retrieve, and secure data. It is preferable to ordinary files when data is shared, frequently updated, related, or important to protect.

Key reasons:

1. **Reduced redundancy:** Reduces unnecessary duplication of the same information.
2. **Data consistency:** Ensures updates are reflected correctly across the database.
3. **Data sharing:** Allows multiple authorized users to access shared information.
4. **Security:** Controls who can view, insert, update, or delete data.
5. **Data integrity:** Uses constraints such as primary keys and foreign keys to maintain correctness.
6. **Backup and recovery:** Helps restore data after system failures.
7. **Concurrency control:** Manages simultaneous access by multiple users.
8. **Efficient querying:** SQL makes it easier to retrieve and analyze information.
9. **Data independence:** Applications are less dependent on physical storage details.

**Exam tip:** Give five distinct reasons and briefly explain each.

## 1(b) Importance / advantages of databases (10 marks)

This question is broader than 1(a). Explain how databases benefit organizations.

- **Centralized management:** Information can be managed from a controlled system.
- **Data integrity:** Constraints help maintain accurate and valid information.
- **Data security:** Authentication, authorization, roles, and auditing protect information.
- **Data independence:** Changes to storage structures do not always require application changes.
- **Concurrency control:** Multiple users can work with shared information safely.
- **Transaction management:** ACID properties help ensure reliable operations.
- **Backup and recovery:** Information can be restored after failures.
- **Reduced redundancy:** Good database design minimizes unnecessary duplication.
- **Better decision-making:** Queries and reports support management decisions.
- **Data sharing:** Different departments and applications can use common information.

**Remember:** Reducing redundancy does not mean duplication is always eliminated. Some systems intentionally duplicate data for performance or availability.

## 1(c) Types of firewalls used in database security (15 marks)

A **firewall** is a security system that monitors and controls network traffic according to predefined rules. It helps prevent unauthorized systems from accessing database servers.

### 1. Packet-filtering firewall
Examines packet information such as source IP, destination IP, port, and protocol. It allows or blocks traffic based on predefined rules.

Example: Allow only the application server to connect to the database on TCP port 3306.

### 2. Stateful inspection firewall
Monitors active network connections and determines whether incoming packets belong to legitimate established connections.

### 3. Circuit-level gateway
Checks whether network sessions and connections are legitimate. It focuses on connection establishment rather than deeply inspecting application content.

### 4. Application-level gateway / proxy firewall
Acts as an intermediary between clients and servers. It can inspect application-layer traffic and enforce more detailed security rules.

### 5. Next-generation firewall (NGFW)
Combines traditional firewall functions with advanced traffic inspection, application awareness, intrusion prevention, and threat intelligence.

### 6. Web application firewall (WAF)
Protects web applications by inspecting HTTP/HTTPS requests. It can help detect and block attacks such as SQL injection.

**Important:** A WAF protects the web application layer. It is not a replacement for a network firewall or database access controls.

### Illustration

```text
        External User
              |
              v
     +------------------+
     | Network Firewall |
     +------------------+
              |
              v
     +------------------+
     | Web Application  |
     | Server           |
     +------------------+
              |
       +------+------+
       |             |
       v             v
     [WAF]       Application
                 Validation
                     |
                     v
             +----------------+
             | Internal       |
             | Firewall/Proxy |
             +----------------+
                     |
                     v
             +----------------+
             | Database       |
             | Server         |
             +----------------+
```

**Exam approach:** For each firewall, explain what it examines, how it operates, and how it protects the database environment. Include a labelled diagram.

## 1(d) Five major parts that describe a database system (10 marks)

A common classification identifies these five components:

1. **Hardware:** Physical or virtual infrastructure used to run the database, including servers, storage devices, and network equipment.
2. **Software:** The DBMS, operating system, network software, and application programs.
3. **Data:** The actual records stored in the database, together with metadata describing their structure.
4. **Procedures:** Instructions and policies for operating, securing, backing up, recovering, and maintaining the database.
5. **People:** Individuals who interact with or manage the database, including DBAs, database designers, developers, and end users.

**Exam caution:** Some textbooks use a different five-part classification, sometimes including database access languages instead of people. Follow the classification used in your lecturer's notes if it differs.

## 1(e) Explain the database terms (10 marks)

| Term | Meaning | Example |
|---|---|---|
| Attribute | A property or characteristic of an entity. | StudentName |
| Domain | The permitted set or range of values for an attribute. | Age: integers from 0 to 120 |
| Entity | A distinguishable real-world object about which data is stored. | One particular student |
| Relationship | An association between entities. | Student enrols in Course |
| Entity set | A collection of similar entities. | All students |
| Relationship set | A collection of relationships of the same type. | All student-course enrolments |
| One-to-many (1:N) | One entity relates to many entities on the other side. | One department has many employees |
| Many-to-many (M:N) | Many entities on either side can relate to many on the other side. | Students take many courses |
| Aggregation | Treating a relationship and its participating entities as a higher-level unit so it can participate in another relationship. | A manager monitors an employee's project assignment |
| Weak entity set | An entity set that depends on an owner entity for its identification. | A dependent identified by EmployeeID and DependentName |

**Remember:**
- An entity is one identifiable object; an entity set is a collection of such objects.
- A relationship is an association; a relationship set is a collection of associations.
- A weak entity has a partial key and depends on an owner entity.

---

# SECTION B – QUESTION TWO

## University database: ER modelling and relational mapping

This question tests your ability to convert a written scenario into an Entity–Relationship (ER) diagram and then translate that diagram into SQL tables.

## 2(a) Design and draw an ER diagram (10 marks)

### Step 1: Identify the entities

| Entity | Attributes | Primary Key |
|---|---|---|
| Professor | SSN, Name, Age, Rank, ResearchSpecialty | SSN |
| Project | ProjectNo, SponsorName, StartDate, EndDate, Budget | ProjectNo |
| GraduateStudent | SSN, Name, Age, DegreeProgram | SSN |
| Department | DepartmentNo, DepartmentName, MainOffice | DepartmentNo |

### Step 2: Identify relationships and cardinalities

1. **Manages:** Professor–Project. Each project has exactly one managing professor. A professor may manage multiple projects. Usually 1:N.
2. **WorksOn / Co-investigates:** Professor–Project. A professor can work on multiple projects, and each project has one or more professors. M:N.
3. **ResearchAssistant:** GraduateStudent–Project. Students can work on multiple projects, and each project has one or more students. M:N.
4. **Supervises:** Professor supervises a student's work on a particular project. The supervisor can differ from one project to another.
5. **WorksIn:** Professor–Department. Professors work in one or more departments. This is M:N, with TimePercentage as a relationship attribute.
6. **Chairs:** Professor–Department. Each department has a chairman. A professor may chair one or more departments unless a stricter rule is specified.
7. **MajorDepartment:** GraduateStudent–Department. Each graduate student has one major department. Usually 1:N from Department to GraduateStudent.
8. **Advises:** GraduateStudent–GraduateStudent. This is a recursive relationship: a senior student advises a junior student.

### Step 3: Draw the ER diagram

Use the following notation:

- Rectangles = entities.
- Ovals = attributes.
- Underlined attributes = primary keys.
- Diamonds = relationships.
- Lines labelled 1, N, or M = cardinalities.
- Double lines = total participation.
- Relationship attributes should be attached to their relationship.

For the recursive student-advisor relationship, connect GraduateStudent to itself using role names such as Advisor and Advisee.

### Important modelling issue: Project supervision

A student may work on several projects and may have a different supervisor for each project.

Therefore, placing `SupervisorSSN` directly inside the GraduateStudent table is incorrect.

A suitable solution is an associative entity:

```text
STUDENT_PROJECT(
    StudentSSN,
    ProjectNo,
    SupervisorSSN
)
```

This connects a student, a project, and the professor supervising that specific assignment.

## 2(b) Write SQL statements to create the corresponding relations (15 marks)

This question tests ER-to-relational mapping and SQL table creation.

### Important mapping rules

- Strong entity → Create a table.
- Primary key → Use PRIMARY KEY.
- 1:N relationship → Usually place the foreign key on the many side.
- M:N relationship → Create a junction table.
- Relationship attributes → Store them in the junction table.
- Recursive relationship → Use a self-referencing foreign key.
- Ternary relationship → Create a table containing foreign keys to all participating entities.

### Possible relational schema

```text
PROFESSOR(
    SSN PK,
    Name,
    Age,
    Rank,
    ResearchSpecialty
)

PROJECT(
    ProjectNo PK,
    SponsorName,
    StartDate,
    EndDate,
    Budget,
    ManagerSSN FK
)

DEPARTMENT(
    DepartmentNo PK,
    DepartmentName,
    MainOffice,
    ChairmanSSN FK
)

GRADUATE_STUDENT(
    SSN PK,
    Name,
    Age,
    DegreeProgram,
    MajorDepartmentNo FK,
    AdvisorSSN FK
)

PROFESSOR_DEPARTMENT(
    ProfessorSSN FK,
    DepartmentNo FK,
    TimePercentage,
    PK(ProfessorSSN, DepartmentNo)
)

PROJECT_PROFESSOR(
    ProjectNo FK,
    ProfessorSSN FK,
    PK(ProjectNo, ProfessorSSN)
)

STUDENT_PROJECT(
    StudentSSN FK,
    ProjectNo FK,
    SupervisorSSN FK,
    PK(StudentSSN, ProjectNo)
)
```

### Constraints to implement

- `PRIMARY KEY` – ensures unique identification.
- `FOREIGN KEY` – ensures referenced records exist.
- `NOT NULL` – prevents missing mandatory values.
- `UNIQUE` – enforces uniqueness where required.
- `CHECK (Age >= 0)` – prevents negative ages.
- `CHECK (Budget >= 0)` – prevents negative budgets.
- `CHECK (TimePercentage BETWEEN 0 AND 100)` – restricts work allocation.
- `CHECK (EndDate >= StartDate)` – validates project dates.

### Constraints that may need additional logic

Some rules cannot be enforced using simple foreign keys or CHECK constraints:

- Every project must have at least one co-investigator.
- Every student-project assignment must have a valid supervisor.
- The student advisor must be more senior than the student.
- The supervisor must be one of the professors working on the project.

These may require triggers, application-level validation, or additional relational constraints.

**Exam tip:** Draw the ER diagram before writing SQL. The diagram helps you identify the correct tables and foreign keys.

---

# SECTION B – QUESTION THREE

## Company database: ER modelling, weak entities, and SQL

This question tests your knowledge of entity identification, cardinality, weak entities, and relational implementation.

## 3(a) Draw an ER diagram (12 marks)

### Step 1: Identify entities

**Employee**
- SSN – Primary key
- Salary
- Phone

**Department**
- DNO – Primary key
- DNAME
- Budget

**Child**
- Name – Partial key
- Age

### Step 2: Identify relationships

1. **WorksIn:** Employee–Department. The question does not explicitly state whether employees can work in multiple departments. State your assumption and show the corresponding cardinality.
2. **Manages:** Employee–Department. Each department is managed by an employee. Usually each department has one manager.
3. **HasChild / DependentOf:** Employee–Child. A child belongs to an employee.

### Why is Child a weak entity?

A child's name is not necessarily unique across the entire company.

For example:

- Employee 100 may have a child named Alex.
- Employee 200 may also have a child named Alex.

The child's identity therefore depends on the employee.

The composite identifier is:

```text
(EmployeeSSN, ChildName)
```

- `EmployeeSSN` is the owner's key.
- `ChildName` is the partial key.
- Child has total participation in the identifying relationship.
- Child cannot exist independently of the employee.

The question also says child information is not needed once the parent leaves the company. This supports using a cascading deletion rule.

### ER diagram notation

- Employee and Department: normal rectangles.
- Child: double rectangle (weak entity).
- Identifying relationship: double diamond.
- ChildName: dashed underline (partial key).
- Show cardinality and participation constraints.

## 3(b) Write SQL statements to create the relations (13 marks)

### Possible relational schema

```text
EMPLOYEE(
    SSN PK,
    Salary,
    Phone,
    DepartmentNo FK
)

DEPARTMENT(
    DNO PK,
    DNAME,
    Budget,
    ManagerSSN FK
)

CHILD(
    EmployeeSSN FK,
    ChildName,
    Age,
    PK(EmployeeSSN, ChildName)
)
```

The placement of `DepartmentNo` depends on the WorksIn relationship:

- If one employee works in one department, place `DepartmentNo` in Employee.
- If employees can work in multiple departments, create an associative table:

```text
EMPLOYEE_DEPARTMENT(
    EmployeeSSN FK,
    DNO FK,
    PK(EmployeeSSN, DNO)
)
```

### Example SQL

```sql
CREATE TABLE Employee (
    SSN VARCHAR(20) PRIMARY KEY,
    Salary DECIMAL(12,2) NOT NULL CHECK (Salary >= 0),
    Phone VARCHAR(25)
);

CREATE TABLE Department (
    DNO INT PRIMARY KEY,
    DNAME VARCHAR(100) NOT NULL,
    Budget DECIMAL(14,2) NOT NULL CHECK (Budget >= 0),
    ManagerSSN VARCHAR(20) NOT NULL,
    FOREIGN KEY (ManagerSSN) REFERENCES Employee(SSN)
);

CREATE TABLE Child (
    EmployeeSSN VARCHAR(20) NOT NULL,
    ChildName VARCHAR(100) NOT NULL,
    Age INT CHECK (Age >= 0),
    PRIMARY KEY (EmployeeSSN, ChildName),
    FOREIGN KEY (EmployeeSSN)
        REFERENCES Employee(SSN)
        ON DELETE CASCADE
);
```

### Constraints enforced

- Primary keys ensure unique identifiers.
- Foreign keys enforce valid references.
- Composite primary key identifies a child using the parent's SSN and child's name.
- `ON DELETE CASCADE` deletes child records when the parent employee is deleted.
- CHECK constraints validate salary, budget, and age.
- NOT NULL ensures required fields are provided.

### Constraints that may require extra logic

- Ensuring a department manager also works in that department.
- Ensuring one employee manages at most one department.
- Ensuring every department has at least one employee.
- Enforcing exactly one department per employee if that is the business rule.

**Exam focus:** Understand weak entities and how their primary keys are formed. This is the central concept in Question 3.

---

# SECTION B – QUESTION FOUR

## Data security, encryption, normalization, proxies, and three-tier architecture

## 4(a) Explain encryption in DBMS security (8 marks)

**Encryption** is the process of converting readable information (plaintext) into unreadable information (ciphertext) using a cryptographic algorithm and a key.

Only an authorized party with the appropriate key can decrypt the information.

### Important terms

- **Plaintext:** Original readable information.
- **Ciphertext:** Encrypted, unreadable information.
- **Encryption algorithm:** Mathematical procedure used to encrypt data.
- **Encryption key:** Value used by the algorithm.
- **Decryption:** Process of converting ciphertext back to plaintext.

### Encryption process

```text
       Original Data
        (Plaintext)
             |
             v
    +------------------+
    | Encryption       |
    | Algorithm        |
    +------------------+
             |
       Encryption Key
             |
             v
    +------------------+
    | Encrypted Data   |
    | (Ciphertext)     |
    +------------------+
             |
      Storage / Transfer
             |
             v
    +------------------+
    | Authorized User  |
    +------------------+
             |
       Decryption Key
             |
             v
       Original Data
        (Plaintext)
```

### Types of encryption

1. **Symmetric encryption:** Uses the same secret key for encryption and decryption. Example: AES.
2. **Asymmetric encryption:** Uses a public/private key pair. Example: RSA.
3. **Encryption at rest:** Protects stored database files, disks, backups, or selected columns.
4. **Encryption in transit:** Protects data moving through networks, commonly using TLS.

### Importance of encryption

- Protects confidential information.
- Reduces the risk of data interception.
- Protects stored data if storage media or backups are exposed.
- Supports regulatory and organizational security requirements.

**Important:** Encryption does not replace authentication, authorization, auditing, or good key management.

## 4(b)(i) Mention at least five levels of normalization (5 marks)

**Normalization** is the process of organizing relational database tables to reduce unnecessary redundancy and prevent insertion, update, and deletion anomalies.

### 1. First Normal Form (1NF)
- Each cell contains one atomic value.
- No repeating groups.
- Each record is uniquely identifiable.

### 2. Second Normal Form (2NF)
- Must already satisfy 1NF.
- Every non-key attribute must depend on the entire candidate key.
- No partial dependency on part of a composite key.

### 3. Third Normal Form (3NF)
- Must satisfy 2NF.
- No inappropriate transitive dependency of non-key attributes on a key.

### 4. Boyce-Codd Normal Form (BCNF)
- Stronger version of 3NF.
- For every non-trivial functional dependency `X → Y`, X must be a superkey.

### 5. Fourth Normal Form (4NF)
- Must satisfy BCNF.
- Removes problematic non-trivial multivalued dependencies.

### 6. Fifth Normal Form (5NF)
- Deals with join dependencies.
- Ensures tables can be decomposed and recombined without generating incorrect or spurious records.

**Exam tip:** If asked for five, explain 1NF, 2NF, 3NF, 4NF, and 5NF. Include BCNF as an additional form.

## 4(b)(ii) Mention five functions of a proxy server (5 marks)

A **proxy server** acts as an intermediary between a client and another server.

Functions include:

1. **Access control:** Restricts which users or systems can access services.
2. **Caching:** Stores frequently requested responses to improve performance.
3. **Traffic filtering:** Blocks requests that violate security policies.
4. **Connection management:** Manages and reuses connections to backend services.
5. **Load balancing:** Distributes requests across multiple servers.
6. **Logging and monitoring:** Records requests for auditing and troubleshooting.
7. **IP masking:** Can hide the client's direct network address from the destination.

For database proxies, emphasize connection pooling, connection limits, routing, authentication integration, and monitoring.

**Do not confuse:** A proxy server is not identical to a firewall, although it can enforce security policies.

## 4(b)(iii) Information flow in a three-tier architecture (7 marks)

Three-tier architecture separates an application into three logical layers.

### 1. Presentation tier
The user interface, such as a web browser or mobile application.

### 2. Application tier
Processes requests, validates input, applies business rules, and communicates with the database.

### 3. Data tier
Contains the database server and stored information.

### Illustration

```text
+-----------------------------+
|       PRESENTATION TIER     |
|    Browser / Mobile App     |
+-----------------------------+
              |
       HTTP / HTTPS Request
              |
              v
+-----------------------------+
|      APPLICATION TIER       |
| API / Business Logic Server |
| Authentication / Validation|
+-----------------------------+
              |
          SQL Request
              |
              v
+-----------------------------+
|           DATA TIER         |
|       DBMS / Database       |
+-----------------------------+

Response travels in reverse:

Database → Application → Presentation → User
```

### Information flow

1. User performs an action through the interface.
2. Client sends a request to the application server.
3. Application validates input and checks authorization.
4. Application executes a database query or transaction.
5. Database processes the query and returns results.
6. Application processes the results and creates a response.
7. Presentation layer displays the response to the user.

### Advantages

- Better separation of responsibilities.
- Improved security.
- Easier maintenance.
- Independent scaling of tiers.
- Centralized business logic.
- Supports different client platforms.

---

# SECTION B – QUESTION FIVE

## Server architecture, entity sets and keys, and SQL language categories

## 5(a) Explain two-tier and three-tier server architecture (9 marks)

### Two-tier architecture

The client communicates directly with the database server. The client usually contains the user interface and some application logic.

```text
+--------------------------+
|       CLIENT TIER        |
| UI + Application Logic   |
+--------------------------+
             |
        SQL Connection
             |
             v
+--------------------------+
|      DATABASE TIER       |
|       DBMS + Data        |
+--------------------------+
```

**Advantages:**
- Simple to develop and deploy.
- Fewer components.
- Suitable for small applications.
- Can have lower communication overhead.

**Disadvantages:**
- Direct database access increases security exposure.
- Difficult to scale when many clients connect.
- Business logic may be duplicated across clients.
- Connection management becomes difficult.

### Three-tier architecture

The client communicates with an application server, which communicates with the database server.

```text
+--------------------------+
|    PRESENTATION TIER     |
| Browser / Mobile App     |
+--------------------------+
             |
             v
+--------------------------+
|    APPLICATION TIER      |
| API + Business Logic     |
+--------------------------+
             |
             v
+--------------------------+
|       DATA TIER          |
|      DBMS + Data         |
+--------------------------+
```

**Advantages:**
- Better security because clients do not directly access the database.
- Centralized business logic.
- Independent maintenance and scaling.
- Supports multiple types of clients.
- Easier monitoring and management.

**Disadvantages:**
- More components to deploy and maintain.
- Additional communication can introduce latency.
- Requires more configuration.

### Main difference

In two-tier architecture, the client generally connects directly to the database.

In three-tier architecture, the application server sits between the client and database and manages requests.

## 5(b) Discuss entity sets and keys used in database systems (8 marks)

### Entity

An entity is a uniquely identifiable real-world object about which the database stores information.

Example: One particular student.

### Entity set

An entity set is a collection of similar entities.

Example: All students in a university.

### Types of keys

1. **Super key:** Any attribute or combination of attributes that uniquely identifies a record. It may contain unnecessary attributes.
2. **Candidate key:** A minimal super key. No attribute can be removed without losing uniqueness.
3. **Primary key:** The candidate key selected as the main identifier. It must be unique and NOT NULL.
4. **Alternate key:** A candidate key that was not selected as the primary key.
5. **Foreign key:** An attribute or group of attributes that references a key in another or the same table.
6. **Composite key:** A key consisting of two or more attributes.
7. **Unique key:** A database constraint that ensures values are unique.
8. **Surrogate key:** An artificial identifier with no direct business meaning, such as an auto-increment ID.

### Example

```sql
CREATE TABLE Student (
    StudentID INT PRIMARY KEY,
    NationalID VARCHAR(30) UNIQUE,
    FullName VARCHAR(100),
    DepartmentID INT,
    FOREIGN KEY (DepartmentID)
        REFERENCES Department(DepartmentID)
);
```

In this example:

- `StudentID` is the primary key.
- `NationalID` can be an alternate candidate key if it is unique and non-null.
- `DepartmentID` is a foreign key.

**Exam tip:** A primary key identifies a record in its own table. A foreign key establishes a relationship with another table.

## 5(c) Write SQL statements for DML, DDL, DCL, and TCL (8 marks)

SQL commands are grouped according to their purpose.

### 1. DDL – Data Definition Language

Used to create and modify database structures.

Common commands:
- CREATE
- ALTER
- DROP
- TRUNCATE

Examples:

```sql
CREATE TABLE Student (
    StudentID INT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL
);

ALTER TABLE Student
ADD Email VARCHAR(150);

TRUNCATE TABLE Student;

DROP TABLE Student;
```

### 2. DML – Data Manipulation Language

Used to insert, update, delete, and retrieve data.

Common commands:
- INSERT
- UPDATE
- DELETE
- SELECT (sometimes classified separately as DQL)

Examples:

```sql
INSERT INTO Student (StudentID, FullName)
VALUES (1, 'Aline');

UPDATE Student
SET FullName = 'Aline Uwase'
WHERE StudentID = 1;

SELECT * FROM Student;

DELETE FROM Student
WHERE StudentID = 1;
```

### 3. DCL – Data Control Language

Used to control access privileges.

Common commands:
- GRANT
- REVOKE

Examples:

```sql
GRANT SELECT, INSERT
ON university.Student
TO 'lecturer'@'localhost';

REVOKE INSERT
ON university.Student
FROM 'lecturer'@'localhost';
```

### 4. TCL – Transaction Control Language

Used to manage database transactions.

Common commands:
- START TRANSACTION
- COMMIT
- ROLLBACK
- SAVEPOINT

Examples:

```sql
START TRANSACTION;

UPDATE Account
SET Balance = Balance - 100
WHERE AccountID = 1;

UPDATE Account
SET Balance = Balance + 100
WHERE AccountID = 2;

COMMIT;
```

If an error occurs before committing:

```sql
ROLLBACK;
```

Using a savepoint:

```sql
START TRANSACTION;

UPDATE Account
SET Balance = Balance - 100
WHERE AccountID = 1;

SAVEPOINT after_debit;

UPDATE Account
SET Balance = Balance + 100
WHERE AccountID = 2;

ROLLBACK TO after_debit;

COMMIT;
```

**Remember:** In a real bank transfer, both the debit and credit should succeed together or both should be rolled back. This is the purpose of transaction control.

---

# FINAL REVISION CHECKLIST

Before the exam, ensure you can:

- Explain why a DBMS is better than ordinary file storage.
- Discuss database advantages and components.
- Explain different types of firewalls.
- Define all ER model terminology.
- Identify entities, attributes, keys, relationships, cardinalities, and participation constraints.
- Convert 1:N and M:N relationships into relational tables.
- Model recursive and ternary relationships.
- Explain weak entities and partial keys.
- Write SQL CREATE TABLE statements.
- Apply PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, and CHECK constraints.
- Explain encryption and distinguish symmetric from asymmetric encryption.
- Explain encryption at rest and encryption in transit.
- Describe 1NF, 2NF, 3NF, BCNF, 4NF, and 5NF.
- Explain proxy server functions.
- Draw two-tier and three-tier architectures.
- Explain super, candidate, primary, alternate, foreign, composite, and surrogate keys.
- Give SQL examples for DDL, DML, DCL, and TCL.

## Recommended study priorities

1. **ER diagrams and relational mapping:** Practise Questions 2 and 3. These require application rather than memorization.
2. **SQL and constraints:** Practise translating ER diagrams into relational tables.
3. **Security:** Revise firewalls, encryption, proxies, and access control.
4. **Architecture:** Practise drawing and explaining two-tier and three-tier systems.
5. **Definitions:** Memorize ER terminology, normal forms, key types, and SQL command groups.

## Common exam mistakes

- Drawing ER diagrams without cardinality constraints.
- Representing an M:N relationship with only one foreign key.
- Treating a weak entity's partial key as globally unique.
- Placing project supervision on the student record when it varies by project.
- Claiming a CHECK constraint can validate data across multiple tables.
- Confusing a WAF with a database firewall.
- Assuming encryption replaces authentication and authorization.
- Listing normal forms without explaining their purpose.
- Writing UPDATE or DELETE statements without a WHERE clause when only one record should change.
- Forgetting that a foreign key must reference a valid candidate or primary key.

**Final advice:** Prioritize Questions 2 and 3 for practical revision. Practise drawing each ER diagram and converting it into SQL. For theory questions, structure your answers as:

**Definition → Explanation → Example / Illustration → Advantages or Limitations.**
