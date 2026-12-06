-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: academic_workload_db
-- ------------------------------------------------------
-- Server version	8.0.45

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_logs` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `allocation_id` int DEFAULT NULL,
  `action_type` varchar(20) NOT NULL,
  `old_hours` decimal(5,2) DEFAULT NULL,
  `new_hours` decimal(5,2) DEFAULT NULL,
  `changed_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `changed_by` varchar(100) DEFAULT 'Database User',
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_logs`
--

LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
INSERT INTO `audit_logs` VALUES (1,9,'INSERT',NULL,3.00,'2026-11-06 21:56:51','Database User'),(2,9,'UPDATE',3.00,4.00,'2026-11-06 21:57:12','Database User'),(3,9,'DELETE',4.00,NULL,'2026-11-06 21:57:46','Database User'),(4,1,'UPDATE',8.00,8.00,'2026-11-07 17:56:59','Database User'),(5,2,'UPDATE',6.00,6.00,'2026-11-07 17:56:59','Database User'),(6,3,'UPDATE',4.00,4.00,'2026-11-07 17:56:59','Database User'),(7,4,'UPDATE',10.00,10.00,'2026-11-07 17:56:59','Database User'),(8,5,'UPDATE',5.00,5.00,'2026-11-07 17:56:59','Database User'),(9,6,'UPDATE',8.00,8.00,'2026-11-07 17:56:59','Database User'),(10,7,'UPDATE',4.00,4.00,'2026-11-07 17:56:59','Database User'),(11,8,'UPDATE',9.00,9.00,'2026-11-07 17:56:59','Database User'),(13,1,'UPDATE',8.00,7.00,'2026-11-07 18:00:24','Database User'),(14,1,'UPDATE',7.00,8.00,'2026-11-07 18:00:52','Database User'),(15,11,'INSERT',NULL,3.00,'2026-11-12 10:46:29','Database User'),(16,11,'UPDATE',3.00,3.00,'2026-11-12 10:46:39','Database User'),(17,11,'UPDATE',3.00,3.00,'2026-11-12 10:46:41','Database User'),(18,11,'UPDATE',3.00,3.00,'2026-11-12 10:46:51','Database User'),(19,11,'UPDATE',3.00,3.00,'2026-11-12 10:46:58','Database User'),(20,NULL,'FACULTY_CREATE',NULL,NULL,'2026-11-15 12:38:25','admin'),(21,12,'INSERT',NULL,5.00,'2026-11-15 12:43:34','Database User'),(22,12,'TASK_ASSIGN',NULL,5.00,'2026-11-15 12:43:34','admin'),(23,11,'UPDATE',3.00,3.00,'2026-11-15 12:44:20','Database User'),(24,12,'UPDATE',5.00,5.00,'2026-11-15 12:44:20','Database User'),(25,NULL,'COURSE_CREATE',NULL,NULL,'2026-11-15 12:53:20','admin');
/*!40000 ALTER TABLE `audit_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `committees`
--

DROP TABLE IF EXISTS `committees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `committees` (
  `committee_id` int NOT NULL AUTO_INCREMENT,
  `committee_name` varchar(100) NOT NULL,
  `committee_type` varchar(50) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`committee_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `committees`
--

