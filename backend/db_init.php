<?php
/**
 * Database initialization script - creates missing tables
 * Run this once to set up the applications table
 */
require_once 'db.php';

header('Content-Type: application/json');

try {
    // Check if applications table exists
    $tableCheck = "SHOW TABLES LIKE 'applications'";
    $result = $conn->query($tableCheck);
    
    if ($result && $result->num_rows === 0) {
        // Table doesn't exist, create it
        $createTableSQL = "
        CREATE TABLE `applications` (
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
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        ";
        
        if ($conn->query($createTableSQL) === TRUE) {
            echo json_encode([
                'success' => true,
                'message' => 'Applications table created successfully'
            ]);
        } else {
            throw new Exception('Failed to create table: ' . $conn->error);
        }
    } else {
        echo json_encode([
            'success' => true,
            'message' => 'Applications table already exists'
        ]);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage()
    ]);
}
?>
