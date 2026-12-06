USE academic_workload_db;

-- Faculty creation events do not have an allocation; allow that field to be NULL.
ALTER TABLE audit_logs MODIFY allocation_id INT NULL;

-- The Flask assignment route writes the audit row itself after reading lastrowid.
-- Keep trigger auditing for inserts made outside that route, without duplicates.
DROP TRIGGER IF EXISTS audit_allocation_insert;
DELIMITER $$
CREATE TRIGGER audit_allocation_insert
AFTER INSERT ON workload_allocations FOR EACH ROW
BEGIN
  IF @fairload_actor IS NULL THEN
    INSERT INTO audit_logs(allocation_id, action_type, old_hours, new_hours, changed_by)
    VALUES (NEW.allocation_id,'TASK_ASSIGN',NULL,NEW.workload_hours,USER());
  END IF;
END$$
DELIMITER ;
