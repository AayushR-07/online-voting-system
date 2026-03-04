<?php
define('DB_HOST',     'sql110.infinityfree.com');
define('DB_USER',     'if0_41303763');
define('DB_PASSWORD', 'SoWhwiEb15');
define('DB_NAME',     'if0_41303763_voting');

$conn = new mysqli(DB_HOST, DB_USER, DB_PASSWORD, DB_NAME);

if ($conn->connect_error) {
    die(json_encode([
        'status'  => 'error',
        'message' => 'Database connection failed: ' . $conn->connect_error
    ]));
}

$conn->set_charset('utf8mb4');

function sendJSON($data) {
    header('Content-Type: application/json');
    echo json_encode($data);
    exit;
}

function sanitize($conn, $value) {
    return $conn->real_escape_string(trim($value));
}
?>