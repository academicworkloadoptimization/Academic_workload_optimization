FairLoad – AI-Driven Academic Workload Optimizer & Equity Analytics System

Comprehensive Specification & Implementation Master Document (spec.md)

Purpose

This document serves as the single source of truth for building the FairLoad project. It contains both the structural database specifications (optimized for an ADBMS academic project) and the exact step-by-step implementation phases.

Instructions for AI Coding Assistants: Follow the implementation phases strictly in order. Do not skip phases. Ensure all PostgreSQL-specific features (Window Functions, Triggers, PL/pgSQL) are prioritized as this is an Advanced DBMS project.

PHASE 1: System Architecture & Core Requirements Definition

Objective: Define the boundaries, tech stack, and data structures.

Database (Core Engine): PostgreSQL 15+ (Mandatory for PL/pgSQL, Triggers, and Window Functions).

Backend: Python 3.10+ with Flask.

Machine Learning: Scikit-Learn (Random Forest Regressor) for effort prediction.

Optimization Solver: Python PuLP library (Linear Programming).

Frontend: HTML5, Bootstrap 5, Chart.js (for workload variance visualization).

1.1 Relational Database Schema (3NF)

1. Departments

id (PK, SERIAL)

name (VARCHAR 100, UNIQUE, NOT NULL)

2. Faculty

id (PK, SERIAL)

name (VARCHAR 100, NOT NULL)

email (VARCHAR 100, UNIQUE, NOT NULL)

department_id (FK -> Departments.id)

max_contract_hours (DECIMAL, NOT NULL)

role (VARCHAR 50) - Enum: 'ADMIN', 'FACULTY'

3. Courses

id (PK, SERIAL)

course_code (VARCHAR 20, UNIQUE, NOT NULL)

name (VARCHAR 100, NOT NULL)

department_id (FK -> Departments.id)

base_credits (DECIMAL, NOT NULL)

expected_enrollment (INTEGER)

4. Committees (Non-teaching Service)

id (PK, SERIAL)

name (VARCHAR 100, NOT NULL)

department_id (FK -> Departments.id)

5. Task_Effort_Weights

id (PK, SERIAL)

task_type (VARCHAR 20) - Enum: 'COURSE', 'COMMITTEE'

task_id (INTEGER)

semester (VARCHAR 20)

predicted_effort_hours (DECIMAL, NOT NULL)

6. Workload_Allocations

id (PK, SERIAL)

faculty_id (FK -> Faculty.id)

task_effort_id (FK -> Task_Effort_Weights.id)

semester (VARCHAR 20)

status (VARCHAR 20) - Enum: 'STAGING', 'PUBLISHED'

CONSTRAINT unique_allocation UNIQUE (faculty_id, task_effort_id, semester)

7. Audit_Logs

id (PK, SERIAL)

table_affected (VARCHAR 50)

record_id (INTEGER)

action (VARCHAR 50) - e.g., 'MANUAL_OVERRIDE'

old_value (TEXT)

new_value (TEXT)

timestamp (TIMESTAMP, DEFAULT CURRENT_TIMESTAMP)

PHASE 2: Database Initialization & DDL Execution

Objective: Create the physical database, tables, relationships, and seed data.

Step 2.1: Write the raw SQL CREATE TABLE scripts ensuring proper foreign key constraints ON DELETE CASCADE.

Step 2.2: Write INSERT scripts to seed the database with mock data: 1 Department, 5 Faculty members (1 ADMIN, 4 FACULTY), 10 Courses, 3 Committees.

PHASE 3: Advanced Database Programmability (ADBMS Features)

Objective: Push business constraints and logic directly into PostgreSQL to demonstrate advanced ADBMS concepts.

Step 3.1: Trigger - Enforce Max Hours

Create a PL/pgSQL function and BEFORE INSERT OR UPDATE trigger on Workload_Allocations. It must calculate the sum of predicted_effort_hours for the target faculty. If sum > max_contract_hours, raise an exception.

Step 3.2: Trigger - Audit Manual Overrides

Create an AFTER UPDATE trigger on Workload_Allocations. If the faculty_id changes, insert a record into Audit_Logs.

Step 3.3: Stored Procedure - Atomic Publish

Create sp_publish_department_schedule(p_department_id INT, p_semester VARCHAR).

