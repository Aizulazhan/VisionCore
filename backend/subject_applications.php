<?php
require_once 'db.php';

try {
    $action = $_GET['action'] ?? '';

    if ($action === 'get_pending') {
        $stmt = $pdo->query("SELECT * FROM subject_applications WHERE status = 'pending' ORDER BY applicationDate DESC");
        $rows = $stmt->fetchAll();
        $apps = [];
        foreach ($rows as $r) {
            $apps[] = [
                'applicationId' => $r['id'],
                'studentId' => $r['studentId'],
                'studentName' => $r['studentName'],
                'studentMatricId' => $r['studentMatricId'],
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
        $stmt = $pdo->query("SELECT * FROM subject_applications WHERE status = 'approved' ORDER BY approvalDate DESC LIMIT 50");
        $rows = $stmt->fetchAll();
        $apps = [];
        foreach ($rows as $r) {
            $apps[] = [
                'applicationId' => $r['id'],
                'studentId' => $r['studentId'],
                'studentName' => $r['studentName'],
                'studentMatricId' => $r['studentMatricId'],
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
        $stmt = $pdo->query("SELECT * FROM subject_applications WHERE status = 'rejected' ORDER BY approvalDate DESC LIMIT 50");
        $rows = $stmt->fetchAll();
        $apps = [];
        foreach ($rows as $r) {
            $apps[] = [
                'applicationId' => $r['id'],
                'studentId' => $r['studentId'],
                'studentName' => $r['studentName'],
                'studentMatricId' => $r['studentMatricId'],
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

    if ($action === 'approve' || $action === 'reject') {
        $data = json_decode(file_get_contents('php://input'), true);
        $applicationId = $data['applicationId'] ?? null;
        $notes = $data['notes'] ?? '';
        if (!$applicationId) {
            http_response_code(400);
            echo json_encode(['success' => false, 'error' => 'applicationId required']);
            exit;
        }
        $status = $action === 'approve' ? 'approved' : 'rejected';
        $stmt = $pdo->prepare("UPDATE subject_applications SET status = ?, approvalDate = NOW(), approvalNotes = ? WHERE id = ?");
        $stmt->execute([$status, $notes, $applicationId]);
        echo json_encode(['success' => true, 'message' => 'Application ' . $status]);
        exit;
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

        // Prevent duplicate pending or approved
        $check = $pdo->prepare("SELECT id FROM subject_applications WHERE studentId = ? AND itemId = ? AND status IN ('pending','approved')");
        $check->execute([$studentId, $itemId]);
        if ($check->fetch()) {
            http_response_code(400);
            echo json_encode(['success' => false, 'error' => 'You have already applied']);
            exit;
        }

        $stmt = $pdo->prepare("INSERT INTO subject_applications (studentId, studentName, studentMatricId, itemId, itemCode, itemName, credits, status, applicationDate) VALUES (?, ?, ?, ?, ?, ?, ?, 'pending', NOW())");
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
