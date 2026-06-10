<?php
// update_conduct.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (empty($data['uid']) || empty($data['status'])) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "uid and status are required."]);
    exit();
}

$uid = $data['uid'];
$status = $data['status']; // 'Cleared' or 'Flagged'

try {
    $stmt = $pdo->prepare("UPDATE users SET statusAdab = ? WHERE uid = ? AND role = 'student'");
    $stmt->execute([$status, $uid]);

    echo json_encode([
        "status" => "success",
        "message" => "Conduct status updated successfully to $status."
    ]);
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
