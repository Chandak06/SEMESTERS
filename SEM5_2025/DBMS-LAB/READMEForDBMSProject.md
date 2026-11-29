# Campus Lost & Found Intelligent Matching System

A DBMS mini-project for managing lost and found items across a college/campus environment. The project models users, departments, campuses, categories, locations, lost reports, found reports, intelligent matching, claims, and notifications in a relational MySQL database.

The repository is currently **database-design focused**: it contains the ER diagram, relational schema documentation, MySQL DDL/triggers, and project requirements document. It does not currently contain a web/mobile frontend, backend service, or implemented AI matching application.

## Repository

Original project repository: https://github.com/Chandak06/DBMS-MINIPROJECT

## What problem does this project solve?

A campus lost-and-found process can become messy when reports are kept in spreadsheets, notebooks, chat groups, or disconnected forms. This project provides a structured database model for the complete lifecycle:

```text
User reports something lost
        |
        v
 LOST_ITEM ----> matching system <---- FOUND_ITEM
        |                 |
        |                 v
        |              MATCH
        |                 |
        |          Staff/Admin review
        |                 |
        +-----------------+
                          v
                       CLAIM
                          |
                 Staff/Admin process
                          |
                          v
                     NOTIFICATION
```

The main idea is simple: **store everything cleanly, connect related records with foreign keys, generate candidate matches, let authorized staff review them, and support the claim/recovery workflow.**

---

## Project goals

1. Maintain a centralized database for campus lost-and-found information.
2. Record where lost and found items were reported or discovered.
3. Classify items consistently using categories.
4. Associate records with the users who reported them.
5. Represent candidate lost/found matches using similarity scores and matching methods.
6. Allow only authorized staff/admin users to review matches and process claims.
7. Track claims and their processing history.
8. Notify users about matches, claims, or general events.
9. Enforce data integrity with primary keys, foreign keys, `NOT NULL`, `UNIQUE`, `CHECK`, and triggers.

---

# 1. Project architecture

The database is organized around four conceptual areas.

### A. Campus organization

- `CAMPUS`
- `DEPARTMENT`
- `USER`

These tables describe the campus structure and the people using the system.

### B. Lost-and-found domain

- `CATEGORY`
- `LOCATION`
- `LOST_ITEM`
- `FOUND_ITEM`

These tables describe what was lost/found, what category it belongs to, and where the event occurred.

### C. Matching and verification

- `MATCH`

A `MATCH` connects one lost item with one found item and stores the similarity score, method, status, and review information.

### D. Recovery and communication

- `CLAIM`
- `NOTIFICATION`

A `CLAIM` represents a user's attempt to recover a found item, while `NOTIFICATION` stores messages sent to users.

---

# 2. Files in the repository

| File | Purpose |
|---|---|
| `CAMPUS_LOST_AND_FOUND-1.drawio` | Editable ER diagram source |
| `CAMPUS_LOST_AND_FOUND-1.drawio.png` | Rendered ER diagram image |
| `Campus_Lost_Found_DDL.sql` | MySQL database/table/trigger definitions |
| `Campus_Lost_Found_Relational_Schema.docx` | Relational schema documentation |
| `DBMS Level 3 Mini_Project Requirements draft.docx` | Project requirements document |
| `README.md` | Project documentation |

The repository's original README is intentionally minimal; this version expands it into full project documentation.

---

# 3. Entity Relationship Diagram

The ER diagram is titled **Campus Lost & Found Intelligent Matching System** and uses:

- Rectangles for entities.
- Ellipses for attributes.
- Diamonds for relationships.
- Underlined attributes for primary keys.
- `1` and `N` labels to show cardinality.

The diagram includes the following entities:

```text
CAMPUS
DEPARTMENT
USER
CATEGORY
LOCATION
LOST_ITEM
FOUND_ITEM
MATCH
CLAIM
NOTIFICATION
```

## Main relationships

