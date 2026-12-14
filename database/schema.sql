CREATE DATABASE IF NOT EXISTS `felonious`;
USE `felonious`;

-- Generic items table (used by items API)
CREATE TABLE IF NOT EXISTS items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  created_by INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Resident accounts (mirrors backend-node/models/Resident.js, which creates
-- this table itself on server start — declared here too so schema.sql stays
-- the single source of truth for the full DB shape).
CREATE TABLE IF NOT EXISTS residents (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  handle      VARCHAR(100) NOT NULL UNIQUE,
  email       VARCHAR(255) NOT NULL UNIQUE,
  password    VARCHAR(255) NOT NULL,
  location    VARCHAR(255),
  bio         TEXT,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Resource records: housing, employment, wellness, legal, and general support by location
CREATE TABLE IF NOT EXISTS kits (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  category ENUM('housing', 'jobs', 'mental_health', 'legal', 'general') NOT NULL DEFAULT 'general',
  location VARCHAR(255),
  description TEXT,
  url VARCHAR(500),
  created_by INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_kits_created_by FOREIGN KEY (created_by) REFERENCES residents(id) ON DELETE SET NULL
);

-- Peer connections: approved resident profiles for supervised connection
CREATE TABLE IF NOT EXISTS connects (
  id INT AUTO_INCREMENT PRIMARY KEY,
  handle VARCHAR(100) NOT NULL,
  location VARCHAR(255),
  released_date DATE,
  bio TEXT,
  contact VARCHAR(255),
  created_by INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_connects_created_by FOREIGN KEY (created_by) REFERENCES residents(id) ON DELETE SET NULL
);

-- Upgrade a database that predates the created_by ownership columns. MySQL has
-- no ADD COLUMN IF NOT EXISTS (that is MariaDB syntax), so each step checks
-- information_schema and runs only when needed. Safe to re-run.
SET @sql := IF((SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'kits' AND COLUMN_NAME = 'created_by') = 0,
  'ALTER TABLE kits ADD COLUMN created_by INT NULL', 'DO 0');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql := IF((SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'kits' AND CONSTRAINT_NAME = 'fk_kits_created_by') = 0,
  'ALTER TABLE kits ADD CONSTRAINT fk_kits_created_by FOREIGN KEY (created_by) REFERENCES residents(id) ON DELETE SET NULL', 'DO 0');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql := IF((SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'connects' AND COLUMN_NAME = 'created_by') = 0,
  'ALTER TABLE connects ADD COLUMN created_by INT NULL', 'DO 0');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql := IF((SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'connects' AND CONSTRAINT_NAME = 'fk_connects_created_by') = 0,
  'ALTER TABLE connects ADD CONSTRAINT fk_connects_created_by FOREIGN KEY (created_by) REFERENCES residents(id) ON DELETE SET NULL', 'DO 0');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF((SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'items' AND COLUMN_NAME = 'created_by') = 0,
  'ALTER TABLE items ADD COLUMN created_by INT NULL', 'DO 0');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql := IF((SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'items' AND CONSTRAINT_NAME = 'fk_items_created_by') = 0,
  'ALTER TABLE items ADD CONSTRAINT fk_items_created_by FOREIGN KEY (created_by) REFERENCES residents(id) ON DELETE SET NULL', 'DO 0');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Sample rows, inserted once (re-running the file does not duplicate them)
INSERT INTO kits (title, category, location, description, url)
SELECT * FROM (
  SELECT 'Transitional Housing Guide - Chicago' AS title, 'housing' AS category, 'Chicago, IL' AS location, 'Transitional housing and shelter resources for program participants' AS description, 'https://example.org' AS url
  UNION ALL SELECT 'Reentry Employment Board - Texas', 'jobs', 'Texas', 'Employers and training programs open to residents with justice-system histories', 'https://example.org'
  UNION ALL SELECT 'Wellness Support Line - National', 'mental_health', 'National', '24/7 crisis line and counseling resources for residents', 'https://example.org'
  UNION ALL SELECT 'Ban the Box Employers - California', 'jobs', 'California', 'Companies that removed the box from job applications', 'https://example.org'
  UNION ALL SELECT 'Legal Aid Society - New York', 'legal', 'New York, NY', 'Free legal help for expungement and record sealing', 'https://example.org'
) AS seed
WHERE NOT EXISTS (SELECT 1 FROM kits);

INSERT INTO connects (handle, location, released_date, bio, contact)
SELECT * FROM (
  SELECT 'Resident_CHI' AS handle, 'Chicago, IL' AS location, DATE '2024-08-15' AS released_date, 'Focused on stable work, housing, and positive peer connection.' AS bio, 'DM only' AS contact
  UNION ALL SELECT 'ATX_Reentry', 'Austin, TX', DATE '2024-06-01', 'Has housing and is looking for steady employment resources and peer support.', 'supervised contact preferred'
) AS seed
WHERE NOT EXISTS (SELECT 1 FROM connects);
