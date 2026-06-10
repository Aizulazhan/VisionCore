<?php
$url = "http://127.0.0.1/VisionCore/backend/curriculum_applications.php?action=submit_application";
$data = json_encode(["studentId"=>"teststudent_1","studentName"=>"Test Student","studentMatricId"=>"TS1001","itemId"=>"cc_34b1affec6d9d163","itemCode"=>"DGRGERHWRHW","itemName"=>"Test Curriculum","credits"=>2]);
$options = ["http"=>["header"=>"Content-Type: application/json\r\n","method"=>"POST","content"=>$data,"ignore_errors"=>true]];
$context = stream_context_create($options);
$result = file_get_contents($url,false,$context);
echo "RESULT= $result\n";
$pdo=new PDO("mysql:host=localhost;dbname=visioncore_db;charset=utf8mb4","root","", array(PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC));
$curr=$pdo->prepare("SELECT subjectId, availableSlot FROM curriculums WHERE subjectId=?");$curr->execute(["cc_34b1affec6d9d163"]); $c=$curr->fetch(); echo "SLOTS_AFTER=".$c["availableSlot"]."\n";
?>
