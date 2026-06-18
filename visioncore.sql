-- VisionCore - UMPSA Student Academic Management System Database Dump
-- Compatible with phpMyAdmin (MySQL/MariaDB)

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `visioncore_db`
--
CREATE DATABASE IF NOT EXISTS `visioncore_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `visioncore_db`;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE IF NOT EXISTS `users` (
  `uid` varchar(128) NOT NULL,
  `name` varchar(255) NOT NULL,
  `matricId` varchar(50) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `programme` varchar(255) NOT NULL,
  `role` varchar(50) NOT NULL DEFAULT 'student',
  `statusAdab` varchar(50) NOT NULL DEFAULT 'Cleared',
  `statusFee` varchar(50) NOT NULL DEFAULT 'Paid',
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`uid`),
  UNIQUE KEY `matricId` (`matricId`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `subjects`
--

CREATE TABLE IF NOT EXISTS `subjects` (
  `subjectId` varchar(128) NOT NULL,
  `subjectCode` varchar(50) NOT NULL,
  `subjectName` varchar(255) NOT NULL,
  `creditHour` int(11) NOT NULL,
  `lecturer` varchar(255) NOT NULL,
  `venue` varchar(255) NOT NULL,
  `schedule` varchar(255) NOT NULL,
  `availableSlot` int(11) NOT NULL,
  `status` varchar(50) NOT NULL DEFAULT 'active',
  PRIMARY KEY (`subjectId`),
  UNIQUE KEY `subjectCode` (`subjectCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `curriculums`
--

