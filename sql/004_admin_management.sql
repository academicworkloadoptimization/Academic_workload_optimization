USE academic_workload_db;

-- Apply to databases created before the admin management forms were added.
ALTER TABLE faculty ADD COLUMN password VARCHAR(255) NULL;
ALTER TABLE audit_logs MODIFY allocation_id INT NULL;

-- Recreate allocation triggers so request-level admin identity is recorded.
DROP TRIGGER IF EXISTS audit_allocation_insert;
DROP TRIGGER IF EXISTS audit_allocation_update;
DROP TRIGGER IF EXISTS audit_allocation_delete;
DELIMITER $$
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
DELIMITER ;
