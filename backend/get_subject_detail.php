<?php

require_once 'db.php';

if (!isset($_GET['subjectId'])) {
    http_response_code(400);
    echo json_encode([
        "status" => "error",
        "message" => "subjectId is required"
    ]);
    exit();
}

$subjectId = $_GET['subjectId'];

try {

    $stmt = $pdo->prepare("
        SELECT *
        FROM subjects
        WHERE subjectId = ?
    ");

    $stmt->execute([$subjectId]);

    $subject = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$subject) {

        http_response_code(404);

        echo json_encode([
            "status" => "error",
            "message" => "Subject not found"
        ]);

        exit();
    }

    $subject['creditHour'] =
        (int)$subject['creditHour'];

    $subject['availableSlot'] =
        (int)$subject['availableSlot'];

    echo json_encode([
        "status" => "success",
        "subject" => $subject
    ]);

} catch(PDOException $e){

    http_response_code(500);

    echo json_encode([
        "status" => "error",
        "message" => $e->getMessage()
    ]);
}