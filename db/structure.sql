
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
DROP TABLE IF EXISTS `accusation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accusation` (
  `accusation_code` varchar(100) NOT NULL,
  `description` text NOT NULL CHECK (char_length(`description`) >= 2),
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`accusation_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ar_internal_metadata`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ar_internal_metadata` (
  `key` varchar(255) NOT NULL,
  `value` varchar(255) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `caseAccusation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `caseAccusation` (
  `case_id` bigint(20) unsigned NOT NULL,
  `accusation_code` varchar(100) NOT NULL,
  `evidence` text DEFAULT 'UNKNOWN',
  PRIMARY KEY (`case_id`,`accusation_code`),
  KEY `idx_caseAccusation_code` (`accusation_code`),
  CONSTRAINT `fk_caseAccusation_accusation` FOREIGN KEY (`accusation_code`) REFERENCES `accusation` (`accusation_code`) ON UPDATE CASCADE,
  CONSTRAINT `fk_caseAccusation_case` FOREIGN KEY (`case_id`) REFERENCES `courtCase` (`case_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `caseCitation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `caseCitation` (
  `case_id` bigint(20) unsigned NOT NULL,
  `citation_code` varchar(100) NOT NULL,
  `notes` text NOT NULL DEFAULT 'UNKNOWN',
  PRIMARY KEY (`case_id`,`citation_code`),
  KEY `idx_caseCitation_code` (`citation_code`),
  CONSTRAINT `fk_caseCitation_case` FOREIGN KEY (`case_id`) REFERENCES `courtCase` (`case_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_caseCitation_citation` FOREIGN KEY (`citation_code`) REFERENCES `citation` (`citation_code`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `case_defendants`;
/*!50001 DROP VIEW IF EXISTS `case_defendants`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `case_defendants` AS SELECT 
 1 AS `case_id`,
 1 AS `case_created_date`,
 1 AS `accusation_code`,
 1 AS `description`,
 1 AS `person_id`,
 1 AS `defendant_name`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `case_defendants_agg`;
/*!50001 DROP VIEW IF EXISTS `case_defendants_agg`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `case_defendants_agg` AS SELECT 
 1 AS `case_id`,
 1 AS `case_created_date`,
 1 AS `description`,
 1 AS `defendants`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `case_full_summary`;
/*!50001 DROP VIEW IF EXISTS `case_full_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `case_full_summary` AS SELECT 
 1 AS `case_id`,
 1 AS `case_created_date`,
 1 AS `court_fees`,
 1 AS `court_name`,
 1 AS `description`,
 1 AS `evidence`,
 1 AS `defendants`,
 1 AS `verdict_name`,
 1 AS `punishment_description`,
 1 AS `fine_amount`,
 1 AS `paid_to_complainant`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `case_summary`;
/*!50001 DROP VIEW IF EXISTS `case_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `case_summary` AS SELECT 
 1 AS `case_id`,
 1 AS `description`,
 1 AS `verdict_name`,
 1 AS `punishment_description`,
 1 AS `fine_amount`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `citation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `citation` (
  `citation_code` varchar(100) NOT NULL,
  `description` text DEFAULT 'UNKNOWN' CHECK (char_length(`description`) >= 2),
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`citation_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `court`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `court` (
  `court_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `court_code` varchar(100) DEFAULT NULL,
  `name` varchar(255) NOT NULL DEFAULT 'UNKNOWN' CHECK (char_length(trim(`name`)) > 0),
  `city` varchar(100) NOT NULL DEFAULT 'UNKNOWN',
  `state` varchar(50) NOT NULL DEFAULT 'UNKNOWN' CHECK (`state` = 'UNKNOWN' or char_length(`state`) = 2),
  `county` varchar(100) DEFAULT 'UNKNOWN',
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`court_id`),
  UNIQUE KEY `uk_court_name_location` (`name`,`city`,`county`,`state`),
  UNIQUE KEY `uk_court_code` (`court_code`),
  KEY `idx_court_location` (`state`,`county`,`city`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `courtCase`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `courtCase` (
  `case_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `temp_case_id` varchar(100) DEFAULT NULL,
  `case_created_date` date DEFAULT NULL,
  `case_updated_date` date DEFAULT NULL,
  `court_fees` decimal(10,2) DEFAULT 0.00 CHECK (`court_fees` >= 0),
  `court_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`case_id`),
  KEY `idx_case_court` (`court_id`,`case_created_date`),
  KEY `idx_case_creation_dates` (`case_created_date`),
  CONSTRAINT `fk_court_case_court` FOREIGN KEY (`court_id`) REFERENCES `court` (`court_id`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1214 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`berwi002_yasha`@`%`*/ /*!50003 TRIGGER trg_validate_case_dates
BEFORE INSERT ON courtCase
FOR EACH ROW
BEGIN
    -- Ensure created date is not in the future (only if provided)
    IF NEW.case_created_date IS NOT NULL
       AND NEW.case_created_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Case creation date cannot be in the future';
    END IF;
    
    -- Ensure updated date is not before created date (only if both provided)
    IF NEW.case_created_date IS NOT NULL
       AND NEW.case_updated_date IS NOT NULL
       AND NEW.case_updated_date < NEW.case_created_date THEN
        SET NEW.case_updated_date = NEW.case_created_date;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `judgement`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `judgement` (
  `case_id` bigint(20) unsigned NOT NULL,
  `verdict_by` varchar(255) NOT NULL DEFAULT 'UNKNOWN' CHECK (char_length(trim(`verdict_by`)) > 0),
  `judgement_date` date DEFAULT NULL,
  `is_final` tinyint(1) DEFAULT 0,
  `verdict_code` varchar(50) NOT NULL,
  `punishment_code` varchar(50) NOT NULL,
  `fine_amount` decimal(10,2) DEFAULT 0.00 CHECK (`fine_amount` >= 0),
  `bond_paid` decimal(10,2) DEFAULT 0.00 CHECK (`bond_paid` >= 0),
  `paid_to_complainant` decimal(10,2) DEFAULT 0.00 CHECK (`paid_to_complainant` >= 0),
  `Temp Case` int(11) DEFAULT NULL,
  PRIMARY KEY (`case_id`),
  KEY `idx_judgement_verdict` (`verdict_code`,`judgement_date`),
  KEY `idx_judgement_punishment` (`punishment_code`),
  KEY `idx_judgement_final` (`is_final`,`judgement_date`),
  CONSTRAINT `fk_judgement_courtCase` FOREIGN KEY (`case_id`) REFERENCES `courtCase` (`case_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_judgement_punishment` FOREIGN KEY (`punishment_code`) REFERENCES `punishment` (`punishment_code`) ON UPDATE CASCADE,
  CONSTRAINT `fk_judgement_verdict` FOREIGN KEY (`verdict_code`) REFERENCES `verdict` (`verdict_code`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`berwi002_yasha`@`%`*/ /*!50003 TRIGGER trg_judgement_date_validation
BEFORE INSERT ON judgement
FOR EACH ROW
BEGIN
    IF NEW.judgement_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Judgement date cannot be in the future';
    END IF;
    
    -- Validate that judgement date is not before case creation
    IF EXISTS (SELECT 1 FROM courtCase 
               WHERE case_id = NEW.case_id 
               AND case_created_date > NEW.judgement_date) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Judgement date cannot be before case creation date';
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`berwi002_yasha`@`%`*/ /*!50003 TRIGGER trg_judgement_after_insert
AFTER INSERT ON judgement
FOR EACH ROW
BEGIN
  IF NEW.judgement_date IS NOT NULL THEN
    UPDATE courtCase
    SET case_updated_date = NEW.judgement_date
    WHERE case_id = NEW.case_id;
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`berwi002_yasha`@`%`*/ /*!50003 TRIGGER trg_judgement_after_update
AFTER UPDATE ON judgement
FOR EACH ROW
BEGIN
  IF NEW.judgement_date IS NOT NULL
     AND (OLD.judgement_date IS NULL OR NEW.judgement_date <> OLD.judgement_date) THEN
    UPDATE courtCase
    SET case_updated_date = NEW.judgement_date
    WHERE case_id = NEW.case_id;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `participation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `participation` (
  `case_id` bigint(20) unsigned NOT NULL,
  `person_id` bigint(20) unsigned NOT NULL,
  `participant_type` varchar(100) NOT NULL DEFAULT 'UNKNOWN' CHECK (`participant_type` in ('defendant','complainant','witness','attorney','judge','jury','clerk','UNKNOWN')),
  `proxy` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`case_id`,`person_id`),
  KEY `idx_participation_person` (`person_id`,`participant_type`),
  KEY `idx_participation_type` (`participant_type`,`case_id`),
  CONSTRAINT `fk_participation_case` FOREIGN KEY (`case_id`) REFERENCES `courtCase` (`case_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_participation_person` FOREIGN KEY (`person_id`) REFERENCES `person` (`person_id`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `person`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `person` (
  `person_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `temp_person_id` varchar(100) DEFAULT NULL,
  `first_name` varchar(100) NOT NULL DEFAULT 'UNKNOWN' CHECK (char_length(trim(`first_name`)) > 0),
  `middle_name` varchar(100) DEFAULT 'UNKNOWN',
  `last_name` varchar(100) NOT NULL DEFAULT 'UNKNOWN' CHECK (char_length(trim(`last_name`)) > 0),
  `suffix` varchar(5) DEFAULT 'NA',
  `title` varchar(50) DEFAULT 'NA',
  `alias` varchar(100) DEFAULT 'NA',
  `original_text` varchar(200) DEFAULT NULL,
  `age` int(11) DEFAULT NULL CHECK (`age` is null or `age` >= 0 and `age` <= 150),
  `date_of_birth` date DEFAULT NULL,
  `street` varchar(255) DEFAULT 'UNKNOWN',
  `unit` varchar(50) DEFAULT 'UNKNOWN',
  `city` varchar(100) DEFAULT 'UNKNOWN',
  `county` varchar(100) DEFAULT 'UNKNOWN',
  `state` varchar(50) DEFAULT 'UNKNOWN' CHECK (`state` = 'UNKNOWN' or char_length(`state`) = 2),
  `zip` varchar(20) DEFAULT 'UNKNOWN' CHECK (`zip` = 'UNKNOWN' or `zip` regexp '^[0-9]{5}(-[0-9]{4})?$'),
  `deceased` tinyint(1) DEFAULT 1,
  `date_of_death` date DEFAULT NULL CHECK (`date_of_death` is null or `date_of_death` >= `date_of_birth`),
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`person_id`),
  KEY `idx_person_name` (`last_name`,`first_name`),
  KEY `idx_person_dob` (`date_of_birth`),
  KEY `idx_person_location` (`state`,`county`,`city`)
) ENGINE=InnoDB AUTO_INCREMENT=1215 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`berwi002_yasha`@`%`*/ /*!50003 TRIGGER trg_person_dob_insert
BEFORE INSERT ON person
FOR EACH ROW
BEGIN
    IF NEW.date_of_birth IS NOT NULL
       AND NEW.date_of_birth > CURRENT_DATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'date_of_birth cannot be in the future';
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`berwi002_yasha`@`%`*/ /*!50003 TRIGGER trg_person_deceased_validation
BEFORE INSERT ON person
FOR EACH ROW
BEGIN
    -- If death date exists, set deceased flag
    IF NEW.date_of_death IS NOT NULL AND NEW.deceased = FALSE THEN
        SET NEW.deceased = TRUE;
    END IF;
    
    -- Auto-calculate age if DOB provided but age is NULL
    IF NEW.date_of_birth IS NOT NULL AND NEW.age IS NULL THEN
        SET NEW.age = TIMESTAMPDIFF(YEAR, NEW.date_of_birth, CURDATE());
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`berwi002_yasha`@`%`*/ /*!50003 TRIGGER trg_person_dob_update
BEFORE UPDATE ON person
FOR EACH ROW
BEGIN
    IF NEW.date_of_birth IS NOT NULL
       AND NEW.date_of_birth > CURRENT_DATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'date_of_birth cannot be in the future';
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`berwi002_yasha`@`%`*/ /*!50003 TRIGGER trg_person_deceased_update
BEFORE UPDATE ON person
FOR EACH ROW
BEGIN
    -- If death date exists, set deceased flag
    IF NEW.date_of_death IS NOT NULL AND NEW.deceased = FALSE THEN
        SET NEW.deceased = TRUE;
    END IF;
    
    -- Update age if DOB changed
    IF NEW.date_of_birth != OLD.date_of_birth AND NEW.date_of_birth IS NOT NULL THEN
        SET NEW.age = TIMESTAMPDIFF(YEAR, NEW.date_of_birth, CURDATE());
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `punishment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `punishment` (
  `punishment_code` varchar(50) NOT NULL,
  `description` text NOT NULL CHECK (char_length(`description`) >= 2),
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`punishment_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `relationship`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `relationship` (
  `related_id` bigint(20) unsigned NOT NULL,
  `related_to` bigint(20) unsigned NOT NULL,
  `relation` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`related_id`,`related_to`),
  KEY `idx_relationship_lookup` (`related_id`),
  KEY `idx_relationship_reverse` (`related_to`),
  CONSTRAINT `fk_relationship_related_id` FOREIGN KEY (`related_id`) REFERENCES `person` (`person_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_relationship_related_to` FOREIGN KEY (`related_to`) REFERENCES `person` (`person_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`berwi002_yasha`@`%`*/ /*!50003 TRIGGER trg_relationship_insert_people_different
BEFORE INSERT ON relationship
FOR EACH ROW
BEGIN
    IF NEW.related_id = NEW.related_to THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'related_id and related_to must be different persons';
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`berwi002_yasha`@`%`*/ /*!50003 TRIGGER trg_relationship_update_people_different
BEFORE UPDATE ON relationship
FOR EACH ROW
BEGIN
    IF NEW.related_id = NEW.related_to THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'related_id and related_to must be different persons';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `schema_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `schema_migrations` (
  `version` varchar(255) NOT NULL,
  PRIMARY KEY (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `email` varchar(255) NOT NULL DEFAULT '',
  `encrypted_password` varchar(255) NOT NULL DEFAULT '',
  `reset_password_token` varchar(255) DEFAULT NULL,
  `reset_password_sent_at` datetime(6) DEFAULT NULL,
  `remember_created_at` datetime(6) DEFAULT NULL,
  `sign_in_count` int(11) NOT NULL DEFAULT 0,
  `current_sign_in_at` datetime(6) DEFAULT NULL,
  `last_sign_in_at` datetime(6) DEFAULT NULL,
  `current_sign_in_ip` varchar(255) DEFAULT NULL,
  `last_sign_in_ip` varchar(255) DEFAULT NULL,
  `provider` varchar(255) DEFAULT NULL,
  `uid` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `avatar_url` varchar(255) DEFAULT NULL,
  `admin` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_users_on_email` (`email`),
  UNIQUE KEY `index_users_on_reset_password_token` (`reset_password_token`),
  UNIQUE KEY `index_users_on_provider_and_uid` (`provider`,`uid`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `verdict`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `verdict` (
  `verdict_code` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL DEFAULT 'UNKNOWN' CHECK (char_length(trim(`name`)) > 0),
  `category` varchar(100) DEFAULT 'UNKNOWN',
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`verdict_code`),
  KEY `idx_verdict_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
--
-- WARNING: can't read the INFORMATION_SCHEMA.libraries table. It's most probably an old server 11.4.7-MariaDB-deb12.
--
--
-- WARNING: can't read the INFORMATION_SCHEMA.libraries table. It's most probably an old server 11.4.7-MariaDB-deb12.
--
/*!50003 DROP FUNCTION IF EXISTS `fn_CalculateTotalCourtFees` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`berwi002_yasha`@`%` FUNCTION `fn_CalculateTotalCourtFees`(p_person_id BIGINT UNSIGNED) RETURNS decimal(10,2)
    READS SQL DATA
    DETERMINISTIC
    COMMENT 'Calculates total court fees across all cases where person is defendant'
BEGIN
    DECLARE total_fees DECIMAL(10,2);
    
    SELECT IFNULL(SUM(cc.court_fees), 0.00) INTO total_fees
    FROM courtCase cc
    INNER JOIN participation p ON cc.case_id = p.case_id
    WHERE p.person_id = p_person_id 
      AND p.participant_type = 'defendant';
    
    RETURN total_fees;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
--
-- WARNING: can't read the INFORMATION_SCHEMA.libraries table. It's most probably an old server 11.4.7-MariaDB-deb12.
--
/*!50003 DROP FUNCTION IF EXISTS `fn_GetPersonAge` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`berwi002_yasha`@`%` FUNCTION `fn_GetPersonAge`(p_date_of_birth DATE) RETURNS int(11)
    DETERMINISTIC
    COMMENT 'Calculates current age from date of birth'
BEGIN
    IF p_date_of_birth IS NULL THEN
        RETURN NULL;
    END IF;
    
    RETURN TIMESTAMPDIFF(YEAR, p_date_of_birth, CURDATE());
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
--
-- WARNING: can't read the INFORMATION_SCHEMA.libraries table. It's most probably an old server 11.4.7-MariaDB-deb12.
--
/*!50003 DROP FUNCTION IF EXISTS `fn_GetPersonCaseCount` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`berwi002_yasha`@`%` FUNCTION `fn_GetPersonCaseCount`(p_person_id BIGINT UNSIGNED,
    p_role VARCHAR(100)
) RETURNS int(11)
    READS SQL DATA
    DETERMINISTIC
    COMMENT 'Returns the number of cases a person has participated in, optionally filtered by role'
BEGIN
    DECLARE case_count INT;
    
    IF p_role IS NULL THEN
        SELECT COUNT(*) INTO case_count
        FROM participation
        WHERE person_id = p_person_id;
    ELSE
        SELECT COUNT(*) INTO case_count
        FROM participation
        WHERE person_id = p_person_id AND participant_type = p_role;
    END IF;
    
    RETURN IFNULL(case_count, 0);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
--
-- WARNING: can't read the INFORMATION_SCHEMA.libraries table. It's most probably an old server 11.4.7-MariaDB-deb12.
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_AddParticipation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`berwi002_yasha`@`%` PROCEDURE `sp_AddParticipation`(
    IN p_case_id BIGINT UNSIGNED,
    IN p_person_id BIGINT UNSIGNED,
    IN p_type VARCHAR(100),
    IN p_proxy BOOLEAN
)
    COMMENT 'Adds a participant to a case with comprehensive validation'
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Error: Could not add participation. Transaction rolled back.' AS error_message;
    END;
    
    START TRANSACTION;
    
    -- Validate case exists
    IF NOT EXISTS (SELECT 1 FROM courtCase WHERE case_id = p_case_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Case ID does not exist';
    END IF;
    
    -- Validate person exists
    IF NOT EXISTS (SELECT 1 FROM person WHERE person_id = p_person_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Person ID does not exist';
    END IF;
    
    -- Check if participation already exists
    IF EXISTS (SELECT 1 FROM participation 
               WHERE case_id = p_case_id AND person_id = p_person_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This person is already a participant in this case';
    END IF;
    
    -- Insert participation
    INSERT INTO participation (case_id, person_id, participant_type, proxy)
    VALUES (p_case_id, p_person_id, p_type, p_proxy);
    
    COMMIT;
    SELECT 'Success: Participation added' AS success_message,
           p_case_id AS case_id,
           p_person_id AS person_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
--
-- WARNING: can't read the INFORMATION_SCHEMA.libraries table. It's most probably an old server 11.4.7-MariaDB-deb12.
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_CreateCase` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`berwi002_yasha`@`%` PROCEDURE `sp_CreateCase`(
    IN p_court_id          BIGINT UNSIGNED,
    IN p_court_fees        DECIMAL(10,2),
    IN p_case_created_date DATE,
    IN p_case_updated_date DATE,
    OUT p_new_case_id      BIGINT UNSIGNED
)
    COMMENT 'Creates a new court case and returns the case ID'
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_new_case_id = NULL;
        SELECT 'Error: Could not create case. Transaction rolled back.' AS error_message;
    END;
    
    START TRANSACTION;
    
    -- Validate court exists
    IF NOT EXISTS (SELECT 1 FROM court WHERE court_id = p_court_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Court ID does not exist';
    END IF;
    
    -- Validate court fees
    IF p_court_fees < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Court fees cannot be negative';
    END IF;

    -- Validate dates only if both are non-NULL
    IF p_case_created_date IS NOT NULL
       AND p_case_updated_date IS NOT NULL
       AND p_case_updated_date < p_case_created_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'case_updated_date cannot be earlier than case_created_date';
    END IF;
    
    -- Insert new case (dates can be NULL)
    INSERT INTO courtCase (
        court_id,
        court_fees,
        case_created_date,
        case_updated_date
    )
    VALUES (
        p_court_id,
        IFNULL(p_court_fees, 0.00),
        p_case_created_date,
        p_case_updated_date
    );
    
    SET p_new_case_id = LAST_INSERT_ID();
    
    COMMIT;
    SELECT 'Success: Case created' AS success_message,
           p_new_case_id AS case_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
--
-- WARNING: can't read the INFORMATION_SCHEMA.libraries table. It's most probably an old server 11.4.7-MariaDB-deb12.
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_GetCaseDetails` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`berwi002_yasha`@`%` PROCEDURE `sp_GetCaseDetails`(IN p_case_id BIGINT UNSIGNED)
    COMMENT 'Retrieves comprehensive case information including all related entities'
BEGIN
    -- Error handling
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT CONCAT('Error retrieving case details for case_id: ', p_case_id) AS error_message;
    END;
    
    -- Validate case exists
    IF NOT EXISTS (SELECT 1 FROM courtCase WHERE case_id = p_case_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Case ID does not exist';
    END IF;
    
    -- Result set 1: Main case info with court
    SELECT 
        cc.case_id,
        cc.case_created_date,
        cc.case_updated_date,
        cc.court_fees,
        c.court_id,
        c.name AS court_name,
        c.city AS court_city,
        c.state AS court_state,
        c.county AS court_county
    FROM courtCase cc
    INNER JOIN court c ON cc.court_id = c.court_id
    WHERE cc.case_id = p_case_id;
    
    -- Result set 2: All participants
    SELECT 
        p.person_id,
        CONCAT_WS(' ', p.first_name, p.middle_name, p.last_name, p.suffix) AS full_name,
        pa.participant_type,
        pa.proxy,
        p.city,
        p.state
    FROM participation pa
    INNER JOIN person p ON pa.person_id = p.person_id
    WHERE pa.case_id = p_case_id
    ORDER BY pa.participant_type, p.last_name;
    
    -- Result set 3: All accusations
    SELECT 
        a.accusation_code,
        a.description AS accusation_description,
        ca.evidence
    FROM caseAccusation ca
    INNER JOIN accusation a ON ca.accusation_code = a.accusation_code
    WHERE ca.case_id = p_case_id;
    
    -- Result set 4: All citations
    SELECT 
        ci.citation_code,
        ci.description AS citation_description,
        cc.notes
    FROM caseCitation cc
    INNER JOIN citation ci ON cc.citation_code = ci.citation_code
    WHERE cc.case_id = p_case_id;
    
    -- Result set 5: Judgement if exists
    SELECT
	    j.case_id,
	    j.verdict_by,
	    j.judgement_date,
	    j.is_final,
	    j.verdict_code,
	    j.punishment_code,
	    j.fine_amount,
	    j.bond_paid,
	    j.paid_to_complainant,
	    v.name       AS verdict_name,
	    v.category   AS verdict_category,
	    p.description AS punishment_description
	FROM judgement j
	LEFT JOIN verdict    v ON j.verdict_code    = v.verdict_code
	LEFT JOIN punishment p ON j.punishment_code = p.punishment_code
	WHERE j.case_id = p_case_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
--
-- WARNING: can't read the INFORMATION_SCHEMA.libraries table. It's most probably an old server 11.4.7-MariaDB-deb12.
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_GetPersonHistory` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`berwi002_yasha`@`%` PROCEDURE `sp_GetPersonHistory`(IN p_person_id BIGINT UNSIGNED)
    COMMENT 'Retrieves complete case history for a person across all roles'
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT CONCAT('Error retrieving history for person_id: ', p_person_id) AS error_message;
    END;
    
    -- Validate person exists
    IF NOT EXISTS (SELECT 1 FROM person WHERE person_id = p_person_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Person ID does not exist';
    END IF;
    
    -- Return all cases with details
    SELECT 
        cc.case_id,
        cc.case_created_date,
        cc.case_updated_date,
        co.name AS court_name,
        co.city AS court_city,
        co.state AS court_state,
        pa.participant_type,
        pa.proxy,
        j.judgement_date,
        v.name AS verdict_name,
        v.category AS verdict_category
    FROM participation pa
    INNER JOIN courtCase cc ON pa.case_id = cc.case_id
    INNER JOIN court co ON cc.court_id = co.court_id
    LEFT JOIN judgement j ON cc.case_id = j.case_id
    LEFT JOIN verdict v ON j.verdict_code = v.verdict_code
    WHERE pa.person_id = p_person_id
    ORDER BY cc.case_created_date DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50001 DROP VIEW IF EXISTS `case_defendants`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`berwi002_yasha`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `case_defendants` AS select `cc`.`case_id` AS `case_id`,`cc`.`case_created_date` AS `case_created_date`,`ca`.`accusation_code` AS `accusation_code`,`a`.`description` AS `description`,`p`.`person_id` AS `person_id`,concat(`p`.`first_name`,' ',`p`.`last_name`) AS `defendant_name` from ((((`courtCase` `cc` join `caseAccusation` `ca` on(`cc`.`case_id` = `ca`.`case_id`)) join `accusation` `a` on(`a`.`accusation_code` = `ca`.`accusation_code`)) join `participation` `pa` on(`cc`.`case_id` = `pa`.`case_id`)) join `person` `p` on(`pa`.`person_id` = `p`.`person_id`)) where `pa`.`participant_type` = 'DEFENDANT' */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `case_defendants_agg`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`berwi002_yasha`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `case_defendants_agg` AS select `cc`.`case_id` AS `case_id`,`cc`.`case_created_date` AS `case_created_date`,`a`.`description` AS `description`,group_concat(distinct concat(`p`.`first_name`,' ',`p`.`last_name`) order by `p`.`last_name` ASC,`p`.`first_name` ASC separator ', ') AS `defendants` from ((((`courtCase` `cc` join `caseAccusation` `ca` on(`ca`.`case_id` = `cc`.`case_id`)) join `accusation` `a` on(`ca`.`accusation_code` = `a`.`accusation_code`)) join `participation` `pa` on(`pa`.`case_id` = `cc`.`case_id`)) join `person` `p` on(`p`.`person_id` = `pa`.`person_id`)) where `pa`.`participant_type` = 'DEFENDANT' group by `cc`.`case_id`,`cc`.`case_created_date`,`a`.`description` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `case_full_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`berwi002_yasha`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `case_full_summary` AS select `cc`.`case_id` AS `case_id`,`cc`.`case_created_date` AS `case_created_date`,`cc`.`court_fees` AS `court_fees`,`c`.`name` AS `court_name`,`a`.`description` AS `description`,`ca`.`evidence` AS `evidence`,`cda`.`defendants` AS `defendants`,`v`.`name` AS `verdict_name`,`p`.`description` AS `punishment_description`,`j`.`fine_amount` AS `fine_amount`,`j`.`paid_to_complainant` AS `paid_to_complainant` from (((((((`courtCase` `cc` join `court` `c` on(`cc`.`court_id` = `c`.`court_id`)) join `caseAccusation` `ca` on(`ca`.`case_id` = `cc`.`case_id`)) join `accusation` `a` on(`ca`.`accusation_code` = `a`.`accusation_code`)) left join `case_defendants_agg` `cda` on(`cda`.`case_id` = `cc`.`case_id` and `cda`.`description` = `a`.`description`)) left join `judgement` `j` on(`j`.`case_id` = `cc`.`case_id`)) left join `verdict` `v` on(`j`.`verdict_code` = `v`.`verdict_code`)) left join `punishment` `p` on(`j`.`punishment_code` = `p`.`punishment_code`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `case_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`berwi002_yasha`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `case_summary` AS select `cc`.`case_id` AS `case_id`,`a`.`description` AS `description`,`v`.`name` AS `verdict_name`,`p`.`description` AS `punishment_description`,`j`.`fine_amount` AS `fine_amount` from (((((`courtCase` `cc` left join `judgement` `j` on(`cc`.`case_id` = `j`.`case_id`)) left join `verdict` `v` on(`j`.`verdict_code` = `v`.`verdict_code`)) left join `punishment` `p` on(`j`.`punishment_code` = `p`.`punishment_code`)) left join `caseAccusation` `ca` on(`cc`.`case_id` = `ca`.`case_id`)) join `accusation` `a` on(`ca`.`accusation_code` = `a`.`accusation_code`)) */;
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

INSERT INTO `schema_migrations` (version) VALUES
('20251209035842'),
('20251209023542'),
('20251209015347'),
('20251209011312'),
('20251209005104'),
('20251202233923');

