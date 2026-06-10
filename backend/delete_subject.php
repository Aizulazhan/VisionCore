<?php
// delete_subject.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (empty($data['subjectId'])) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "subjectId is required."]);
    exit();
}

$subjectId = $data['subjectId'];

try {
    $stmt = $pdo->prepare("DELETE FROM subjects WHERE subjectId = ?");
    $stmt->execute([$subjectId]);

    echo json_encode([
        "status" => "success",
        "message" => "Subject deleted successfully."
    ]);
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
