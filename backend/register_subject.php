<?php
// register_subject.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (empty($data['studentId']) || empty($data['subjectId'])) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "studentId and subjectId are required."]);
    exit();
}

$studentId = $data['studentId'];
$subjectId = $data['subjectId'];

try {
    // Start Transaction
    $pdo->beginTransaction();

    // 1. Check student status
    $stmt = $pdo->prepare("SELECT statusAdab, statusFee FROM users WHERE uid = ?");
    $stmt->execute([$studentId]);
    $student = $stmt->fetch();

    if (!$student) {
        $pdo->rollBack();
        http_response_code(404);
        echo json_encode(["status" => "error", "message" => "Student profile not found."]);
        exit();
    }

    if ($student['statusAdab'] === 'Flagged') {
        $pdo->rollBack();
        http_response_code(403);
        echo json_encode(["status" => "error", "message" => "Registration blocked! Please clear your conduct status with Pusat Adab."]);
        exit();
    }

    if ($student['statusFee'] === 'Outstanding') {
        $pdo->rollBack();
        http_response_code(403);
        echo json_encode(["status" => "error", "message" => "Registration blocked! Outstanding balance detected. Please settle your fees with the Treasury."]);
        exit();
    }

    // 2. Fetch subject details (with locking)
    $stmt = $pdo->prepare("SELECT * FROM subjects WHERE subjectId = ? FOR UPDATE");
    $stmt->execute([$subjectId]);
    $subject = $stmt->fetch();

    if (!$subject) {
        $pdo->rollBack();
        http_response_code(404);
        echo json_encode(["status" => "error", "message" => "Subject not found."]);
        exit();
    }

    if ($subject['status'] !== 'active') {
        $pdo->rollBack();
        http_response_code(400);
        echo json_encode(["status" => "error", "message" => "Registration period for this subject is inactive."]);
        exit();
    }

    if ((int)$subject['availableSlot'] <= 0) {
        $pdo->rollBack();
        http_response_code(400);
        echo json_encode(["status" => "error", "message" => "No slots available! This subject is fully registered."]);
        exit();
    }

    // 3. Check duplicate registration
    $regId = $studentId . '_' . $subjectId;
    $stmt = $pdo->prepare("SELECT registrationId FROM registrations WHERE registrationId = ? AND status = 'registered'");
    $stmt->execute([$regId]);
    if ($stmt->fetch()) {
        $pdo->rollBack();
        http_response_code(400);
        echo json_encode(["status" => "error", "message" => "You have already registered for this subject."]);
        exit();
    }

    // 4. Calculate total credit hours
    $stmt = $pdo->prepare("SELECT SUM(creditHour) as totalCredits FROM registrations WHERE studentId = ? AND status = 'registered'");
    $stmt->execute([$studentId]);
    $creditsResult = $stmt->fetch();
    $currentCredits = (int)($creditsResult['totalCredits'] ?? 0);
    $newCreditHour = (int)$subject['creditHour'];

    if ($currentCredits + $newCreditHour > 20) {
        $pdo->rollBack();
        http_response_code(400);
        echo json_encode([
            "status" => "error", 
            "message" => "Credit hour limit exceeded! You cannot register for more than 20 credit hours (Currently: $currentCredits, Adding: $newCreditHour)."
        ]);
        exit();
    }

    // 5. Decrement available slot
    $stmt = $pdo->prepare("UPDATE subjects SET availableSlot = availableSlot - 1 WHERE subjectId = ?");
    $stmt->execute([$subjectId]);

    // 6. Insert registration record
    $stmt = $pdo->prepare("INSERT INTO registrations (registrationId, studentId, subjectId, subjectCode, subjectName, creditHour, schedule, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'registered')");
    $stmt->execute([$regId, $studentId, $subjectId, $subject['subjectCode'], $subject['subjectName'], $newCreditHour, $subject['schedule']]);

    // Commit Transaction
    $pdo->commit();

    echo json_encode([
        "status" => "success",
        "message" => "Registered successfully.",
        "registrationId" => $regId
    ]);

} catch (\Exception $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Transaction failed: " . $e->getMessage()]);
}
?>
