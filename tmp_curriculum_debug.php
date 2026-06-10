<?php
$pdo=new PDO("mysql:host=localhost;dbname=visioncore_db;charset=utf8mb4","root","", array(PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC));
$apps=$pdo->query("SELECT * FROM curriculum_applications ORDER BY status, applicationDate DESC")->fetchAll();
echo "Curriculum applications:\n";
foreach($apps as $a){ echo "id={$a['id']} student={$a['studentId']} itemId={$a['itemId']} status={$a['status']} credits={$a['credits']} approvalDate={$a['approvalDate']}\n"; }
$curr=$pdo->query("SELECT * FROM curriculums")->fetchAll();
echo "\nCurriculums:\n";
foreach($curr as $c){ echo "subjectId={$c['subjectId']} code={$c['subjectCode']} slots={$c['availableSlot']} status={$c['status']} schedule={$c['schedule']}\n"; }
$regs=$pdo->query("SELECT * FROM registrations ORDER BY registrationDate DESC")->fetchAll();
echo "\nRegistrations:\n";
foreach($regs as $r){ echo "reg={$r['registrationId']} student={$r['studentId']} subj={$r['subjectId']} code={$r['subjectCode']} schedule={$r['schedule']}\n"; }
?>
