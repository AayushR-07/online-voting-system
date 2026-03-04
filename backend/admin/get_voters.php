<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once '../db_config.php';

$result = $conn->query("SELECT * FROM vw_VoterActivity");
$voters = [];
while ($row = $result->fetch_assoc()) {
    $voters[] = $row;
}
sendJSON(['status'=>'success','voters'=>$voters]);
?>