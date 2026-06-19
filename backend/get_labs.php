<?php
require_once 'db.php';

header('Content-Type: application/json');

if (!isset($_GET['sectionId'])) {
    echo json_encode([
        "status" => "error",
        "message" => "sectionId is required"
    ]);
    exit;
}

$sectionId = $_GET['sectionId'];

try {

    $stmt = $pdo->prepare("
        SELECT *
        FROM labs
        WHERE section_id = ?
        ORDER BY lab_name ASC
    ");

    $stmt->execute([$sectionId]);

    $labs = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "status" => "success",
        "labs" => $labs
    ]);

} catch (PDOException $e) {

    http_response_code(500);

    echo json_encode([
        "status" => "error",
        "message" => $e->getMessage()
    ]);
}
?>