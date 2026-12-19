# Database Systems CAT 2026 — Complete Answers

**Source:** `CAT_DB_2026.pdf`  
**Coverage:** Section A, Question 1 (A–F), and all questions in Section B (Questions 2–5).  
**Note:** Section B instructs students to answer any two questions. This document answers all three Section B questions for revision and reference.

---

# SECTION A — COMPULSORY QUESTION

## QUESTION ONE: School Library Database

### A. Create a database named `School_Library`

```sql
CREATE DATABASE School_Library;
```

Select the database before creating its tables:

```sql
USE School_Library;
```

### B. Create the `Books` table

The table contains a unique book identifier and its category. `Book_ID` is the primary key because each book must have a unique identifier.

```sql
CREATE TABLE Books (
    Book_ID INT PRIMARY KEY,
    Category VARCHAR(50) NOT NULL
);
```

### C. Insert the five book records

```sql
INSERT INTO Books (Book_ID, Category)
VALUES
    (101, 'Science'),
    (102, 'Mathematics'),
    (103, 'Literature'),
    (104, 'Science'),
    (105, 'History');
```

To verify the inserted records:

```sql
SELECT * FROM Books;
```

**Expected result:**

| Book_ID | Category |
|---:|---|
| 101 | Science |
| 102 | Mathematics |
| 103 | Literature |
| 104 | Science |
| 105 | History |

### D. Create the `Loans` table

`Loan_ID` is the primary key because each borrowing event has a unique identifier. `Book_ID` is a foreign key referencing `Books(Book_ID)`. This relationship allows one book to appear in multiple loan records over time.

```sql
CREATE TABLE Loans (
    Loan_ID INT PRIMARY KEY,
    Book_ID INT NOT NULL,
    Borrower_Name VARCHAR(100) NOT NULL,
    Borrow_Date DATE NOT NULL,
    CONSTRAINT fk_loans_books
        FOREIGN KEY (Book_ID)
        REFERENCES Books(Book_ID)
);
```

### E. Insert the two loan records and display each borrower's name, book category, and borrowing date

Insert the supplied records:

```sql
INSERT INTO Loans (Loan_ID, Book_ID, Borrower_Name, Borrow_Date)
VALUES
    (1, 101, 'Mugisha Ivan', '2026-12-01'),
    (2, 103, 'Kagabo AEric', '2026-12-02');
```

Join `Loans` to `Books` using their common `Book_ID`:

```sql
SELECT
    Loans.Loan_ID,
    Loans.Borrower_Name,
    Books.Category,
    Loans.Borrow_Date
FROM Loans
INNER JOIN Books
    ON Loans.Book_ID = Books.Book_ID;
```

**Expected result:**

| Loan_ID | Borrower_Name | Category | Borrow_Date |
|---:|---|---|---|
| 1 | Mugisha Ivan | Science | 2026-12-01 |
| 2 | Kagabo AEric | Literature | 2026-12-02 |

### F. Display the borrowing details for book 101

The query must show the book ID, category, loan ID, borrower's name, and borrowing date. It joins the two tables and filters the result to `Book_ID = 101`.

```sql
SELECT
    Books.Book_ID,
    Books.Category,
    Loans.Loan_ID,
    Loans.Borrower_Name,
    Loans.Borrow_Date
FROM Books
INNER JOIN Loans
    ON Books.Book_ID = Loans.Book_ID
WHERE Books.Book_ID = 101;
```

**Expected result:**

| Book_ID | Category | Loan_ID | Borrower_Name | Borrow_Date |
|---:|---|---:|---|---|
| 101 | Science | 1 | Mugisha Ivan | 2026-12-01 |

---

# SECTION B — QUESTION TWO

## A. Define a relational database and explain how it organizes data

A **relational database** is a type of database that stores data in structured tables consisting of rows and columns. Each table represents a particular entity, such as customers, products, or orders.

- **Rows (records):** Each row represents one individual instance of an entity. For example, one row in a Customers table represents one customer.
- **Columns (fields/attributes):** Each column stores a specific property of the entity, such as customer name, email address, or phone number.
- **Primary keys:** A primary key uniquely identifies each record in a table.
- **Foreign keys:** A foreign key is a field in one table that references a primary key in another table. It establishes a relationship between the tables.
- **Relationships:** Tables can be related through one-to-one, one-to-many, or many-to-many relationships.