| Relationship | Meaning | Cardinality |
|---|---|---|
| `HAS` | A campus has departments | CAMPUS 1 : N DEPARTMENT |
| `MEMBER_OF` | Users belong to departments | DEPARTMENT 1 : N USER |
| `CONTAINS` | A campus contains locations | CAMPUS 1 : N LOCATION |
| `REPORTS_LOST` | A user reports lost items | USER 1 : N LOST_ITEM |
| `REPORTS_FOUND` | A user reports found items | USER 1 : N FOUND_ITEM |
| `CLASSIFIES` | A category classifies items | CATEGORY 1 : N LOST_ITEM / FOUND_ITEM |
| `LOST_AT` | Lost items are associated with locations | LOCATION 1 : N LOST_ITEM |
| `FOUND_AT` | Found items are associated with locations | LOCATION 1 : N FOUND_ITEM |
| `MATCHES_LOST` | A match references a lost item | LOST_ITEM 1 : N MATCH |
| `MATCHES_FOUND` | A match references a found item | FOUND_ITEM 1 : N MATCH |
| `REVIEWS` | A user reviews matches | USER 1 : N MATCH |
| `SUBMITS` | A user submits claims | USER 1 : N CLAIM |
| `IS_FOR` | A claim is for a found item | FOUND_ITEM 1 : N CLAIM |
| `PROCESSES` | A user processes claims | USER 1 : N CLAIM |
| `RECEIVES` | A user receives notifications | USER 1 : N NOTIFICATION |

The ER model also documents the business rule that **only users with role `ADMIN` or `STAFF` may participate in `REVIEWS` and `PROCESSES`.**

---

# 4. Database schema explained

The SQL creates a database named:

```sql
campus_lost_found
```

The tables are created in dependency order so referenced parent tables exist before their child tables.

## 4.1 CAMPUS

Stores campus-level information.

### Columns

| Column | Type | Purpose |
|---|---|---|
| `campus_id` | `INT` | Primary key |
| `campus_name` | `VARCHAR(120)` | Campus name |
| `street` | `VARCHAR(150)` | Street address |
| `city` | `VARCHAR(80)` | City |
| `state` | `VARCHAR(80)` | State/region |
| `postal_code` | `VARCHAR(20)` | Postal/ZIP code |

`campus_id` uniquely identifies each campus.

The ER diagram treats address as a composite attribute (`street`, `city`, `state`, `postal_code`). The relational design correctly stores the components as separate columns.

---

## 4.2 DEPARTMENT

Stores academic/administrative departments.

### Columns

- `department_id` — primary key.
- `department_name` — department name.
- `campus_id` — foreign key to `CAMPUS`.

A department belongs to one campus, while one campus can contain many departments.

```text
CAMPUS (1) -------- (N) DEPARTMENT
```

---

## 4.3 USER

Stores everyone who interacts with the system.

### Columns

- `user_id` — primary key.
- `first_name`
- `middle_name`
- `last_name`
- `phone`
- `email` — unique user email.
- `role` — system role.
- `created_at` — registration timestamp.
- `department_id` — optional department foreign key.

### Allowed roles

```text
STUDENT
STAFF
ADMIN
```

The `role` `CHECK` constraint prevents values outside this list.

The DDL uses backticks around `USER` because `USER` is a special/reserved-style identifier in MySQL contexts and quoting makes the intended table reference unambiguous.

---

## 4.4 CATEGORY

Provides a common classification system for lost and found items.

### Columns

- `category_id` — primary key.
- `category_name` — unique category name.
- `description` — optional description.

Example categories could be electronics, documents, clothing, keys, accessories, etc. The database itself does not hard-code those examples.

---

## 4.5 LOCATION

Represents a campus place where an item was lost or found.

### Columns

- `location_id` — primary key.
- `location_name`
- `building`
- `floor`
- `area`
- `type`
- `campus_id` — foreign key to `CAMPUS`.

A campus can contain many locations.

---

## 4.6 LOST_ITEM

Represents a lost-item report.

### Columns

- `lost_id` — primary key.
- `item_name` — short item name.
- `description` — detailed description.
- `lost_datetime` — when it was lost.
- `color`
- `brand`
- `status`
- `remarks`
- `created_at`
- `reported_by` — reporting user.
- `category_id` — item category.
- `location_id` — associated location.

### Allowed statuses

```text
OPEN
MATCHED
CLOSED
```

### Meaning of the foreign keys

```text
reported_by  -> USER
category_id  -> CATEGORY
location_id  -> LOCATION
```

Thus, the database can answer questions such as:

> Who reported this item?

> What category is it?

> Where was it lost?

> What is its current lifecycle status?

---

## 4.7 FOUND_ITEM

Represents a found-item report and mirrors the structure of `LOST_ITEM`.

### Columns

- `found_id`
- `item_name`
- `description`
- `found_datetime`
- `color`
- `brand`
- `status`
- `remarks`
- `created_at`
- `reported_by`
- `category_id`
- `location_id`

