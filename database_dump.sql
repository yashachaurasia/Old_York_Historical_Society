-- =====================================================================
-- COMPLETE COURT SYSTEM DATABASE SCHEMA
-- Normalized to 3NF with comprehensive constraints, indexes, and modularity
-- =====================================================================

-- Drop existing objects if they exist (for clean reinstall)
DROP TRIGGER IF EXISTS trg_person_dob_insert;
DROP TRIGGER IF EXISTS trg_person_dob_update;
DROP TRIGGER IF EXISTS trg_relationship_insert_people_different;
DROP TRIGGER IF EXISTS trg_relationship_update_people_different;
DROP TRIGGER IF EXISTS trg_person_deceased_validation;
DROP TRIGGER IF EXISTS trg_person_deceased_update;
DROP TRIGGER IF EXISTS trg_judgement_date_validation;
DROP TRIGGER IF EXISTS trg_judgement_after_insert;
DROP TRIGGER IF EXISTS trg_judgement_after_update;
DROP TRIGGER IF EXISTS trg_validate_case_dates;
DROP PROCEDURE IF EXISTS sp_GetCaseDetails;
DROP PROCEDURE IF EXISTS sp_AddParticipation;
DROP PROCEDURE IF EXISTS sp_CreateCase;
DROP PROCEDURE IF EXISTS sp_GetPersonHistory;
DROP FUNCTION IF EXISTS fn_GetPersonCaseCount;
DROP FUNCTION IF EXISTS fn_CalculateTotalCourtFees;
DROP FUNCTION IF EXISTS fn_GetPersonAge;
DROP TABLE IF EXISTS relationship;
DROP TABLE IF EXISTS participation;
DROP TABLE IF EXISTS caseCitation;
DROP TABLE IF EXISTS caseAccusation;
DROP TABLE IF EXISTS judgement;
DROP TABLE IF EXISTS courtCase;
DROP TABLE IF EXISTS verdict;
DROP TABLE IF EXISTS punishment;
DROP TABLE IF EXISTS accusation;
DROP TABLE IF EXISTS citation;
DROP TABLE IF EXISTS court;
DROP TABLE IF EXISTS person;


-- =====================================================================
-- TABLE DEFINITIONS
-- =====================================================================

