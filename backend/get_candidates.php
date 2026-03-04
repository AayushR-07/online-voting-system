<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
error_reporting(E_ALL);
ini_set('display_errors', 1);
include_once 'db_config.php';

$constituency_id = (int)($_GET['constituency_id'] ?? 0);
$election_id     = (int)($_GET['election_id'] ?? 1);

$sql = "SELECT c.candidate_id, c.full_name, c.symbol, c.bio,
               COALESCE(p.party_name, 'Independent') AS party_name,
               COALESCE(p.abbreviation, 'IND') AS party_abbr,
               con.constituency_name
        FROM Candidate c
        LEFT JOIN Party        p   ON c.party_id        = p.party_id
        JOIN      Constituency con ON c.constituency_id  = con.constituency_id
        WHERE c.constituency_id = $constituency_id
          AND c.election_id     = $election_id";

$result     = $conn->query($sql);
$candidates = [];
while ($row = $result->fetch_assoc()) {
    $candidates[] = $row;
}
sendJSON(['status' => 'success', 'candidates' => $candidates]);
?>