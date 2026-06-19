<?php
// migrations/update_curriculums_from_subjects.php
// Copies missing fields from `subjects` into `curriculums` when possible.

require_once __DIR__ . '/../db.php';

try {
    $countChecked = 0;
    $countUpdated = 0;

    // Select all curriculum entries
    $stmt = $pdo->query("SELECT * FROM curriculums ORDER BY subjectCode ASC");
    $curriculums = $stmt->fetchAll();

    foreach ($curriculums as $c) {
        $countChecked++;
        $subjectId = $c['subjectId'] ?? null;
        $subjectCode = $c['subjectCode'] ?? null;

        // Determine if any important fields are missing
        $missing = (
            empty($c['venue']) ||
            empty($c['schedule']) ||
            empty($c['lecturer']) ||
            empty($c['subjectDescription']) ||
            !isset($c['availableSlot']) || $c['availableSlot'] === ''
        );

        if (!$missing) continue; // nothing to do for this row

        // Try to find a matching subject in primary `subjects` table
        $findSql = "SELECT * FROM subjects WHERE " . (!empty($subjectId) ? "subjectId = :id" : "subjectCode = :code") . " LIMIT 1";
        $findStmt = $pdo->prepare($findSql);
        if (!empty($subjectId)) {
            $findStmt->execute([':id' => $subjectId]);
        } else {
            $findStmt->execute([':code' => $subjectCode]);
        }
        $s = $findStmt->fetch();

        if (!$s) {
            // no match in subjects table
            echo "No match found for curriculum {$c['subjectCode']} ({$c['subjectId']})\n";
            continue;
        }

        // Build update using only fields that are missing in curriculum
        $updates = [];
        $params = [];

        if (empty($c['venue']) && !empty($s['venue'])) {
            $updates[] = 'venue = :venue';
            $params[':venue'] = $s['venue'];
        }
        if (empty($c['schedule']) && !empty($s['schedule'])) {
            $updates[] = 'schedule = :schedule';
            $params[':schedule'] = $s['schedule'];
        }
        if (empty($c['lecturer']) && !empty($s['lecturer'])) {
            $updates[] = 'lecturer = :lecturer';
            $params[':lecturer'] = $s['lecturer'];
        }
        if (empty($c['subjectDescription']) && !empty($s['subjectDescription'])) {
            $updates[] = 'subjectDescription = :subjectDescription';
            $params[':subjectDescription'] = $s['subjectDescription'];
        }
        if ((!isset($c['availableSlot']) || $c['availableSlot'] === '') && isset($s['availableSlot'])) {
            $updates[] = 'availableSlot = :availableSlot';
            $params[':availableSlot'] = (int)$s['availableSlot'];
        }
        if ((!isset($c['totalSlot']) || $c['totalSlot'] === '') && isset($s['totalSlot'])) {
            $updates[] = 'totalSlot = :totalSlot';
            $params[':totalSlot'] = (int)$s['totalSlot'];
        }

        if (count($updates) === 0) {
            echo "No updatable fields for curriculum {$c['subjectCode']} ({$c['subjectId']})\n";
            continue;
        }

        $sql = 'UPDATE curriculums SET ' . implode(', ', $updates) . ' WHERE id = :id';
        $params[':id'] = $c['id'];

        $upd = $pdo->prepare($sql);
        $ok = $upd->execute($params);
        if ($ok) {
            $countUpdated++;
            echo "Updated curriculum {$c['subjectCode']} ({$c['subjectId']}) with fields: " . implode(', ', array_map(function($u){return explode(' = ', $u)[0];}, $updates)) . "\n";
        } else {
            echo "Failed to update curriculum {$c['subjectCode']} ({$c['subjectId']})\n";
        }
    }

    echo "\nChecked: $countChecked rows. Updated: $countUpdated rows.\n";
} catch (\PDOException $e) {
    echo "Database error: " . $e->getMessage() . "\n";
}

?>