LOCK TABLES `committees` WRITE;
/*!40000 ALTER TABLE `committees` DISABLE KEYS */;
INSERT INTO `committees` VALUES (1,'Technical Committee','Technical','Organizes technical events'),(2,'Cultural Committee','Cultural','Organizes cultural activities'),(3,'Examination Committee','Academic','Manages university examinations');
/*!40000 ALTER TABLE `committees` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `courses`
--

DROP TABLE IF EXISTS `courses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `courses` (
  `course_id` int NOT NULL AUTO_INCREMENT,
  `course_name` varchar(100) NOT NULL,
  `department` varchar(100) NOT NULL,
  `credits` int NOT NULL,
  PRIMARY KEY (`course_id`),
  CONSTRAINT `courses_chk_1` CHECK ((`credits` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `courses`
--

LOCK TABLES `courses` WRITE;
/*!40000 ALTER TABLE `courses` DISABLE KEYS */;
INSERT INTO `courses` VALUES (1,'Database Management Systems','Computer Science',4),(2,'Artificial Intelligence','Computer Science',3),(3,'Statistics','Mathematics',4),(4,'Discrete Mathematics','Mathematics',3),(5,'mooc','mca',3);
/*!40000 ALTER TABLE `courses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `department_workload_analytics`
--

DROP TABLE IF EXISTS `department_workload_analytics`;
/*!50001 DROP VIEW IF EXISTS `department_workload_analytics`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `department_workload_analytics` AS SELECT 
 1 AS `department`,
 1 AS `academic_year`,
 1 AS `faculty_count`,
 1 AS `avg_workload`,
 1 AS `workload_stddev`,
 1 AS `highest_workload`,
 1 AS `lowest_workload`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `faculty`
--

DROP TABLE IF EXISTS `faculty`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `faculty` (
  `faculty_id` int NOT NULL AUTO_INCREMENT,
  `faculty_name` varchar(100) NOT NULL,
  `department` varchar(100) NOT NULL,
  `designation` varchar(50) DEFAULT NULL,
  `max_workload` decimal(5,2) NOT NULL,
  `password` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`faculty_id`),
  CONSTRAINT `faculty_chk_1` CHECK ((`max_workload` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `faculty`
--

LOCK TABLES `faculty` WRITE;
/*!40000 ALTER TABLE `faculty` DISABLE KEYS */;
INSERT INTO `faculty` VALUES (1,'Ananya','Computer Science','Professor',20.00,NULL),(2,'Rahul','Computer Science','Assistant Professor',22.00,NULL),(3,'Priya','Mathematics','Associate Professor',18.00,NULL),(4,'Kiran','Mathematics','Assistant Professor',20.00,NULL),(13,'yashu','computer science','Assistant Professor',20.00,'Yashu(2004)');
/*!40000 ALTER TABLE `faculty` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `faculty_workload_ranking`
--

DROP TABLE IF EXISTS `faculty_workload_ranking`;
/*!50001 DROP VIEW IF EXISTS `faculty_workload_ranking`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `faculty_workload_ranking` AS SELECT 
 1 AS `faculty_id`,
 1 AS `faculty_name`,
 1 AS `department`,
 1 AS `academic_year`,
 1 AS `total_workload`,
 1 AS `workload_rank`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `faculty_workload_summary`
--

DROP TABLE IF EXISTS `faculty_workload_summary`;
/*!50001 DROP VIEW IF EXISTS `faculty_workload_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `faculty_workload_summary` AS SELECT 
 1 AS `faculty_id`,
 1 AS `faculty_name`,
 1 AS `department`,
 1 AS `designation`,
 1 AS `max_workload`,
 1 AS `academic_year`,
 1 AS `total_workload`,
 1 AS `total_allocations`,
 1 AS `remaining_capacity`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `workload_allocations`
--

DROP TABLE IF EXISTS `workload_allocations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `workload_allocations` (
  `allocation_id` int NOT NULL AUTO_INCREMENT,
  `faculty_id` int NOT NULL,
  `course_id` int DEFAULT NULL,
  `committee_id` int DEFAULT NULL,
  `workload_hours` decimal(5,2) NOT NULL,
  `academic_year` varchar(10) NOT NULL,
  `status` varchar(20) DEFAULT 'Draft',
  PRIMARY KEY (`allocation_id`),
  KEY `fk_allocation_faculty` (`faculty_id`),
  KEY `fk_allocation_course` (`course_id`),
  KEY `fk_allocation_committee` (`committee_id`),
  CONSTRAINT `fk_allocation_committee` FOREIGN KEY (`committee_id`) REFERENCES `committees` (`committee_id`),
  CONSTRAINT `fk_allocation_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`course_id`),
  CONSTRAINT `fk_allocation_faculty` FOREIGN KEY (`faculty_id`) REFERENCES `faculty` (`faculty_id`),
  CONSTRAINT `chk_allocation_type` CHECK ((((`course_id` is not null) and (`committee_id` is null)) or ((`course_id` is null) and (`committee_id` is not null)))),
  CONSTRAINT `workload_allocations_chk_1` CHECK ((`workload_hours` > 0)),
  CONSTRAINT `workload_allocations_chk_3` CHECK ((`status` in (_utf8mb4'Draft',_utf8mb4'Published')))
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `workload_allocations`
--

LOCK TABLES `workload_allocations` WRITE;
/*!40000 ALTER TABLE `workload_allocations` DISABLE KEYS */;
INSERT INTO `workload_allocations` VALUES (1,1,1,NULL,8.00,'2026-27','Published'),(2,1,2,NULL,6.00,'2026-27','Published'),(3,1,NULL,1,4.00,'2026-27','Published'),(4,2,1,NULL,10.00,'2026-27','Published'),(5,2,2,NULL,5.00,'2026-27','Published'),(6,3,3,NULL,8.00,'2026-27','Published'),(7,3,NULL,3,4.00,'2026-27','Published'),(8,4,4,NULL,9.00,'2026-27','Published'),(11,4,1,NULL,3.00,'2026-27','Published'),(12,13,2,NULL,5.00,'2026-27','Published');
/*!40000 ALTER TABLE `workload_allocations` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `check_workload_before_insert` BEFORE INSERT ON `workload_allocations` FOR EACH ROW BEGIN
    DECLARE current_total DECIMAL(8,2);
    DECLARE maximum_hours DECIMAL(8,2);

    SELECT max_workload
    INTO maximum_hours
    FROM Faculty
    WHERE faculty_id = NEW.faculty_id
    FOR UPDATE;

    SELECT COALESCE(SUM(workload_hours), 0)
    INTO current_total
    FROM Workload_Allocations
    WHERE faculty_id = NEW.faculty_id
      AND academic_year = NEW.academic_year;

    IF current_total + NEW.workload_hours > maximum_hours THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Error: Faculty workload limit exceeded!';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `audit_allocation_insert` AFTER INSERT ON `workload_allocations` FOR EACH ROW BEGIN
    INSERT INTO Audit_Logs
    (allocation_id, action_type, old_hours, new_hours)
    VALUES
    (NEW.allocation_id, 'INSERT',
     NULL, NEW.workload_hours);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `check_workload_before_update` BEFORE UPDATE ON `workload_allocations` FOR EACH ROW BEGIN
    DECLARE current_total DECIMAL(8,2);
    DECLARE maximum_hours DECIMAL(8,2);

    SELECT max_workload
    INTO maximum_hours
    FROM Faculty
    WHERE faculty_id = NEW.faculty_id
    FOR UPDATE;

    SELECT COALESCE(SUM(workload_hours), 0)
    INTO current_total
    FROM Workload_Allocations
    WHERE faculty_id = NEW.faculty_id
      AND academic_year = NEW.academic_year
      AND allocation_id <> OLD.allocation_id;

    IF current_total + NEW.workload_hours > maximum_hours THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Error: Updated workload exceeds faculty limit!';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `audit_allocation_update` AFTER UPDATE ON `workload_allocations` FOR EACH ROW BEGIN
    INSERT INTO Audit_Logs
    (allocation_id, action_type, old_hours, new_hours)
    VALUES
    (NEW.allocation_id, 'UPDATE',
     OLD.workload_hours, NEW.workload_hours);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `audit_allocation_delete` AFTER DELETE ON `workload_allocations` FOR EACH ROW BEGIN
    INSERT INTO Audit_Logs
    (allocation_id, action_type, old_hours, new_hours)
    VALUES
    (OLD.allocation_id, 'DELETE',
     OLD.workload_hours, NULL);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Dumping events for database 'academic_workload_db'
--

--
-- Dumping routines for database 'academic_workload_db'
--
/*!50003 DROP PROCEDURE IF EXISTS `publish_workload` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `publish_workload`(
    IN p_academic_year VARCHAR(10)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE Workload_Allocations
    SET status = 'Published'
    WHERE academic_year = p_academic_year
      AND status = 'Draft';

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `department_workload_analytics`
--

/*!50001 DROP VIEW IF EXISTS `department_workload_analytics`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `department_workload_analytics` AS select `faculty_workload_summary`.`department` AS `department`,`faculty_workload_summary`.`academic_year` AS `academic_year`,count(`faculty_workload_summary`.`faculty_id`) AS `faculty_count`,avg(`faculty_workload_summary`.`total_workload`) AS `avg_workload`,std(`faculty_workload_summary`.`total_workload`) AS `workload_stddev`,max(`faculty_workload_summary`.`total_workload`) AS `highest_workload`,min(`faculty_workload_summary`.`total_workload`) AS `lowest_workload` from `faculty_workload_summary` where (`faculty_workload_summary`.`academic_year` is not null) group by `faculty_workload_summary`.`department`,`faculty_workload_summary`.`academic_year` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `faculty_workload_ranking`
--

/*!50001 DROP VIEW IF EXISTS `faculty_workload_ranking`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `faculty_workload_ranking` AS select `faculty_workload_summary`.`faculty_id` AS `faculty_id`,`faculty_workload_summary`.`faculty_name` AS `faculty_name`,`faculty_workload_summary`.`department` AS `department`,`faculty_workload_summary`.`academic_year` AS `academic_year`,`faculty_workload_summary`.`total_workload` AS `total_workload`,dense_rank() OVER (PARTITION BY `faculty_workload_summary`.`department`,`faculty_workload_summary`.`academic_year` ORDER BY `faculty_workload_summary`.`total_workload` desc )  AS `workload_rank` from `faculty_workload_summary` where (`faculty_workload_summary`.`academic_year` is not null) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `faculty_workload_summary`
--

/*!50001 DROP VIEW IF EXISTS `faculty_workload_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `faculty_workload_summary` AS select `f`.`faculty_id` AS `faculty_id`,`f`.`faculty_name` AS `faculty_name`,`f`.`department` AS `department`,`f`.`designation` AS `designation`,`f`.`max_workload` AS `max_workload`,`wa`.`academic_year` AS `academic_year`,coalesce(sum(`wa`.`workload_hours`),0) AS `total_workload`,count(`wa`.`allocation_id`) AS `total_allocations`,(`f`.`max_workload` - coalesce(sum(`wa`.`workload_hours`),0)) AS `remaining_capacity` from (`faculty` `f` left join `workload_allocations` `wa` on((`f`.`faculty_id` = `wa`.`faculty_id`))) group by `f`.`faculty_id`,`f`.`faculty_name`,`f`.`department`,`f`.`designation`,`f`.`max_workload`,`wa`.`academic_year` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-06  9:15:52



