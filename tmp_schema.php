<?php
$pdo = new PDO("mysql:host=localhost;dbname=visioncore_db;charset=utf8mb4","root","", array(PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC));
$row = $pdo->query("SHOW CREATE TABLE curriculum_applications")->fetch(PDO::FETCH_ASSOC);
var_dump($row);
?>
