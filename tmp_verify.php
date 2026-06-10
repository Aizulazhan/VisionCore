<?php
$pdo=new PDO("mysql:host=localhost;dbname=visioncore_db;charset=utf8mb4","root","", array(PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC));
$apps=$pdo->query("SELECT * FROM curriculum_applications ORDER BY id DESC LIMIT 2")->fetchAll();
foreach($apps as $a){
    echo "app id={$a["id"]} status={$a["status"]} itemId={$a["itemId"]} student={$a["studentId"]}\n";
}
$curr=$pdo->prepare("SELECT subjectId, availableSlot FROM curriculums WHERE subjectId=?");
$curr->execute(["cc_34b1affec6d9d163"]);
$c=$curr->fetch();
echo "curr slots={$c["availableSlot"]}\n";
$reg=$pdo->prepare("SELECT * FROM registrations WHERE registrationId=?");
$reg->execute(["usr_a7c535994b6865b58034acd357f4e991_cc_34b1affec6d9d163"]);
var_dump($reg->fetch());
?>