For example, an online shop may have Customers, Products, and Orders tables. The Orders table can contain a `Customer_ID` foreign key that links each order to the customer who placed it. This allows the system to retrieve customer information together with order details without unnecessarily repeating customer data.

Relational databases organize information systematically, reduce duplication, support data integrity, and make it possible to retrieve related information using SQL.

## B. What does CRUD stand for? Name the SQL statement used for each operation and give a real-world example

CRUD represents the four basic operations performed on database records: **Create, Read, Update, and Delete**.

### 1. Create — `INSERT`

The Create operation adds new records to a database table.

**Example:** An online shop registers a new product.

```sql
INSERT INTO Products (Product_ID, Product_Name, Price, Quantity)
VALUES (1, 'Laptop', 850000, 10);
```

### 2. Read — `SELECT`

The Read operation retrieves or displays existing records from a database.

**Example:** A shop employee views all available products.

```sql
SELECT * FROM Products;
```

To retrieve only products that are in stock:

```sql
SELECT Product_Name, Price, Quantity
FROM Products
WHERE Quantity > 0;
```

### 3. Update — `UPDATE`

The Update operation modifies existing records in a database.

**Example:** A shop employee changes the price of a laptop.

```sql
UPDATE Products
SET Price = 900000
WHERE Product_ID = 1;
```

### 4. Delete — `DELETE`

The Delete operation removes existing records from a database.

**Example:** A shop removes a discontinued product.

```sql
DELETE FROM Products
WHERE Product_ID = 1;
```

**Summary:**

| CRUD operation | SQL statement | Purpose |
|---|---|---|
| Create | `INSERT` | Add a new record |
| Read | `SELECT` | Retrieve existing records |
| Update | `UPDATE` | Modify an existing record |
| Delete | `DELETE` | Remove a record |

**Important:** An `UPDATE` or `DELETE` statement should normally include a suitable `WHERE` clause. Without it, the statement may affect every record in the table.

## C. Explain the difference between SQL and an RDBMS. Give two examples of an RDBMS

**SQL (Structured Query Language)** is a standard language used to communicate with relational databases. It allows users to create database structures, insert records, retrieve information, update data, delete records, and manage permissions.

An **RDBMS (Relational Database Management System)** is software that creates, stores, manages, and controls relational databases. It executes SQL statements and provides services such as access control, transaction management, backup, recovery, and enforcement of data integrity rules.

### Differences

| SQL | RDBMS |
|---|---|
| It is a database query language. | It is database management software. |
| It is used to issue commands and retrieve or manipulate data. | It stores, organizes, manages, and protects data. |
| It defines statements such as `SELECT`, `INSERT`, `UPDATE`, and `DELETE`. | It interprets and executes SQL statements. |
| It is not itself a database management application. | It provides the environment in which relational databases operate. |

**Examples of RDBMS:**

1. **MySQL** — An open-source relational database management system commonly used in web applications.
2. **PostgreSQL** — An open-source object-relational database management system known for its standards compliance and advanced features.

Other examples include MariaDB, Oracle Database, and Microsoft SQL Server.

---

# SECTION B — QUESTION THREE

## A. Define database architecture. Explain how the choice of architecture can affect database performance and scalability

**Database architecture** refers to the structure and organization of a database system, including how users, applications, processing logic, and data storage interact.

The architecture determines where the database is stored, where application processing takes place, and how requests move between the different components.

The choice of architecture affects performance and scalability in several ways:

1. **Processing distribution:** In a single-tier architecture, most operations occur on one system. In a multi-tier architecture, responsibilities can be distributed between the client, application server, and database server. This can reduce the workload on individual components.
2. **Response time:** A well-designed architecture reduces unnecessary communication and processing. For example, application servers can process requests before sending database queries, improving efficiency.
3. **Scalability:** Multi-tier and n-tier architectures allow organizations to add application servers or database resources as the number of users and volume of data increase.
4. **Resource management:** Separating application logic from database storage allows each component to use resources more effectively.
5. **Maintenance and availability:** Separate components can be updated, monitored, or scaled independently. Redundancy and load balancing can also improve availability.

For example, a three-tier online shopping application can place the user interface on the client, business logic on an application server, and data storage on a database server. If user traffic increases, the organization can add application-server instances without redesigning the entire application.

Therefore, selecting an appropriate database architecture helps an organization achieve better performance, scalability, security, and maintainability.

## B. Design the information flow in a three-tier architecture, distinguishing between static and dynamic page requests

A **three-tier architecture** separates an application into three layers:

