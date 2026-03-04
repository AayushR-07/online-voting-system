<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once 'db_config.php';

$election_id = (int)($_GET['election_id'] ?? 1);
$result = $conn->query("SELECT * FROM vw_LiveResults WHERE election_id=$election_id ORDER BY constituency_name, current_rank");
$rows = [];
while ($row = $result->fetch_assoc()) {
    $rows[] = $row;
}
sendJSON(['status'=>'success','results'=>$rows]);
?>