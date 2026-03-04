-- ============================================================
-- FILE: 05_views.sql
-- PROJECT: Online Voting System
-- DESC: Views for reporting and role-based access
-- ============================================================

USE online_voting_db;

-- ─────────────────────────────────────────────
-- VIEW 1: Live Election Results
-- Shows real-time vote counts per candidate.
-- This is the public-facing results view.
-- ─────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_LiveResults AS
SELECT
    e.election_id,
    e.election_name,
    e.status AS election_status,
    c.candidate_id,
    c.full_name    AS candidate_name,
    p.party_name,
    p.abbreviation AS party_abbr,
    con.constituency_name,
    COUNT(v.vote_id) AS total_votes,
    RANK() OVER (
        PARTITION BY e.election_id, con.constituency_id
        ORDER BY COUNT(v.vote_id) DESC
    ) AS current_rank
FROM Election  e
JOIN Candidate c   ON c.election_id     = e.election_id
JOIN Constituency con ON c.constituency_id = con.constituency_id
LEFT JOIN Party p  ON c.party_id        = p.party_id
LEFT JOIN Vote  v  ON v.candidate_id    = c.candidate_id
               AND v.election_id        = e.election_id
GROUP BY e.election_id, c.candidate_id, con.constituency_id;

-- ─────────────────────────────────────────────
-- VIEW 2: Voter Activity (ADMIN USE ONLY)
-- Shows who has voted and who hasn't.
-- ─────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_VoterActivity AS
SELECT
    v.voter_id,
    v.full_name,
    v.email,
    v.phone,
    v.is_eligible,
    v.has_voted,
    v.registered_at,
    c.constituency_name,
    d.district_name
FROM Voter v
JOIN Constituency c ON v.constituency_id = c.constituency_id
JOIN District     d ON c.district_id     = d.district_id
ORDER BY v.has_voted DESC, v.full_name;

-- ─────────────────────────────────────────────
-- VIEW 3: Candidate List (Public)
-- Shows all candidates in active elections.
-- ─────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_CandidateList AS
SELECT
    c.candidate_id,
    c.full_name    AS candidate_name,
    p.party_name,
    p.abbreviation AS party_abbr,
    c.symbol,
    c.bio,
    con.constituency_name,
    e.election_name,
    e.status       AS election_status
FROM Candidate    c
JOIN Election     e   ON c.election_id     = e.election_id
JOIN Constituency con ON c.constituency_id = con.constituency_id
LEFT JOIN Party   p   ON c.party_id        = p.party_id
WHERE e.status IN ('Active', 'Upcoming')
ORDER BY con.constituency_name, c.full_name;

-- ─────────────────────────────────────────────
-- VIEW 4: Election Summary
-- High-level stats per election.
-- ─────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_ElectionSummary AS
SELECT
    e.election_id,
    e.election_name,
    e.election_type,
    e.start_date,
    e.end_date,
    e.status,
    COUNT(DISTINCT c.candidate_id) AS total_candidates,
    COUNT(DISTINCT v.vote_id)      AS total_votes_cast,
    COUNT(DISTINCT voter.voter_id) AS registered_voters
FROM Election e
LEFT JOIN Candidate  c     ON c.election_id = e.election_id
LEFT JOIN Vote       v     ON v.election_id = e.election_id
LEFT JOIN Voter      voter ON voter.is_eligible = TRUE
GROUP BY e.election_id;

-- ─────────────────────────────────────────────
-- VIEW 5: Audit Trail (Admin only)
-- ─────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_AuditTrail AS
SELECT
    l.log_id,
    l.user_type,
    l.user_id,
    CASE
        WHEN l.user_type = 'Voter' THEN (SELECT full_name FROM Voter WHERE voter_id = l.user_id)
        WHEN l.user_type = 'Admin' THEN (SELECT full_name FROM Admin WHERE admin_id = l.user_id)
    END AS user_name,
    l.action,
    l.detail,
    l.logged_at
FROM Audit_Log l
ORDER BY l.logged_at DESC;

SELECT 'Views created successfully!' AS status;
