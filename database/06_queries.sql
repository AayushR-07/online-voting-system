-- ============================================================
-- FILE: 06_queries.sql
-- PROJECT: Online Voting System
-- DESC: Sample SQL queries for reports and demonstrations
-- ============================================================

USE online_voting_db;

-- ──────────────────────────────────────────────────────
-- QUERY 1: Get all candidates for a specific election
-- ──────────────────────────────────────────────────────
SELECT
    c.candidate_id,
    c.full_name   AS candidate_name,
    p.party_name,
    con.constituency_name,
    c.symbol
FROM Candidate c
JOIN Constituency con ON c.constituency_id = con.constituency_id
LEFT JOIN Party   p   ON c.party_id        = p.party_id
WHERE c.election_id = 1
ORDER BY con.constituency_name, c.full_name;

-- ──────────────────────────────────────────────────────
-- QUERY 2: Total votes per candidate in Election 1
-- ──────────────────────────────────────────────────────
SELECT
    c.full_name   AS candidate_name,
    p.party_name,
    con.constituency_name,
    COUNT(v.vote_id) AS votes_received
FROM Candidate c
LEFT JOIN Vote        v   ON v.candidate_id    = c.candidate_id
                         AND v.election_id     = 1
LEFT JOIN Party       p   ON c.party_id        = p.party_id
JOIN  Constituency    con ON c.constituency_id = con.constituency_id
WHERE c.election_id = 1
GROUP BY c.candidate_id
ORDER BY votes_received DESC;

-- ──────────────────────────────────────────────────────
-- QUERY 3: Winner of each constituency in Election 1
-- ──────────────────────────────────────────────────────
SELECT
    con.constituency_name,
    c.full_name  AS winner_name,
    p.party_name AS winner_party,
    vote_counts.total AS votes_won
FROM (
    SELECT
        candidate_id,
        COUNT(*) AS total,
        RANK() OVER (PARTITION BY (
            SELECT constituency_id FROM Candidate WHERE candidate_id = v.candidate_id
        ) ORDER BY COUNT(*) DESC) AS rnk
    FROM Vote v
    WHERE election_id = 1
    GROUP BY candidate_id
) AS vote_counts
JOIN Candidate c   ON vote_counts.candidate_id = c.candidate_id
JOIN Constituency con ON c.constituency_id     = con.constituency_id
LEFT JOIN Party   p   ON c.party_id            = p.party_id
WHERE vote_counts.rnk = 1;

-- ──────────────────────────────────────────────────────
-- QUERY 4: Voter turnout per constituency
-- ──────────────────────────────────────────────────────
SELECT
    con.constituency_name,
    con.total_voters                                       AS registered_voters,
    COUNT(v.vote_id)                                       AS votes_cast,
    ROUND(COUNT(v.vote_id) * 100.0 / con.total_voters, 2) AS turnout_percentage
FROM Constituency con
LEFT JOIN Voter voter ON voter.constituency_id = con.constituency_id
LEFT JOIN Vote  v     ON v.voter_id            = voter.voter_id
                     AND v.election_id         = 1
GROUP BY con.constituency_id
ORDER BY turnout_percentage DESC;

-- ──────────────────────────────────────────────────────
-- QUERY 5: Voters who have NOT voted yet (for admin follow-up)
-- ──────────────────────────────────────────────────────
SELECT
    v.voter_id,
    v.full_name,
    v.email,
    v.phone,
    con.constituency_name
FROM Voter v
JOIN Constituency con ON v.constituency_id = con.constituency_id
WHERE v.has_voted = FALSE
  AND v.is_eligible = TRUE
ORDER BY con.constituency_name, v.full_name;

-- ──────────────────────────────────────────────────────
-- QUERY 6: Party-wise total seats won (constituency winners)
-- ──────────────────────────────────────────────────────
SELECT
    p.party_name,
    COUNT(*) AS seats_won
FROM Result r
JOIN Candidate c ON r.candidate_id = c.candidate_id
JOIN Party     p ON c.party_id     = p.party_id
WHERE r.rank_position = 1
  AND r.election_id   = 1
GROUP BY p.party_id
ORDER BY seats_won DESC;

-- ──────────────────────────────────────────────────────
-- QUERY 7: Complete audit trail for a specific voter
-- ──────────────────────────────────────────────────────
SELECT
    al.action,
    al.detail,
    al.logged_at
FROM Audit_Log al
WHERE al.user_type = 'Voter'
  AND al.user_id   = 1
ORDER BY al.logged_at;

-- ──────────────────────────────────────────────────────
-- QUERY 8: Election summary statistics
-- ──────────────────────────────────────────────────────
SELECT * FROM vw_ElectionSummary;

-- ──────────────────────────────────────────────────────
-- QUERY 9: Live results view
-- ──────────────────────────────────────────────────────
SELECT * FROM vw_LiveResults WHERE election_id = 1;

-- ──────────────────────────────────────────────────────
-- QUERY 10: Call stored procedure to get voter status
-- ──────────────────────────────────────────────────────
CALL sp_GetVoterStatus(1);
