<?php
// run_migration.php
// Admin-only endpoint to execute SQL migration script.
// Usage: POST to this endpoint with form field 'token' or header 'X-Admin-Token'.

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type, X-Admin-Token");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Configure a strong token here BEFORE you run this endpoint.
// After running the migration, remove or disable this file for security.
$ADMIN_TOKEN = 'REPLACE_ME_WITH_A_STRONG_TOKEN';

$provided = null;
// Token from header
if (!empty($_SERVER['HTTP_X_ADMIN_TOKEN'])) {
    $provided = $_SERVER['HTTP_X_ADMIN_TOKEN'];
}
// Token from POST body (form or JSON)
if ($provided === null) {
    if (isset($_POST['token'])) {
        $provided = $_POST['token'];
    } else {
        // Try JSON body
        $data = json_decode(file_get_contents('php://input'), true);
        if (is_array($data) && isset($data['token'])) {
            $provided = $data['token'];
        }
    }
}

if ($provided === null || $provided !== $ADMIN_TOKEN) {
    http_response_code(403);
    echo json_encode(['status' => 'error', 'message' => 'Forbidden: invalid token']);
    exit();
}

require_once __DIR__ . '/db.php';

$migrationPath = __DIR__ . '/migrations/migrate_uqu_to_curriculums.sql';
if (!file_exists($migrationPath)) {
    http_response_code(500);
    echo json_encode(['status' => 'error', 'message' => 'Migration file not found: ' . $migrationPath]);
    exit();
}

$sql = file_get_contents($migrationPath);
if ($sql === false) {
    http_response_code(500);
    echo json_encode(['status' => 'error', 'message' => 'Failed to read migration file']);
    exit();
}

try {
    // Execute statements one by one to avoid multi-statement issues.
    $statements = array_filter(array_map('trim', explode(';', $sql)));

    $pdo->beginTransaction();
    $count = 0;
    foreach ($statements as $stmt) {
        if ($stmt === '') continue;
        // Skip SQL comments-only lines
        if (strpos($stmt, '--') === 0) continue;
        $pdo->exec($stmt);
        $count++;
    }
    $pdo->commit();

    echo json_encode(['status' => 'ok', 'message' => 'Migration executed', 'statements_executed' => $count]);
} catch (Exception $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    http_response_code(500);
    echo json_encode(['status' => 'error', 'message' => 'Migration failed: ' . $e->getMessage()]);
}

?>