Include Transaction Control (BEGIN, COMMIT, ROLLBACK).

Include row-level locking (SELECT ... FOR UPDATE) on target rows.

Update statuses from 'STAGING' to 'PUBLISHED'.

Step 3.4: Analytical View - Equity Metrics

Create vw_department_equity_metrics using SQL Window Functions (AVG() OVER(), STDDEV() OVER(), DENSE_RANK()).

Calculate Total_Load, Dept_Avg, Deviation, and Dept_Variance per faculty member.

PHASE 4: Python Backend & Mathematical Optimization

Objective: Build the AI and Linear Programming engine in Python.

Step 4.1: Predictive ML Module

Write a Python script that uses a dummy Random Forest model to calculate predicted_effort_hours based on course credits and enrollment, then inserts the results into the Task_Effort_Weights DB table.

Step 4.2: PuLP Optimization Solver

Write a Python function using the pulp library.

Hard Constraints: Assigned hours <= Max hours. All tasks must be assigned exactly once.

Soft Constraints: Minimize the variance between the max-loaded and min-loaded faculty member.

Output: Batch insert the drafted assignments into Workload_Allocations with status = 'STAGING'.

PHASE 5: Flask Backend Integration (API layer)

Objective: Expose the logic via HTTP endpoints using psycopg2 or SQLAlchemy for DB connection.

Step 5.1: Set up app.py.

Step 5.2: Create endpoints:

POST /api/generate-schedule (Triggers ML and PuLP modules).

GET /api/schedule/staging (Fetches draft schedules).

POST /api/schedule/override (Updates assignment, triggering DB audit).

POST /api/schedule/publish (Executes the Stored Procedure).

GET /api/analytics (Fetches data from vw_department_equity_metrics).

PHASE 6: Frontend Development (UI/UX)

Objective: Build clean, responsive HTML/JS dashboards using Bootstrap and Chart.js.

Step 6.1: Admin Dashboard (Department Head)

Button to generate schedule.

Data table showing staging allocations.

Interactive ability to re-assign a professor (calls override API).

Chart.js Bar Chart rendering the workload deviation of the department.

"Publish Schedule" button.

Step 6.2: Faculty Dashboard

Simple view showing personal published assignments.

Chart showing personal load vs. department average (transparency).

PHASE 7: Testing & Final Demonstration Script

Objective: Ensure all systems work together and prove ADBMS concepts.

Step 7.1: Verify ML data flow into DB.

Step 7.2: Test the hard constraint trigger (intentionally try to over-allocate a professor and show the DB error).

Step 7.3: Perform an override and query the Audit_Logs to show it recorded successfully.

Step 7.4: Run the Atomic Publish stored procedure.







Refactor the FairLoad Flask application to migrate the database layer from PostgreSQL to MySQL (`academic_workload_db`) and implement a role-based Login Page (Admin and Faculty). Modify the existing project files (`requirements.txt`, `.env.example`, `fairload/db.py`, `app.py`, `templates/`, and `static/`) to meet all specifications below:

### 1. Database Migration (PostgreSQL -> MySQL with PyMySQL)
- Update `requirements.txt` to replace `psycopg2` / `psycopg` with `pymysql` and `cryptography`.
- Update `fairload/db.py` to connect to MySQL using `pymysql` (returning dictionary cursors via `pymysql.cursors.DictCursor`) reading `DATABASE_URL` (format: `mysql+pymysql://root:admin123@127.0.0.1:3306/academic_workload_db`) from `.env`.
- Remove all PostgreSQL-specific SQL syntax (`SERIAL`, `FILTER`, `::DECIMAL`, `department_id`, `semester`) and replace it with standard MySQL 8.0 queries matching the exact `academic_workload_db` schema below.

