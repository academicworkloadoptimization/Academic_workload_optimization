import os
import math

import pymysql
from dotenv import load_dotenv
load_dotenv()
from flask import Flask, jsonify, redirect, render_template, request, session, url_for

from fairload.db import connection
from fairload.optimizer import generate_schedule

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY", "local-fairload-demo-change-this")
DEFAULT_YEAR = os.getenv("DEFAULT_ACADEMIC_YEAR", "2026-27")


def error(message, status=400):
    return jsonify({"error": str(message)}), status


def db_error(exc):
    # Normalize MySQL errors for the API and admin forms.
    if isinstance(exc, (pymysql.err.OperationalError, pymysql.err.InternalError)):
        args = getattr(exc, "args", ())
        message = str(args[1]) if len(args) > 1 else str(exc)
        return error(message, 400)
    return error(str(exc), 400)


def login_required(role=None):
    current = session.get("role")
    if current is None or (role and current != role and current != "admin"):
        return redirect(url_for("login"))
    return None


@app.get("/")
def index():
    return redirect(url_for("admin_dashboard") if session.get("role") == "admin" else
                    url_for("faculty_dashboard") if session.get("role") == "faculty" else url_for("login"))


@app.route("/login", methods=["GET", "POST"])
def login():
    message = None
    if request.method == "POST":
        mode = request.form.get("mode", "faculty")
        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")
        if mode == "admin" and username.casefold() == "admin" and password == "admin123":
            session.clear()
            session["role"] = "admin"
            session["admin_name"] = "admin"
            return redirect(url_for("admin_dashboard"))
        if mode == "faculty":
            try:
                with connection() as conn, conn.cursor() as cur:
                    cur.execute("SELECT faculty_id, faculty_name, password FROM faculty WHERE LOWER(faculty_name)=LOWER(%s)", (username,))
                    person = cur.fetchone()
                    if not person and username.isdigit():
                        cur.execute("SELECT faculty_id, faculty_name, password FROM faculty WHERE faculty_id=%s", (int(username),))
                        person = cur.fetchone()
                password_ok = person and person.get("password") == password
                if password_ok:
                    session.clear()
                    session["role"] = "faculty"
                    session["faculty_id"] = person["faculty_id"]
                    session["faculty_name"] = person["faculty_name"]
                    return redirect(url_for("faculty_dashboard"))
            except pymysql.MySQLError as exc:
                message = str(exc)
        message = message or "Invalid username or password."
    return render_template("login.html", message=message)


@app.get("/logout")
def logout():
    session.clear()
    return redirect(url_for("login"))


@app.get("/admin")
def admin_dashboard():
    denied = login_required("admin")
    if denied: return denied
    try:
        with connection() as conn, conn.cursor() as cur:
            cur.execute("SELECT faculty_id, faculty_name, department FROM faculty ORDER BY faculty_name")
            faculty = cur.fetchall()
            cur.execute("SELECT course_id AS task_id, course_name AS task_name FROM courses ORDER BY course_name")
            courses = cur.fetchall()
            cur.execute("SELECT committee_id AS task_id, committee_name AS task_name FROM committees ORDER BY committee_name")
            committees = cur.fetchall()
        return render_template("admin.html", academic_year=DEFAULT_YEAR, faculty=faculty,
                               courses=courses, committees=committees, notice=request.args.get("notice"),
                               notice_type=request.args.get("type", "success"))
    except pymysql.MySQLError as exc: return db_error(exc)


@app.post("/admin/faculty")
def admin_create_faculty():
    if (denied := login_required("admin")): return denied
    fields = [request.form.get(k, "").strip() for k in ("faculty_name", "department", "designation")]
    password = request.form.get("password", "")
    try:
        name, department, designation = fields
        max_workload = float(request.form.get("max_workload", ""))
        if not all(fields) or len(password) < 8 or max_workload <= 0: raise ValueError("Enter all fields, a positive maximum workload, and a password of at least 8 characters.")
        with connection() as conn, conn.cursor() as cur:
            cur.execute("INSERT INTO faculty (faculty_name, department, designation, max_workload, password) VALUES (%s,%s,%s,%s,%s)",
                        (name, department, designation, max_workload, password))
            faculty_id = cur.lastrowid
            cur.execute("INSERT INTO audit_logs (action_type, changed_by) VALUES ('FACULTY_CREATE',%s)",
                        (session.get("admin_name", "admin"),))
        return redirect(url_for("admin_dashboard", notice=f"Faculty member {name} created."))
    except ValueError as exc: return redirect(url_for("admin_dashboard", notice=str(exc), type="danger"))
    except pymysql.MySQLError as exc: return redirect(url_for("admin_dashboard", notice=str(exc), type="danger"))


