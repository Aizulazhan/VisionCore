<?php

require_once 'db.php';

$subjectId = $_GET['subjectId'] ?? '';

if (empty($subjectId)) {
    echo json_encode([
        "status" => "error",
        "message" => "subjectId required"
    ]);
    exit();
}

$stmt = $pdo->prepare("
SELECT *
FROM sections
WHERE subject_id = ?
ORDER BY section_name
");

$stmt->execute([$subjectId]);

echo json_encode([
    "status" => "success",
    "sections" => $stmt->fetchAll(PDO::FETCH_ASSOC)
]);