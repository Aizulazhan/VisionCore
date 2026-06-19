<?php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

$student_uid = $data['student_uid'];
$payment_amount = $data['payment_amount'];
$payment_method = $data['payment_method'];

try {

    $stmt = $pdo->prepare("
        INSERT INTO payments
        (student_uid, payment_amount, payment_method, payment_status)
        VALUES (?, ?, ?, 'Success')
    ");

    $stmt->execute([
        $student_uid,
        $payment_amount,
        $payment_method
    ]);

    echo json_encode([
        "status" => "success"
    ]);

} catch(PDOException $e) {

    http_response_code(500);

    echo json_encode([
        "status" => "error",
        "message" => $e->getMessage()
    ]);
}
?>