1. **Presentation tier:** The user interface through which users interact with the application, usually a web browser.
2. **Application tier:** The web or application server that processes requests and applies business logic.
3. **Data tier:** The database server that stores and retrieves application data.

### General three-tier architecture

```text
+-----------------------------+
|       PRESENTATION TIER     |
|       Client / Browser      |
|                             |
|  Displays pages and accepts |
|  user input                  |
+--------------+--------------+
               |
               | HTTP / HTTPS request
               v
+-----------------------------+
|       APPLICATION TIER      |
|       Web / App Server       |
|                             |
|  Routes requests, applies   |
|  business logic, and builds |
|  dynamic responses          |
+--------------+--------------+
               |
               | SQL query / result
               v
+-----------------------------+
|          DATA TIER          |
|        Database Server      |
|                             |
|  Stores and retrieves data  |
+-----------------------------+
```

### 1. Static page request

A static page contains fixed content that does not need to be generated from current database records. Examples include a basic HTML page, CSS file, JavaScript file, or logo image.

**Information flow:**

1. The user enters a URL or clicks a link in the browser.
2. The browser sends an HTTP/HTTPS request for a static resource.
3. The web server locates the requested file.
4. The server returns the file to the browser.
5. The browser renders the page.

```text
+------------------+
| Client / Browser |
+--------+---------+
         |
         | Request static page/file
         v
+------------------+
| Web Server       |
| Finds stored file|
+--------+---------+
         |
         | HTML / CSS / JS / image
         v
+------------------+
| Client / Browser |
| Renders content  |
+------------------+

Database: Not normally required
```

### 2. Dynamic page request

A dynamic page contains information generated or updated according to user input, business rules, or database records. Examples include a customer's order history, product availability, and account information.

**Information flow:**

1. The user requests a dynamic page, such as an order-history page.
2. The browser sends an HTTP/HTTPS request to the application server.
3. The application server checks the request and executes the required business logic.
4. The application server sends an SQL query to the database server.
5. The database processes the query and returns the requested records.
6. The application server uses the returned data to generate the response.
7. The server sends the generated page or data to the browser.
8. The browser displays the result.

```text
+------------------+
| Client / Browser |
+--------+---------+
         |
         | Dynamic page request
         v
+--------------------------+
| Application / Web Server |
| Applies business logic   |
+------------+-------------+
             |
             | SQL query
             v
+--------------------------+
| Database Server          |
| Retrieves requested data|
+------------+-------------+
             |
             | Query results
             v
+--------------------------+
| Application / Web Server |
| Generates dynamic page   |
+------------+-------------+
             |
             | HTML / JSON response
             v
+------------------+
| Client / Browser |
| Displays result  |
+------------------+
```

### Difference between static and dynamic requests

| Static request | Dynamic request |
|---|---|
| Returns pre-existing content or files. | Generates content based on data or processing. |
| Does not normally require database access. | Often requires database access. |
| Usually involves less server-side processing. | Requires application logic and may require database queries. |
| Example: displaying a logo or an informational HTML page. | Example: displaying a customer's latest orders. |

## C. Design the generic three-tier architecture and discuss whether it is necessary for three-level architecture

The question refers to two related but different concepts:

- **Three-tier architecture** describes how an application is divided into presentation, application, and data tiers.
- **Three-level (three-schema) architecture** describes how a database is viewed at the external, conceptual, and internal levels of data abstraction.

### 1. Generic three-tier architecture

```text
+------------------------------------+
|          PRESENTATION TIER         |
|                                    |
|  User interface / Client           |
|  - Displays information            |
|  - Accepts user input              |
+------------------+-----------------+
                   |
                   v
+------------------------------------+
|          APPLICATION TIER          |
|                                    |
|  Application / Business Logic      |
|  - Validates input                  |
|  - Applies business rules           |
|  - Processes requests               |
+------------------+-----------------+
                   |
                   v
+------------------------------------+
|              DATA TIER             |
|                                    |
|  Database Management System        |
|  - Stores records                   |
|  - Executes queries                 |
|  - Manages data integrity           |
+------------------------------------+
```

**Explanation:**

- The presentation tier provides the interface used by people.
- The application tier processes requests and enforces business rules.
- The data tier stores and manages persistent information.

### 2. Three-level database architecture

The three-level architecture, also called the ANSI/SPARC three-schema architecture, separates the user's view of data from the logical structure and physical storage of the database.

**A. External level (view level)**

