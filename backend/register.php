<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once 'db_config.php';

$data         = json_decode(file_get_contents('php://input'), true);
$name         = sanitize($conn, $data['full_name']       ?? '');
$dob          = sanitize($conn, $data['dob']             ?? '');
$gender       = sanitize($conn, $data['gender']          ?? '');
$address      = sanitize($conn, $data['address']         ?? '');
$email        = sanitize($conn, $data['email']           ?? '');
$phone        = sanitize($conn, $data['phone']           ?? '');
$password     = sanitize($conn, $data['password']        ?? '');
$constituency = (int)($data['constituency_id']           ?? 0);

$stmt = $conn->prepare("CALL sp_RegisterVoter(?,?,?,?,?,?,?,?,@msg)");
$stmt->bind_param('sssssssi', $name, $dob, $gender, $address, $email, $phone, $password, $constituency);
$stmt->execute();
$result  = $conn->query("SELECT @msg AS message");
$message = $result->fetch_assoc()['message'];

if (strpos($message, 'SUCCESS') === 0) {
    sendJSON(['status' => 'success', 'message' => $message]);
} else {
    sendJSON(['status' => 'error', 'message' => $message]);
}
?>