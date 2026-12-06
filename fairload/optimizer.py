"""Balance unassigned course and committee workloads with PuLP."""
import pulp

from .db import get_connection


def generate_schedule(department, academic_year, connection=None):
    owns_connection = connection is None
    conn = connection or get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute(
                "SELECT faculty_id, faculty_name, max_workload FROM faculty WHERE department=%s ORDER BY faculty_id",
                (department,),
            )
            faculty = cur.fetchall()
            if not faculty:
                raise ValueError(f"Department {department} has no faculty")

            cur.execute(
                """SELECT course_id AS task_id, 'course' AS task_type,
                          course_name AS task_name, GREATEST(credits * 4, 1) AS hours
                   FROM courses c WHERE department=%s AND NOT EXISTS
                     (SELECT 1 FROM workload_allocations wa WHERE wa.course_id=c.course_id AND wa.academic_year=%s)
                   UNION ALL
                   SELECT committee_id, 'committee', committee_name, 8 AS hours
                   FROM committees cm WHERE NOT EXISTS
                     (SELECT 1 FROM workload_allocations wa WHERE wa.committee_id=cm.committee_id AND wa.academic_year=%s)
                   ORDER BY task_type, task_id""",
                (department, academic_year, academic_year),
            )
            tasks = cur.fetchall()
            cur.execute(
                """SELECT wa.faculty_id, COALESCE(SUM(wa.workload_hours),0) AS `load`
                   FROM workload_allocations wa JOIN faculty f ON f.faculty_id=wa.faculty_id
                   WHERE f.department=%s AND wa.academic_year=%s AND wa.status IN ('Draft','Published')
                   GROUP BY wa.faculty_id""",
                (department, academic_year),
            )
            fixed = {r['faculty_id']: float(r['load']) for r in cur.fetchall()}
            cur.execute(
                """SELECT wa.faculty_id, COALESCE(SUM(wa.workload_hours),0) AS completed
                   FROM workload_allocations wa JOIN faculty f ON f.faculty_id=wa.faculty_id
                   WHERE f.department=%s AND wa.academic_year=%s AND wa.status IN ('Draft','Published')
                     AND wa.task_status='Completed'
                   GROUP BY wa.faculty_id""",
                (department, academic_year),
            )
            completed = {r['faculty_id']: float(r['completed']) for r in cur.fetchall()}
            fixed = {faculty_id: max(0.0, hours - completed.get(faculty_id, 0.0))
                     for faculty_id, hours in fixed.items()}

            if tasks:
                model = pulp.LpProblem("FairLoad_Balance", pulp.LpMinimize)
                assign = {(f['faculty_id'], i): pulp.LpVariable(f"x_{f['faculty_id']}_{i}", cat="Binary")
                          for f in faculty for i in range(len(tasks))}
                loads = {f['faculty_id']: fixed.get(f['faculty_id'], 0) + pulp.lpSum(
                    float(t['hours']) * assign[(f['faculty_id'], i)] for i, t in enumerate(tasks)) for f in faculty}
                high, low = pulp.LpVariable("max_load", lowBound=0), pulp.LpVariable("min_load", lowBound=0)
                model += high - low
                for i in range(len(tasks)):
                    model += pulp.lpSum(assign[(f['faculty_id'], i)] for f in faculty) == 1
                for f in faculty:
                    fid = f['faculty_id']
                    model += loads[fid] <= float(f['max_workload'])
                    model += loads[fid] <= high
                    model += loads[fid] >= low
                result = model.solve(pulp.PULP_CBC_CMD(msg=False))
                if pulp.LpStatus[result] != "Optimal":
                    raise ValueError(f"No feasible workload assignment found ({pulp.LpStatus[result]})")
                assignments = [(i, f['faculty_id']) for i, t in enumerate(tasks) for f in faculty
                               if pulp.value(assign[(f['faculty_id'], i)]) > 0.5]
                for i, faculty_id in assignments:
                    task = tasks[i]
                    course_id = task['task_id'] if task['task_type'] == 'course' else None
                    committee_id = task['task_id'] if task['task_type'] == 'committee' else None
                    cur.execute(
                        """INSERT INTO workload_allocations
                           (faculty_id, course_id, committee_id, workload_hours, academic_year, status)
                           VALUES (%s,%s,%s,%s,%s,'Draft')""",
                        (faculty_id, course_id, committee_id, task['hours'], academic_year),
                    )
                    cur.execute(
                        "INSERT INTO audit_logs (allocation_id, action_type, old_hours, new_hours, changed_by) VALUES (%s,'TASK_ASSIGN',NULL,%s,'schedule-generator')",
                        (cur.lastrowid, task['hours']),
                    )
            else:
                assignments = []
        if owns_connection:
            conn.commit()
        return len(assignments)
    except Exception:
        if owns_connection:
            conn.rollback()
        raise
    finally:
        if owns_connection:
            conn.close()
