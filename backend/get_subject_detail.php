<?php
// get_subject_detail.php
require_once 'db.php';

// Accept either GET or POST parameter 'subjectId' or 'subjectCode'
$subjectId = $_GET['subjectId'] ?? $_POST['subjectId'] ?? null;
$subjectCode = $_GET['subjectCode'] ?? $_POST['subjectCode'] ?? null;

if (empty($subjectId) && empty($subjectCode)) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "subjectId or subjectCode required"]);
    exit;
}

try {
    $curriculum = null;
    $subject = null;

    if (!empty($subjectId)) {
        $stmt = $pdo->prepare("SELECT * FROM curriculums WHERE subjectId = :id LIMIT 1");
        $stmt->execute([':id' => $subjectId]);
        $curriculum = $stmt->fetch(PDO::FETCH_ASSOC);

        // Try subject ref by subjectId first, then fallback to subjectCode from curriculum if available.
        $stmt = $pdo->prepare("SELECT * FROM subjects WHERE subjectId = :id LIMIT 1");
        $stmt->execute([':id' => $subjectId]);
        $subject = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$subject && $curriculum && !empty($curriculum['subjectCode'])) {
            $stmt = $pdo->prepare("SELECT * FROM subjects WHERE subjectCode = :code LIMIT 1");
            $stmt->execute([':code' => $curriculum['subjectCode']]);
            $subject = $stmt->fetch(PDO::FETCH_ASSOC);
        }
    } else {
        $stmt = $pdo->prepare("SELECT * FROM curriculums WHERE subjectCode = :code LIMIT 1");
        $stmt->execute([':code' => $subjectCode]);
        $curriculum = $stmt->fetch(PDO::FETCH_ASSOC);

        $stmt = $pdo->prepare("SELECT * FROM subjects WHERE subjectCode = :code LIMIT 1");
        $stmt->execute([':code' => $subjectCode]);
        $subject = $stmt->fetch(PDO::FETCH_ASSOC);
    }

    if (!$curriculum && !$subject) {
        http_response_code(404);
        echo json_encode(["status" => "error", "message" => "Subject not found"]);
        exit;
    }

    $result = $subject ?: $curriculum;
    $source = $curriculum ? ($subject ? 'both' : 'curriculum') : 'subject';

    if ($curriculum && $subject) {
        // Keep subject as a fallback, and overwrite only with non-empty curriculum values.
        $result = $subject;
        foreach (['subjectId', 'subjectCode', 'subjectName', 'creditHour', 'availableSlot', 'totalSlot', 'schedule', 'venue', 'lecturer', 'subjectDescription', 'status'] as $key) {
            if (isset($curriculum[$key]) && $curriculum[$key] !== '') {
                $result[$key] = $curriculum[$key];
            }
        }
    }

    // Normalize numeric fields
    $result['creditHour'] = isset($result['creditHour']) ? (int)$result['creditHour'] : 0;
    $result['availableSlot'] = isset($result['availableSlot']) ? (int)$result['availableSlot'] : 0;
    $result['totalSlot'] = isset($result['totalSlot']) ? (int)$result['totalSlot'] : 0;

    // Ensure keys expected by the Flutter app exist
    $result['subjectId'] = $result['subjectId'] ?? '';
    $result['subjectCode'] = $result['subjectCode'] ?? '';
    $result['subjectName'] = $result['subjectName'] ?? '';
    $result['subjectDescription'] = $result['subjectDescription'] ?? $result['description'] ?? '';
    $result['schedule'] = $result['schedule'] ?? '';
    $result['venue'] = $result['venue'] ?? '';
    $result['lecturer'] = $result['lecturer'] ?? '';
    $result['status'] = $result['status'] ?? ($result['subjectStatus'] ?? 'active');

    echo json_encode(["status" => "success", "source" => $source, "subject" => $result]);
} catch (\PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Database error: " . $e->getMessage()]);
}

