<?php
// drop_subject.php
require_once 'db.php';

$data = json_decode(file_get_contents("php://input"), true);

if (empty($data['registrationId'])) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "registrationId is required."]);
    exit();
}

$registrationId = $data['registrationId'];

try {
    $pdo->beginTransaction();

    $stmt = $pdo->prepare("SELECT studentId, subjectId FROM registrations WHERE registrationId = ?");
    $stmt->execute([$registrationId]);
    $registration = $stmt->fetch();

    if (!$registration) {
        // If no registration row exists, check if this is a curriculum application
        // Parse studentId and itemId from registrationId (format: studentId_itemId)
        $parts = explode('_', $registrationId, 2);
        if (count($parts) === 2) {
            $studentId = $parts[0];
            $itemId = $parts[1];
            
            // Check if this is an approved curriculum application
            if (str_starts_with($itemId, 'cc_')) {
                $stmt = $pdo->prepare("SELECT id FROM curriculum_applications WHERE studentId = ? AND itemId = ? AND status = 'approved'");
                $stmt->execute([$studentId, $itemId]);
                $app = $stmt->fetch();
                
                if ($app) {
                    // Restore the slot for the curriculum offering
                    $stmt = $pdo->prepare("UPDATE curriculums SET availableSlot = availableSlot + 1 WHERE subjectId = ?");
                    $stmt->execute([$itemId]);
                    if ($stmt->rowCount() === 0) {
                        $pdo->rollBack();
                        http_response_code(404);
                        echo json_encode(["status" => "error", "message" => "Curriculum offering not found when restoring slot."]);
                        exit();
                    }
                    
                    // Delete the approved curriculum application
                    $stmt = $pdo->prepare("DELETE FROM curriculum_applications WHERE id = ?");
                    $stmt->execute([$app['id']]);
                    
                    $pdo->commit();
                    echo json_encode([
                        "status" => "success",
                        "message" => "Curriculum course dropped successfully."
                    ]);
                    exit();
                }
            }
        }
        
        $pdo->rollBack();
        http_response_code(404);
        echo json_encode(["status" => "error", "message" => "Registration or curriculum application not found."]); 
        exit();
    }

    $registrationSubjectId = $registration['subjectId'];
    $stmt = $pdo->prepare("DELETE FROM registrations WHERE registrationId = ?");
    $stmt->execute([$registrationId]);
    if ($stmt->rowCount() === 0) {
        $pdo->rollBack();
        http_response_code(400);
        echo json_encode(["status" => "error", "message" => "Failed to remove registration record."]);
        exit();
    }

    // 1b. If this registration came from an approved curriculum application, remove that application too
    if (str_starts_with($registrationSubjectId, 'cc_')) {
        $stmt = $pdo->prepare("DELETE FROM curriculum_applications WHERE studentId = ? AND itemId = ? AND status = 'approved'");
        $stmt->execute([$registration['studentId'], $registrationSubjectId]);
    }

    // 2. Increment available slot on the correct calendar table using the registration's subjectId
    if (str_starts_with($registrationSubjectId, 'cc_')) {
        $stmt = $pdo->prepare("UPDATE curriculums SET availableSlot = availableSlot + 1 WHERE subjectId = ?");
        $stmt->execute([$registrationSubjectId]);
    } else {
        $stmt = $pdo->prepare("UPDATE subjects SET availableSlot = availableSlot + 1 WHERE subjectId = ?");
        $stmt->execute([$registrationSubjectId]);
    }
    if ($stmt->rowCount() === 0) {
        $pdo->rollBack();
        http_response_code(404);
        echo json_encode(["status" => "error", "message" => "Calendar entry not found when restoring slot."]);
        exit();
    }

    $pdo->commit();

    echo json_encode([
        "status" => "success",
        "message" => "Subject dropped successfully."
    ]);
} catch (\Exception $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Transaction failed: " . $e->getMessage()]);
}
?>
