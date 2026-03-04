<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once '../db_config.php';

$data        = json_decode(file_get_contents('php://input'), true);
$election_id = (int)($data['election_id'] ?? 0);

// First close the election
$conn->query("UPDATE Election SET status='Closed' WHERE election_id=$election_id");

// Then generate results
$stmt = $conn->prepare("CALL sp_GenerateResults(?,@msg)");
$stmt->bind_param('i', $election_id);
$stmt->execute();
$result  = $conn->query("SELECT @msg AS message");
$message = $result->fetch_assoc()['message'];

sendJSON(['status' => 'success', 'message' => $message]);
?>