### Allowed statuses

```text
OPEN
MATCHED
CLOSED
```

### Foreign keys

```text
reported_by  -> USER
category_id  -> CATEGORY
location_id  -> LOCATION
```

The separation between `LOST_ITEM` and `FOUND_ITEM` is intentional: the two reports have similar properties but different lifecycle events (`lost_datetime` vs `found_datetime`) and different identifiers.

---

# 5. Intelligent matching model

## MATCH

The `MATCH` table connects a lost report to a found report.

### Columns

| Column | Meaning |
|---|---|
| `match_id` | Unique match record |
| `lost_id` | Candidate lost item |
| `found_id` | Candidate found item |
| `similarity_score` | Numeric confidence/score from 0 to 1 |
| `match_method` | How the match was generated |
| `status` | Review state |
| `matched_at` | Match creation time |
| `reviewed_by` | Staff/Admin reviewer |
| `reviewed_at` | Review time |
| `review_remarks` | Review notes |

### Allowed match methods

```text
AI
MANUAL
HYBRID
```

### Allowed match statuses

```text
PENDING
ACCEPTED
REJECTED
```

### Similarity score

The following constraint is enforced:

```sql
similarity_score >= 0 AND similarity_score <= 1
```

A score near `1` represents a stronger similarity than a score near `0`.

Example:

```text
0.95  -> very strong candidate
0.72  -> plausible candidate
0.30  -> weak candidate
```

The database stores the score, but the repository does **not** currently contain an actual AI/ML model or matching service. The schema is prepared to store results produced by such a component later.

Think of `MATCH` as the project's dating-app table for lost and found records: it introduces two records that *might* belong together, then lets an authorized human decide whether they really are a match. 😄

---

# 6. Claims and recovery workflow

## CLAIM

A claim is a user's formal request for a found item.

### Columns

- `claim_id` — primary key.
- `claim_description` — explanation/evidence from claimant.
- `status` — claim workflow status.
- `created_at`
- `claim_remarks`
- `submitted_by` — claimant/user.
- `found_id` — found item being claimed.
- `processed_by` — staff/admin processor.
- `processed_at`
- `processing_remarks`

### Allowed claim statuses

```text
PENDING
APPROVED
REJECTED
```

### Workflow

```text
USER
  |
  | submits
  v
CLAIM (PENDING)
  |
  | staff/admin processes
  +----------------------+
  |                      |
  v                      v
APPROVED               REJECTED
```

`processed_by`, `processed_at`, and `processing_remarks` allow the system to retain the decision history.

---

# 7. Notification system

## NOTIFICATION

Stores notifications sent to users.

### Columns

- `notification_id`
- `title`
- `message`
- `type`
- `is_read`
- `created_at`
- `user_id`

### Allowed notification types

```text
MATCH
CLAIM
GENERAL
```

`is_read` is a Boolean flag, defaulting to `FALSE`.

This supports future application behavior such as:

```text
"A possible match was found for your lost backpack."
"Your claim has been approved."
"Your claim needs review."
```

---

# 8. Integrity constraints used by the database

The DDL does more than simply create columns. It actively protects the data model.

## Primary keys

Every main entity has a unique identifier:

```text
campus_id
 department_id
 user_id
 category_id
 location_id
 lost_id
 found_id
 match_id
 claim_id
 notification_id
```

## Foreign keys

Foreign keys enforce valid relationships between tables.

Examples:

```sql
DEPARTMENT.campus_id -> CAMPUS.campus_id
LOST_ITEM.reported_by -> USER.user_id
LOST_ITEM.category_id -> CATEGORY.category_id
LOST_ITEM.location_id -> LOCATION.location_id
MATCH.lost_id -> LOST_ITEM.lost_id
MATCH.found_id -> FOUND_ITEM.found_id
CLAIM.found_id -> FOUND_ITEM.found_id
NOTIFICATION.user_id -> USER.user_id
```

This prevents orphan references.

## NOT NULL

Important fields are required. For example, a lost item cannot exist without:

- an ID,
- an item name,
- a loss timestamp,
- a status,
- a reporting user,
- a category,
- and a location.

## UNIQUE

The schema enforces:

```text
USER.email is unique
CATEGORY.category_name is unique
```

## CHECK constraints

The schema restricts legal values for roles, item statuses, match methods, match statuses, claim statuses, notification types, and the similarity-score range.

