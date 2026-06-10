<?php
$pdo=new PDO("mysql:host=localhost;dbname=visioncore_db;charset=utf8mb4","root","", [PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC]);
foreach(["curriculums","subjects"] as $t){
 echo "TABLE=$t\n";
 $stmt=$pdo->prepare("SELECT subjectId,subjectCode,subjectName,availableSlot FROM $t WHERE subjectId=?");
 $stmt->execute(["cc_34b1affec6d9d163"]);
 foreach($stmt->fetchAll() as $r){
   print_r($r);
 }
}
?>
