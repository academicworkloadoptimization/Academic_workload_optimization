-- MySQL 8.0 schema for academic_workload_db.
CREATE DATABASE IF NOT EXISTS academic_workload_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE academic_workload_db;

CREATE TABLE IF NOT EXISTS faculty (
  faculty_id INT AUTO_INCREMENT PRIMARY KEY,
  faculty_name VARCHAR(100) NOT NULL,
  department VARCHAR(100) NOT NULL,
  designation VARCHAR(100) NOT NULL,
  max_workload DECIMAL(8,2) NOT NULL,
  password VARCHAR(255) NULL,
  INDEX idx_faculty_department (department)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS courses (
  course_id INT AUTO_INCREMENT PRIMARY KEY,
  course_name VARCHAR(100) NOT NULL,
  department VARCHAR(100) NOT NULL,
  credits DECIMAL(5,2) NOT NULL,
  INDEX idx_courses_department (department)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS committees (
  committee_id INT AUTO_INCREMENT PRIMARY KEY,
  committee_name VARCHAR(100) NOT NULL,
  committee_type VARCHAR(100) NOT NULL,
  description TEXT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS workload_allocations (
  allocation_id INT AUTO_INCREMENT PRIMARY KEY,
  faculty_id INT NOT NULL,
  course_id INT NULL,
  committee_id INT NULL,
  workload_hours DECIMAL(8,2) NOT NULL,
  academic_year VARCHAR(20) NOT NULL,
  status ENUM('Draft','Published') NOT NULL DEFAULT 'Draft',
  CONSTRAINT fk_allocation_faculty FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id) ON DELETE CASCADE,
  CONSTRAINT fk_allocation_course FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE,
  CONSTRAINT fk_allocation_committee FOREIGN KEY (committee_id) REFERENCES committees(committee_id) ON DELETE CASCADE,
  CONSTRAINT chk_allocation_task CHECK ((course_id IS NOT NULL AND committee_id IS NULL) OR (course_id IS NULL AND committee_id IS NOT NULL)),
  INDEX idx_allocation_year_status (academic_year, status),
  INDEX idx_allocation_faculty_year (faculty_id, academic_year)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_logs (
  log_id INT AUTO_INCREMENT PRIMARY KEY,
  allocation_id INT NULL,
  action_type VARCHAR(50) NOT NULL,
  old_hours DECIMAL(8,2) NULL,
  new_hours DECIMAL(8,2) NULL,
  changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  changed_by VARCHAR(100) NOT NULL DEFAULT 'system',
  INDEX idx_audit_changed_at (changed_at)
) ENGINE=InnoDB;