This is the highest level. It describes how individual users or groups view the database. Different users can have different views of the same database.

Example: A librarian may view book and loan records, while a student may only view the books available for borrowing.

**B. Conceptual level (logical level)**

This level describes the overall logical structure of the entire database. It defines entities, attributes, relationships, and constraints without describing how the data is physically stored.

Example: The library database contains Books and Loans tables linked through `Book_ID`.

**C. Internal level (physical level)**

This is the lowest level. It describes how data is physically stored, including files, indexes, storage blocks, and access paths.

Example: The database system stores table records on disk and may use an index on `Book_ID` to improve retrieval.

### Three-level architecture diagram

```text
+--------------------------------------+
|            EXTERNAL LEVEL            |
|                                      |
|  User View 1   User View 2   User 3  |
|  (Librarian)  (Student)   (Admin)    |
+-------------------+------------------+
                    |
          External / Conceptual
                Mapping
                    |
                    v
+--------------------------------------+
|           CONCEPTUAL LEVEL           |
|                                      |
|  Overall logical database structure  |
|  Entities, attributes, relationships |
|  and constraints                     |
+-------------------+------------------+
                    |
          Conceptual / Internal
                Mapping
                    |
                    v
+--------------------------------------+
|             INTERNAL LEVEL           |
|                                      |
|  Physical files, indexes, storage,   |
|  and access paths                    |
+--------------------------------------+
```

### 3. Is the three-level architecture necessary for a three-tier architecture?

No. The three-tier application architecture and the three-level database architecture serve different purposes. They are related, but one does not require the other.

A three-tier application can use a DBMS designed around the three-level architecture. However, the application can still be organized into presentation, application, and data tiers even when the database system does not expose all three schema levels explicitly.

The three-level architecture is useful because it provides:

1. **Data abstraction:** Users do not need to understand physical storage details.
2. **Logical data independence:** Changes to the conceptual schema can be made with limited impact on external user views, where mappings allow.
3. **Physical data independence:** Changes to physical storage structures can be made without changing the conceptual schema or user applications.
4. **Multiple user views:** Different users can access appropriate views of the same database.
5. **Security:** External views can restrict which data different users are allowed to see.

**Conclusion:** Three-tier architecture organizes application components, while three-level architecture organizes database abstraction. They can be used together, but the three-level architecture is not a mandatory prerequisite for implementing a three-tier application.

---

# SECTION B — QUESTION FOUR

## A. Identify five participants in a database environment and state one responsibility of each

A database environment includes different people who contribute to the design, development, administration, and use of a database system.

1. **Database Administrator (DBA):** Manages the database system, including user permissions, security, backup, recovery, and performance.
2. **Database Designer:** Designs the database structure, including tables, attributes, relationships, keys, and constraints.
3. **System Analyst:** Studies organizational requirements and determines what the database system should do to support business processes.
4. **Application Programmer / Developer:** Develops applications and interfaces that interact with the database using SQL and programming languages.
5. **End User:** Uses the database application to enter, retrieve, update, or report information needed for daily activities.

Other participants may include database operators, system administrators, and data analysts.

## B. Explain how Kerberos uses tickets to authenticate a user requesting access to a service. Draw a clearly labelled diagram showing the main steps. With clear illustrations, discuss roles of participants in a database environment

### 1. Kerberos authentication

**Kerberos** is a network authentication protocol that uses secret-key cryptography and tickets to authenticate users and services over an insecure network. It helps users prove their identity without repeatedly sending their password across the network.

The main Kerberos components are:

- **Client/User:** The person or computer requesting access to a network service.
- **Authentication Server (AS):** Verifies the user's initial identity and issues a Ticket-Granting Ticket (TGT).
- **Ticket-Granting Server (TGS):** Uses a valid TGT to issue a service ticket for a particular service.
- **Service Server:** The server hosting the resource the user wants to access.
- **Key Distribution Center (KDC):** The trusted Kerberos authority, which includes the AS and TGS.

### 2. Main steps in Kerberos authentication

1. **Initial authentication request:** The client sends an authentication request to the Authentication Server.
2. **Ticket-Granting Ticket issuance:** After validating the request, the AS provides the client with a Ticket-Granting Ticket (TGT) and related session information. The TGT is protected so that it can be verified by the TGS.
3. **Service-ticket request:** When the client needs a particular service, it sends the TGT and an authenticator to the TGS, requesting access to that service.
4. **Service-ticket issuance:** The TGS validates the TGT and authenticator, then issues a service ticket for the requested service.
5. **Service authentication:** The client presents the service ticket and an authenticator to the service server.
6. **Access granted:** The service server validates the ticket and authenticator. If valid and authorized, it provides access to the requested service. Mutual authentication may also allow the client to verify the service server.

