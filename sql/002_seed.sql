USE academic_workload_db;

INSERT INTO faculty (faculty_name, department, designation, max_workload) VALUES
('Asha Menon','Computer Science','Professor',55),
('Ravi Shah','Computer Science','Associate Professor',55),
('Meera Iyer','Computer Science','Assistant Professor',55),
('Arjun Rao','Mathematics','Professor',55),
('Nina Das','Mathematics','Assistant Professor',55);

INSERT INTO courses (course_name, department, credits) VALUES
('Programming Fundamentals','Computer Science',3),
('Discrete Mathematics','Computer Science',3),
('Data Structures','Computer Science',4),
('Database Systems','Computer Science',4),
('Computer Networks','Computer Science',3),
('Operating Systems','Computer Science',4),
('Software Engineering','Computer Science',3),
('Artificial Intelligence','Computer Science',4),
('Information Security','Computer Science',3),
('Machine Learning','Computer Science',4);

INSERT INTO committees (committee_name, committee_type, description) VALUES
('Curriculum Review','Academic','Reviews curriculum proposals'),
('Research Seminar','Academic','Coordinates the department research seminar'),
('Student Advisory','Service','Supports student academic advising');
