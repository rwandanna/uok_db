# Advanced Database Design & Management: 2-Hour Exam Study Brief

Built from Dr. Rwigema's lecture slides (Chapters 1 to 6, plus the Systems Analysis & Design section). Read it top to bottom with a timer. Each block ends with a **Can you answer this?** check, so you practise recalling instead of just re-reading.

**How the exam is likely to work:** the final is 50% of your grade, and this material typically produces three kinds of questions: (1) define, list or compare, (2) draw or label a diagram, (3) take a messy table and normalize it step by step. Normalization (Block 5) is the highest-value skill. Protect that time.

## Your 2-hour plan

| Time | Block | Focus |
| --- | --- | --- |
| 0:00 to 0:15 | 1 | Database basics and file-based systems |
| 0:15 to 0:35 | 2 | DBMS: components, pros/cons, views, roles |
| 0:35 to 0:55 | 3 | Architecture, dependencies, SQL languages |
| 0:55 to 1:15 | 4 | Data modeling and keys |
| 1:15 to 1:40 | 5 | Normalization (most important) |
| 1:40 to 1:50 | 6 | Systems analysis and design (SDLC) |
| 1:50 to 2:00 | 7 | Mock exam and last-minute checklist |

Tip: in each block, spend the first two-thirds reading and the last third covering the page and answering the check questions out loud.

## Block 1 (0:00 to 0:15): Database basics and file-based systems

### What a database is

A **database** is a collection of related data organized so it can be easily accessed, managed and updated. **Data** is raw facts (a name, a district). **Information** is data organized so humans can understand it. A **database system** is the whole environment: data, DBMS software, hardware, users.

### Why use a database (memorize these seven)

Reduce redundancy, avoid inconsistency, share data, enforce standards, apply security restrictions, maintain integrity, provide data independence.

**Integrity** means the data is trustworthy and accurate, protected from unauthorized modification.

### The quality of a good database

Organization of data, efficient retrieval, reliable storage, consistency, sharing, structure.

### File-based systems

A **file-based system** is a collection of application programs where **each program defines and manages its own data**. Example from the slides: HR, Accounts and Production departments each keep separate data pools with no link between them.

**Advantages (few, and a favourite trick question):** no external storage needed, no highly technical person needed, high processing speed compared with a DBMS, low cost.

**Disadvantages (learn each with a one-line definition):**

| Problem | Meaning |
| --- | --- |
| Data redundancy | Multiple copies of the same data; wastes storage and means every copy must be updated |
| Data inconsistency | Different files hold different values for the same thing. **Redundancy leads to inconsistency** |
| Data isolation / separation | Data sits in separate files, so it is hard to access or update across them |
| Data atomicity | A record is either entered as a whole or not at all (file systems cannot guarantee this) |
| Data dependence | File structure is coupled to the application program that created it |
| Program maintenance | Changing a field's size or type forces you to modify the program |
| Poor data sharing | Each program uses private files; no sharing among network users |
| Poor security | Anyone can change or delete data (the slides call this the most complicated problem) |
| Incompatible file formats | Structure depends on the programming language used |
| Inflexibility | Hard to organize and query data; more and more application programs |

**Solution:** a DBMS, which gives sharing, consistency, integrity, security, higher productivity, better backup and recovery, and data independence.

**Can you answer this?** (a) Explain why redundancy causes inconsistency. (b) Why is changing a file's structure harder in a file system than in a DBMS? (c) Name three advantages and five disadvantages of file-based systems.

## Block 2 (0:15 to 0:35): The DBMS

### Definition

A **DBMS** is software that allows creation, definition and manipulation of a database. It also provides protection and security and keeps data consistent with multiple users. Examples: MySQL, Oracle, Microsoft Access, SQL Server, FileMaker.

### Five components of a DBMS

1. **Hardware:** PCs up to networks of computers, plus storage and I/O devices.
2. **Software:** the DBMS plus operating system, network software and application programs.
3. **Data:** numeric and non-numeric (characters, dates, logical values).
4. **Users (people):** application programmers, database administrator, end users.
5. **Procedures:** instructions and rules for designing and using the database, e.g. installing the DBMS, logging on, making backups, generating reports. The **database access language** is how users enter, change and retrieve data.

### Advantages and disadvantages

**Advantages:** minimal duplication, easy retrieval, concurrency (many users at once), security control, integrity, backup and recovery, data independence, automatic query optimization, reduced development and maintenance time, report writers.

**Disadvantages:** complexity, size, cost of the DBMS, extra hardware cost, cost of conversion, staff training cost, need to appoint technical staff, database damage, higher impact of a failure (everything is in one place).