@app.post("/admin/task-catalog")
def admin_create_catalog_task():
    if (denied := login_required("admin")): return denied
    task_type = request.form.get("task_type", "").strip()
    admin_name = session.get("admin_name", "admin")
    try:
        with connection() as conn, conn.cursor() as cur:
            if task_type == "course":
                name = request.form.get("course_name", "").strip()
                department = request.form.get("department", "").strip()
                credits = float(request.form.get("credits", ""))
                if not name or not department or not math.isfinite(credits) or credits <= 0:
                    raise ValueError("Enter a course name, department, and positive credit value.")
                cur.execute(
                    "INSERT INTO courses (course_name, department, credits) VALUES (%s, %s, %s)",
                    (name, department, credits),
                )
                cur.execute(
                    "INSERT INTO audit_logs (action_type, changed_by) VALUES ('COURSE_CREATE', %s)",
                    (admin_name,),
                )
                notice = f"Course {name} created."
            elif task_type == "committee":
                name = request.form.get("committee_name", "").strip()
                committee_type = request.form.get("committee_type", "").strip()
                description = request.form.get("description", "").strip() or None
                if not name or not committee_type:
                    raise ValueError("Enter a committee name and committee type.")
                cur.execute(
                    "INSERT INTO committees (committee_name, committee_type, description) VALUES (%s, %s, %s)",
                    (name, committee_type, description),
                )
                cur.execute(
                    "INSERT INTO audit_logs (action_type, changed_by) VALUES ('COMMITTEE_CREATE', %s)",
                    (admin_name,),
                )
                notice = f"Committee {name} created."
            else:
                raise ValueError("Choose Course or Committee.")
        return redirect(url_for("admin_dashboard", notice=notice))
    except (ValueError, TypeError) as exc:
        return redirect(url_for("admin_dashboard", notice=str(exc), type="danger"))
    except pymysql.MySQLError as exc:
        return redirect(url_for("admin_dashboard", notice=str(exc), type="danger"))


@app.post("/admin/assignment")
def admin_assign_task():
    if (denied := login_required("admin")): return denied
    try:
        faculty_id = int(request.form["faculty_id"])
        task_type = request.form["task_type"]
        task_id = int(request.form["task_id"])
        hours = float(request.form["workload_hours"])
        year = request.form.get("academic_year", DEFAULT_YEAR).strip()[:20]
        if hours <= 0 or not year or task_type not in ("course", "committee"): raise ValueError("Choose a task and enter positive hours and an academic year.")
        course_id, committee_id = (task_id, None) if task_type == "course" else (None, task_id)
        with connection() as conn, conn.cursor() as cur:
            cur.execute("SELECT max_workload FROM faculty WHERE faculty_id=%s FOR UPDATE", (faculty_id,))
            faculty = cur.fetchone()
            if not faculty:
                raise ValueError("Faculty member not found")
            cur.execute("SELECT COALESCE(SUM(workload_hours),0) AS `load` FROM workload_allocations WHERE faculty_id=%s AND academic_year=%s", (faculty_id, year))
            current_load = float(cur.fetchone()["load"])
            cur.execute("SELECT COALESCE(SUM(workload_hours),0) AS completed FROM workload_allocations WHERE faculty_id=%s AND academic_year=%s AND task_status='Completed'", (faculty_id, year))
            active_load = max(0.0, current_load - float(cur.fetchone()["completed"]))
            if active_load + hours > float(faculty["max_workload"]):
                raise ValueError("Allocation exceeds faculty max_workload")
            cur.execute(
                """INSERT INTO workload_allocations
                   (faculty_id, course_id, committee_id, workload_hours, academic_year, status)
                   VALUES (%s, %s, %s, %s, %s, 'Draft')""",
                (faculty_id, course_id, committee_id, hours, year),
            )
            allocation_id = int(cur.lastrowid)
            if allocation_id <= 0:
                raise RuntimeError("Database did not return the new allocation ID")
            cur.execute(
                """INSERT INTO audit_logs
                   (allocation_id, action_type, old_hours, new_hours, changed_by)
                   VALUES (%s, 'TASK_ASSIGN', NULL, %s, %s)""",
                (allocation_id, hours, session.get("admin_name", "admin")),
            )
        return redirect(url_for("admin_dashboard", notice="Task assigned as a draft."))
    except (KeyError, ValueError) as exc: return redirect(url_for("admin_dashboard", notice=f"Invalid assignment: {exc}", type="danger"))
    except pymysql.MySQLError as exc: return redirect(url_for("admin_dashboard", notice=str(exc), type="danger"))


