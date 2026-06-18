<?php
require_once 'db.php';

$uid = $_GET['uid'] ?? '';

if (empty($uid)) {
    echo json_encode([
        "status" => "error",
        "message" => "UID required"
    ]);
    exit();
}

try {
    $stmt = $pdo->prepare("
        SELECT uid,name,matricId,email,programme,
               role,statusAdab,statusFee,createdAt
        FROM users
        WHERE uid = ?
    ");

    $stmt->execute([$uid]);

    $user = $stmt->fetch();

    if ($user) {
        echo json_encode([
            "status" => "success",
            "user" => $user
        ]);
    } else {
        echo json_encode([
            "status" => "error",
            "message" => "User not found"
        ]);
    }

} catch(PDOException $e) {
    echo json_encode([
        "status" => "error",
        "message" => $e->getMessage()
    ]);
}
?>