### The database approach

The database is a **shared collection of logically related data**, integrated with minimum duplication. It is no longer owned by one department; it is a **shared corporate resource**. It stores the operational data **and a description of that data** (metadata).

**Building blocks:** a **column** is a field (e.g. student name), a **row** is a record (data across columns), a **table** is a logical group of columns.

### Characteristics of a database

Organized/related, shared, persistent, valid (correct), secure, consistent, non-redundant, independent (changes at one level do not affect others), easily accessible, recoverable, flexible to change.

### Database views

A **view** is a searchable object defined by a query. It stores **no data** (it is a "virtual table"), can combine data from several tables using joins, and can show just a subset.

|  | Points |
| --- | --- |
| Characteristics | Built from one or more source tables; defined with a SELECT statement; generally read-only; needs no extra storage |
| Benefits | **Security** (hide confidential columns), **simplicity** (a flattened view avoids complex joins), **space** (data stored once) |
| Disadvantages | **Performance** (the defining query reruns each time the view is used); **modifications** (not all views allow INSERT/UPDATE/DELETE, and complex multi-table views are generally read-only) |

### Roles in the database environment

- **Data Administrator (DA):** long-range planning, policies, standards and data models; consults managers on data requirements and access rules.
- **Database Administrator (DBA):** keeps the database available, monitors performance, controls privileges and permissions, backup and recovery, security, plans for expansion.
- **Database Designer** (logical and physical): decides what data is stored and the structures that represent it; advises developers on DBMS specifications.
- **Application Programmer:** writes and tests application programs (using 4GLs), packages new applications, restarts failed jobs.
- **End users:** **naive** (no technical knowledge, use simple interfaces) and **sophisticated** (know the database structure and DBMS facilities).

**Database design rules (8 steps):** determine the purpose, find and organize the information, divide it into tables, turn items into columns, specify primary keys, set up table relationships, refine the design, apply normalization rules.

**Can you answer this?** (a) List the five components of a DBMS. (b) Compare a DA and a DBA. (c) Why is a view called a virtual table, and give two benefits and two limits.

## Block 3 (0:35 to 0:55): Architecture, dependencies and SQL languages

### Client/server architectures

**DBMS architecture** is the way data is viewed by users.

- **Two-tier:** clients talk directly to the database server. The **front-end** has forms, report writers and GUI tools; the **back-end** manages access structures, query evaluation and optimization, concurrency control and recovery. They connect through SQL or an application program interface.
- **Three-tier:** thin client (user interface only) then **application/web server** (business logic and web connectivity) then **database server** (the DBMS). The middle layer passes partially processed data between client and database. Most common for web applications. **Advantages:** easy to modify without affecting other modules, fast communication, good performance.

### ANSI-SPARC three-level architecture

**Why three levels?** Users get independent customized views, physical storage details are hidden, and the DBA can change storage or the global structure without breaking users' views. This is the basis of **data independence**.

| Level | Also called | What it shows |
| --- | --- | --- |
| **External** | View level | Each user's customized view; hides the rest of the database; gives security by showing only needed data; allows many users at once |
| **Conceptual** | Logical/community level | The whole logical structure: what data, and relationships. Ignores physical implementation. A buffer between external and internal. Only the DBA modifies it |
| **Internal** | Physical level | How data is actually stored and organized for access. The most technical level |

Slide example: the Finance Department sees only ID, Name, Age, Salary and the Switchboard sees FirstName, LastName, Job\_title, Number (external). Both map onto one employee table with Id, Fname, Sname, DOB, J\_title, Empl\_date, Scale, Tel\_no (conceptual). That table is physically an array of structs, with indexes (internal).

### Functional dependencies (needed for normalization)

A **functional dependency (FD)** X → Y means X uniquely determines Y. X is the **determinant**, Y is the **dependent**. Examples: ISBN → Title; StdID → StdName, SchoolName, Address.

| Type | Rule | Example |
| --- | --- | --- |
| **Trivial** | Y is a subset of X | {A, B} → B |
| **Non-trivial** | Y is not a subset of X | StdID → StdName |
| **Full** | Y depends on all of X; removing any attribute breaks it | {SSN, PNUMBER} → HOURS |
| **Partial** | Y depends on only part of a composite key | {SSN, PNUMBER} → ENAME, because SSN → ENAME alone |
| **Transitive** | X → Y and Y → Z (but Y does not → X), so X → Z indirectly | SSN → DNUMBER → DMGRSSN |
| **Multivalued** | One or more rows imply the presence of other rows in the same table |  |

**Memory hook:** partial = part of the key (breaks 2NF). Transitive = through a non-key attribute (breaks 3NF).

