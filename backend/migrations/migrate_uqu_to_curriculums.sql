-- Migration: Move existing UQU (co-curriculum) subjects and applications
-- Run this on your MySQL server after taking a DB backup.
-- Location: backend/migrations/migrate_uqu_to_curriculums.sql

START TRANSACTION;

-- 1) Create destination tables if they don't exist (safety)
-- (These CREATE TABLE statements should match the ones in visioncore.sql)

CREATE TABLE IF NOT EXISTS curriculums (
  subjectId varchar(128) NOT NULL,
  subjectCode varchar(50) NOT NULL,
  subjectName varchar(255) NOT NULL,
  creditHour int(11) NOT NULL,
  lecturer varchar(255) NOT NULL,
  venue varchar(255) NOT NULL,
  schedule varchar(255) NOT NULL,
  availableSlot int(11) NOT NULL,
  status varchar(50) NOT NULL DEFAULT 'active',
  PRIMARY KEY (subjectId),
  UNIQUE KEY subjectCode (subjectCode)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS subject_applications (
  id int(11) NOT NULL AUTO_INCREMENT,
  studentId varchar(128) NOT NULL,
  studentName varchar(255) NOT NULL,
  studentMatricId varchar(50) NOT NULL,
  itemId varchar(128) NOT NULL,
  itemCode varchar(50) NOT NULL,
  itemName varchar(255) NOT NULL,
  credits int(11) NOT NULL,
  status varchar(50) NOT NULL DEFAULT 'pending',
  applicationDate timestamp NOT NULL DEFAULT current_timestamp(),
  approvalDate timestamp NULL,
  approvalNotes text,
  PRIMARY KEY (id),
  KEY studentId (studentId),
  KEY itemId (itemId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS curriculum_applications (
  id int(11) NOT NULL AUTO_INCREMENT,
  studentId varchar(128) NOT NULL,
  studentName varchar(255) NOT NULL,
  studentMatricId varchar(50) NOT NULL,
  itemId varchar(128) NOT NULL,
  itemCode varchar(50) NOT NULL,
  itemName varchar(255) NOT NULL,
  credits int(11) NOT NULL,
  status varchar(50) NOT NULL DEFAULT 'pending',
  applicationDate timestamp NOT NULL DEFAULT current_timestamp(),
  approvalDate timestamp NULL,
  approvalNotes text,
  PRIMARY KEY (id),
  KEY studentId (studentId),
  KEY itemId (itemId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2) Move UQU subjects into curriculums (avoid duplicates using subjectCode)

INSERT INTO curriculums (subjectId, subjectCode, subjectName, creditHour, lecturer, venue, schedule, availableSlot, status)
SELECT subjectId, subjectCode, subjectName, creditHour, lecturer, venue, schedule, availableSlot, status
FROM subjects
WHERE UPPER(subjectCode) LIKE 'UQU%'
ON DUPLICATE KEY UPDATE
  subjectName = VALUES(subjectName),
  creditHour = VALUES(creditHour),
  lecturer = VALUES(lecturer),
  venue = VALUES(venue),
  schedule = VALUES(schedule),
  availableSlot = VALUES(availableSlot),
  status = VALUES(status);

-- 3) Migrate applications from generic 'applications' table (if exists)
--    into curriculum_applications and subject_applications based on the 'type' field
--    or itemCode prefix as fallback.

-- First move curriculum-type rows
INSERT INTO curriculum_applications (studentId, studentName, studentMatricId, itemId, itemCode, itemName, credits, status, applicationDate, approvalDate, approvalNotes)
SELECT studentId, studentName, studentMatricId, itemId, itemCode, itemName, credits, status, applicationDate, approvalDate, approvalNotes
FROM applications
WHERE LOWER(type) = 'curriculum' OR UPPER(itemCode) LIKE 'UQU%'
ON DUPLICATE KEY UPDATE
  status = VALUES(status),
  approvalDate = VALUES(approvalDate),
  approvalNotes = VALUES(approvalNotes);

-- Then move subject-type rows
INSERT INTO subject_applications (studentId, studentName, studentMatricId, itemId, itemCode, itemName, credits, status, applicationDate, approvalDate, approvalNotes)
SELECT studentId, studentName, studentMatricId, itemId, itemCode, itemName, credits, status, applicationDate, approvalDate, approvalNotes
FROM applications
WHERE LOWER(type) = 'subject' OR NOT (UPPER(itemCode) LIKE 'UQU%')
ON DUPLICATE KEY UPDATE
  status = VALUES(status),
  approvalDate = VALUES(approvalDate),
  approvalNotes = VALUES(approvalNotes);

-- 4) Optionally remove migrated rows from generic applications table
--    Uncomment the following DELETE if you are confident migration succeeded

-- DELETE FROM applications WHERE LOWER(type) = 'curriculum' OR UPPER(itemCode) LIKE 'UQU%';
-- DELETE FROM applications WHERE LOWER(type) = 'subject' OR NOT (UPPER(itemCode) LIKE 'UQU%');

-- 5) Remove moved rows from subjects table (UQU rows) to avoid duplication
DELETE FROM subjects WHERE UPPER(subjectCode) LIKE 'UQU%';

COMMIT;

-- Notes:
-- 1) Backup the database before running this script.
-- 2) Review rows inserted into curriculum_applications and subject_applications
--    to ensure no duplicates; the ON DUPLICATE KEY behavior relies on the
--    unique key definitions (you may want to adjust indexes for deduplication).
-- 3) If you prefer an idempotent migration, run the INSERT ... SELECT steps
--    without the DELETEs, inspect results, then run DELETEs when satisfied.