### Kerberos authentication diagram

```text
+-------------------+
|   CLIENT / USER   |
+---------+---------+
          |
          | 1. Initial authentication request
          v
+---------------------------+
| AUTHENTICATION SERVER (AS)|
| Part of the KDC           |
+-------------+-------------+
              |
              | 2. Ticket-Granting Ticket (TGT)
              v
+-------------------+
|   CLIENT / USER   |
+---------+---------+
          |
          | 3. TGT + authenticator + service request
          v
+---------------------------+
| TICKET-GRANTING SERVER    |
| (TGS) — Part of the KDC   |
+-------------+-------------+
              |
              | 4. Service ticket
              v
+-------------------+
|   CLIENT / USER   |
+---------+---------+
          |
          | 5. Service ticket + authenticator
          v
+---------------------------+
|       SERVICE SERVER      |
|   (e.g. Database Server)  |
+-------------+-------------+
              |
              | 6. Validate ticket;
              |    grant authorized access
              v
+---------------------------+
|       SERVICE ACCESS      |
+---------------------------+
```

### Benefits of Kerberos

- **Password protection:** The user's password is not repeatedly transmitted to each service.
- **Single sign-on (SSO):** A user can access multiple trusted services using tickets after initial authentication.
- **Mutual authentication:** The client and service can verify each other's identity.
- **Ticket-based access:** Tickets are time-limited and help reduce repeated authentication exchanges.
- **Centralized authentication:** The KDC provides a trusted point for issuing authentication tickets.

### 3. Roles of participants in a database environment

| Participant | Main role / responsibility |
|---|---|
| Database Administrator (DBA) | Controls database security, user accounts, backups, recovery, and performance. |
| Database Designer | Defines the database schema, tables, relationships, keys, and constraints. |
| System Analyst | Gathers user requirements and specifies how the database system should support the organization. |
| Application Programmer / Developer | Builds software that accesses and manipulates database records. |
| End User | Enters, retrieves, updates, and uses data through database applications. |

**Illustration of how the participants work together:**

```text
+-----------------------+
|     ORGANIZATION      |
| Business requirements |
+-----------+-----------+
            |
            v
+-----------------------+
|     SYSTEM ANALYST    |
| Identifies needs      |
+-----------+-----------+
            |
            v
+-----------------------+
|   DATABASE DESIGNER   |
| Designs database      |
+-----------+-----------+
            |
            v
+-----------------------+
| APPLICATION DEVELOPER |
| Builds application    |
+-----------+-----------+
            |
            v
+-----------------------+
|       DBA             |
| Administers database  |
+-----------+-----------+
            |
            v
+-----------------------+
|       END USERS       |
| Use the system        |
+-----------------------+
```

The DBA also works throughout the system's lifecycle, rather than only after development. End users provide feedback that can lead to changes in requirements, design, and application functionality.

## C. With clear illustrations, discuss the Kerberos and Secure Sockets Layer security process

Kerberos and Secure Sockets Layer (SSL) address different security needs. Kerberos provides authentication using tickets, while SSL is the historical name for a protocol family designed to secure communication over a network. In modern systems, SSL has been superseded by **Transport Layer Security (TLS)**. The term SSL is still commonly used informally when referring to TLS certificates and HTTPS.

### 1. Kerberos security process

Kerberos authenticates users and services through a trusted Key Distribution Center (KDC).

**Process:**

1. The client requests authentication from the Authentication Server (AS).
2. The AS verifies the client's initial credentials and issues a Ticket-Granting Ticket (TGT).
3. The client presents the TGT to the Ticket-Granting Server (TGS) to request access to a particular service.
4. The TGS validates the TGT and issues a service ticket.
5. The client presents the service ticket to the target service.
6. The service validates the ticket and authenticator and grants access if the request is valid and authorized.

**Kerberos process diagram:**

```text
+--------+       Authentication request       +---------+
| Client | ---------------------------------> |   AS    |
+--------+                                    +---------+
    ^                                             |
    |          Ticket-Granting Ticket (TGT)        |
    +---------------------------------------------+

+--------+       TGT + service request        +---------+
| Client | ---------------------------------> |   TGS   |
+--------+                                    +---------+
    ^                                             |
    |              Service ticket                 |
    +---------------------------------------------+

+--------+       Service ticket + authenticator +---------------+
| Client | ------------------------------------> | Service       |
+--------+                                       | Server        |
    |                                            +---------------+
    |                                                   |
    |             Authenticated / authorized             |
    +<--------------------------------------------------+
```