### Database languages (SQL families)

| Language | Purpose | Commands |
| --- | --- | --- |
| **DDL** (Definition) | Create, modify, remove objects (tables, indexes, users) | CREATE, ALTER, DROP |
| **DML** (Manipulation) | Select, insert, delete, update data | SELECT, INSERT, UPDATE, DELETE |
| **DCL** (Control) | Authorization and access | GRANT, REVOKE, DENY |
| **TCL** (Transaction control) | Manage changes made by DML | COMMIT, ROLLBACK, SAVEPOINT, SET TRANSACTION |

- `GRANT SELECT ON HR.employees TO Joe` adds a permission. The `GRANT OPTION FOR` clause lets the user pass it on.
- `REVOKE SELECT ON HR.employees FROM Joe` removes it. `CASCADE` also revokes it from anyone Joe granted it to.
- `DENY DELETE ON HR.employees TO Matthew` explicitly blocks a permission, even one inherited through a role.
- **COMMIT** saves permanently (cannot be undone). **ROLLBACK** undoes uncommitted changes. **SAVEPOINT** marks a point you can roll back to. **SET TRANSACTION** names a transaction.

**Can you answer this?** (a) Draw the three levels and say who sees each. (b) Give an example of a partial and a transitive dependency. (c) Which language does GRANT belong to, and how does DENY differ from REVOKE?

## Block 4 (0:55 to 1:15): Data modeling and keys

A **data model** is the logical structure of a database: entities, attributes, relationships and constraints (NOT NULL, UNIQUE, PRIMARY KEY, FOREIGN KEY).

### Categories of data models

| Model | Key idea | Notes |
| --- | --- | --- |
| **Hierarchical** | Tree: one parent per child, many children per parent | Easy to understand and fast, but only one parent, many-to-many unsupported, deleting a parent deletes its children, pointers waste space. Used by IBM IMS in the 60s and 70s |
| **Network** | Graph: a record can have **more than one parent** | Same as hierarchical but graph-shaped |
| **Relational** | Data and relationships stored in related tables (rows = tuples/records, columns = attributes) | The dominant model |
| **Object-oriented** | Information stored as objects, as in OO programming | Not widely developed; an approach rather than a technology |
| **Entity-relationship** | The conceptual view: real-world entities and associations | Good for design at view level |

### ER model concepts

- **Entity:** an identifiable real-world object (student, course). An **entity set** is entities of the same type.
- **Attribute types:** **simple** (atomic, e.g. phone number), **composite** (made of parts, e.g. name = first + middle + last), **single-valued** (e.g. SSN), **multi-valued** (e.g. several phone numbers), **derived** (calculated, not stored, e.g. age from date of birth).
- **Cardinality:** one-to-one, one-to-many, many-to-one, many-to-many.

### ER diagram symbols (Chen)

Rectangle = entity. Ellipse = attribute. **Double ellipse = multi-valued.** **Dashed ellipse = derived.** Composite attributes branch like a tree. The primary key is **underlined**. The slides also show **crow's foot** notation for cardinality.

### Three levels of data model (very examinable)

| Feature | Conceptual | Logical | Physical |
| --- | --- | --- | --- |
| Entity names | Yes | Yes |  |
| Relationships | Yes | Yes |  |
| Attributes |  | Yes |  |
| Primary keys |  | Yes | Yes |
| Foreign keys |  | Yes | Yes |
| Table names |  |  | Yes |
| Column names and data types |  |  | Yes |

- **Conceptual:** highest-level entities and relationships only. No attributes, no keys.
- **Logical:** all attributes, primary and foreign keys; **normalization happens here**. Steps: specify primary keys, find relationships, find attributes, resolve many-to-many relationships, normalize.
- **Physical:** how it is built: tables, columns, data types, constraints. **Denormalization may occur** here. Steps: entities become tables, relationships become foreign keys, attributes become columns.
- Always design in the order conceptual, logical, physical, because complexity increases each step.

### Keys

| Key | Definition |
| --- | --- |
| **Key** | Any attribute(s) that uniquely identify each record |
| **Super key** | Any combination of fields that uniquely identifies a record (a superset of a candidate key) |
| **Candidate key** | The **minimal** super key: the fewest fields that still identify each record |
| **Primary key** | The candidate key the designer **chooses**. Cannot be null |
| **Foreign key** | A primary key of one table appearing in another to create a relationship |
| **Compound key** | Two or more columns combined to identify a record; individually they are not keys in that table (e.g. STUDENT\_ID + COURSE\_ID in STUDENT\_COURSE) |
| **Composite key** | Like compound, but each column is itself a key in that table |
| **Surrogate key** | System-generated identifier with no business meaning, hidden from users |