---

# 9. Triggers and authorization rules

The project contains four triggers.

## Match reviewer INSERT trigger

`check_match_reviewer_insert`

Before inserting a `MATCH`, if `reviewed_by` is supplied, the referenced user must have role `ADMIN` or `STAFF`.

Otherwise the insert fails with:

```text
Only ADMIN or STAFF can review matches
```

## Match reviewer UPDATE trigger

`check_match_reviewer_update`

Applies the same rule when a match is updated.

## Claim processor INSERT trigger

`check_claim_processor_insert`

Before inserting a `CLAIM`, if `processed_by` is supplied, the referenced user must be `ADMIN` or `STAFF`.

Otherwise:

```text
Only ADMIN or STAFF can process claims
```

## Claim processor UPDATE trigger

`check_claim_processor_update`

Applies the same authorization rule when a claim is updated.

### Why triggers are useful here

A normal foreign key can answer:

> "Does user 42 exist?"

But it cannot by itself answer:

> "Is user 42 authorized to perform this action?"

The trigger fills that gap by checking the user's role before allowing the operation.

---

# 10. End-to-end system workflow

A typical system flow can be understood as follows.

### Step 1: Setup the campus

Create a `CAMPUS` record.

### Step 2: Add departments and users

Create `DEPARTMENT` records and associate users with departments.

### Step 3: Define categories and locations

Create reusable `CATEGORY` and `LOCATION` records.

### Step 4: Report a lost item

A user creates a `LOST_ITEM` record with its description, attributes, category, location, and reporting user.

### Step 5: Report a found item

Another user creates a `FOUND_ITEM` record.

### Step 6: Generate a candidate match

A matching subsystem can compare lost/found records using features such as:

- item name,
- description,
- category,
- color,
- brand,
- location,
- timestamps.

The resulting candidate is stored in `MATCH` together with a score and method (`AI`, `MANUAL`, or `HYBRID`).

### Step 7: Review the match

An `ADMIN` or `STAFF` user reviews the match and updates:

- `status`,
- `reviewed_by`,
- `reviewed_at`,
- `review_remarks`.

### Step 8: Submit a claim

A user submits a `CLAIM` for the found item.

### Step 9: Process the claim

A staff/admin member updates:

- `status`,
- `processed_by`,
- `processed_at`,
- `processing_remarks`.

### Step 10: Notify the user

A `NOTIFICATION` can communicate the match or claim result.

---

# 11. How the relational design maps to the ER diagram

The ER diagram expresses relationships using diamonds, while the relational schema implements those relationships using foreign keys.

For example:

```text
ER model:

USER --- REPORTS_LOST --- LOST_ITEM

Relational model:

LOST_ITEM.reported_by
        |
        +---- REFERENCES USER(user_id)
```

Similarly:

```text
LOST_ITEM --- MATCH --- FOUND_ITEM

becomes

MATCH.lost_id   -> LOST_ITEM.lost_id
MATCH.found_id  -> FOUND_ITEM.found_id
```

This is why the SQL may appear to contain extra columns that are not drawn as ordinary attributes in the conceptual ER diagram. Those columns are the relational implementation of relationships.

---

# 12. Normalization/design notes

The schema separates major concepts instead of storing everything in one giant table.

Examples:

- Campus information is stored once in `CAMPUS`.
- Department information is stored once in `DEPARTMENT`.
- Categories are reusable through `CATEGORY`.
- Locations are reusable through `LOCATION`.
- A user is not duplicated inside every lost/found report.
- A match is represented separately from the lost/found records.
- Claims are represented separately from found items.
- Notifications are stored separately from user and item records.

This reduces unnecessary duplication and makes relationships explicit through foreign keys.

The schema is suitable for a DBMS mini-project demonstrating entity modeling, relational conversion, referential integrity, domain constraints, and trigger-based business rules.

---

# 13. Setup instructions

## Prerequisites

Recommended:

- MySQL 8.0 or newer
- MySQL Workbench, MySQL CLI, or another MySQL-compatible client

## Step 1: Clone the repository

```bash
git clone https://github.com/Chandak06/DBMS-MINIPROJECT.git
cd DBMS-MINIPROJECT
```

## Step 2: Execute the DDL

Using the MySQL command-line client:

```bash
mysql -u YOUR_USERNAME -p < Campus_Lost_Found_DDL.sql
```

Or open `Campus_Lost_Found_DDL.sql` in MySQL Workbench and execute it.

