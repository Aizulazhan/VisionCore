<?php
$pdo=new PDO("mysql:host=localhost;dbname=visioncore_db;charset=utf8mb4","root","", array(PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC));
$pdo->exec("ALTER TABLE registrations DROP FOREIGN KEY fk_registrations_subjects;");
echo "Dropped fk_registrations_subjects\n";
?>