How to remember: super key ⊇ candidate key ⊇ primary key (one of the candidates).

### ER to relational mapping

Entities become tables, attributes become columns, relationships are represented by a common attribute (the foreign key).

**Can you answer this?** (a) Give three differences between the logical and physical model. (b) Difference between super, candidate and primary key. (c) How do you resolve a many-to-many relationship?

## Block 5 (1:15 to 1:40): Normalization

**Normalization** is a systematic way of decomposing tables to remove redundancy and the three anomalies. Result: tables without needless duplication. Most databases should reach **3NF or BCNF**.

### The three anomalies (use the student/course table in the slides)

| Anomaly | Meaning | Example |
| --- | --- | --- |
| **Update** | Duplicated data is changed in some places but not all | Jones moves; must edit every Jones row |
| **Delete** | Deleting a row loses other facts | Last student leaves a course, and the course information is lost |
| **Insert** | You cannot add one fact without another being present | Cannot add a course with no students |

### Normal forms at a glance

| Form | Rule | Fixes |
| --- | --- | --- |
| **1NF** | Every column holds a single atomic value; no repeating groups | Multi-valued cells |
| **2NF** | In 1NF **and** no non-key attribute depends on only **part** of the key | Partial dependencies |
| **3NF** | In 2NF **and** no **transitive** dependency of non-key attributes | Transitive dependencies |
| **BCNF** | For every FD X → Y: it is trivial **or X is a super key** | Anomalies left in 3NF |

**Shortcut:** a table in 1NF with a **single-attribute primary key** is automatically in 2NF.\
**BCNF phrase to memorize:** every attribute must be "a fact about the key, the whole key, and nothing but the key." (Key = 1NF, whole key = 2NF, nothing but the key = 3NF/BCNF.)

### Worked example (the lecturer's Module / Dept / Lecturer / Text table)

Unnormalized: each module has a list of texts in one cell, e.g. M1 has "T1, T2".

**Step 1, to 1NF:** split so each row has one text. Rows: (M1, D1, L1, T1), (M1, D1, L1, T2), (M2, D1, L1, T1), (M2, D1, L1, T3), (M3, D1, L2, T4), (M4, D2, L3, T1), (M4, D2, L3, T5), (M5, D2, L4, T6). Primary key is **{Module, Text}**.

Problems still in 1NF: cannot add a module with no texts (insert), changing M1's lecturer means editing two rows (update), deleting M3 also deletes L2 (delete).

**Step 2, to 2NF:** find partial dependencies. {Module} → {Lecturer, Dept}, and Module is only part of the key. Split into:

- **2NFa** (Module, Dept, Lecturer), key Module
- **2NFb** (Module, Text), key {Module, Text}

This fixes the insert and update problems. The delete problem remains. Remaining problems in 2NFa: cannot add a lecturer who teaches nothing, changing L1's department means editing two rows, deleting M3 deletes L2.

**Step 3, to 3NF:** find transitive dependencies. {Module} → {Lecturer} and {Lecturer} → {Dept}, so Module → Dept is transitive. Split 2NFa into:

- **3NFa** (Lecturer, Dept), key Lecturer
- **3NFb** (Module, Lecturer), key Module

Now all three anomalies are resolved for this relation. Note the slide's warning: **3NF can still have anomalies**, which is why BCNF exists.

**The general decomposition rule from the slides:** for an FD A → B with A ∩ B empty, let C be all other attributes. Split R into R1 = (C ∪ A) and R2 = (A ∪ B). The original is recovered by a **natural join** of R1 and R2.

### BCNF worked example (Author / Nationality / Book title / Genre / Pages)

FDs: Author → Nationality; Book title → Genre, Number of pages. The only key is {Author, Book title}. Both FDs have a left side that is **not a super key**, so the table violates BCNF.

Decompose in two steps, repeating until every table passes:

1. Find a non-trivial FD X → Y where X is not a super key. Split into (X, Y) and (X, the remaining attributes).
2. Repeat on any table that still violates.

Result: **(Author, Nationality)**, **(Book title, Genre, Pages)**, **(Author, Book title)**. All three are in BCNF.

### Exam method for any normalization question

1. Write down the primary key and list every FD.
2. Check 1NF: any multi-valued cells or repeating groups? Split.
3. Check 2NF: any non-key attribute depending on part of the key? Split.
4. Check 3NF: any non-key attribute depending on another non-key attribute? Split.
5. Check BCNF: is every determinant a super key? If not, decompose.
6. State each resulting table with its primary key and foreign keys. Say which anomaly each step removes. Show that a natural join recovers the original.