@app.get("/faculty")
def faculty_dashboard():
    denied = login_required("faculty")
    return denied or render_template("faculty.html", academic_year=DEFAULT_YEAR,
                                    logged_in_id=session.get("faculty_id"), role=session.get("role"),
                                    session_name=session.get("faculty_name", "Select a faculty member"))


def api_auth(role=None):
    if not session.get("role") or (role and session.get("role") != role and session.get("role") != "admin"):
        return error("Authentication required", 401)
    return None


@app.post("/api/generate-schedule")
def api_generate_schedule():
    if (denied := api_auth("admin")): return denied
    data = request.get_json(silent=True) or {}
    try:
        department = str(data.get("department", "Computer Science"))
        year = str(data.get("academic_year", DEFAULT_YEAR))[:20]
        with connection() as conn:
            if department == "All":
                with conn.cursor() as cur:
                    cur.execute("SELECT DISTINCT f.department FROM faculty AS f ORDER BY f.department")
                    departments = [row["department"] for row in cur.fetchall()]
                count = sum(generate_schedule(name, year, conn) for name in departments)
            else:
                count = generate_schedule(department, year, conn)
        return jsonify({"academic_year": year, "assignments": count})
    except (ValueError, RuntimeError, pymysql.MySQLError) as exc:
        return db_error(exc)


@app.get("/api/schedule/staging")
def api_staging_schedule():
    if (denied := api_auth("admin")): return denied
    department = request.args.get("department", "Computer Science")
    year = request.args.get("academic_year", DEFAULT_YEAR)[:20]
    try:
        with connection() as conn, conn.cursor() as cur:
            query = """SELECT wa.allocation_id, wa.faculty_id, f.faculty_name,
                          COALESCE(c.course_name, cm.committee_name) AS task_name,
                          IF(c.course_id IS NULL,'Committee','Course') AS task_type,
                          wa.workload_hours, wa.academic_year, wa.status,
                          wa.task_status, wa.completed_at
                   FROM workload_allocations wa JOIN faculty f ON f.faculty_id=wa.faculty_id
                   LEFT JOIN courses c ON c.course_id=wa.course_id
                   LEFT JOIN committees cm ON cm.committee_id=wa.committee_id
                   WHERE wa.academic_year=%s"""
            params = [year]
            if department != "All": query += " AND f.department=%s"; params.append(department)
            query += " ORDER BY wa.status, task_name"
            cur.execute(query, params)
            return jsonify(cur.fetchall())
    except pymysql.MySQLError as exc: return db_error(exc)


@app.post("/api/schedule/override")
def api_override():
    if (denied := api_auth("admin")): return denied
    data = request.get_json(silent=True) or {}
    try:
        with connection() as conn, conn.cursor() as cur:
            faculty_id, allocation_id = int(data["faculty_id"]), int(data["allocation_id"])
            cur.execute("SELECT faculty_id, workload_hours, academic_year FROM workload_allocations WHERE allocation_id=%s AND status='Draft' FOR UPDATE", (allocation_id,))
            allocation = cur.fetchone()
            if not allocation: return error("Draft allocation not found", 404)
            cur.execute("SELECT max_workload FROM faculty WHERE faculty_id=%s FOR UPDATE", (faculty_id,))
            faculty = cur.fetchone()
            if not faculty: return error("Faculty member not found", 404)
            cur.execute("SELECT COALESCE(SUM(workload_hours),0) AS `load` FROM workload_allocations WHERE faculty_id=%s AND academic_year=%s AND allocation_id<>%s", (faculty_id, allocation["academic_year"], allocation_id))
            current_load = float(cur.fetchone()["load"])
            cur.execute("SELECT COALESCE(SUM(workload_hours),0) AS completed FROM workload_allocations WHERE faculty_id=%s AND academic_year=%s AND allocation_id<>%s AND task_status='Completed'", (faculty_id, allocation["academic_year"], allocation_id))
            active_load = max(0.0, current_load - float(cur.fetchone()["completed"]))
            if active_load + float(allocation["workload_hours"]) > float(faculty["max_workload"]):
                return error("Allocation exceeds faculty max_workload")
            cur.execute("UPDATE workload_allocations SET faculty_id=%s WHERE allocation_id=%s AND status='Draft'", (faculty_id, allocation_id))
            if not cur.rowcount: return error("Draft allocation not found", 404)
            cur.execute("INSERT INTO audit_logs (allocation_id, action_type, old_hours, new_hours, changed_by) VALUES (%s,'REASSIGN',%s,%s,%s)",
                        (allocation_id, allocation["workload_hours"], allocation["workload_hours"], session.get("admin_name", "admin")))
        return jsonify({"message": "Assignment updated"})
    except (KeyError, ValueError) as exc: return error(f"Invalid request: {exc}")
    except pymysql.MySQLError as exc: return db_error(exc)


