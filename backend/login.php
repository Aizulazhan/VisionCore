<?php
// login.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (empty($data['matricId']) || empty($data['password'])) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Matric/Staff ID and password are required."]);
    exit();
}

$matricId = trim($data['matricId']);
$password = $data['password'];

try {
    $stmt = $pdo->prepare("SELECT uid, name, matricId, email, password, programme, role, statusAdab, statusFee, createdAt FROM users WHERE matricId = ?");
    $stmt->execute([$matricId]);
    $user = $stmt->fetch();

    if ($user && password_verify($password, $user['password'])) {
        // Remove password hash from response
        unset($user['password']);
        echo json_encode([
            "status" => "success",
            "message" => "Login successful.",
            "user" => $user
        ]);
    } else {
        http_response_code(401);
        echo json_encode(["status" => "error", "message" => "Invalid Matric/Staff ID or password."]);
    }
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