### 2. Exact MySQL Schema & Programmability Alignment (`academic_workload_db`)
All backend queries, optimization/scheduling logic, and JSON API responses must use these exact tables, columns, views, and procedures:
- **Tables:**
  1. `faculty` (`faculty_id`, `faculty_name`, `department`, `designation`, `max_workload`)
  2. `courses` (`course_id`, `course_name`, `department`, `credits`)
  3. `committees` (`committee_id`, `committee_name`, `committee_type`, `description`)
  4. `workload_allocations` (`allocation_id`, `faculty_id`, `course_id`, `committee_id`, `workload_hours`, `academic_year`, `status`)
     - *Constraint note:* Each row assigns EITHER a course (`course_id` NOT NULL, `committee_id` NULL) OR a committee (`course_id` NULL, `committee_id` NOT NULL). `status` is `'Draft'` or `'Published'`.
  5. `audit_logs` (`log_id`, `allocation_id`, `action_type`, `old_hours`, `new_hours`, `changed_at`, `changed_by`)
- **Database Views (use these for analytics & dashboards):**
  1. `faculty_workload_summary` (`faculty_id`, `faculty_name`, `department`, `designation`, `max_workload`, `academic_year`, `total_workload`, `total_allocations`, `remaining_capacity`)
  2. `faculty_workload_ranking` (`faculty_id`, `faculty_name`, `department`, `academic_year`, `total_workload`, `workload_rank`)
  3. `department_workload_analytics` (`department`, `academic_year`, `faculty_count`, `avg_workload`, `workload_stddev`, `highest_workload`, `lowest_workload`)
- **Stored Procedure & Triggers:**
  - When publishing a schedule, execute `CALL publish_workload(%s)` passing `academic_year` (e.g., `'2026-27'`).
  - Existing MySQL triggers (`check_workload_before_insert`, `check_workload_before_update`, `audit_allocation_insert`, `audit_allocation_update`, `audit_allocation_delete`) automatically enforce `max_workload` and log changes to `audit_logs`. Catch `pymysql.err.OperationalError` / `pymysql.err.InternalError` (SQLSTATE `45000`) in Flask routes and return clean JSON error responses (`HTTP 400`) with the trigger's exact `MESSAGE_TEXT` so the UI displays validation alerts instead of 500 HTML errors.

### 3. Role-Based Login Page & Session Management
- Configure Flask `session` with a `SECRET_KEY` in `app.py`.
- Create `templates/login.html` matching the existing clean UI aesthetic in `static/styles.css`.
- Support two login modes on the login page without altering the core `faculty` table schema:
  1. **Admin Login:** Authenticates with username `admin` and password `admin123` -> sets `session['role'] = 'admin'` and redirects to `/admin`.
  2. **Faculty Login:** Authenticates by matching `faculty_name` (case-insensitive) or `faculty_id` against the `faculty` table with password `faculty123` -> sets `session['role'] = 'faculty'`, `session['faculty_id']`, and `session['faculty_name']`, and redirects to `/faculty`.
- Protect `/admin` and `/faculty` routes so unauthenticated users are redirected to `/login`. Add a **Logout** (`/logout`) link in the top navigation bar of both `admin.html` and `faculty.html`.

### 4. Frontend & API Updates (`app.py`, `templates/`, `static/`)
- **Admin Dashboard (`templates/admin.html` & `static/admin.js`):**
  - Replace the `Semester` (`2026-Fall`) input with an `Academic Year` input defaulting to `2026-27` and a `Department` filter (`All`, `Computer Science`, `Mathematics`).
  - Populate the **Workload Equity** chart and **Department Metrics** card using `faculty_workload_summary`, `faculty_workload_ranking`, and `department_workload_analytics`.
  - Populate **Draft & Current Assignments** from `workload_allocations` joined with `faculty`, `courses`, and `committees` (displaying either `course_name` or `committee_name`, `workload_hours`, `status`, and a dropdown to reassign `faculty_id` via a `PUT`/`POST` endpoint).
  - Update **Generate schedule** so it balances any unassigned `courses` and `committees` for the chosen `academic_year` across faculty in the same `department` as `'Draft'` rows without exceeding `max_workload`.
  - Add an **Audit Logs** table section on the Admin Dashboard reading from `audit_logs` (`ORDER BY changed_at DESC LIMIT 15`) so live trigger updates are visible on the web UI.
- **Faculty View (`templates/faculty.html` & `static/faculty.js`):**
  - Automatically load the logged-in faculty member's data using `session['faculty_id']` (while still allowing an Admin viewing `/faculty` to switch between faculty members via dropdown).
  - Display their `total_workload`, `max_workload`, `remaining_capacity`, `workload_rank`, department average (`avg_workload`), and their `'Published'` courses and committees.