<?php
// get_registrations.php
require_once 'db.php';

$studentId = $_GET['studentId'] ?? $_GET['student_id'] ?? '';
if (empty($studentId)) {
    $data = json_decode(file_get_contents("php://input"), true);
    $studentId = $data['studentId'] ?? '';
}

if (empty($studentId)) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "studentId is required."]);
    exit();
}

try {
    $stmt = $pdo->prepare("SELECT * FROM registrations WHERE studentId = ? AND status = 'registered' ORDER BY registrationDate DESC");
    $stmt->execute([$studentId]);
    $registrations = $stmt->fetchAll();

    $existingRegistrationIds = array_map(
        function ($reg) {
            return $reg['registrationId'];
        },
        $registrations,
    );

    $stmt = $pdo->prepare(
        "SELECT ca.*, s.schedule AS subjectSchedule
         FROM curriculum_applications ca
         LEFT JOIN subjects s ON ca.itemId = s.subjectId
         WHERE ca.studentId = ? AND ca.status = 'approved'
         ORDER BY ca.approvalDate DESC"
    );
    $stmt->execute([$studentId]);
    $approvedCurriculums = $stmt->fetchAll();

    foreach ($approvedCurriculums as $app) {
        $syntheticId = $app['studentId'] . '_' . $app['itemId'];
        if (in_array($syntheticId, $existingRegistrationIds, true)) {
            continue;
        }

        $registrationDate = $app['approvalDate'] ?? $app['applicationDate'];
        $registrations[] = [
            'registrationId' => $syntheticId,
            'studentId' => $app['studentId'],
            'subjectId' => $app['itemId'],
            'subjectCode' => $app['itemCode'],
            'subjectName' => $app['itemName'],
            'creditHour' => (int)$app['credits'],
            'schedule' => $app['subjectSchedule'] ?? '',
            'registrationDate' => $registrationDate,
            'status' => 'registered',
        ];
    }

    foreach ($registrations as &$reg) {
        $reg['creditHour'] = (int)$reg['creditHour'];
    }

    echo json_encode([
        "success" => true,        // ← Flutter check ini
        "data" => $registrations  // ← Flutter expect 'data'
    ]);
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
