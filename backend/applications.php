<?php
require_once 'db.php';

header('Content-Type: application/json');

$action = $_GET['action'] ?? '';

// Get pending applications (for registrar dashboard)
if ($action === 'get_pending') {
    try {
        $query = "SELECT * FROM applications WHERE status = 'pending' ORDER BY applicationDate DESC";
        $result = $conn->query($query);
        
        if (!$result) {
            throw new Exception('Database query failed: ' . $conn->error);
        }
        
        $applications = [];
        while ($row = $result->fetch_assoc()) {
            $applications[] = [
                'applicationId' => $row['id'],
                'studentId' => $row['studentId'],
                'studentName' => $row['studentName'],
                'studentMatricId' => $row['studentMatricId'],
                'type' => $row['type'],
                'itemId' => $row['itemId'],
                'itemCode' => $row['itemCode'],
                'itemName' => $row['itemName'],
                'credits' => $row['credits'],
                'status' => $row['status'],
                'applicationDate' => $row['applicationDate'],
            ];
        }
        
        echo json_encode(['success' => true, 'data' => $applications]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'error' => $e->getMessage()]);
    }
}

// Get approved applications
elseif ($action === 'get_approved') {
    try {
        $query = "SELECT * FROM applications WHERE status = 'approved' ORDER BY approvalDate DESC LIMIT 50";
        $result = $conn->query($query);
        
        if (!$result) {
            throw new Exception('Database query failed: ' . $conn->error);
        }
        
        $applications = [];
        while ($row = $result->fetch_assoc()) {
            $applications[] = [
                'applicationId' => $row['id'],
                'studentId' => $row['studentId'],
                'studentName' => $row['studentName'],
                'studentMatricId' => $row['studentMatricId'],
                'type' => $row['type'],
                'itemId' => $row['itemId'],
                'itemCode' => $row['itemCode'],
                'itemName' => $row['itemName'],
                'credits' => $row['credits'],
                'status' => $row['status'],
                'applicationDate' => $row['applicationDate'],
                'approvalDate' => $row['approvalDate'],
            ];
        }
        
        echo json_encode(['success' => true, 'data' => $applications]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'error' => $e->getMessage()]);
    }
}

// Get rejected applications
elseif ($action === 'get_rejected') {
    try {
        $query = "SELECT * FROM applications WHERE status = 'rejected' ORDER BY approvalDate DESC LIMIT 50";
        $result = $conn->query($query);
        
        if (!$result) {
            throw new Exception('Database query failed: ' . $conn->error);
        }
        
        $applications = [];
        while ($row = $result->fetch_assoc()) {
            $applications[] = [
                'applicationId' => $row['id'],
                'studentId' => $row['studentId'],
                'studentName' => $row['studentName'],
                'studentMatricId' => $row['studentMatricId'],
                'type' => $row['type'],
                'itemId' => $row['itemId'],
                'itemCode' => $row['itemCode'],
                'itemName' => $row['itemName'],
                'credits' => $row['credits'],
                'status' => $row['status'],
                'applicationDate' => $row['applicationDate'],
                'approvalDate' => $row['approvalDate'],
                'approvalNotes' => $row['approvalNotes'],
            ];
        }
        
        echo json_encode(['success' => true, 'data' => $applications]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'error' => $e->getMessage()]);
    }
}

// Approve application
elseif ($action === 'approve') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $applicationId = $data['applicationId'] ?? '';
        $notes = $data['notes'] ?? '';
        
        if (empty($applicationId)) {
            throw new Exception('Application ID is required');
        }
        
        $query = "UPDATE applications SET status = 'approved', approvalDate = NOW(), approvalNotes = ? WHERE id = ?";
        $stmt = $conn->prepare($query);
        
        if (!$stmt) {
            throw new Exception('Prepare failed: ' . $conn->error);
        }
        
        $stmt->bind_param('si', $notes, $applicationId);
        
        if (!$stmt->execute()) {
            throw new Exception('Execute failed: ' . $stmt->error);
        }
        
        echo json_encode(['success' => true, 'message' => 'Application approved']);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'error' => $e->getMessage()]);
    }
}

// Reject application
elseif ($action === 'reject') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $applicationId = $data['applicationId'] ?? '';
        $notes = $data['notes'] ?? '';
        
        if (empty($applicationId)) {
            throw new Exception('Application ID is required');
        }
        
        $query = "UPDATE applications SET status = 'rejected', approvalDate = NOW(), approvalNotes = ? WHERE id = ?";
        $stmt = $conn->prepare($query);
        
        if (!$stmt) {
            throw new Exception('Prepare failed: ' . $conn->error);
        }
        
        $stmt->bind_param('si', $notes, $applicationId);
        
        if (!$stmt->execute()) {
            throw new Exception('Execute failed: ' . $stmt->error);
        }
        
        echo json_encode(['success' => true, 'message' => 'Application rejected']);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'error' => $e->getMessage()]);
    }
}

// Submit new application (called by student when registering)
elseif ($action === 'submit_application') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        
        $studentId = $data['studentId'] ?? '';
        $studentName = $data['studentName'] ?? '';
        $studentMatricId = $data['studentMatricId'] ?? '';
        $type = $data['type'] ?? 'subject'; // 'subject' or 'curriculum'
        $itemId = $data['itemId'] ?? '';
        $itemCode = $data['itemCode'] ?? '';
        $itemName = $data['itemName'] ?? '';
        $credits = $data['credits'] ?? 0;
        
        if (empty($studentId) || empty($itemId) || empty($type)) {
            throw new Exception('Missing required fields');
        }
        
        // Check if already applied
        $checkQuery = "SELECT id FROM applications WHERE studentId = ? AND itemId = ? AND type = ? AND status IN ('pending', 'approved')";
        $checkStmt = $conn->prepare($checkQuery);
        
        if (!$checkStmt) {
            throw new Exception('Prepare failed: ' . $conn->error);
        }
        
        $checkStmt->bind_param('sss', $studentId, $itemId, $type);
        
        if (!$checkStmt->execute()) {
            throw new Exception('Execute failed: ' . $checkStmt->error);
        }
        
        $result = $checkStmt->get_result();
        
        if ($result->num_rows > 0) {
            throw new Exception('You have already applied for this ' . $type);
        }
        
        // Insert application
        $query = "INSERT INTO applications (studentId, studentName, studentMatricId, type, itemId, itemCode, itemName, credits, status, applicationDate) 
                  VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'pending', NOW())";
        $stmt = $conn->prepare($query);
        
        if (!$stmt) {
            throw new Exception('Prepare failed: ' . $conn->error);
        }
        
        $stmt->bind_param('sssssssi', $studentId, $studentName, $studentMatricId, $type, $itemId, $itemCode, $itemName, $credits);
        
        if (!$stmt->execute()) {
            throw new Exception('Execute failed: ' . $stmt->error);
        }
        
        echo json_encode(['success' => true, 'message' => 'Application submitted for registrar approval']);
    } catch (Exception $e) {
        http_response_code(400);
        echo json_encode(['success' => false, 'error' => $e->getMessage()]);
    }
}

else {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'Invalid action']);
}
?>
