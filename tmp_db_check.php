<?php
$pdo=new PDO("mysql:host=localhost;dbname=visioncore_db;charset=utf8mb4","root","", array(PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC));
$apps=$pdo->query("SELECT * FROM curriculum_applications WHERE status=\"approved\"")->fetchAll();
foreach($apps as $a){
    echo "App id=".$a["id"]." student=".$a["studentId"]." itemId=".$a["itemId"]." itemCode=".$a["itemCode"]." credits=".$a["credits"]."\n";
    $stmt=$pdo->prepare("SELECT * FROM registrations WHERE subjectId=? OR subjectCode=? OR studentId=?");
    $stmt->execute(array($a["itemId"], $a["itemCode"], $a["studentId"]));
    $regs=$stmt->fetchAll();
    echo "Regs: ".count($regs)."\n";
    foreach($regs as $r){
        echo "  reg=".$r["registrationId"]." subj=".$r["subjectId"]." code=".$r["subjectCode"]."\n";
    }
}
?>
