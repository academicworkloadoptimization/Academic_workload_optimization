# FairLoad

FairLoad balances course and committee assignments across faculty, enforces workload limits in MySQL, and presents role-based workload dashboards.

## Stack

- MySQL 8.0 database `academic_workload_db` with workload triggers, publishing procedure, and analytics views.
- Flask/Python API using PyMySQL and PuLP.
- Bootstrap and Chart.js admin and faculty dashboards.

## Setup

Use Python 3.10+ and MySQL 8.0. Create the database objects and demo data, copy `.env.example` to `.env`, then install and launch:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
mysql -u root -p < sql/001_schema.sql
mysql -u root -p academic_workload_db < sql/002_seed.sql
mysql -u root -p academic_workload_db < sql/003_programmability.sql
python app.py
```

Set `DATABASE_URL` and `FLASK_SECRET_KEY` in `.env` before use. The default academic year is `2026-27`.

## Login

- Admin: username `admin`, password `admin123`.
- Faculty: accounts created in FairLoad use their assigned password and can sign in with a name (case-insensitive) or faculty ID. Existing seed accounts without a password hash retain the demo password `faculty123`.

For an existing database, apply the relevant migration scripts in order. `sql/004_admin_management.sql` updates the audit schema and triggers; `sql/005_assignment_audit_trigger.sql` lets the Flask assignment route write its audit row using the generated allocation ID without creating a duplicate trigger row. Faculty creation and task assignment are recorded in `audit_logs` with the admin username and database timestamp.

The supplied login credentials are for a local project demonstration. Change the Flask secret key for a deployed instance.
