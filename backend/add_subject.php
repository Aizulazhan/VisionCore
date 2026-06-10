<?php
// add_subject.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (
    empty($data['subjectCode']) ||
    empty($data['subjectName']) ||
    !isset($data['creditHour']) ||
    empty($data['lecturer']) ||
    empty($data['venue']) ||
    empty($data['schedule']) ||
    !isset($data['availableSlot'])
) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Incomplete details. All fields are required."]);
    exit();
}

$subjectCode = strtoupper(trim($data['subjectCode']));
$subjectName = trim($data['subjectName']);
$creditHour = (int)$data['creditHour'];
$lecturer = trim($data['lecturer']);
$venue = trim($data['venue']);
$schedule = trim($data['schedule']);
$availableSlot = (int)$data['availableSlot'];
$status = 'active';
$type = isset($data['type']) ? trim($data['type']) : 'subject';

try {
    if ($type === 'curriculum') {
        // Insert into curriculums table
        $stmt = $pdo->prepare("SELECT subjectId FROM curriculums WHERE subjectCode = ?");
        $stmt->execute([$subjectCode]);
        if ($stmt->fetch()) {
            http_response_code(400);
            echo json_encode(["status" => "error", "message" => "Curriculum code is already in use."]);
            exit();
        }

        $subjectId = 'cc_' . bin2hex(random_bytes(8));

        $stmt = $pdo->prepare("INSERT INTO curriculums (subjectId, subjectCode, subjectName, creditHour, lecturer, venue, schedule, availableSlot, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
        $stmt->execute([$subjectId, $subjectCode, $subjectName, $creditHour, $lecturer, $venue, $schedule, $availableSlot, $status]);

        echo json_encode([
            "status" => "success",
            "message" => "Curriculum added successfully.",
            "subjectId" => $subjectId
        ]);
    } else {
        // Check if code exists in subjects
        $stmt = $pdo->prepare("SELECT subjectId FROM subjects WHERE subjectCode = ?");
        $stmt->execute([$subjectCode]);
        if ($stmt->fetch()) {
            http_response_code(400);
            echo json_encode(["status" => "error", "message" => "Subject code is already in use."]);
            exit();
        }

        $subjectId = 'sub_' . bin2hex(random_bytes(8));

        $stmt = $pdo->prepare("INSERT INTO subjects (subjectId, subjectCode, subjectName, creditHour, lecturer, venue, schedule, availableSlot, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
        $stmt->execute([$subjectId, $subjectCode, $subjectName, $creditHour, $lecturer, $venue, $schedule, $availableSlot, $status]);

        echo json_encode([
            "status" => "success",
            "message" => "Subject added successfully.",
            "subjectId" => $subjectId
        ]);
    }
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}
?>
