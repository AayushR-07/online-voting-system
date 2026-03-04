<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once 'db_config.php';

$data         = json_decode(file_get_contents('php://input'), true);
$voter_id     = (int)($data['voter_id']     ?? 0);
$candidate_id = (int)($data['candidate_id'] ?? 0);
$election_id  = (int)($data['election_id']  ?? 1);

try {
    $stmt = $conn->prepare("CALL sp_CastVote(?,?,?,@msg)");
    $stmt->bind_param('iii', $voter_id, $candidate_id, $election_id);
    $stmt->execute();
    $result  = $conn->query("SELECT @msg AS message");
    $message = $result->fetch_assoc()['message'];

    if (strpos($message, 'SUCCESS') === 0) {
        sendJSON(['status' => 'success', 'message' => $message]);
    } else {
        sendJSON(['status' => 'error', 'message' => $message]);
    }
} catch (Exception $e) {
    // Triggers throw exceptions — catch them and return clean error message
    $errorMsg = $e->getMessage();
    sendJSON(['status' => 'error', 'message' => $errorMsg]);
}
?>