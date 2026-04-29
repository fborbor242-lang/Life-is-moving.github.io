-- Run this in phpMyAdmin or MySQL to add document management support

-- Documents sent FROM HQ TO borders
CREATE TABLE IF NOT EXISTS `hq_documents` (
  `id`            INT(11) NOT NULL AUTO_INCREMENT,
  `uploaded_by`   INT(11) NOT NULL,
  `title`         VARCHAR(255) NOT NULL,
  `description`   TEXT DEFAULT NULL,
  `file_name`     VARCHAR(255) NOT NULL,
  `file_type`     VARCHAR(100) NOT NULL,
  `file_size`     INT(11) NOT NULL DEFAULT 0,
  `send_to_all`   TINYINT(1) NOT NULL DEFAULT 0,
  `created_at`    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Junction table: which borders received which HQ document
CREATE TABLE IF NOT EXISTS `hq_document_recipients` (
  `id`          INT(11) NOT NULL AUTO_INCREMENT,
  `doc_id`      INT(11) NOT NULL,
  `border_id`   INT(11) NOT NULL,
  `is_read`     TINYINT(1) NOT NULL DEFAULT 0,
  `read_at`     DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `doc_id` (`doc_id`),
  KEY `border_id` (`border_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Documents sent FROM borders TO HQ
CREATE TABLE IF NOT EXISTS `border_documents` (
  `id`            INT(11) NOT NULL AUTO_INCREMENT,
  `border_id`     INT(11) NOT NULL,
  `uploaded_by`   INT(11) NOT NULL,
  `title`         VARCHAR(255) NOT NULL,
  `description`   TEXT DEFAULT NULL,
  `file_name`     VARCHAR(255) NOT NULL,
  `file_type`     VARCHAR(100) NOT NULL,
  `file_size`     INT(11) NOT NULL DEFAULT 0,
  `sent_to_main`  TINYINT(1) NOT NULL DEFAULT 0,
  `sent_at`       DATETIME DEFAULT NULL,
  `created_at`    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `border_id` (`border_id`),
  KEY `uploaded_by` (`uploaded_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