@app.post("/api/schedule/publish")
def api_publish():
    if (denied := api_auth("admin")): return denied
    year = str((request.get_json(silent=True) or {}).get("academic_year", DEFAULT_YEAR))[:20]
    try:
        with connection() as conn, conn.cursor() as cur:
            cur.execute("SELECT allocation_id, workload_hours FROM workload_allocations WHERE academic_year=%s AND status='Draft' FOR UPDATE", (year,))
            allocations = cur.fetchall()
            cur.execute("UPDATE workload_allocations SET status='Published' WHERE academic_year=%s AND status='Draft'", (year,))
            actor = session.get("admin_name", "admin")
            cur.executemany("INSERT INTO audit_logs (allocation_id, action_type, old_hours, new_hours, changed_by) VALUES (%s,'PUBLISH',%s,%s,%s)",
                            [(row["allocation_id"], row["workload_hours"], row["workload_hours"], actor) for row in allocations])
        return jsonify({"message": "Schedule published", "academic_year": year})
    except pymysql.MySQLError as exc: return db_error(exc)


@app.get("/api/analytics")
def api_analytics():
    if (denied := api_auth()): return denied
    year = request.args.get("academic_year", DEFAULT_YEAR)[:20]
    department = request.args.get("department")
    try:
        with connection() as conn, conn.cursor() as cur:
            query = """WITH faculty_load AS (
                           SELECT f.faculty_id, f.faculty_name, f.department, f.designation,
                                  f.max_workload, years.academic_year,
                                  COALESCE(SUM(CASE WHEN wa.status='Published'
                                      AND COALESCE(wa.task_status, 'Pending') <> 'Completed'
                                      THEN wa.workload_hours ELSE 0 END),0) AS total_workload,
                                  COALESCE(SUM(CASE WHEN wa.status='Published'
                                      AND COALESCE(wa.task_status, 'Pending') <> 'Completed'
                                      THEN wa.workload_hours ELSE 0 END),0) AS pending_hours,
                                  COALESCE(SUM(CASE WHEN wa.status='Published'
                                      AND wa.task_status='Completed'
                                      THEN wa.workload_hours ELSE 0 END),0) AS completed_hours,
                                  SUM(CASE WHEN wa.status='Published' THEN 1 ELSE 0 END) AS total_allocations,
                                  GREATEST(0, f.max_workload-COALESCE(SUM(CASE WHEN wa.status='Published'
                                      AND COALESCE(wa.task_status, 'Pending') <> 'Completed'
                                      THEN wa.workload_hours ELSE 0 END),0)) AS remaining_capacity
                           FROM faculty f
                           CROSS JOIN (SELECT DISTINCT academic_year FROM workload_allocations) years
                           LEFT JOIN workload_allocations wa
                             ON wa.faculty_id=f.faculty_id AND wa.academic_year=years.academic_year
                           GROUP BY f.faculty_id, f.faculty_name, f.department, f.designation,
                                    f.max_workload, years.academic_year
                       )
                       SELECT faculty_load.*,
                              DENSE_RANK() OVER (PARTITION BY department, academic_year
                                  ORDER BY total_workload DESC) AS workload_rank,
                              AVG(total_workload) OVER (PARTITION BY department, academic_year) AS avg_workload,
                              STDDEV_POP(total_workload) OVER (PARTITION BY department, academic_year) AS workload_stddev,
                              MAX(total_workload) OVER (PARTITION BY department, academic_year) AS highest_workload,
                              MIN(total_workload) OVER (PARTITION BY department, academic_year) AS lowest_workload,
                              total_workload-AVG(total_workload) OVER
                                  (PARTITION BY department, academic_year) AS deviation
                       FROM faculty_load WHERE academic_year=%s"""
            params = [year]
            if department:
                query += " AND s.department=%s"; params.append(department)
            query += " ORDER BY s.department, s.faculty_name"
            cur.execute(query, params)
            return jsonify(cur.fetchall())
    except pymysql.MySQLError as exc: return db_error(exc)


