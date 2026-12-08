# Zoo Management Relational Database

A normalized relational database designed and implemented to manage daily zoo operations, built as an academic project for the Databases course.

## Overview
The schema models core zoo entities and workflows across **10+ interconnected tables** (such as animals, species, habitats, staff, medical records, and feeding schedules), enforcing data consistency through primary keys, foreign keys, and validation constraints.

## Key Features
* **Normalized Schema:** Structured table design with referential integrity and check constraints to prevent invalid or duplicate records.
* **Data Population (`INSERT`):** Structured datasets covering standard operational records and edge cases.
* **Queries & Views:** Multi-table `JOIN` queries, aggregations, and custom SQL `VIEW`s for operational reporting and data filtering.
* **Schema Versioning:** Stored procedures and a version-tracking table enabling controlled database schema migrations and rollbacks across versions.

## Technologies Used
* **Language:** SQL (T-SQL)
* **DBMS:** SQL Server

## Repository Structure
* `ZOO.sql` – Database schema, relationships, and constraints
* `ZOO_insert.sql` – Sample data scripts
* `ZOO_queries.sql` – Reporting queries and views
* `versioning.sql` – Stored procedures for database schema versioning
