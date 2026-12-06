USE academic_workload_db;

-- The BEFORE triggers enforce max_workload and surface exact SIGNAL text to Flask.
DROP TRIGGER IF EXISTS check_workload_before_insert;
DROP TRIGGER IF EXISTS check_workload_before_update;
DROP TRIGGER IF EXISTS audit_allocation_insert;
DROP TRIGGER IF EXISTS audit_allocation_update;
DROP TRIGGER IF EXISTS audit_allocation_delete;
DROP PROCEDURE IF EXISTS publish_workload;
DELIMITER $$
CREATE TRIGGER check_workload_before_insert
BEFORE INSERT ON workload_allocations FOR EACH ROW
BEGIN
  DECLARE v_limit DECIMAL(8,2);
  DECLARE v_current DECIMAL(10,2);
  SELECT max_workload INTO v_limit FROM faculty WHERE faculty_id=NEW.faculty_id FOR UPDATE;
  SELECT COALESCE(SUM(workload_hours),0) INTO v_current FROM workload_allocations
    WHERE faculty_id=NEW.faculty_id AND academic_year=NEW.academic_year;
  IF v_current + NEW.workload_hours > v_limit THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Allocation exceeds faculty max_workload';
  END IF;
END$$

CREATE TRIGGER check_workload_before_update
BEFORE UPDATE ON workload_allocations FOR EACH ROW
BEGIN
  DECLARE v_limit DECIMAL(8,2);
  DECLARE v_current DECIMAL(10,2);
  SELECT max_workload INTO v_limit FROM faculty WHERE faculty_id=NEW.faculty_id FOR UPDATE;
  SELECT COALESCE(SUM(workload_hours),0) INTO v_current FROM workload_allocations
    WHERE faculty_id=NEW.faculty_id AND academic_year=NEW.academic_year
      AND allocation_id<>OLD.allocation_id;
  IF v_current + NEW.workload_hours > v_limit THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Allocation exceeds faculty max_workload';
  END IF;
END$$

CREATE TRIGGER audit_allocation_insert
AFTER INSERT ON workload_allocations FOR EACH ROW
BEGIN
  IF @fairload_actor IS NULL THEN
    INSERT INTO audit_logs(allocation_id, action_type, old_hours, new_hours, changed_by)
    VALUES (NEW.allocation_id,'TASK_ASSIGN',NULL,NEW.workload_hours,USER());
  END IF;
END$$

CREATE TRIGGER audit_allocation_update
AFTER UPDATE ON workload_allocations FOR EACH ROW
BEGIN
  INSERT INTO audit_logs(allocation_id, action_type, old_hours, new_hours, changed_by)
  VALUES (NEW.allocation_id,IF(OLD.faculty_id<>NEW.faculty_id,'REASSIGN','UPDATE'),OLD.workload_hours,NEW.workload_hours,COALESCE(@fairload_actor, USER()));
END$$

CREATE TRIGGER audit_allocation_delete
AFTER DELETE ON workload_allocations FOR EACH ROW
BEGIN
  INSERT INTO audit_logs(allocation_id, action_type, old_hours, new_hours, changed_by)
  VALUES (OLD.allocation_id,'DELETE',OLD.workload_hours,NULL,COALESCE(@fairload_actor, USER()));
END$$

CREATE PROCEDURE publish_workload(IN p_academic_year VARCHAR(20))
BEGIN
  START TRANSACTION;
  -- Updating Draft rows to themselves obtains row locks before the atomic publish.
  UPDATE workload_allocations SET status='Draft'
    WHERE academic_year=p_academic_year AND status='Draft';
  UPDATE workload_allocations SET status='Published'
    WHERE academic_year=p_academic_year AND status='Draft';
  COMMIT;
END$$
DELIMITER ;

CREATE OR REPLACE VIEW faculty_workload_summary AS
SELECT f.faculty_id, f.faculty_name, f.department, f.designation, f.max_workload,
       years.academic_year,
       COALESCE(SUM(CASE WHEN wa.status='Published' THEN wa.workload_hours ELSE 0 END),0) AS total_workload,
       SUM(CASE WHEN wa.status='Published' THEN 1 ELSE 0 END) AS total_allocations,
       f.max_workload-COALESCE(SUM(CASE WHEN wa.status='Published' THEN wa.workload_hours ELSE 0 END),0) AS remaining_capacity
FROM faculty f
CROSS JOIN (SELECT DISTINCT academic_year FROM workload_allocations) years
LEFT JOIN workload_allocations wa ON wa.faculty_id=f.faculty_id AND wa.academic_year=years.academic_year
GROUP BY f.faculty_id, f.faculty_name, f.department, f.designation, f.max_workload, years.academic_year;

CREATE OR REPLACE VIEW faculty_workload_ranking AS
SELECT faculty_id, faculty_name, department, academic_year, total_workload,
       DENSE_RANK() OVER (PARTITION BY department, academic_year ORDER BY total_workload DESC) AS workload_rank
FROM faculty_workload_summary;

CREATE OR REPLACE VIEW department_workload_analytics AS
SELECT department, academic_year, COUNT(*) AS faculty_count,
       AVG(total_workload) AS avg_workload, STDDEV_POP(total_workload) AS workload_stddev,
       MAX(total_workload) AS highest_workload, MIN(total_workload) AS lowest_workload
FROM faculty_workload_summary
GROUP BY department, academic_year;