@app.get("/api/departments")
def api_departments():
    if (denied := api_auth()): return denied
    try:
        with connection() as conn, conn.cursor() as cur:
            cur.execute("SELECT DISTINCT f.department FROM faculty AS f ORDER BY f.department")
            return jsonify(cur.fetchall())
    except pymysql.MySQLError as exc: return db_error(exc)


@app.get("/api/audit-logs")
def api_audit_logs():
    if (denied := api_auth("admin")): return denied
    try:
        with connection() as conn, conn.cursor() as cur:
            cur.execute("SELECT log_id, allocation_id, action_type, old_hours, new_hours, changed_at, changed_by FROM audit_logs ORDER BY changed_at DESC LIMIT 15")
            return jsonify(cur.fetchall())
    except pymysql.MySQLError as exc: return db_error(exc)


@app.get("/api/faculty")
def api_faculty_list():
    if (denied := api_auth()): return denied
    department = request.args.get("department")
    try:
        with connection() as conn, conn.cursor() as cur:
            query = "SELECT f.faculty_id, f.faculty_name, f.department FROM faculty AS f"
            params = []
            if department and department != "All": query += " WHERE f.department=%s"; params.append(department)
            query += " ORDER BY f.faculty_name"
            cur.execute(query, params)
            return jsonify(cur.fetchall())
    except pymysql.MySQLError as exc: return db_error(exc)


@app.get("/api/faculty/<int:faculty_id>/schedule")
def api_faculty_schedule(faculty_id):
    if (denied := api_auth("faculty")): return denied
    if session.get("role") == "faculty" and faculty_id != session.get("faculty_id"):
        return error("You can only view your own workload", 403)
    year = request.args.get("academic_year", DEFAULT_YEAR)[:20]
    try:
        with connection() as conn, conn.cursor() as cur:
            cur.execute(
                """SELECT wa.allocation_id, COALESCE(c.course_name, cm.committee_name) AS task_name,
                          IF(c.course_id IS NULL,'Committee','Course') AS task_type, wa.workload_hours,
                          wa.task_status, wa.completed_at
                   FROM workload_allocations wa LEFT JOIN courses c ON c.course_id=wa.course_id
                   LEFT JOIN committees cm ON cm.committee_id=wa.committee_id
                   WHERE wa.faculty_id=%s AND wa.academic_year=%s AND wa.status='Published' ORDER BY task_name""",
                (faculty_id, year))
            return jsonify(cur.fetchall())
    except pymysql.MySQLError as exc: return db_error(exc)


@app.post("/api/faculty/allocations/<int:allocation_id>/complete")
def api_complete_allocation(allocation_id):
    if (denied := api_auth("faculty")): return denied
    if session.get("role") != "faculty":
        return error("Only faculty members can complete their own assignments", 403)
    faculty_id = session.get("faculty_id")
    try:
        with connection() as conn, conn.cursor() as cur:
            cur.execute(
                """UPDATE workload_allocations
                   SET task_status = 'Completed', completed_at = NOW()
                   WHERE allocation_id = %s AND faculty_id = %s
                     AND status = 'Published'
                     AND (task_status IS NULL OR task_status <> 'Completed')""",
                (allocation_id, faculty_id),
            )
            if not cur.rowcount:
                cur.execute(
                    """SELECT task_status, completed_at FROM workload_allocations
                       WHERE allocation_id=%s AND faculty_id=%s AND status='Published'""",
                    (allocation_id, faculty_id),
                )
                allocation = cur.fetchone()
                if not allocation:
                    return error("Assignment not found", 404)
                if allocation.get("task_status") != "Completed":
                    return error("Assignment could not be marked completed", 409)
            else:
                cur.execute(
                    """INSERT INTO audit_logs (allocation_id, action_type, changed_by)
                       VALUES (%s, 'TASK_COMPLETED', %s)""",
                    (allocation_id, session.get("faculty_name", str(faculty_id))),
                )
                cur.execute(
                    "SELECT task_status, completed_at FROM workload_allocations WHERE allocation_id=%s AND faculty_id=%s",
                    (allocation_id, faculty_id),
                )
                allocation = cur.fetchone()
        return jsonify(allocation)
    except pymysql.MySQLError as exc: return db_error(exc)


if __name__ == "__main__":
    app.run(debug=os.getenv("FLASK_DEBUG", "false").lower() == "true")
