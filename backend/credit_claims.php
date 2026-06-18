<?php
require_once 'db.php';

try {

    $action = $_GET['action'] ?? '';

    if ($action === 'submit_claim') {

    $data = json_decode(file_get_contents('php://input'), true);

    $studentId = $data['studentId'] ?? '';
    $activityId = $data['activityId'] ?? '';
    $creditValue = $data['creditValue'] ?? 0;

    if (empty($studentId) || empty($activityId)) {
        http_response_code(400);

        echo json_encode([
            'success' => false,
            'error' => 'Missing fields'
        ]);
        exit;
    }
$check = $pdo->prepare("
    SELECT claim_id
    FROM credit_claims
    WHERE student_id = ?
    AND activity_id = ?
");

$check->execute([
    $studentId,
    $activityId
]);

if ($check->fetch()) {
    echo json_encode([
        'success' => false,
        'error' => 'You have already claimed this activity'
    ]);
    exit;
}
    $stmt = $pdo->prepare("
        INSERT INTO credit_claims
        (student_id, activity_id, claim_date, claim_status, credit_value)
        VALUES (?, ?, NOW(), 'Pending', ?)
    ");

    $stmt->execute([
        $studentId,
        $activityId,
        $creditValue
    ]);

    echo json_encode([
        'success' => true,
        'message' => 'Claim submitted successfully'
    ]);

    exit;
}
    if ($action === 'get_claims') {

        $stmt = $pdo->query("
            SELECT *
            FROM credit_claims
            ORDER BY claim_date DESC
        ");

        $claims = $stmt->fetchAll();

        echo json_encode([
            'success' => true,
            'data' => $claims
        ]);
        exit;
    }

    echo json_encode([
        'success' => false,
        'error' => 'Invalid action'
    ]);

} catch (Exception $e) {

    http_response_code(500);

    echo json_encode([
        'success' => false,
        'error' => $e->getMessage()
    ]);
}
?>