-- 1. PERSON TABLE
-- Stores information about all individuals involved in court cases
CREATE TABLE person (
    person_id       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    temp_person_id  VARCHAR(100),
    first_name      VARCHAR(100) NOT NULL DEFAULT 'UNKNOWN' CHECK (CHAR_LENGTH(TRIM(first_name)) > 0),
    middle_name     VARCHAR(100) DEFAULT 'UNKNOWN',
    last_name       VARCHAR(100) NOT NULL DEFAULT 'UNKNOWN' CHECK (CHAR_LENGTH(TRIM(last_name)) > 0),
    suffix          VARCHAR(5) DEFAULT 'NA',
    title           VARCHAR(50) DEFAULT 'NA',
    alias           VARCHAR(100) DEFAULT 'NA',
    original_text   VARCHAR(200),
    age             INT CHECK (age is NULL or (age >= 0 AND age <= 150)),
    date_of_birth   DATE,
    street          VARCHAR(255) DEFAULT 'UNKNOWN',
    unit            VARCHAR(50) DEFAULT 'UNKNOWN',
    city            VARCHAR(100) DEFAULT 'UNKNOWN',
    county          VARCHAR(100) DEFAULT 'UNKNOWN',
    state           VARCHAR(50) DEFAULT 'UNKNOWN' CHECK (state = 'UNKNOWN' OR CHAR_LENGTH(state) = 2),
    zip             VARCHAR(20) DEFAULT 'UNKNOWN' CHECK (zip = 'UNKNOWN' OR zip REGEXP '^[0-9]{5}(-[0-9]{4})?$'),
    deceased        BOOLEAN DEFAULT TRUE,
    date_of_death   DATE CHECK (date_of_death IS NULL OR date_of_death >= date_of_birth),
    active          BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (person_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Indexes for person table
-- Justification: Name searches are the most common query in court systems
CREATE INDEX idx_person_name ON person(last_name, first_name);

-- Justification: Date range queries for demographic analysis and age verification
CREATE INDEX idx_person_dob ON person(date_of_birth);

-- Justification: Geographic searches for jurisdiction determination
CREATE INDEX idx_person_location ON person(state, county, city);


-- 2. COURT TABLE
-- Stores court location and identification information
CREATE TABLE court (
    court_id    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    court_code  VARCHAR(100),
    name        VARCHAR(255) NOT NULL DEFAULT 'UNKNOWN' CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    city        VARCHAR(100) NOT NULL DEFAULT 'UNKNOWN',
    state       VARCHAR(50) NOT NULL DEFAULT 'UNKNOWN' CHECK (state = 'UNKNOWN' OR CHAR_LENGTH(state) = 2),
    county      VARCHAR(100) DEFAULT 'UNKNOWN',
    active      BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (court_id),
    UNIQUE KEY uk_court_name_location (name, city, county, state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Justification: Geographic court searches for case assignment and jurisdiction
CREATE INDEX idx_court_location ON court(state, county, city);

-- 3. CITATION TABLE
-- Legal references and precedents
CREATE TABLE citation (
    citation_code   VARCHAR(100) NOT NULL,
    description     TEXT DEFAULT 'UNKNOWN' CHECK (CHAR_LENGTH(description) >= 2),
    active          BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (citation_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. ACCUSATION TABLE
-- Types of charges or accusations
CREATE TABLE accusation (
    accusation_code VARCHAR(100) NOT NULL,
    description     TEXT NOT NULL CHECK (CHAR_LENGTH(description) >= 2),
    active          BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (accusation_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- 5. PUNISHMENT TABLE
-- Types of sentences and penalties
CREATE TABLE punishment (
    punishment_code VARCHAR(50) NOT NULL,
    description     TEXT NOT NULL CHECK (CHAR_LENGTH(description) >= 2),
    active          BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (punishment_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. VERDICT TABLE
-- Possible case outcomes
CREATE TABLE verdict (
    verdict_code VARCHAR(50) NOT NULL,
    name         VARCHAR(100) NOT NULL DEFAULT 'UNKNOWN' CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    category     VARCHAR(100) DEFAULT 'UNKNOWN',
    active 		 BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (verdict_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Justification: Filtering verdicts by category for statistical analysis
CREATE INDEX idx_verdict_category ON verdict(category);


-- 7. COURTCASE TABLE
-- Main case information
CREATE TABLE courtCase (
    case_id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    temp_case_id        VARCHAR(100),
    case_created_date   DATE,
    case_updated_date   DATE,
    court_fees          DECIMAL(10,2) DEFAULT 0.00 CHECK (court_fees >= 0),
    court_id            BIGINT UNSIGNED NULL,
    PRIMARY KEY (case_id),
    CONSTRAINT fk_court_case_court
        FOREIGN KEY (court_id)
        REFERENCES court(court_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Justification: Date range queries for pending/recent/historical case filtering
CREATE INDEX idx_case_creation_dates ON courtCase(case_created_date);

-- Justification: Finding all cases in a specific court for workload analysis
CREATE INDEX idx_case_court ON courtCase(court_id, case_created_date);


-- 8. JUDGEMENT TABLE
-- Case outcomes and verdicts (1:1 with courtCase)
CREATE TABLE judgement (
    case_id         BIGINT UNSIGNED NOT NULL,
    verdict_by      VARCHAR(255) NOT NULL DEFAULT 'UNKNOWN' CHECK (CHAR_LENGTH(TRIM(verdict_by)) > 0),
    judgement_date  DATE,
    is_final        BOOLEAN DEFAULT FALSE,
    verdict_code    VARCHAR(50) NOT NULL,
    punishment_code VARCHAR(50) NOT NULL,
    fine_amount     DECIMAL(10,2) DEFAULT 0.00 CHECK (fine_amount >= 0),
	bond_paid		DECIMAL(10,2) DEFAULT 0.00 CHECK (bond_paid >= 0),
	paid_to_complainant DECIMAL(10,2) DEFAULT 0.00 CHECK (paid_to_complainant >= 0),
    PRIMARY KEY (case_id),
    CONSTRAINT fk_judgement_courtCase
        FOREIGN KEY (case_id)
        REFERENCES courtCase(case_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_judgement_verdict
        FOREIGN KEY (verdict_code)
        REFERENCES verdict(verdict_code)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_judgement_punishment
        FOREIGN KEY (punishment_code)
        REFERENCES punishment(punishment_code)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Justification: Analyzing verdict patterns and outcomes over time
CREATE INDEX idx_judgement_verdict ON judgement(verdict_code, judgement_date);

-- Justification: Finding cases by punishment type for sentencing analysis
CREATE INDEX idx_judgement_punishment ON judgement(punishment_code);

-- Justification: Filtering by finality status for appeals tracking
CREATE INDEX idx_judgement_final ON judgement(is_final, judgement_date);



-- 9. CASEACCUSATION TABLE
-- Bridge table between courtCase and accusation (many-to-many)
CREATE TABLE caseAccusation (
    case_id         BIGINT UNSIGNED NOT NULL,
    accusation_code VARCHAR(100) NOT NULL,
    evidence        TEXT DEFAULT 'UNKNOWN',
    PRIMARY KEY (case_id, accusation_code),
    CONSTRAINT fk_caseAccusation_case
        FOREIGN KEY (case_id)
        REFERENCES courtCase(case_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_caseAccusation_accusation
        FOREIGN KEY (accusation_code)
        REFERENCES accusation(accusation_code)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Justification: Finding all cases with specific accusations for crime statistics
CREATE INDEX idx_caseAccusation_code ON caseAccusation(accusation_code);

-- 10. CASECITATION TABLE
-- Bridge table between courtCase and citation (many-to-many)
CREATE TABLE caseCitation (
    case_id         BIGINT UNSIGNED NOT NULL,
    citation_code   VARCHAR(100) NOT NULL,
    notes           TEXT NOT NULL DEFAULT 'UNKNOWN',
    PRIMARY KEY (case_id, citation_code),
    CONSTRAINT fk_caseCitation_case
        FOREIGN KEY (case_id)
        REFERENCES courtCase(case_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_caseCitation_citation
        FOREIGN KEY (citation_code)
        REFERENCES citation(citation_code)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Justification: Finding precedent usage patterns across cases
CREATE INDEX idx_caseCitation_code ON caseCitation(citation_code);


-- 11. PARTICIPATION TABLE
-- Bridge table between courtCase and person (many-to-many)
CREATE TABLE participation (
    case_id          BIGINT UNSIGNED NOT NULL,
    person_id        BIGINT UNSIGNED NOT NULL,
    participant_type VARCHAR(100) NOT NULL DEFAULT 'UNKNOWN'
        CHECK (participant_type IN ('defendant', 'complainant', 'witness', 'attorney', 'judge', 'jury', 'clerk', 'UNKNOWN')),
    proxy            BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (case_id, person_id),
    CONSTRAINT fk_participation_case
        FOREIGN KEY (case_id)
        REFERENCES courtCase(case_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_participation_person
        FOREIGN KEY (person_id)
        REFERENCES person(person_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Justification: Finding all cases for a person (defendant/plaintiff history search)
CREATE INDEX idx_participation_person ON participation(person_id, participant_type);

-- Justification: Finding specific participant types in cases (e.g., all witnesses)
CREATE INDEX idx_participation_type ON participation(participant_type, case_id);


-- 12. RELATIONSHIP TABLE
-- Person-to-person relationships (many-to-many, self-referential)
CREATE TABLE relationship (
    related_id BIGINT UNSIGNED NOT NULL,
    related_to BIGINT UNSIGNED NOT NULL,
    relation   VARCHAR(100) NOT NULL DEFAULT 'UNKNOWN'
        CHECK (relation IN ('spouse','parent','father','mother','daughter','son','brother','sister','uncle','aunt','child','sibling','guardian','friend','dependent','family member','other','business_partner','colleague','UNKNOWN')),
    PRIMARY KEY (related_id, related_to),
    CONSTRAINT fk_relationship_related_id
        FOREIGN KEY (related_id)
        REFERENCES person(person_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_relationship_related_to
        FOREIGN KEY (related_to)
        REFERENCES person(person_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE relationship CHANGE column relationship relation VARCHAR(100);

-- Justification: Quick lookup of a person's relationships for conflict of interest checks
CREATE INDEX idx_relationship_lookup ON relationship(related_id, relation);

-- Justification: Reverse relationship lookup (who is related TO this person)
CREATE INDEX idx_relationship_reverse ON relationship(related_to, relation);


-- =====================================================================
-- TRIGGERS
-- =====================================================================

-- Triggers to check dob is not in the future

CREATE TRIGGER trg_person_dob_insert
BEFORE INSERT ON person
FOR EACH ROW
BEGIN
    IF NEW.date_of_birth IS NOT NULL
       AND NEW.date_of_birth > CURRENT_DATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'date_of_birth cannot be in the future';
    END IF;
END;

CREATE TRIGGER trg_person_dob_update
BEFORE UPDATE ON person
FOR EACH ROW
BEGIN
    IF NEW.date_of_birth IS NOT NULL
       AND NEW.date_of_birth > CURRENT_DATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'date_of_birth cannot be in the future';
    END IF;
END;

-- Trigger to check both individuals in a relationship have different ids and are not the same

CREATE TRIGGER trg_relationship_insert_people_different
BEFORE INSERT ON relationship
FOR EACH ROW
BEGIN
    IF NEW.related_id = NEW.related_to THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'related_id and related_to must be different persons';
    END IF;
END;

CREATE TRIGGER trg_relationship_update_people_different
BEFORE UPDATE ON relationship
FOR EACH ROW
BEGIN
    IF NEW.related_id = NEW.related_to THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'related_id and related_to must be different persons';
    END IF;
END;

-- Trigger to validate deceased person logic on insert

CREATE TRIGGER trg_person_deceased_validation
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
END;


-- Trigger to validate deceased person logic on update

CREATE TRIGGER trg_person_deceased_update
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
END;


-- Trigger to prevent future dates in judgement

CREATE TRIGGER trg_judgement_date_validation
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
END;

-- After INSERT on judgement
CREATE TRIGGER trg_judgement_after_insert
AFTER INSERT ON judgement
FOR EACH ROW
BEGIN
  IF NEW.judgement_date IS NOT NULL THEN
    UPDATE courtCase
    SET case_updated_date = NEW.judgement_date
    WHERE case_id = NEW.case_id;
  END IF;
END;

-- After UPDATE on judgement
CREATE TRIGGER trg_judgement_after_update
AFTER UPDATE ON judgement
FOR EACH ROW
BEGIN
  IF NEW.judgement_date IS NOT NULL
     AND (OLD.judgement_date IS NULL OR NEW.judgement_date <> OLD.judgement_date) THEN
    UPDATE courtCase
    SET case_updated_date = NEW.judgement_date
    WHERE case_id = NEW.case_id;
  END IF;
END;


-- Trigger to validate case dates
CREATE TRIGGER trg_validate_case_dates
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
END;


-- =====================================================================
-- STORED PROCEDURES
-- =====================================================================

-- Procedure to get complete case details with multiple result sets

CREATE PROCEDURE sp_GetCaseDetails(IN p_case_id BIGINT UNSIGNED)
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
END;

-- Procedure to add participation with validation and error handling

CREATE PROCEDURE sp_AddParticipation(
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
END;

-- Procedure to create a new case

CREATE PROCEDURE sp_CreateCase(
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
END;

-- Procedure to get person's complete case history

CREATE PROCEDURE sp_GetPersonHistory(IN p_person_id BIGINT UNSIGNED)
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
END;



-- =====================================================================
-- STORED FUNCTIONS
-- =====================================================================

-- Function to get count of cases for a person by role

CREATE FUNCTION fn_GetPersonCaseCount(
    p_person_id BIGINT UNSIGNED,
    p_role VARCHAR(100)
)
RETURNS INT
DETERMINISTIC
READS SQL DATA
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
END;


-- Function to calculate total court fees for a person across all cases
CREATE FUNCTION fn_CalculateTotalCourtFees(p_person_id BIGINT UNSIGNED)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
COMMENT 'Calculates total court fees across all cases where person is defendant'
BEGIN
    DECLARE total_fees DECIMAL(10,2);
    
    SELECT IFNULL(SUM(cc.court_fees), 0.00) INTO total_fees
    FROM courtCase cc
    INNER JOIN participation p ON cc.case_id = p.case_id
    WHERE p.person_id = p_person_id 
      AND p.participant_type = 'defendant';
    
    RETURN total_fees;
END;

-- Function to calculate age from date of birth

CREATE FUNCTION fn_GetPersonAge(p_date_of_birth DATE)
RETURNS INT
DETERMINISTIC
COMMENT 'Calculates current age from date of birth'
BEGIN
    IF p_date_of_birth IS NULL THEN
        RETURN NULL;
    END IF;
    
    RETURN TIMESTAMPDIFF(YEAR, p_date_of_birth, CURDATE());
END;



/* -- =====================================================================
-- EVENTS (Scheduled Tasks)
-- Designed for historical court data from 1600-1800 AD with incomplete biographical records
-- =====================================================================
-- Superuser needs to run the below commands.

-- Enable event scheduler (must be enabled for events to run)

SHOW VARIABLES LIKE 'event_scheduler';

SET GLOBAL event_scheduler = ON; -- need to be run by a superuser (TODO: Superuser must run)



-- =====================================================================
-- EVENT 1: Mark Historical Persons as Deceased
-- =====================================================================
-- Purpose: Anyone appearing in 1600-1800 cases is definitely deceased
-- Does NOT require birth/death dates - uses case participation as proof of existence

CREATE EVENT evt_mark_historical_persons_deceased
ON SCHEDULE EVERY 3 MONTH
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
COMMENT 'Marks all persons from 1600-1800 cases as deceased (they lived 200-400 years ago)'
DO
BEGIN
    UPDATE person p
    SET deceased = TRUE
    WHERE deceased = FALSE
    AND EXISTS (
        SELECT 1 
        FROM participation pa
        INNER JOIN courtCase cc ON pa.case_id = cc.case_id
        WHERE pa.person_id = p.person_id
        AND cc.case_created_date BETWEEN '1600-01-01' AND '1800-12-31'
    );
END;

-- =====================================================================
-- EVENT 2: Flag Incomplete Historical Records
-- =====================================================================
-- Purpose: Identify cases from 1600-1800 missing critical information for research prioritization

CREATE EVENT evt_flag_incomplete_cases
ON SCHEDULE EVERY 1 MONTH
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
COMMENT 'Updates timestamp on incomplete cases to flag them for archival research'
DO
BEGIN
    UPDATE courtCase cc
    SET case_updated_date = CURDATE()
    WHERE cc.case_created_date BETWEEN '1600-01-01' AND '1800-12-31'
    AND (
        -- Missing participants
        NOT EXISTS (SELECT 1 FROM participation WHERE case_id = cc.case_id)
        OR
        -- Missing accusations
        NOT EXISTS (SELECT 1 FROM caseAccusation WHERE case_id = cc.case_id)
        OR
        -- Missing judgement
        NOT EXISTS (SELECT 1 FROM judgement WHERE case_id = cc.case_id)
    );
END;

-- =====================================================================
-- EVENT 3: Estimate Person Activity Periods
-- =====================================================================
-- Purpose: Create estimated lifespans based on court appearances when birth/death dates are missing

CREATE EVENT evt_estimate_person_active_periods
ON SCHEDULE EVERY 6 MONTH
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
COMMENT 'Estimates birth/death years from case participation dates for persons with missing biographical data'
DO
BEGIN
    -- Create table to store estimated activity periods if not exists
    CREATE TABLE IF NOT EXISTS person_activity_periods (
        person_id BIGINT UNSIGNED PRIMARY KEY,
        earliest_case_date DATE,
        latest_case_date DATE,
        estimated_birth_year INT COMMENT 'Assumes person was ~20 at first case appearance',
        estimated_death_year INT COMMENT 'Assumes person died ~30 years after last case',
        case_count INT,
        last_updated DATE,
        CONSTRAINT fk_activity_person
            FOREIGN KEY (person_id)
            REFERENCES person(person_id)
            ON DELETE CASCADE
            ON UPDATE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    
    -- Calculate or update activity periods from case participation
    INSERT INTO person_activity_periods 
        (person_id, earliest_case_date, latest_case_date, 
         estimated_birth_year, estimated_death_year, case_count, last_updated)
    SELECT 
        p.person_id,
        MIN(cc.case_created_date) as earliest_case_date,
        MAX(cc.case_created_date) as latest_case_date,
        YEAR(MIN(cc.case_created_date)) - 20 as estimated_birth_year,
        YEAR(MAX(cc.case_created_date)) + 30 as estimated_death_year,
        COUNT(DISTINCT cc.case_id) as case_count,
        CURDATE() as last_updated
    FROM person p
    INNER JOIN participation pa ON p.person_id = pa.person_id
    INNER JOIN courtCase cc ON pa.case_id = cc.case_id
    WHERE cc.case_created_date BETWEEN '1600-01-01' AND '1800-12-31'
    GROUP BY p.person_id
    ON DUPLICATE KEY UPDATE
        earliest_case_date = VALUES(earliest_case_date),
        latest_case_date = VALUES(latest_case_date),
        estimated_birth_year = VALUES(estimated_birth_year),
        estimated_death_year = VALUES(estimated_death_year),
        case_count = VALUES(case_count),
        last_updated = CURDATE();
END;

-- =====================================================================
-- EVENT 4: Flag Missing Biographical Data for Research
-- =====================================================================
-- Purpose: Track which persons need more biographical research, prioritized by importance

CREATE EVENT evt_flag_missing_biographical_data
ON SCHEDULE EVERY 1 MONTH
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
COMMENT 'Creates research to-do list for persons with missing biographical data'
DO
BEGIN
    -- Create research tracking table if not exists
    CREATE TABLE IF NOT EXISTS research_needed (
        research_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        person_id BIGINT UNSIGNED,
        issue_type VARCHAR(100) COMMENT 'Type of missing data',
        priority VARCHAR(20) COMMENT 'HIGH/MEDIUM/LOW based on person importance',
        flagged_date DATE,
        resolved BOOLEAN DEFAULT FALSE,
        notes TEXT DEFAULT 'UNKNOWN',
        CONSTRAINT fk_research_person
            FOREIGN KEY (person_id)
            REFERENCES person(person_id)
            ON DELETE CASCADE
            ON UPDATE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    
    -- Flag persons with missing biographical data
    INSERT INTO research_needed (person_id, issue_type, priority, flagged_date)
    SELECT DISTINCT
        p.person_id,
        CASE 
            WHEN p.date_of_birth IS NULL AND p.date_of_death IS NULL 
                THEN 'MISSING_ALL_DATES'
            WHEN p.date_of_birth IS NULL 
                THEN 'MISSING_BIRTH_DATE'
            WHEN p.date_of_death IS NULL AND p.deceased = TRUE 
                THEN 'MISSING_DEATH_DATE'
            WHEN p.occupation = 'UNKNOWN' OR p.occupation IS NULL
                THEN 'MISSING_OCCUPATION'
            ELSE 'OTHER'
        END as issue_type,
        CASE 
            WHEN (SELECT COUNT(*) FROM participation WHERE person_id = p.person_id) >= 3 
                THEN 'HIGH'
            WHEN (SELECT COUNT(*) FROM participation WHERE person_id = p.person_id) = 2 
                THEN 'MEDIUM'
            ELSE 'LOW'
        END as priority,
        CURDATE() as flagged_date
    FROM person p
    INNER JOIN participation pa ON p.person_id = pa.person_id
    INNER JOIN courtCase cc ON pa.case_id = cc.case_id
    WHERE cc.case_created_date BETWEEN '1600-01-01' AND '1800-12-31'
    AND (
        p.date_of_birth IS NULL 
        OR p.date_of_death IS NULL 
        OR p.occupation = 'UNKNOWN' 
        OR p.occupation IS NULL
    )
    AND NOT EXISTS (
        SELECT 1 FROM research_needed 
        WHERE person_id = p.person_id 
        AND resolved = FALSE
    );
END;

-- =====================================================================
-- EVENT 5: Weekly Data Quality Check for Historical Records
-- =====================================================================
-- Purpose: Identify and flag data anomalies in historical court records

CREATE EVENT evt_historical_data_quality_check
ON SCHEDULE EVERY 1 WEEK
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
COMMENT 'Regular audit for data quality issues in 1600-1800 records'
DO
BEGIN
    UPDATE courtCase cc
    SET case_updated_date = CURDATE()
    WHERE cc.case_created_date BETWEEN '1600-01-01' AND '1800-12-31'
    AND (
        -- Anachronistic dates (case date before participant birth)
        EXISTS (
            SELECT 1 FROM participation p
            INNER JOIN person pe ON p.person_id = pe.person_id
            WHERE p.case_id = cc.case_id
            AND pe.date_of_birth IS NOT NULL
            AND pe.date_of_birth > cc.case_created_date
        )
        OR
        -- Missing critical location data for colonial courts
        cc.court_id IN (
            SELECT court_id FROM court 
            WHERE state = 'UNKNOWN' OR city = 'UNKNOWN'
        )
        OR
        -- Unusual court fees (possible data entry errors)
        cc.court_fees > 1000.00 OR cc.court_fees < 0
    );
END;

-- =====================================================================
-- EVENT 6: Identify Family Network Patterns
-- =====================================================================
-- Purpose: Flag cases involving multiple family members for social history research

CREATE EVENT evt_identify_family_case_patterns
ON SCHEDULE EVERY 1 MONTH
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
COMMENT 'Tracks cases with family involvement for colonial social pattern analysis'
DO
BEGIN
    -- Create flags table if not exists
    CREATE TABLE IF NOT EXISTS research_flags (
        flag_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        case_id BIGINT UNSIGNED,
        flag_type VARCHAR(100),
        description TEXT DEFAULT 'UNKNOWN',
        flagged_date DATE,
        CONSTRAINT fk_flag_case
            FOREIGN KEY (case_id)
            REFERENCES courtCase(case_id)
            ON DELETE CASCADE
            ON UPDATE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    
    -- Flag cases where family members appear together
    INSERT INTO research_flags (case_id, flag_type, description, flagged_date)
    SELECT DISTINCT
        p1.case_id,
        'FAMILY_INVOLVEMENT' as flag_type,
        CONCAT('Multiple family members in case: ', 
               GROUP_CONCAT(DISTINCT r.relation SEPARATOR ', ')) as description,
        CURDATE() as flagged_date
    FROM participation p1
    INNER JOIN relationship r ON p1.person_id = r.related_id
    INNER JOIN participation p2 ON r.related_to = p2.person_id 
        AND p1.case_id = p2.case_id
    INNER JOIN courtCase cc ON p1.case_id = cc.case_id
    WHERE YEAR(cc.case_created_date) BETWEEN 1600 AND 1800
    AND NOT EXISTS (
        SELECT 1 FROM research_flags 
        WHERE case_id = p1.case_id 
        AND flag_type = 'FAMILY_INVOLVEMENT'
    )
    GROUP BY p1.case_id
    HAVING COUNT(DISTINCT r.related_to) >= 2;
END;

-- =====================================================================
-- EVENT 7: Audit Geographic Data Completeness
-- =====================================================================
-- Purpose: Track progress in filling geographic data gaps over time

CREATE EVENT evt_audit_geographic_data
ON SCHEDULE EVERY 1 MONTH
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
COMMENT 'Monitors geographic data completeness for persons and courts'
DO
BEGIN
    -- Create audit tracking table if not exists
    CREATE TABLE IF NOT EXISTS geographic_data_audit (
        audit_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        entity_type VARCHAR(50) COMMENT 'person or court',
        missing_city INT,
        missing_county INT,
        missing_state INT,
        total_records INT,
        audit_date DATE,
        INDEX idx_audit_date (audit_date)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    
    -- Audit person locations
    INSERT INTO geographic_data_audit 
        (entity_type, missing_city, missing_county, missing_state, total_records, audit_date)
    SELECT 
        'person' as entity_type,
        SUM(CASE WHEN city = 'UNKNOWN' OR city IS NULL THEN 1 ELSE 0 END) as missing_city,
        SUM(CASE WHEN county = 'UNKNOWN' OR county IS NULL THEN 1 ELSE 0 END) as missing_county,
        SUM(CASE WHEN state = 'UNKNOWN' OR state IS NULL THEN 1 ELSE 0 END) as missing_state,
        COUNT(*) as total_records,
        CURDATE() as audit_date
    FROM person p
    WHERE EXISTS (
        SELECT 1 FROM participation pa
        INNER JOIN courtCase cc ON pa.case_id = cc.case_id
        WHERE pa.person_id = p.person_id
        AND cc.case_created_date BETWEEN '1600-01-01' AND '1800-12-31'
    );
    
    -- Audit court locations
    INSERT INTO geographic_data_audit 
        (entity_type, missing_city, missing_county, missing_state, total_records, audit_date)
    SELECT 
        'court' as entity_type,
        SUM(CASE WHEN city = 'UNKNOWN' THEN 1 ELSE 0 END) as missing_city,
        SUM(CASE WHEN county = 'UNKNOWN' OR county IS NULL THEN 1 ELSE 0 END) as missing_county,
        SUM(CASE WHEN state = 'UNKNOWN' THEN 1 ELSE 0 END) as missing_state,
        COUNT(*) as total_records,
        CURDATE() as audit_date
    FROM court;
END;
*/

-- =====================================================================
-- SAMPLE DATA (SYNTHETIC DEMO RECORDS)
-- This data is FICTIONAL and safe to share. It is only for evaluation.
-- =====================================================================

-- Use the correct database if needed
-- USE oyhs_demo;   -- uncomment and adjust if applicable

-- -------------------------------------------------------
-- 1) COURTS
-- -------------------------------------------------------
INSERT INTO court (court_id, court_code, name, city, state, county, active)
VALUES
  (1, 'YORK-CT-1',  'York County Court',      'York',    'ME', 'York',      TRUE),
  (2, 'CUMB-CT-1',  'Cumberland County Court','Portland','ME', 'Cumberland',TRUE);

-- -------------------------------------------------------
-- 2) PERSONS
-- Note: modern DOBs so age <= 150 is satisfied by trigger.
-- -------------------------------------------------------
INSERT INTO person (
    person_id, temp_person_id, first_name, middle_name, last_name, suffix,
    title, alias, original_text, age, date_of_birth,
    street, unit, city, county, state, zip,
    deceased, date_of_death, active
)
VALUES
  (1, NULL, 'John',   NULL, 'Sample',  'NA',
   'Mr', NULL, NULL, NULL, '1980-05-10',
   '12 Court St', NULL, 'York', 'York', 'ME', '03909',
   FALSE, NULL, TRUE),

  (2, NULL, 'Mary',   NULL, 'Demo',    'NA',
   'Ms', NULL, NULL, NULL, '1985-09-21',
   '34 Harbor Rd', NULL, 'York', 'York', 'ME', '03909',
   FALSE, NULL, TRUE),

  (3, NULL, 'Alice',  NULL, 'Test',    'NA',
   'Ms', NULL, NULL, NULL, '1992-01-15',
   '101 Main St', NULL, 'Portland', 'Cumberland', 'ME', '04101',
   FALSE, NULL, TRUE),

  (4, NULL, 'Robert', NULL, 'Judge',   'NA',
   'Hon.', NULL, NULL, NULL, '1970-03-02',
   '22 Bench Ave', NULL, 'Portland', 'Cumberland', 'ME', '04101',
   FALSE, NULL, TRUE),

  (5, NULL, 'Ellen',  NULL, 'Witness', 'NA',
   'Ms', NULL, NULL, NULL, '1990-07-30',
   '5 River Way', NULL, 'York', 'York', 'ME', '03909',
   FALSE, NULL, TRUE);

-- -------------------------------------------------------
-- 3) LOOKUP TABLES: CITATION, ACCUSATION, PUNISHMENT, VERDICT
-- -------------------------------------------------------

INSERT INTO citation (citation_code, description, active)
VALUES
  ('STAT-101', 'Colonial statute 101 regarding property disputes', TRUE),
  ('STAT-202', 'Colonial statute 202 regarding assault and battery', TRUE);

INSERT INTO accusation (accusation_code, description, active)
VALUES
  ('ACC-THEFT',     'Theft of goods or property', TRUE),
  ('ACC-ASSAULT',   'Physical assault of another person', TRUE),
  ('ACC-DEBT',      'Failure to repay agreed debt', TRUE);

INSERT INTO punishment (punishment_code, description, active)
VALUES
  ('PUN-FINE',  'Monetary fine imposed by the court', TRUE),
  ('PUN-STOCKS','Public punishment in the stocks', TRUE),
  ('PUN-NONE',  'No punishment assigned', TRUE);

INSERT INTO verdict (verdict_code, name, category, active)
VALUES
  ('VER-GUILTY',     'Guilty',          'Liability', TRUE),
  ('VER-NOTGUILTY',  'Not Guilty',      'Acquittal', TRUE),
  ('VER-DISMISSED',  'Case Dismissed',  'Dismissal', TRUE);

-- -------------------------------------------------------
-- 4) CASES
-- Dates chosen to be valid w.r.t. CURRENT_DATE and triggers.
-- -------------------------------------------------------
INSERT INTO courtCase (
    case_id, temp_case_id, case_created_date, case_updated_date, court_fees, court_id
)
VALUES
  (1001, 'YC-001', '2023-01-10', '2023-01-10',  2.50, 1),
  (1002, 'YC-002', '2023-02-05', '2023-02-15',  5.00, 1),
  (1003, 'CC-001', '2023-03-01', '2023-03-20', 10.00, 2);

-- -------------------------------------------------------
-- 5) JUDGEMENTS
-- judgement_date is <= today and >= case_created_date.
-- -------------------------------------------------------
INSERT INTO judgement (
    case_id, verdict_by, judgement_date, is_final,
    verdict_code, punishment_code,
    fine_amount, bond_paid, paid_to_complainant
)
VALUES
  (1001, 'Hon. Robert Judge', '2023-01-20', TRUE,
   'VER-GUILTY', 'PUN-FINE',
   2.50, 0.00, 2.50),

  (1002, 'Hon. Robert Judge', '2023-02-20', TRUE,
   'VER-NOTGUILTY', 'PUN-NONE',
   0.00, 0.00, 0.00),

  (1003, 'Hon. Robert Judge', '2023-03-25', TRUE,
   'VER-GUILTY', 'PUN-STOCKS',
   10.00, 0.00, 0.00);

-- -------------------------------------------------------
-- 6) CASE ACCUSATIONS (many-to-many courtCase ↔ accusation)
-- -------------------------------------------------------
INSERT INTO caseAccusation (case_id, accusation_code, evidence)
VALUES
  (1001, 'ACC-DEBT',   'Ledger records show unpaid balance.'),
  (1002, 'ACC-ASSAULT','Witness testimony indicates no physical contact.'),
  (1003, 'ACC-THEFT',  'Recovered goods identified by merchant.');

-- -------------------------------------------------------
-- 7) CASE CITATIONS (many-to-many courtCase ↔ citation)
-- -------------------------------------------------------
INSERT INTO caseCitation (case_id, citation_code, notes)
VALUES
  (1001, 'STAT-101', 'Applied statute 101 regarding debt disputes.'),
  (1002, 'STAT-202', 'Assault statute referenced but not proven.'),
  (1003, 'STAT-101', 'Property article used as primary guidance.');

-- -------------------------------------------------------
-- 8) PARTICIPATION (many-to-many courtCase ↔ person)
--   - 1001: John defendant, Mary complainant, Robert judge
--   - 1002: Alice defendant, Mary complainant, Robert judge, Ellen witness
--   - 1003: John defendant, Ellen complainant, Robert judge
-- -------------------------------------------------------
INSERT INTO participation (case_id, person_id, participant_type, proxy)
VALUES
  -- Case 1001
  (1001, 1, 'defendant',   FALSE),
  (1001, 2, 'complainant', FALSE),
  (1001, 4, 'judge',       FALSE),

  -- Case 1002
  (1002, 3, 'defendant',   FALSE),
  (1002, 2, 'complainant', FALSE),
  (1002, 4, 'judge',       FALSE),
  (1002, 5, 'witness',     FALSE),

  -- Case 1003
  (1003, 1, 'defendant',   FALSE),
  (1003, 5, 'complainant', FALSE),
  (1003, 4, 'judge',       FALSE);

-- -------------------------------------------------------
-- 9) RELATIONSHIPS (self-referential person ↔ person)
-- related_id and related_to must differ (trigger enforces this).
-- -------------------------------------------------------
INSERT INTO relationship (related_id, related_to, relation)
VALUES
  (1, 2, 'spouse'),     -- John is spouse of Mary
  (2, 1, 'spouse'),     -- Mary is spouse of John
  (1, 5, 'friend'),     -- John and Ellen know each other
  (3, 2, 'friend');     -- Alice and Mary are friends


