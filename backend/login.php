<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once 'db_config.php';

$data     = json_decode(file_get_contents('php://input'), true);
$email    = sanitize($conn, $data['email'] ?? '');
$password = sanitize($conn, $data['password'] ?? '');
$role     = sanitize($conn, $data['role'] ?? 'voter');

if ($role === 'voter') {
    $sql = "SELECT voter_id, full_name, email, constituency_id, is_eligible, has_voted
            FROM Voter WHERE email='$email' AND password_hash=MD5('$password')";
    $res = $conn->query($sql);
    if ($res && $res->num_rows === 1) {
        $voter = $res->fetch_assoc();
        if (!$voter['is_eligible']) {
            sendJSON(['status'=>'error','message'=>'Your account is not eligible to vote.']);
        }
        $cq = $conn->query("SELECT constituency_name FROM Constituency WHERE constituency_id={$voter['constituency_id']}");
        $voter['constituency_name'] = $cq->fetch_assoc()['constituency_name'];
        $conn->query("INSERT INTO Audit_Log (user_type,user_id,action,detail) VALUES ('Voter',{$voter['voter_id']},'LOGIN','Voter logged in')");
        sendJSON(['status'=>'success','role'=>'voter','user'=>$voter]);
    } else {
        sendJSON(['status'=>'error','message'=>'Invalid email or password.']);
    }
} else {
    $sql = "SELECT admin_id, full_name, email, role FROM Admin
            WHERE email='$email' AND password_hash=MD5('$password')";
    $res = $conn->query($sql);
    if ($res && $res->num_rows === 1) {
        $admin = $res->fetch_assoc();
        $conn->query("INSERT INTO Audit_Log (user_type,user_id,action,detail) VALUES ('Admin',{$admin['admin_id']},'LOGIN','Admin logged in')");
        sendJSON(['status'=>'success','role'=>'admin','user'=>$admin]);
    } else {
        sendJSON(['status'=>'error','message'=>'Invalid admin credentials.']);
    }
}
?>