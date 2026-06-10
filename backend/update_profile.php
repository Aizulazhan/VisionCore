<?php
// update_profile.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (empty($data['uid']) || empty($data['name']) || empty($data['programme'])) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "All fields (uid, name, programme) are required."]);
    exit();
}

$uid = $data['uid'];
$name = trim($data['name']);
$programme = trim($data['programme']);

try {
    $stmt = $pdo->prepare("UPDATE users SET name = ?, programme = ? WHERE uid = ?");
    $stmt->execute([$name, $programme, $uid]);

    // Fetch the updated user profile
    $stmt = $pdo->prepare("SELECT uid, name, matricId, email, programme, role, statusAdab, statusFee, createdAt FROM users WHERE uid = ?");
    $stmt->execute([$uid]);
    $user = $stmt->fetch();

    if ($user) {
        echo json_encode([
            "status" => "success",
            "message" => "Profile updated successfully.",
            "user" => $user
        ]);
    } else {
        http_response_code(404);
        echo json_encode(["status" => "error", "message" => "User not found."]);
    }
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