**Security services provided by Kerberos:**

- Authenticates users and services.
- Supports single sign-on.
- Uses encrypted tickets and session keys.
- Reduces the need to transmit passwords repeatedly.
- Can provide mutual authentication.

### 2. SSL/TLS security process

SSL/TLS protects data exchanged between a client and a server. It provides encryption, integrity protection, and server authentication. Modern HTTPS connections use TLS.

**Process:**

1. **Client hello:** The client contacts the server and proposes supported TLS versions, cryptographic algorithms, and other connection parameters.
2. **Server hello:** The server selects compatible parameters and responds.
3. **Server authentication:** The server provides its digital certificate. The client checks that the certificate is valid, trusted, matches the server's hostname, and has not expired.
4. **Key establishment:** The client and server perform a key-exchange process to establish shared session keys. Modern TLS commonly uses ephemeral Diffie–Hellman key exchange.
5. **Secure connection established:** Both sides confirm that the handshake has completed successfully.
6. **Encrypted data transfer:** Application data is protected using symmetric authenticated encryption. Integrity and confidentiality are maintained during transmission.

**SSL/TLS process diagram:**

```text
+------------------+                         +------------------+
| CLIENT / BROWSER |                         | WEB SERVER       |
+--------+---------+                         +--------+---------+
         |                                            |
         | 1. Client Hello                            |
         |------------------------------------------->|
         |                                            |
         | 2. Server Hello + Digital Certificate     |
         |<-------------------------------------------|
         |                                            |
         | 3. Validate certificate                    |
         |                                            |
         | 4. Key exchange / establish session keys  |
         |<------------------------------------------>|
         |                                            |
         | 5. Handshake confirmation                 |
         |<------------------------------------------>|
         |                                            |
         | 6. Encrypted application data             |
         |<==========================================>|
         |                                            |
+--------+---------+                         +--------+---------+
| Secure Client    |                         | Secure Server    |
+------------------+                         +------------------+
```

### 3. Difference between Kerberos and SSL/TLS

| Kerberos | SSL/TLS |
|---|---|
| Primarily provides network authentication. | Primarily secures communication between endpoints. |
| Uses tickets issued by a trusted KDC. | Uses a handshake to authenticate the server and establish session keys. |
| Supports single sign-on in a trusted domain. | Protects data exchanged over a connection, commonly HTTPS. |
| Uses symmetric-key cryptography in its ticket-based authentication design. | Uses certificates and key exchange, then symmetric encryption for application data. |
| Commonly used in enterprise networks and domain environments. | Commonly used for websites, APIs, and other network connections. |

**Conclusion:** Kerberos establishes the identity of users and services through a ticket-based authentication system. TLS protects information while it travels between a client and a server. They can complement one another: Kerberos can authenticate a user, while TLS protects the network connection carrying application data.

---

# SECTION B — QUESTION FIVE

## A. Briefly explain how a file-based system and a DBMS each store, retrieve, and update records

### File-based system

A file-based system stores information in separate files managed by individual applications or departments. Each application is responsible for reading, writing, and updating its own files.

- **Storage:** Records are stored in files such as text files, spreadsheets, or application-specific data files.
- **Retrieval:** An application searches or reads the relevant file to find required records.
- **Updating:** The application modifies the file directly, replacing or changing stored information.

For example, the Finance Department may keep customer information in one spreadsheet while the Sales Department maintains a separate spreadsheet containing similar information.

### Database Management System (DBMS)

A DBMS stores related information in a structured database and provides a central system for managing access to the records.

- **Storage:** Data is stored in structured tables or other database structures managed by the DBMS.
- **Retrieval:** Users and applications execute queries, commonly SQL statements, to retrieve required records.
- **Updating:** Users execute controlled operations such as `INSERT`, `UPDATE`, and `DELETE` to change records.

For example, both Finance and Sales can use the same customer database, subject to their assigned permissions.

### Comparison

