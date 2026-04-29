-- ============================================================
-- NEW FEATURES SQL — Run in phpMyAdmin
-- ============================================================

-- FEATURE 7: Audit Log
CREATE TABLE IF NOT EXISTS `audit_logs` (
  `id`          INT(11) NOT NULL AUTO_INCREMENT,
  `user_id`     INT(11) DEFAULT NULL,
  `username`    VARCHAR(100) DEFAULT NULL,
  `role`        VARCHAR(50) DEFAULT NULL,
  `border_id`   INT(11) DEFAULT NULL,
  `action`      VARCHAR(100) NOT NULL,
  `module`      VARCHAR(80) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `ip_address`  VARCHAR(45) DEFAULT NULL,
  `created_at`  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- FEATURE 2: Flagged / Wanted Persons
CREATE TABLE IF NOT EXISTS `flagged_persons` (
  `id`              INT(11) NOT NULL AUTO_INCREMENT,
  `full_name`       VARCHAR(150) NOT NULL,
  `document_number` VARCHAR(80) DEFAULT NULL,
  `nationality`     VARCHAR(80) DEFAULT NULL,
  `reason`          TEXT NOT NULL,
  `severity`        ENUM('low','medium','high','critical') DEFAULT 'medium',
  `status`          ENUM('active','resolved') DEFAULT 'active',
  `added_by`        INT(11) NOT NULL,
  `resolved_by`     INT(11) DEFAULT NULL,
  `resolved_at`     DATETIME DEFAULT NULL,
  `created_at`      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `document_number` (`document_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Flagged person alerts (when a match is found at a border)
CREATE TABLE IF NOT EXISTS `flagged_alerts` (
  `id`            INT(11) NOT NULL AUTO_INCREMENT,
  `flagged_id`    INT(11) NOT NULL,
  `border_id`     INT(11) NOT NULL,
  `crossing_id`   INT(11) DEFAULT NULL,
  `detected_by`   INT(11) NOT NULL,
  `status`        ENUM('open','acknowledged','resolved') DEFAULT 'open',
  `notes`         TEXT DEFAULT NULL,
  `created_at`    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- FEATURE 5: Incident Management
CREATE TABLE IF NOT EXISTS `incidents` (
  `id`            INT(11) NOT NULL AUTO_INCREMENT,
  `border_id`     INT(11) NOT NULL,
  `reported_by`   INT(11) NOT NULL,
  `title`         VARCHAR(255) NOT NULL,
  `description`   TEXT NOT NULL,
  `incident_type` ENUM('smuggling','overstay','document_fraud','assault','theft','other') DEFAULT 'other',
  `severity`      ENUM('low','medium','high','critical') DEFAULT 'medium',
  `incident_date` DATETIME NOT NULL,
  `persons_involved` TEXT DEFAULT NULL,
  `action_taken`  TEXT DEFAULT NULL,
  `evidence_file` VARCHAR(255) DEFAULT NULL,
  `status`        ENUM('open','under_review','resolved','closed') DEFAULT 'open',
  `resolved_by`   INT(11) DEFAULT NULL,
  `resolved_at`   DATETIME DEFAULT NULL,
  `created_at`    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `border_id` (`border_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- FEATURE 4: LP Digital Register (individual LP entries)
CREATE TABLE IF NOT EXISTS `lp_register` (
  `id`            INT(11) NOT NULL AUTO_INCREMENT,
  `lp_book_id`    INT(11) DEFAULT NULL,
  `border_id`     INT(11) NOT NULL,
  `lp_number`     VARCHAR(80) NOT NULL,
  `issued_to`     VARCHAR(150) NOT NULL,
  `nationality`   VARCHAR(80) DEFAULT NULL,
  `purpose`       VARCHAR(200) DEFAULT NULL,
  `issue_date`    DATE NOT NULL,
  `expiry_date`   DATE DEFAULT NULL,
  `issued_by`     INT(11) NOT NULL,
  `status`        ENUM('active','expired','cancelled') DEFAULT 'active',
  `created_at`    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `lp_number` (`lp_number`),
  KEY `border_id` (`border_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- FEATURE 3: Officer Performance (monthly summary cache)
CREATE TABLE IF NOT EXISTS `officer_performance` (
  `id`            INT(11) NOT NULL AUTO_INCREMENT,
  `officer_id`    INT(11) NOT NULL,
  `border_id`     INT(11) NOT NULL,
  `month`         INT(2) NOT NULL,
  `year`          INT(4) NOT NULL,
  `days_present`  INT DEFAULT 0,
  `days_absent`   INT DEFAULT 0,
  `days_late`     INT DEFAULT 0,
  `days_leave`    INT DEFAULT 0,
  `assignments`   INT DEFAULT 0,
  `created_at`    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `officer_month` (`officer_id`,`month`,`year`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
