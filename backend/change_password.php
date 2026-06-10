<?php
// change_password.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (empty($data['uid']) || empty($data['currentPassword']) || empty($data['newPassword'])) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "All fields (uid, currentPassword, newPassword) are required."]);
    exit();
}

$uid = $data['uid'];
$currentPassword = $data['currentPassword'];
$newPassword = $data['newPassword'];

try {
    $stmt = $pdo->prepare("SELECT password FROM users WHERE uid = ?");
    $stmt->execute([$uid]);
    $user = $stmt->fetch();

    if ($user && password_verify($currentPassword, $user['password'])) {
        $newPasswordHash = password_hash($newPassword, PASSWORD_BCRYPT);
        $updateStmt = $pdo->prepare("UPDATE users SET password = ? WHERE uid = ?");
        $updateStmt->execute([$newPasswordHash, $uid]);

        echo json_encode([
            "status" => "success",
            "message" => "Password updated successfully."
        ]);
    } else {
        http_response_code(401);
        echo json_encode(["status" => "error", "message" => "The current password provided is incorrect."]);
    }
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