## Step 3: Select the database

```sql
USE campus_lost_found;
```

## Step 4: Verify the tables

```sql
SHOW TABLES;
```

You should see:

```text
CAMPUS
DEPARTMENT
USER
CATEGORY
LOCATION
LOST_ITEM
FOUND_ITEM
MATCH
CLAIM
NOTIFICATION
```

## Step 5: Verify triggers

```sql
SHOW TRIGGERS;
```

You should see four project-specific authorization triggers.

---

# 14. Suggested creation order

The DDL already creates objects in a sensible dependency order:

```text
CAMPUS
  |
  +--> DEPARTMENT --> USER
  |
  +--> LOCATION

CATEGORY
  |
  +--> LOST_ITEM
  +--> FOUND_ITEM

USER + LOST_ITEM + FOUND_ITEM
  |
  +--> MATCH
  |
  +--> CLAIM
  |
  +--> NOTIFICATION
```

The order matters because foreign keys reference previously created tables.

---

# 15. Useful SQL checks after installation

## Show all tables

```sql
SHOW TABLES;
```

## Inspect a table

```sql
DESCRIBE CAMPUS;
DESCRIBE DEPARTMENT;
DESCRIBE `USER`;
DESCRIBE CATEGORY;
DESCRIBE LOCATION;
DESCRIBE LOST_ITEM;
DESCRIBE FOUND_ITEM;
DESCRIBE `MATCH`;
DESCRIBE CLAIM;
DESCRIBE NOTIFICATION;
```

## Inspect foreign keys

```sql
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'campus_lost_found'
  AND REFERENCED_TABLE_NAME IS NOT NULL;
```

## Inspect constraints

```sql
SELECT
    CONSTRAINT_NAME,
    TABLE_NAME,
    CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'campus_lost_found';
```

---

# 16. Example test data flow

The following is a conceptual example of how records would be created. IDs are illustrative.

```sql
INSERT INTO CAMPUS
    (campus_id, campus_name, street, city, state, postal_code)
VALUES
    (1, 'Main Campus', 'College Road', 'Example City', 'Example State', '000001');

INSERT INTO DEPARTMENT
    (department_id, department_name, campus_id)
VALUES
    (10, 'Computer Science', 1);

INSERT INTO `USER`
    (user_id, first_name, last_name, email, role, department_id)
VALUES
    (100, 'Asha', 'Kumar', 'asha@example.edu', 'STUDENT', 10),
    (101, 'Ravi', 'Shah', 'ravi@example.edu', 'STAFF', 10);

INSERT INTO CATEGORY
    (category_id, category_name, description)
VALUES
    (20, 'Electronics', 'Electronic devices and accessories');

INSERT INTO LOCATION
    (location_id, location_name, building, floor, area, type, campus_id)
VALUES
    (30, 'Library Entrance', 'Central Library', 'Ground', 'Main Entrance', 'Building', 1);
```

Then lost/found records, matches, claims, and notifications can reference those IDs.

---

# 17. Authorization test for triggers

A good trigger test is to attempt to use a student as a reviewer/processor.

For example, this should fail because user `100` is a `STUDENT`:

```sql
-- Example only: requires an existing MATCH row and user 100 as reviewer
UPDATE `MATCH`
SET reviewed_by = 100
WHERE match_id = 1;
```

The trigger should reject the operation with:

```text
Only ADMIN or STAFF can review matches
```

Similarly, using a student as `processed_by` for a claim should fail.

Using a `STAFF` or `ADMIN` user should satisfy the trigger's role check.

---

# 18. Current strengths of the project

### Strong conceptual separation

The design cleanly separates campus structure, users, item reports, matching, claims, and notifications.

### Good referential integrity

Foreign keys make the relationships explicit and prevent invalid references.

### Useful business constraints

The status/method/role checks prevent many accidental invalid values.

### Role-aware operations

The triggers enforce the important rule that reviewing matches and processing claims are restricted to staff/admin users.

### Extensible matching model

The `MATCH` table is flexible enough to support AI-generated, manual, or hybrid matching later.

---

# 19. Current limitations

The repository is primarily a **DBMS design/project artifact**, not a complete deployed application.

### No frontend/backend implementation

There are no application source files such as a web frontend, REST API, mobile app, or server-side service in the repository's current file set.

### No actual AI matching engine

