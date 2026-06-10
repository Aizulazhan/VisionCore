<?php
// toggle_subject_status.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (empty($data['subjectId']) || empty($data['currentStatus'])) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "subjectId and currentStatus are required."]);
    exit();
}

$subjectId = $data['subjectId'];
$currentStatus = $data['currentStatus'];
$newStatus = ($currentStatus === 'active') ? 'inactive' : 'active';

try {
    $stmt = $pdo->prepare("UPDATE subjects SET status = ? WHERE subjectId = ?");
    $stmt->execute([$newStatus, $subjectId]);

    echo json_encode([
        "status" => "success",
        "message" => "Subject status updated to $newStatus.",
        "status" => $newStatus
    ]);
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
