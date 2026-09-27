# Gym Management System – Software Engineering Project

This repository contains the complete analysis, design, and database implementation of a **Gym Management System**, developed as a Software Engineering academic project.
The project was executed in **three structured phases**, starting from procedural analysis, evolving into object-oriented design, and culminating in a working relational database.

---

## 📌 Project Overview

The goal of this project is to design a **comprehensive, scalable, and secure system** for managing gym operations, including:

- Member registration & membership management
- Class and service management
- Coach management
- Attendance tracking
- Billing, invoicing, and online payments
- Financial reporting and notifications

The system is designed to improve operational efficiency, reduce manual errors, and enhance user experience for **gym managers, coaches, and athletes**.

---

## 🧩 Project Phases

### Phase 1: Procedural Analysis

In the first phase, the system was analyzed using **process-oriented modeling techniques** to clearly understand data flows and business processes.

**Artifacts:**

- Data Flow Diagrams (DFD)
  - Context Diagram (Level 0)
  - Level 1 and Level 2 diagrams for core subsystems
  - Detailed Billing & Invoicing DFD (L0–L2)
- Entity Relationship Diagram (ERD)
  - Including entities such as Athlete, Coach, Membership, Invoice, Payment, and Attendance

📁 Folder: `procedural-design`

---

### Phase 2: Object-Oriented Design

Based on the analysis phase, the system was redesigned using **Object-Oriented principles** and **UML diagrams**.

**Artifacts:**

- Use Case Diagrams (Athlete, Coach, Gym Manager)
- Class Diagrams
  - Service Management
  - Class & Scheduling
  - Financial & Billing subsystem
- Sequence Diagrams
  - Invoice generation
  - Online payment
  - Membership renewal
  - Notifications
- Activity Diagrams
  - Service management
  - Financial workflows
  - Attendance tracking

📁 Folder: `oop-design`

---

### Phase 3: Relational Database Implementation

Building on the entities and relationships identified in Phase 1, this phase translates the design into a fully working **SQLite relational database**, implemented as a final project for Harvard's CS50 SQL course.

The original ERD was refined to fix normalization issues (e.g., separating a coach's multiple specialties into their own table) and to better reflect real-world billing behavior (e.g., allowing a membership to have multiple payments over time instead of just one).

**Artifacts:**

- `schema.sql` — annotated `CREATE TABLE`, `CREATE INDEX`, and `CREATE VIEW` statements defining nine core tables (`users`, `coach_specialties`, `gyms`, `memberships`, `payments`, `attendances`, `comments`, `notifications`, `dashboards`) plus a derived `daily_income` view
- `queries.sql` — annotated `INSERT`, `SELECT`, `UPDATE`, and `DELETE` statements covering common platform operations, such as registering users, recording payments, logging attendance, and generating gym income reports
- `DESIGN.md` — a full design document covering scope, entities, relationships (with an embedded Mermaid ERD), optimizations, and limitations
- A short video walkthrough of the database design and live queries

📁 Folder: `sql-project`

---

## 💳 Billing & Invoicing System

A dedicated billing and invoicing subsystem was designed, analyzed, and ultimately implemented in the database:

- Multi-level DFD (Level 0–2) for invoicing and payment workflows *(Phase 1)*
- ERD entities for Invoice, Payment, Membership, and Financial Reports *(Phase 1)*
- UML Class and Sequence Diagrams for billing logic and system interactions *(Phase 2)*
- A `payments` table supporting multiple installment payments per membership, plus a `daily_income` view computing real-time gym earnings *(Phase 3)*

This approach ensures **traceability from analysis to design to implementation**.

---

## 🛠 Tools & Technologies

- UML & DFD Modeling: draw.io
- Documentation & Diagrams: Canva, Mermaid.js
- Database: SQLite, DataGrip
- Collaboration: Google Meet
- Methodologies:
  - Procedural Analysis (DFD, ERD)
  - Object-Oriented Design (UML)
  - Relational Database Design (CS50 SQL)

---

## 👥 Team Project

This project was developed as a **team-based academic project**, focusing on software analysis, system design, database implementation, and documentation.

---

## 🎯 Key Learning Outcomes

- Applying software engineering methodologies in a real-world system
- Designing multi-level DFDs for complex subsystems
- Transitioning from procedural analysis to object-oriented design
- Modeling financial and billing systems with clear traceability
- Translating a conceptual ERD into a normalized, working relational database
- Writing optimized SQL queries and indexes for real-world access patterns
- Team collaboration and structured documentation

---

## 📬 Feedback

Any feedback, suggestions, or discussions are highly appreciated.