`MATCH.similarity_score` and `MATCH.match_method` prepare the database for intelligent matching, but the repository does not include a trained model, NLP pipeline, computer-vision system, embedding service, or matching algorithm.

### No sample dataset included in the SQL file

The DDL defines the database structure but does not populate it with a full production-like dataset.

### Some application-level rules are not database-enforced

For example, the current triggers verify the role of a reviewer/processor when the relevant ID is supplied, but they do not enforce every possible workflow rule such as requiring `reviewed_by` whenever a match becomes `ACCEPTED` or requiring `processed_by` whenever a claim leaves `PENDING`.

These are suitable candidates for additional constraints or triggers in a production-grade implementation.

---

# 20. Recommended future improvements

1. Build a backend REST API around the schema.
2. Add authentication and role-based authorization at the application layer.
3. Implement the actual intelligent matching engine.
4. Add full-text search for item descriptions.
5. Add indexes for frequent lookup columns such as `status`, `category_id`, `location_id`, and reporting-user columns.
6. Add audit/history tables for status transitions.
7. Add `ON DELETE` / `ON UPDATE` policies explicitly where appropriate.
8. Enforce workflow consistency between status fields and review/processing fields.
9. Add sample data and automated SQL test cases.
10. Add dashboards for open lost items, open found items, candidate matches, pending claims, and unresolved cases.
11. Add image support for item photographs in a future application layer.
12. Add notification generation rules that react to accepted matches and claim decisions.

---

# 21. ER diagram and DDL consistency

The current ER diagram and DDL are closely aligned.

### Entity coverage

All major entities in the ER diagram have corresponding SQL tables:

```text
CAMPUS       -> CAMPUS
DEPARTMENT   -> DEPARTMENT
USER         -> USER
CATEGORY     -> CATEGORY
LOCATION     -> LOCATION
LOST_ITEM    -> LOST_ITEM
FOUND_ITEM   -> FOUND_ITEM
MATCH        -> MATCH
CLAIM        -> CLAIM
NOTIFICATION -> NOTIFICATION
```

### Relationship implementation

The ER relationships are implemented primarily through foreign keys, for example:

```text
HAS             -> DEPARTMENT.campus_id
MEMBER_OF       -> USER.department_id
REPORTS_LOST    -> LOST_ITEM.reported_by
REPORTS_FOUND   -> FOUND_ITEM.reported_by
CLASSIFIES      -> LOST_ITEM.category_id / FOUND_ITEM.category_id
LOST_AT         -> LOST_ITEM.location_id
FOUND_AT        -> FOUND_ITEM.location_id
MATCHES_LOST    -> MATCH.lost_id
MATCHES_FOUND   -> MATCH.found_id
REVIEWS         -> MATCH.reviewed_by
SUBMITS         -> CLAIM.submitted_by
IS_FOR          -> CLAIM.found_id
PROCESSES       -> CLAIM.processed_by
RECEIVES        -> NOTIFICATION.user_id
```

The only notable design consideration is optionality: `USER.department_id`, `MATCH.reviewed_by`, and `CLAIM.processed_by` are nullable in the SQL. This is reasonable for pending/unassigned states, but if the intended business rules require those relationships to be mandatory in certain states, additional checks/triggers would be needed.

---

# 22. Project summary for viva/presentation

### One-line explanation

> A MySQL-based campus lost-and-found database that manages item reports, locations, categories, intelligent match candidates, claims, notifications, and role-controlled review/processing.

### Main entities

```text
Campus
Department
User
Category
Location
Lost Item
Found Item
Match
Claim
Notification
```

### Core idea

```text
Lost report + Found report
          |
          v
       Candidate
        MATCH
          |
    Admin/Staff review
          |
          v
        CLAIM
          |
    Admin/Staff process
          |
          v
     Notification
```

### DBMS concepts demonstrated

- Entity-relationship modeling
- Relational schema design
- Primary keys
- Foreign keys
- Referential integrity
- `NOT NULL`
- `UNIQUE`
- `CHECK` constraints
- Composite attributes in ER modeling
- Role-based business rules
- SQL triggers
- Status-driven workflows
- Future-ready AI matching metadata

---

# 23. License / academic-use note

No explicit open-source license is declared in the repository. Treat the project according to the repository owner's intended academic/project-sharing terms unless a license is added.

---

## Credits

Project repository: **Chandak06 / DBMS-MINIPROJECT**

This README documents the repository's database design and the SQL DDL present in the current `main` branch.