| File-based system | DBMS |
|---|---|
| Data is stored in separate files. | Data is stored in a centrally managed database. |
| Each application may manage its own data. | A DBMS provides shared data management. |
| Retrieval often depends on application-specific procedures. | Data can be retrieved using queries such as SQL. |
| Updates may need to be repeated in multiple files. | Authorized users can update shared records centrally. |
| Greater risk of duplication and inconsistent data. | Constraints and centralized control help reduce duplication and inconsistency. |

## B. Two departments need to access and update the same records. Use clearly labelled diagrams to show how the departments access data in each approach. Compare the two approaches in terms of data duplication, consistency, and access control

### 1. File-based approach

In a file-based system, each department may maintain its own copy of the records. The departments update their separate files independently.

**Diagram:**

```text
             +----------------------+
             |   CUSTOMER RECORDS   |
             |    (Same subject)    |
             +----------+-----------+
                        |
              +---------+---------+
              |                   |
              v                   v
+-----------------------+  +-----------------------+
|     SALES DEPARTMENT  |  |   FINANCE DEPARTMENT  |
|                       |  |                       |
| Sales_Customer.xlsx   |  | Finance_Customer.xlsx |
|                       |  |                       |
| Own copy of records   |  | Own copy of records   |
+-----------------------+  +-----------------------+
              |                   |
              v                   v
       Updates its file     Updates its file

       Copies may become different or inconsistent.
```

**Explanation:**

- Each department stores its own copy of the data.
- When Sales updates a customer's telephone number, Finance may still have the old number.
- Staff may need to copy or exchange files to keep information synchronized.
- Different files may have different access permissions, but security and access control may be managed separately by each application or file system.

### 2. DBMS approach

In a DBMS approach, both departments access a shared database. Their permissions determine which records or operations they can use.

**Diagram:**

```text
+-----------------------+       +-----------------------+
|   SALES DEPARTMENT    |       |  FINANCE DEPARTMENT   |
|                       |       |                       |
| Sales Application     |       | Finance Application   |
+-----------+-----------+       +-----------+-----------+
            |                               |
            | Read / authorized update      |
            |                               |
            +---------------+---------------+
                            |
                            v
              +---------------------------+
              |       SHARED DBMS         |
              |                           |
              |   Central Customer Table  |
              |                           |
              |   Access Control          |
              |   Constraints             |
              |   Transaction Management  |
              +---------------------------+
                            |
                            v
              +---------------------------+
              |     CONSISTENT RECORDS    |
              +---------------------------+
```

**Explanation:**

- Both departments access the same centrally managed records.
- Changes made by an authorized user are stored in the shared database.
- The DBMS manages concurrent access and transactions to help prevent conflicting updates.
- Roles and permissions can restrict what each department is allowed to view or change.

### 3. Comparison of the two approaches

| Aspect | File-based system | DBMS |
|---|---|---|
| Data duplication | High risk because departments may keep separate copies. | Reduced because departments can share centrally managed records. |
| Data consistency | Updates may not be reflected in every file, leading to conflicting information. | Constraints and transaction management help maintain consistency. |
| Access control | Often managed separately for individual files and applications. | Centralized user accounts, roles, and permissions can control access. |
| Concurrent access | Simultaneous updates can be difficult to coordinate. | DBMS concurrency control manages simultaneous transactions. |
| Data sharing | Files may need to be copied or manually exchanged. | Authorized departments can access shared data directly. |

**Conclusion:** A DBMS is generally more suitable when several departments need to access and update the same records. It reduces unnecessary duplication, improves consistency, and provides centralized access control.

## C. Identify three core components of a DBMS and explain how they work together to process a request. Then discuss two characteristics of an advanced database system and explain how each would benefit the organization

### 1. Three core components of a DBMS

Three important DBMS components are the **query processor**, **storage manager**, and **transaction manager**.

#### A. Query processor

The query processor receives and interprets database queries. It checks SQL syntax, validates references, determines an efficient execution plan, and coordinates execution.

For example, when a user executes:

```sql
SELECT * FROM Customers
WHERE Customer_ID = 10;
```

the query processor parses and plans the request.

#### B. Storage manager

The storage manager controls how data is stored, retrieved, and updated on physical storage. It manages database files, indexes, buffers, and access to stored records.

For example, it locates the record for `Customer_ID = 10` and retrieves the required data.

#### C. Transaction manager

The transaction manager coordinates database transactions and helps maintain reliability when several users access or modify data. It supports transaction properties such as atomicity, consistency, isolation, and durability (ACID).

For example, it helps ensure that an update is completed correctly or rolled back if a failure occurs before the transaction completes.

### 2. How the components work together to process a request