CREATE TABLE IF NOT EXISTS `curriculums` (
  `subjectId` varchar(128) NOT NULL,
  `subjectCode` varchar(50) NOT NULL,
  `subjectName` varchar(255) NOT NULL,
  `creditHour` int(11) NOT NULL,
  `lecturer` varchar(255) NOT NULL,
  `venue` varchar(255) NOT NULL,
  `schedule` varchar(255) NOT NULL,
  `availableSlot` int(11) NOT NULL,
  `status` varchar(50) NOT NULL DEFAULT 'active',
  PRIMARY KEY (`subjectId`),
  UNIQUE KEY `subjectCode` (`subjectCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `subject_applications`
--

CREATE TABLE IF NOT EXISTS `subject_applications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `studentId` varchar(128) NOT NULL,
  `studentName` varchar(255) NOT NULL,
  `studentMatricId` varchar(50) NOT NULL,
  `itemId` varchar(128) NOT NULL,
  `itemCode` varchar(50) NOT NULL,
  `itemName` varchar(255) NOT NULL,
  `credits` int(11) NOT NULL,
  `status` varchar(50) NOT NULL DEFAULT 'pending',
  `applicationDate` timestamp NOT NULL DEFAULT current_timestamp(),
  `approvalDate` timestamp NULL,
  `approvalNotes` text,
  PRIMARY KEY (`id`),
  KEY `studentId` (`studentId`),
  KEY `itemId` (`itemId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `curriculum_applications`
--

CREATE TABLE IF NOT EXISTS `curriculum_applications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `studentId` varchar(128) NOT NULL,
  `studentName` varchar(255) NOT NULL,
  `studentMatricId` varchar(50) NOT NULL,
  `itemId` varchar(128) NOT NULL,
  `itemCode` varchar(50) NOT NULL,
  `itemName` varchar(255) NOT NULL,
  `credits` int(11) NOT NULL,
  `status` varchar(50) NOT NULL DEFAULT 'pending',
  `applicationDate` timestamp NOT NULL DEFAULT current_timestamp(),
  `approvalDate` timestamp NULL,
  `approvalNotes` text,
  PRIMARY KEY (`id`),
  KEY `studentId` (`studentId`),
  KEY `itemId` (`itemId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `subjects`
--

INSERT INTO `subjects` (`subjectId`, `subjectCode`, `subjectName`, `creditHour`, `lecturer`, `venue`, `schedule`, `availableSlot`, `status`) VALUES
('sub_01', 'SE3103', 'Mobile Application Development', 3, 'Dr. Ahmad Rizal', 'Lab Web & Mobile, FK', 'Monday 8:00 AM - 11:00 AM', 45, 'active'),
('sub_02', 'SE3113', 'Software Engineering Project', 4, 'Assoc. Prof. Dr. Noraziah', 'Dewan Kuliah 2, FK', 'Tuesday 2:00 PM - 5:00 PM', 30, 'active'),
('sub_03', 'SE3123', 'Cloud Computing Technologies', 3, 'Dr. Mazlina Abdul Majid', 'Lab Cloud, FK', 'Wednesday 10:00 AM - 1:00 PM', 40, 'active'),
('sub_04', 'SE2133', 'Database Systems & Design', 3, 'Dr. Rizal Mohd', 'Lab Database, FK', 'Thursday 9:00 AM - 12:00 PM', 50, 'active'),
('sub_05', 'SE2143', 'Web Application Development', 3, 'Madam Saliza', 'Lab Software, FK', 'Friday 8:00 AM - 11:00 AM', 2, 'active'),
('sub_06', 'SE4103', 'Multimedia & Graphic Design', 3, 'Dr. Faisal', 'Dewan Kuliah 1, FK', 'Thursday 2:00 PM - 5:00 PM', 25, 'active'),
('sub_07', 'SE4123', 'Cybersecurity & Ethical Hacking', 3, 'Dr. Hafizah', 'Lab Network, FK', 'Wednesday 2:00 PM - 5:00 PM', 0, 'active');

-- --------------------------------------------------------

--
-- Table structure for table `registrations`
--

CREATE TABLE IF NOT EXISTS `registrations` (
  `registrationId` varchar(255) NOT NULL,
  `studentId` varchar(128) NOT NULL,
  `subjectId` varchar(128) NOT NULL,
  `subjectCode` varchar(50) NOT NULL,
  `subjectName` varchar(255) NOT NULL,
  `creditHour` int(11) NOT NULL,
  `schedule` varchar(255) NOT NULL,
  `registrationDate` timestamp NOT NULL DEFAULT current_timestamp(),
  `status` varchar(50) NOT NULL DEFAULT 'registered',
  PRIMARY KEY (`registrationId`),
  KEY `studentId` (`studentId`),
  KEY `subjectId` (`subjectId`),
  CONSTRAINT `fk_registrations_users` FOREIGN KEY (`studentId`) REFERENCES `users` (`uid`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `applications`
--

CREATE TABLE IF NOT EXISTS `applications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `studentId` varchar(128) NOT NULL,
  `studentName` varchar(255) NOT NULL,
  `studentMatricId` varchar(50) NOT NULL,
  `type` varchar(50) NOT NULL,
  `itemId` varchar(128) NOT NULL,
  `itemCode` varchar(50) NOT NULL,
  `itemName` varchar(255) NOT NULL,
  `credits` int(11) NOT NULL,
  `status` varchar(50) NOT NULL DEFAULT 'pending',
  `applicationDate` timestamp NOT NULL DEFAULT current_timestamp(),
  `approvalDate` timestamp NULL,
  `approvalNotes` text,
  PRIMARY KEY (`id`),
  KEY `studentId` (`studentId`),
  KEY `status` (`status`),
  KEY `type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `activities`
--

CREATE TABLE IF NOT EXISTS `activities` (
  `activity_id` int(11) NOT NULL,
  `activity_name` varchar(150) NOT NULL,
  `activity_category` varchar(100) DEFAULT NULL,
  `activity_date` date DEFAULT NULL,
  `credit_value` decimal(3,1) DEFAULT NULL,
  `eligibility_status` enum('Eligible','Not Eligible') DEFAULT 'Eligible'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

ALTER TABLE `activities`
  ADD PRIMARY KEY (`activity_id`);

ALTER TABLE `activities`
  MODIFY `activity_id` int(11) NOT NULL AUTO_INCREMENT;



-- --------------------------------------------------------

--
-- Table structure for table `attendance`
--

CREATE TABLE IF NOT EXISTS `attendance` (
  `attendance_id` int(11) NOT NULL,
  `student_id` varchar(128) NOT NULL,
  `activity_id` int(11) NOT NULL,
  `attendance_status` enum('Present','Absent') DEFAULT 'Absent',
  `verification_date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

ALTER TABLE `attendance`
  ADD PRIMARY KEY (`attendance_id`),
  ADD KEY `activity_id` (`activity_id`);

ALTER TABLE `attendance`
  MODIFY `attendance_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `attendance`
  ADD CONSTRAINT `attendance_ibfk_1`
  FOREIGN KEY (`activity_id`)
  REFERENCES `activities` (`activity_id`);



-- --------------------------------------------------------

--
-- Table structure for table `credit_claims`
--

CREATE TABLE IF NOT EXISTS `credit_claims` (
  `claim_id` int(11) NOT NULL,
  `student_id` varchar(128) NOT NULL,
  `activity_id` int(11) NOT NULL,
  `claim_date` date DEFAULT NULL,
  `claim_status` enum('Pending','Approved','Rejected') DEFAULT 'Pending',
  `credit_value` decimal(3,1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

ALTER TABLE `credit_claims`
  ADD PRIMARY KEY (`claim_id`),
  ADD KEY `activity_id` (`activity_id`);

ALTER TABLE `credit_claims`
  MODIFY `claim_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `credit_claims`
  ADD CONSTRAINT `credit_claims_ibfk_1`
  FOREIGN KEY (`activity_id`)
  REFERENCES `activities` (`activity_id`);


-- --------------------------------------------------------

--
-- Table structure for table `credit_approvals`
--

CREATE TABLE IF NOT EXISTS `credit_approvals` (
  `approval_id` int(11) NOT NULL,
  `claim_id` int(11) NOT NULL,
  `approval_status` enum('Approved','Rejected') DEFAULT NULL,
  `approval_date` date DEFAULT NULL,
  `approval_remarks` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

ALTER TABLE `credit_approvals`
  ADD PRIMARY KEY (`approval_id`),
  ADD KEY `claim_id` (`claim_id`);

ALTER TABLE `credit_approvals`
  MODIFY `approval_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `credit_approvals`
  ADD CONSTRAINT `credit_approvals_ibfk_1`
  FOREIGN KEY (`claim_id`)
  REFERENCES `credit_claims` (`claim_id`);

COMMIT;


