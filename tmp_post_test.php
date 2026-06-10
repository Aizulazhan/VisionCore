<?php
$url = "http://127.0.0.1/VisionCore/backend/curriculum_applications.php?action=approve";
$data = json_encode(["applicationId" => 2, "notes" => "Test approve second student"]);
$options = [
    "http" => [
        "header" => "Content-Type: application/json\r\n",
        "method" => "POST",
        "content" => $data,
        "ignore_errors" => true,
    ],
];
$context = stream_context_create($options);
$result = file_get_contents($url, false, $context);
echo "RESULT: ";
var_dump($result);
echo "HEADERS:\n";
var_dump($http_response_header);
?>
