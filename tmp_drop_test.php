<?php
$url = "http://127.0.0.1/VisionCore/backend/drop_subject.php";
$data = json_encode(["registrationId" => "usr_65333d4f67a1bf69623b2b55b4d026c1_sub_05", "subjectId" => "sub_05"]);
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
var_dump($result);
var_dump($http_response_header);
?>
