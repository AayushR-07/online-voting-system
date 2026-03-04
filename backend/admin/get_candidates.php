<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once '../db_config.php';

$sql = "SELECT c.candidate_id, c.full_name,
               COALESCE(p.party_name, 'Independent') AS party,
               COALESCE(p.abbreviation, 'IND') AS party_abbr,
               con.constituency_name,
               e.election_name,
               COALESCE(c.symbol, '—') AS symbol
        FROM Candidate c
        LEFT JOIN Party        p   ON c.party_id        = p.party_id
        JOIN      Constituency con ON c.constituency_id  = con.constituency_id
        JOIN      Election     e   ON c.election_id      = e.election_id
        ORDER BY con.constituency_name, c.full_name";

$result     = $conn->query($sql);
$candidates = [];
while ($row = $result->fetch_assoc()) {
    $candidates[] = $row;
}
sendJSON(['status' => 'success', 'candidates' => $candidates]);
?>