When a user submits a database request:

1. The query processor receives and checks the SQL statement.
2. The query processor determines how the request should be executed.
3. The transaction manager coordinates the transaction and manages concurrency and recovery requirements.
4. The storage manager accesses the necessary files, indexes, or records.
5. The requested data is returned through the DBMS to the user or application.
6. If the request changes data, the transaction manager coordinates a commit or rollback as appropriate.

**Diagram:**

```text
+---------------------------+
|       USER / APP          |
| Submits SQL request       |
+-------------+-------------+
              |
              v
+---------------------------+
|      QUERY PROCESSOR      |
| Parses, validates, plans  |
| and executes the query   |
+-------------+-------------+
              |
              v
+---------------------------+
|     TRANSACTION MANAGER   |
| Coordinates transactions |
| Concurrency and recovery |
+-------------+-------------+
              |
              v
+---------------------------+
|       STORAGE MANAGER     |
| Accesses files, indexes,  |
| buffers and stored data   |
+-------------+-------------+
              |
              v
+---------------------------+
|      DATABASE STORAGE     |
| Tables, records, indexes  |
+-------------+-------------+
              |
              | Results / status
              v
+---------------------------+
|       USER / APP          |
| Receives response         |
+---------------------------+
```

### 3. Two characteristics of an advanced database system and their benefits

#### A. Scalability

Scalability is the ability of a database system to handle increasing amounts of data, more users, and higher workloads without unacceptable loss of performance.

**Benefits to the organization:**

- Supports organizational growth and increasing data volumes.
- Allows the system to serve more users.
- Helps maintain acceptable response times as demand increases.
- Reduces the need to replace the entire system when the organization expands.

For example, an online shop can scale its database resources as the number of customers and transactions grows.

#### B. High availability and fault tolerance

High availability is the ability of a database system to remain accessible when failures occur. Fault tolerance is the ability to continue operating, or recover reliably, despite hardware, software, or network problems.

These capabilities may be supported by replication, failover, backups, and recovery mechanisms.

**Benefits to the organization:**

- Reduces service interruptions.
- Helps prevent loss of important business data.
- Supports continuity of operations.
- Improves reliability for staff and customers.

For example, a business can use database replication and automated failover so that a standby database can take over when the primary database server becomes unavailable.

**Conclusion:** The query processor, storage manager, and transaction manager work together to execute database requests reliably. Scalability and high availability help an organization support growth and maintain access to important information.

---

# Quick Revision Summary

| Topic | Key point |
|---|---|
| Relational database | Stores structured data in related tables of rows and columns. |
| Primary key | Uniquely identifies each row in a table. |
| Foreign key | References a key in another table and establishes a relationship. |
| SQL | Language used to define, query, and manipulate relational data. |
| RDBMS | Software that manages relational databases and executes SQL. |
| CRUD | Create (`INSERT`), Read (`SELECT`), Update (`UPDATE`), Delete (`DELETE`). |
| Database architecture | Organization of database and application components. |
| Three-tier architecture | Presentation tier, application tier, and data tier. |
| Three-level architecture | External, conceptual, and internal levels of data abstraction. |
| Kerberos | Ticket-based network authentication using a KDC, AS, and TGS. |
| SSL/TLS | Protects network communication through authentication, key establishment, encryption, and integrity protection. |
| File-based system | Separate application-managed files; greater risk of duplication and inconsistency. |
| DBMS | Centrally managed data with query processing, access control, and transaction management. |
| Query processor | Parses, validates, plans, and executes queries. |
| Storage manager | Manages access to stored data and indexes. |
| Transaction manager | Coordinates transactions, concurrency, and recovery. |
| Scalability | Ability to handle growing data and workloads. |
| High availability | Ability to keep services accessible despite failures. |

---

# Important SQL Notes

1. The SQL in Question One uses common MySQL-compatible syntax.
2. Run `CREATE DATABASE` first, then `USE School_Library`, then create the tables and insert records in the order shown.
3. Create `Books` before `Loans`, because `Loans.Book_ID` references `Books.Book_ID`.
4. Insert the book records before inserting the loan records, so the foreign-key references already exist.
5. The sample loan data uses the borrower name exactly as printed in the question: `Kagabo AEric`.
6. If your DBMS does not support `USE`, select the database through its interface or connect directly to `School_Library`.
7. The question paper's Section B says to answer any two questions in an examination. This file includes Questions Two, Three, Four, and Five so that all are available for study.
