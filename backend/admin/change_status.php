<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once '../db_config.php';

$data        = json_decode(file_get_contents('php://input'), true);
$election_id = (int)($data['election_id'] ?? 0);
$new_status  = sanitize($conn, $data['status'] ?? '');
$admin_id    = (int)($data['admin_id'] ?? 1);

$stmt = $conn->prepare("CALL sp_ChangeElectionStatus(?,?,?,@msg)");
$stmt->bind_param('isi', $election_id, $new_status, $admin_id);
$stmt->execute();
$result  = $conn->query("SELECT @msg AS message");
$message = $result->fetch_assoc()['message'];
sendJSON(['status'=>'success','message'=>$message]);
?>