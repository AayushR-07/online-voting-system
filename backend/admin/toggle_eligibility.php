<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once '../db_config.php';

$data       = json_decode(file_get_contents('php://input'), true);
$voter_id   = (int)($data['voter_id']   ?? 0);
$is_eligible = (int)($data['is_eligible'] ?? 0);

$conn->query("UPDATE Voter SET is_eligible = $is_eligible WHERE voter_id = $voter_id");
$msg = $is_eligible ? 'Voter eligibility restored.' : 'Voter eligibility revoked.';
sendJSON(['status' => 'success', 'message' => $msg]);
?>