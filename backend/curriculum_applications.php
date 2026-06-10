<?php
require_once 'db.php';

try {
    $action = $_GET['action'] ?? '';

    if ($action === 'get_pending') {
        $stmt = $pdo->query("SELECT * FROM curriculum_applications WHERE status = 'pending' ORDER BY applicationDate DESC");
        $rows = $stmt->fetchAll();
        $apps = [];
        foreach ($rows as $r) {
            $apps[] = [
                'applicationId' => $r['id'],
                'studentId' => $r['studentId'],
                'studentName' => $r['studentName'],
                'studentMatricId' => $r['studentMatricId'],
                'type' => 'curriculum',
                'itemId' => $r['itemId'],
                'itemCode' => $r['itemCode'],
                'itemName' => $r['itemName'],
                'credits' => (int)$r['credits'],
                'status' => $r['status'],
                'applicationDate' => $r['applicationDate'],
            ];
        }
        echo json_encode(['success' => true, 'data' => $apps]);
        exit;
    }

    if ($action === 'get_approved') {
        $stmt = $pdo->query("SELECT * FROM curriculum_applications WHERE status = 'approved' ORDER BY approvalDate DESC LIMIT 50");
        $rows = $stmt->fetchAll();
        $apps = [];
        foreach ($rows as $r) {
            $apps[] = [
                'applicationId' => $r['id'],
                'studentId' => $r['studentId'],
                'studentName' => $r['studentName'],
                'studentMatricId' => $r['studentMatricId'],
                'type' => 'curriculum',
                'itemId' => $r['itemId'],
                'itemCode' => $r['itemCode'],
                'itemName' => $r['itemName'],
                'credits' => (int)$r['credits'],
                'status' => $r['status'],
                'applicationDate' => $r['applicationDate'],
                'approvalDate' => $r['approvalDate'],
            ];
        }
        echo json_encode(['success' => true, 'data' => $apps]);
        exit;
    }

    if ($action === 'get_rejected') {
        $stmt = $pdo->query("SELECT * FROM curriculum_applications WHERE status = 'rejected' ORDER BY approvalDate DESC LIMIT 50");
        $rows = $stmt->fetchAll();
        $apps = [];
        foreach ($rows as $r) {
            $apps[] = [
                'applicationId' => $r['id'],
                'studentId' => $r['studentId'],
                'studentName' => $r['studentName'],
                'studentMatricId' => $r['studentMatricId'],
                'type' => 'curriculum',
                'itemId' => $r['itemId'],
                'itemCode' => $r['itemCode'],
                'itemName' => $r['itemName'],
                'credits' => (int)$r['credits'],
                'status' => $r['status'],
                'applicationDate' => $r['applicationDate'],
                'approvalDate' => $r['approvalDate'],
                'approvalNotes' => $r['approvalNotes'],
            ];
        }
        echo json_encode(['success' => true, 'data' => $apps]);
        exit;
    }

    if ($action === 'get_by_student') {
        $studentId = $_GET['studentId'] ?? '';
        if (empty($studentId)) {
            http_response_code(400);
            echo json_encode(['success' => false, 'error' => 'studentId required']);
            exit;
        }

        $stmt = $pdo->prepare(
            "SELECT ca.*, s.schedule AS schedule, s.venue AS venue, s.lecturer AS lecturer
             FROM curriculum_applications ca
             LEFT JOIN subjects s ON ca.itemId = s.subjectId
             WHERE ca.studentId = ?
             ORDER BY ca.applicationDate DESC"
        );
        $stmt->execute([$studentId]);
        $rows = $stmt->fetchAll();
        $apps = [];
        foreach ($rows as $r) {
            $apps[] = [
                'applicationId' => $r['id'],
                'studentId' => $r['studentId'],
                'studentName' => $r['studentName'],
                'studentMatricId' => $r['studentMatricId'],
                'type' => 'curriculum',
                'itemId' => $r['itemId'],
                'itemCode' => $r['itemCode'],
                'itemName' => $r['itemName'],
                'credits' => (int)$r['credits'],
                'status' => $r['status'],
                'applicationDate' => $r['applicationDate'],
                'approvalDate' => $r['approvalDate'],
                'approvalNotes' => $r['approvalNotes'],
                'schedule' => $r['schedule'],
                'venue' => $r['venue'],
                'lecturer' => $r['lecturer'],
            ];
        }
        echo json_encode(['success' => true, 'data' => $apps]);
        exit;
    }

    if ($action === 'drop') {
        $data = json_decode(file_get_contents('php://input'), true);
        $applicationId = $data['applicationId'] ?? null;
        if (!$applicationId) {
            http_response_code(400);
            echo json_encode(['success' => false, 'error' => 'applicationId required']);
            exit;
        }

        $pdo->beginTransaction();
        try {
            $stmt = $pdo->prepare("SELECT * FROM curriculum_applications WHERE id = ? AND status = 'approved'");
            $stmt->execute([$applicationId]);
            $application = $stmt->fetch();

            if (!$application) {
                $pdo->rollBack();
                http_response_code(400);
                echo json_encode(['success' => false, 'error' => 'Only approved applications can be dropped']);
                exit;
            }

            $studentId = $application['studentId'];
            $itemId = $application['itemId'];
            $registrationId = $studentId . '_' . $itemId;

            $deleteReg = $pdo->prepare("DELETE FROM registrations WHERE registrationId = ? AND status = 'registered'");
            $deleteReg->execute([$registrationId]);

            $updateSlot = $pdo->prepare("UPDATE curriculums SET availableSlot = availableSlot + 1 WHERE subjectId = ?");
            $updateSlot->execute([$itemId]);

            $deleteApp = $pdo->prepare("DELETE FROM curriculum_applications WHERE id = ?");
            $deleteApp->execute([$applicationId]);

            $pdo->commit();
            echo json_encode(['success' => true, 'message' => 'Application dropped']);
            exit;
        } catch (Exception $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            http_response_code(500);
            echo json_encode(['success' => false, 'error' => $e->getMessage()]);
            exit;
        }
    }

    if ($action === 'approve' || $action === 'reject') {
        $data = json_decode(file_get_contents('php://input'), true);
        $applicationId = $data['applicationId'] ?? null;
        $notes = $data['notes'] ?? '';
        if (!$applicationId) {
            http_response_code(400);
            echo json_encode(['success' => false, 'error' => 'applicationId required']);
            exit;
        }

        if ($action === 'reject') {
            $stmt = $pdo->prepare("UPDATE curriculum_applications SET status = ?, approvalDate = NOW(), approvalNotes = ? WHERE id = ?");
            $stmt->execute(['rejected', $notes, $applicationId]);
            echo json_encode(['success' => true, 'message' => 'Application rejected']);
            exit;
        }

        $pdo->beginTransaction();
        try {
            $stmt = $pdo->prepare("SELECT * FROM curriculum_applications WHERE id = ? FOR UPDATE");
            $stmt->execute([$applicationId]);
            $application = $stmt->fetch();

            if (!$application || $application['status'] !== 'pending') {
                $pdo->rollBack();
                http_response_code(400);
                echo json_encode(['success' => false, 'error' => 'Only pending applications can be approved']);
                exit;
            }

            $studentId = $application['studentId'];
            $itemId = $application['itemId'];
            $credits = (int)$application['credits'];
            $registrationId = $studentId . '_' . $itemId;

            $stmt = $pdo->prepare("SELECT SUM(creditHour) as totalCredits FROM registrations WHERE studentId = ? AND status = 'registered'");
            $stmt->execute([$studentId]);
            $creditsResult = $stmt->fetch();
            $currentCredits = (int)($creditsResult['totalCredits'] ?? 0);

            if ($currentCredits + $credits > 20) {
                $pdo->rollBack();
                http_response_code(400);
                echo json_encode(['success' => false, 'error' => 'Approving this curriculum would exceed the 20 credit hour limit.']);
                exit;
            }

            $stmt = $pdo->prepare("SELECT availableSlot, status, schedule FROM curriculums WHERE subjectId = ? FOR UPDATE");
            $stmt->execute([$itemId]);
            $curriculum = $stmt->fetch();

            if (!$curriculum) {
                $pdo->rollBack();
                http_response_code(404);
                echo json_encode(['success' => false, 'error' => 'Curriculum offering no longer exists.']);
                exit;
            }

            if ($curriculum['status'] !== 'active') {
                $pdo->rollBack();
                http_response_code(400);
                echo json_encode(['success' => false, 'error' => 'Curriculum offering is not active.']);
                exit;
            }

            if ((int)$curriculum['availableSlot'] <= 0) {
                $pdo->rollBack();
                http_response_code(400);
                echo json_encode(['success' => false, 'error' => 'No slots available for this curriculum offering.']);
                exit;
            }

            $stmt = $pdo->prepare("SELECT registrationId FROM registrations WHERE registrationId = ? AND status = 'registered'");
            $stmt->execute([$registrationId]);
            if ($stmt->fetch()) {
                $pdo->rollBack();
                http_response_code(400);
                echo json_encode(['success' => false, 'error' => 'This student is already registered for the curriculum offering.']);
                exit;
            }

            $stmt = $pdo->prepare("UPDATE curriculums SET availableSlot = availableSlot - 1 WHERE subjectId = ?");
            $stmt->execute([$itemId]);

            $stmt = $pdo->prepare("INSERT INTO registrations (registrationId, studentId, subjectId, subjectCode, subjectName, creditHour, schedule, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'registered')");
            $stmt->execute([
                $registrationId,
                $studentId,
                $itemId,
                $application['itemCode'],
                $application['itemName'],
                $credits,
                $curriculum['schedule'],
            ]);

            $stmt = $pdo->prepare("UPDATE curriculum_applications SET status = ?, approvalDate = NOW(), approvalNotes = ? WHERE id = ?");
            $stmt->execute(['approved', $notes, $applicationId]);

            $pdo->commit();
            echo json_encode(['success' => true, 'message' => 'Application approved']);
            exit;
        } catch (Exception $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            http_response_code(500);
            echo json_encode(['success' => false, 'error' => $e->getMessage()]);
            exit;
        }
    }

    if ($action === 'submit_application') {
        $data = json_decode(file_get_contents('php://input'), true);
        $studentId = $data['studentId'] ?? '';
        $studentName = $data['studentName'] ?? '';
        $studentMatricId = $data['studentMatricId'] ?? '';
        $itemId = $data['itemId'] ?? '';
        $itemCode = $data['itemCode'] ?? '';
        $itemName = $data['itemName'] ?? '';
        $credits = (int)($data['credits'] ?? 0);

        if (empty($studentId) || empty($itemId)) {
            http_response_code(400);
            echo json_encode(['success' => false, 'error' => 'Missing fields']);
            exit;
        }

        // Prevent a student from registering more than one curriculum offering
        $check = $pdo->prepare("SELECT id FROM curriculum_applications WHERE studentId = ? AND status IN ('pending','approved')");
        $check->execute([$studentId]);
        if ($check->fetch()) {
            http_response_code(400);
            echo json_encode(['success' => false, 'error' => 'You may only register one curriculum offering at a time.']);
            exit;
        }

        $stmt = $pdo->prepare("INSERT INTO curriculum_applications (studentId, studentName, studentMatricId, itemId, itemCode, itemName, credits, status, applicationDate) VALUES (?, ?, ?, ?, ?, ?, ?, 'pending', NOW())");
        $stmt->execute([$studentId, $studentName, $studentMatricId, $itemId, $itemCode, $itemName, $credits]);
        echo json_encode(['success' => true, 'message' => 'Application submitted']);
        exit;
    }

    echo json_encode(['success' => false, 'error' => 'Invalid action']);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}

?>
