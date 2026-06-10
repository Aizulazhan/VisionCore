<?php
// get_students.php
require_once 'db.php';

try {
    $stmt = $pdo->prepare("SELECT uid, name, matricId, email, programme, role, statusAdab, statusFee, createdAt FROM users WHERE role = 'student' ORDER BY name ASC");
    $stmt->execute();
    $students = $stmt->fetchAll();

    echo json_encode([
        "status" => "success",
        "students" => $students
    ]);
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
