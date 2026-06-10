<?php
$pdo=new PDO("mysql:host=localhost;dbname=visioncore_db;charset=utf8mb4","root","", [PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC]);
$before=$pdo->prepare("SELECT availableSlot FROM curriculums WHERE subjectId=?");$before->execute(["cc_34b1affec6d9d163"]);$b=$before->fetch();echo "BEFORE=".($b? $b["availableSlot"] : "NULL")."\n";
$ch=curl_init();curl_setopt($ch,CURLOPT_URL,'http://127.0.0.1/VisionCore/backend/curriculum_applications.php?action=submit_application');curl_setopt($ch,CURLOPT_POST,1);curl_setopt($ch,CURLOPT_RETURNTRANSFER,1);curl_setopt($ch,CURLOPT_HTTPHEADER,['Content-Type: application/json']);curl_setopt($ch,CURLOPT_POSTFIELDS,json_encode(['studentId'=>'STU_TEST','studentName'=>'Test User','studentMatricId'=>'MAT123','itemId'=>'cc_34b1affec6d9d163','itemCode'=>'DGRGERHWRHW','itemName'=>'e554555ej5','credits'=>2]));
$res=curl_exec($ch);curl_close($ch);echo "RESP=$res\n";
$after=$pdo->prepare("SELECT availableSlot FROM curriculums WHERE subjectId=?");$after->execute(["cc_34b1affec6d9d163"]);$a=$after->fetch();echo "AFTER=".($a? $a["availableSlot"] : "NULL")."\n";
?>
