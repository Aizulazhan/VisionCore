<?php
// register_subject.php

require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (
    empty($data['studentId']) ||
    empty($data['subjectId']) ||
    empty($data['sectionId'])
) {
    http_response_code(400);

    echo json_encode([
        "status" => "error",
        "message" => "studentId, subjectId and sectionId are required."
    ]);

    exit();
}

$studentId = $data['studentId'];
$subjectId = $data['subjectId'];
$sectionId = $data['sectionId'];
$labId = $data['labId'];

try {

    // Start Transaction
    $pdo->beginTransaction();

    // =====================================================
    // 1. Check student status
    // =====================================================

    $stmt = $pdo->prepare("
        SELECT statusAdab, statusFee
        FROM users
        WHERE uid = ?
    ");

    $stmt->execute([$studentId]);

    $student = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$student) {

        $pdo->rollBack();

        http_response_code(404);

        echo json_encode([
            "status" => "error",
            "message" => "Student profile not found."
        ]);

        exit();
    }

    if ($student['statusAdab'] === 'Flagged') {

        $pdo->rollBack();

        http_response_code(403);

        echo json_encode([
            "status" => "error",
            "message" => "Registration blocked! Please clear your conduct status with Pusat Adab."
        ]);

        exit();
    }

    if ($student['statusFee'] === 'Outstanding') {

        $pdo->rollBack();

        http_response_code(403);

        echo json_encode([
            "status" => "error",
            "message" => "Registration blocked! Outstanding balance detected. Please settle your fees with the Treasury."
        ]);

        exit();
    }

    // =====================================================
    // 2. Fetch subject
    // =====================================================

    $stmt = $pdo->prepare("
        SELECT *
        FROM subjects
        WHERE subjectId = ?
        FOR UPDATE
    ");

    $stmt->execute([$subjectId]);

    $subject = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$subject) {

        $pdo->rollBack();

        http_response_code(404);

        echo json_encode([
            "status" => "error",
            "message" => "Subject not found."
        ]);

        exit();
    }

    if ($subject['status'] !== 'active') {

        $pdo->rollBack();

        http_response_code(400);

        echo json_encode([
            "status" => "error",
            "message" => "Registration period for this subject is inactive."
        ]);

        exit();
    }

    if ((int)$subject['availableSlot'] <= 0) {

        $pdo->rollBack();

        http_response_code(400);

        echo json_encode([
            "status" => "error",
            "message" => "No slots available! This subject is fully registered."
        ]);

        exit();
    }

    // =====================================================
    // 3. Validate Section
    // =====================================================

    $stmt = $pdo->prepare("
        SELECT *
        FROM sections
        WHERE section_id = ?
    ");

    $stmt->execute([$sectionId]);

    $section = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$section) {

        $pdo->rollBack();

        http_response_code(404);

        echo json_encode([
            "status" => "error",
            "message" => "Section not found."
        ]);

        exit();
    }

    // Pastikan section milik subject yang dipilih

    if ($section['subject_id'] !== $subjectId) {

        $pdo->rollBack();

        http_response_code(400);

        echo json_encode([
            "status" => "error",
            "message" => "Invalid section selected."
        ]);

        exit();
    }

    // Check capacity

    if ((int)$section['registered_count'] >= (int)$section['capacity']) {

        $pdo->rollBack();

        http_response_code(400);

        echo json_encode([
            "status" => "error",
            "message" => "Selected section is already full."
        ]);

        exit();
    }

    // =====================================================
    // 4. Check duplicate registration
    // =====================================================

    $regId = $studentId . '_' . $subjectId;

    $stmt = $pdo->prepare("
        SELECT registrationId
        FROM registrations
        WHERE registrationId = ?
        AND status = 'registered'
    ");

    $stmt->execute([$regId]);

    if ($stmt->fetch()) {

        $pdo->rollBack();

        http_response_code(400);

        echo json_encode([
            "status" => "error",
            "message" => "You have already registered for this subject."
        ]);

        exit();
    }

    // =====================================================
    // 5. Credit Hour Validation
    // =====================================================

    $stmt = $pdo->prepare("
        SELECT SUM(creditHour) AS totalCredits
        FROM registrations
        WHERE studentId = ?
        AND status = 'registered'
    ");

    $stmt->execute([$studentId]);

    $creditsResult = $stmt->fetch(PDO::FETCH_ASSOC);

    $currentCredits =
        (int)($creditsResult['totalCredits'] ?? 0);

    $newCreditHour =
        (int)$subject['creditHour'];

    if (($currentCredits + $newCreditHour) > 20) {

        $pdo->rollBack();

        http_response_code(400);

        echo json_encode([
            "status" => "error",
            "message" =>
            "Credit hour limit exceeded! You cannot register for more than 20 credit hours."
        ]);

        exit();
    }

    // =====================================================
    // 6. Update Subject Slot
    // =====================================================

    $stmt = $pdo->prepare("
        UPDATE subjects
        SET availableSlot = availableSlot - 1
        WHERE subjectId = ?
    ");

    $stmt->execute([$subjectId]);

    // =====================================================
    // 7. Update Section Count
    // =====================================================

    $stmt = $pdo->prepare("
        UPDATE sections
        SET registered_count = registered_count + 1
        WHERE section_id = ?
    ");

    $stmt->execute([$sectionId]);

    // =====================================================
    // 8. Insert Registration
    // =====================================================

    $stmt = $pdo->prepare("
        INSERT INTO registrations
        (
            registrationId,
            studentId,
            subjectId,
            sectionId,
            labId,
            subjectCode,
            subjectName,
            creditHour,
            schedule,
            status
        )
        VALUES
        (
            ?, ?, ?, ?, ?, ?, ?, ?, 'registered'
        )
    ");

    $stmt->execute([
        $regId,
        $studentId,
        $subjectId,
        $sectionId,
        $labId,
        $subject['subjectCode'],
        $subject['subjectName'],
        $newCreditHour,
        $subject['schedule']
    ]);

    // =====================================================
    // Commit
    // =====================================================

    $stmt = $pdo->prepare("
    UPDATE labs
    SET registered_count = registered_count + 1
    WHERE lab_id = ?
    ");

    $stmt->execute([$labId]);
    
    $pdo->commit();

    echo json_encode([
        "status" => "success",
        "message" => "Registered successfully.",
        "registrationId" => $regId
    ]);

} catch (Exception $e) {

    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    http_response_code(500);

    echo json_encode([
        "status" => "error",
        "message" => "Transaction failed: " . $e->getMessage()
    ]);
}
?>