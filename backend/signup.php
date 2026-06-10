<?php
// signup.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (
    empty($data['name']) ||
    empty($data['matricId']) ||
    empty($data['email']) ||
    empty($data['password']) ||
    empty($data['programme']) ||
    empty($data['role'])
) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Incomplete details. All fields are required."]);
    exit();
}

$name = trim($data['name']);
$matricId = strtoupper(trim($data['matricId']));
$email = strtolower(trim($data['email']));
$password = $data['password'];
$programme = trim($data['programme']);
$role = trim($data['role']);

// Default values for student flags
$statusAdab = 'Cleared';
$statusFee = 'Paid';

try {
    // 1. Check duplicate matricId
    $stmt = $pdo->prepare("SELECT uid FROM users WHERE matricId = ?");
    $stmt->execute([$matricId]);
    if ($stmt->fetch()) {
        http_response_code(400);
        $idLabel = $role === 'student' ? 'Matric ID' : 'Staff ID';
        echo json_encode(["status" => "error", "message" => "$idLabel is already registered by another user."]);
        exit();
    }

    // 2. Check duplicate email
    $stmt = $pdo->prepare("SELECT uid FROM users WHERE email = ?");
    $stmt->execute([$email]);
    if ($stmt->fetch()) {
        http_response_code(400);
        echo json_encode(["status" => "error", "message" => "The email address is already in use by another account."]);
        exit();
    }

    // 3. Generate unique user ID
    $uid = 'usr_' . bin2hex(random_bytes(16));

    // 4. Hash password
    $passwordHash = password_hash($password, PASSWORD_BCRYPT);

    // 5. Insert new user
    $stmt = $pdo->prepare("INSERT INTO users (uid, name, matricId, email, password, programme, role, statusAdab, statusFee) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
    $stmt->execute([$uid, $name, $matricId, $email, $passwordHash, $programme, $role, $statusAdab, $statusFee]);

    // Fetch the newly created user (excluding password)
    $stmt = $pdo->prepare("SELECT uid, name, matricId, email, programme, role, statusAdab, statusFee, createdAt FROM users WHERE uid = ?");
    $stmt->execute([$uid]);
    $user = $stmt->fetch();

    echo json_encode([
        "status" => "success",
        "message" => "Registration successful.",
        "user" => $user
    ]);
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
