<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once '../db_config.php';

$result = $conn->query("SELECT * FROM vw_AuditTrail LIMIT 100");
$logs = [];
while ($row = $result->fetch_assoc()) {
    $logs[] = $row;
}
sendJSON(['status'=>'success','logs'=>$logs]);
?>