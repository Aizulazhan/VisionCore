<?php
// update_fees.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (empty($data['uid']) || empty($data['status'])) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "uid and status are required."]);
    exit();
}

$uid = $data['uid'];
$status = $data['status']; // 'Paid' or 'Outstanding'

try {
    $stmt = $pdo->prepare("UPDATE users SET statusFee = ? WHERE uid = ? AND role = 'student'");
    $stmt->execute([$status, $uid]);

    echo json_encode([
        "status" => "success",
        "message" => "Fee status updated successfully to $status."
    ]);
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
