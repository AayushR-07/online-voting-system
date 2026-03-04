<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include_once '../db_config.php';

$method = $_SERVER['REQUEST_METHOD'];

// ADD candidate
if ($method === 'POST') {
    $data           = json_decode(file_get_contents('php://input'), true);
    $action         = $data['action'] ?? '';

    if ($action === 'add') {
        $full_name       = sanitize($conn, $data['full_name']       ?? '');
        $party_id        = (int)($data['party_id']                  ?? 0);
        $constituency_id = (int)($data['constituency_id']           ?? 0);
        $election_id     = (int)($data['election_id']               ?? 1);
        $symbol          = sanitize($conn, $data['symbol']          ?? '');
        $bio             = sanitize($conn, $data['bio']             ?? '');

        if (!$full_name || !$constituency_id || !$election_id) {
            sendJSON(['status' => 'error', 'message' => 'Name, constituency and election are required.']);
        }

        $party_val = $party_id > 0 ? $party_id : 'NULL';
        $sql = "INSERT INTO Candidate (full_name, party_id, constituency_id, election_id, symbol, bio)
                VALUES ('$full_name', $party_val, $constituency_id, $election_id, '$symbol', '$bio')";

        if ($conn->query($sql)) {
            $conn->query("INSERT INTO Audit_Log (user_type, user_id, action, detail)
                          VALUES ('Admin', 1, 'CANDIDATE_ADDED', 'Added candidate: $full_name')");
            sendJSON(['status' => 'success', 'message' => 'Candidate added successfully.']);
        } else {
            sendJSON(['status' => 'error', 'message' => 'Failed to add candidate: ' . $conn->error]);
        }
    }

    // DELETE candidate
    if ($action === 'delete') {
        $candidate_id = (int)($data['candidate_id'] ?? 0);

        // Check if candidate has votes
        $vcheck = $conn->query("SELECT COUNT(*) as cnt FROM Vote WHERE candidate_id = $candidate_id");
        $votes  = $vcheck->fetch_assoc()['cnt'];

        if ($votes > 0) {
            sendJSON(['status' => 'error', 'message' => 'Cannot delete candidate who already has votes.']);
        }

        $conn->query("DELETE FROM Candidate WHERE candidate_id = $candidate_id");
        $conn->query("INSERT INTO Audit_Log (user_type, user_id, action, detail)
                      VALUES ('Admin', 1, 'CANDIDATE_REMOVED', 'Removed candidate_id: $candidate_id')");
        sendJSON(['status' => 'success', 'message' => 'Candidate removed successfully.']);
    }
}

// GET — list all candidates
if ($method === 'GET') {
    $result     = $conn->query("
        SELECT c.candidate_id, c.full_name,
               COALESCE(p.party_name, 'Independent') AS party,
               COALESCE(p.abbreviation, 'IND')       AS party_abbr,
               p.party_id,
               con.constituency_name, con.constituency_id,
               e.election_name, e.election_id,
               COALESCE(c.symbol, '') AS symbol,
               COALESCE(c.bio, '')    AS bio
        FROM Candidate c
        LEFT JOIN Party        p   ON c.party_id        = p.party_id
        JOIN      Constituency con ON c.constituency_id  = con.constituency_id
        JOIN      Election     e   ON c.election_id      = e.election_id
        ORDER BY con.constituency_name, c.full_name
    ");
    $candidates = [];
    while ($row = $result->fetch_assoc()) {
        $candidates[] = $row;
    }

    // Also send parties, constituencies and elections for the add form dropdowns
    $parties = [];
    $pr = $conn->query("SELECT party_id, party_name, abbreviation FROM Party ORDER BY party_name");
    while ($row = $pr->fetch_assoc()) { $parties[] = $row; }

    $constituencies = [];
    $cr = $conn->query("SELECT constituency_id, constituency_name FROM Constituency ORDER BY constituency_name");
    while ($row = $cr->fetch_assoc()) { $constituencies[] = $row; }

    $elections = [];
    $er = $conn->query("SELECT election_id, election_name, status FROM Election ORDER BY election_id");
    while ($row = $er->fetch_assoc()) { $elections[] = $row; }

    sendJSON([
        'status'         => 'success',
        'candidates'     => $candidates,
        'parties'        => $parties,
        'constituencies' => $constituencies,
        'elections'      => $elections
    ]);
}
?>