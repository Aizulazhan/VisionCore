<?php
require_once 'db.php';

try {

    $stmt = $pdo->query("
        SELECT *
        FROM activities
        ORDER BY activity_id DESC
    ");

    $activities = $stmt->fetchAll();

    echo json_encode([
        'success' => true,
        'data' => $activities
    ]);

} catch (Exception $e) {

    http_response_code(500);

    echo json_encode([
        'success' => false,
        'error' => $e->getMessage()
    ]);
}
?>