**Can you answer this?** (a) Define the three anomalies with your own example. (b) Why is a single-key table in 1NF automatically 2NF? (c) Normalize any table from the slides without looking, then check.

## Block 6 (1:40 to 1:50): Systems analysis and design

This section of the deck is about the broader process around building a database system.

- **Information systems analysis and design** is a structured method for creating and maintaining systems that perform business functions. The **systems analyst** works from an understanding of the organization and of how to exploit technology.
- **System:** an interrelated set of components working together for a purpose. **Nine characteristics:** components, interrelated components, boundary, purpose, environment, interfaces, constraints, input, output.
- **Concepts:** **decomposition** (break into subsystems), **modularity** (modules of uniform size), **coupling** (dependence between subsystems; lower is better), **cohesion** (how well a subsystem performs a single function; higher is better).
- **Data vs information:** data is raw facts; information is data organized so humans understand it.
- **Approaches:** **process-oriented** (focus on flow and transformation of data, data flow diagrams, but data files are tied to specific applications) vs **data-oriented** (ideal organization of data, independent of how it is used; gives application independence).
- **Analyst skills:** analytical, technical, managerial, interpersonal.
- **Four types of information systems:** **TPS** (automates transactions), **MIS** (turns TPS data into meaningful reports), **DSS** (supports decision makers interactively), **Expert Systems** (replicate an expert's decision-making).
- **SDLC, 7 stages in the slides:** planning, requirements, design, development, testing, deployment, maintenance, then feedback restarts the cycle. The textbook version has four phases: **planning and selection, analysis, design (logical then physical), implementation and operation**. Phases need not be strictly sequential.
- **Alternatives to SDLC:** **prototyping** (build a scaled-down working version; users get involved), **RAD** (uses prototyping to delay design until requirements are clear), **JAD** (users, managers and analysts work together in structured meetings over several days).

**Can you answer this?** Differentiate coupling and cohesion; list the four information system types with one purpose each; list the SDLC stages in order.

## Block 7 (1:50 to 2:00): Mock exam

Cover the answers and write your own first.

### Short questions

1. Define a database and a DBMS. *(Database: shared collection of logically related data organized for access and update. DBMS: software to create, define and manipulate it, with security and consistency.)*
2. Name five problems of file-based systems. *(Redundancy, inconsistency, isolation, data dependence, poor security, incompatible formats.)*
3. What does the external level provide? *(User-specific views, security by hiding data, support for many users.)*
4. DDL vs DML vs DCL vs TCL. *(Structure / data / permissions / transactions.)*
5. Difference between candidate and primary key. *(Candidate = any minimal unique identifier; primary = the one the designer picks.)*
6. What is a partial dependency and which normal form removes it? *(Non-key attribute depends on part of a composite key; 2NF.)*
7. What is a transitive dependency and which form removes it? *(X → Y → Z via a non-key; 3NF.)*
8. State the BCNF condition. *(For every non-trivial FD X → Y, X must be a super key.)*
9. Name two disadvantages of views. *(Performance cost because the query reruns; many views cannot be updated.)*
10. What is a surrogate key? *(System-generated, meaningless identifier hidden from users.)*

### Long questions

- **A.** Explain the ANSI-SPARC three-level architecture and how it achieves data independence. Include a diagram. (Cover each level, the mappings, and why changing one level leaves the others unaffected.)
- **B.** Compare conceptual, logical and physical data models and state at which stage normalization and denormalization occur.
- **C.** Given a table with a composite key and mixed dependencies, normalize to 3NF and test for BCNF, naming each anomaly removed.

### Last-minute checklist

- Can I list the 5 DBMS components, 4 SQL language families and 3 levels of ANSI-SPARC?
- Can I state 1NF, 2NF, 3NF and BCNF in one line each and run the six-step method?
- Can I distinguish super, candidate, primary, foreign, compound, composite and surrogate keys?
- Can I name the three anomalies with an example?

## Things to double-check in the slides

The deck has a few quirks worth knowing so they do not trip you up:

- Chapter 3 (DBMS) appears twice in the file; the content is identical.
- Slide 248 shows "M1, T6" in the Module/Text table; from the data it should be **M5, T6**.
- Slide 257 lists "Book title → Nationality" as a dependency; from the example it should be **Book title → Genre, Number of pages** (as slide 259 says).
- The slide about IBM IMS in the 60s and 70s sits after the object-oriented section but describes the **hierarchical model**.
- The outline lists Chapters 7 to 11 (security, database modeling, implementation, administration, application development), but **those chapters are not in this file**. If they will be examined, send me those slides and I will add them.


