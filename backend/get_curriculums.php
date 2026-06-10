<?php
// get_curriculums.php
require_once 'db.php';

try {
    $stmt = $pdo->query("SELECT * FROM curriculums ORDER BY subjectCode ASC");
    $subjects = $stmt->fetchAll();

    // Standardize types
    foreach ($subjects as &$subject) {
        $subject['creditHour'] = (int)$subject['creditHour'];
        $subject['availableSlot'] = (int)$subject['availableSlot'];
    }

    echo json_encode([
        "status" => "success",
        "subjects" => $subjects
    ]);
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
