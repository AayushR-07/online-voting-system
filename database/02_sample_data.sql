-- ============================================================
-- FILE: 02_sample_data.sql
-- PROJECT: Online Voting System
-- DESC: Insert sample data for testing (DML)
-- NOTE: Passwords are stored as MD5 hashes here (for simplicity).
--       In production, use bcrypt or SHA-256.
-- ============================================================

USE online_voting_db;

-- ─────────────────────────────────────────────
-- District Data
-- ─────────────────────────────────────────────
INSERT INTO District (district_name, province) VALUES
('Kathmandu', 'Bagmati Province'),
('Lalitpur', 'Bagmati Province'),
('Bhaktapur', 'Bagmati Province'),
('Chitwan', 'Bagmati Province'),
('Kaski', 'Gandaki Province');

-- ─────────────────────────────────────────────
-- Constituency Data
-- ─────────────────────────────────────────────
INSERT INTO Constituency (constituency_name, district_id, total_voters) VALUES
('Kathmandu-1', 1, 15000),
('Kathmandu-2', 1, 14500),
('Lalitpur-1',  2, 12000),
('Bhaktapur-1', 3, 11000),
('Pokhara-1',   5, 13000);

-- ─────────────────────────────────────────────
-- Party Data
-- ─────────────────────────────────────────────
INSERT INTO Party (party_name, abbreviation, symbol, founded_year) VALUES
('Nepal Communist Party', 'NCP', 'Sun', 1949),
('Nepali Congress', 'NC', 'Tree', 1950),
('Rastriya Prajatantra Party', 'RPP', 'Cow', 1990),
('Independent', 'IND', NULL, NULL);

-- ─────────────────────────────────────────────
-- Admin Data (password: admin123 → MD5)
-- ─────────────────────────────────────────────
INSERT INTO Admin (full_name, email, password_hash, role) VALUES
('Rajesh Sharma', 'admin@election.gov.np', MD5('admin123'), 'SuperAdmin'),
('Sunita Gurung', 'officer@election.gov.np', MD5('officer123'), 'ElectionOfficer');

-- ─────────────────────────────────────────────
-- Voter Data (password: password123 → MD5)
-- ─────────────────────────────────────────────
INSERT INTO Voter (full_name, dob, gender, address, email, phone, password_hash, constituency_id, is_eligible, has_voted) VALUES
('Ram Prasad Thapa',   '1990-05-12', 'Male',   'Bouddha, KTM',    'voter1@example.com', '9841000001', MD5('password123'), 1, TRUE, FALSE),
('Sita Devi Shrestha', '1992-08-20', 'Female', 'Patan, Lalitpur',  'voter2@example.com', '9841000002', MD5('password123'), 3, TRUE, FALSE),
('Bikash Karmacharya', '1988-03-15', 'Male',   'Bhaktapur Tole',  'voter3@example.com', '9841000003', MD5('password123'), 4, TRUE, FALSE),
('Anita Maharjan',     '1995-11-30', 'Female', 'Kirtipur, KTM',   'voter4@example.com', '9841000004', MD5('password123'), 1, TRUE, FALSE),
('Suresh Rai',         '1985-07-07', 'Male',   'Lakeside, Pokhara','voter5@example.com', '9841000005', MD5('password123'), 5, TRUE, FALSE),
('Manisha Tamang',     '1993-01-25', 'Female', 'Baneshwor, KTM',  'voter6@example.com', '9841000006', MD5('password123'), 2, TRUE, FALSE),
('Deepak Adhikari',    '1980-09-10', 'Male',   'Koteshwor, KTM',  'voter7@example.com', '9841000007', MD5('password123'), 1, TRUE, FALSE),
('Priya Basnet',       '1998-04-18', 'Female', 'New Baneshwor',   'voter8@example.com', '9841000008', MD5('password123'), 2, FALSE, FALSE); -- ineligible voter

-- ─────────────────────────────────────────────
-- Election Data
-- ─────────────────────────────────────────────
INSERT INTO Election (election_name, election_type, start_date, end_date, status, created_by) VALUES
('General Election 2025', 'General', '2025-11-20 06:00:00', '2025-11-20 18:00:00', 'Active', 1),
('Local Body Election 2025', 'Local', '2025-12-15 06:00:00', '2025-12-15 18:00:00', 'Upcoming', 1);

-- ─────────────────────────────────────────────
-- Candidate Data
-- ─────────────────────────────────────────────
INSERT INTO Candidate (full_name, party_id, constituency_id, election_id, symbol, bio) VALUES
-- Kathmandu-1 candidates (Election 1)
('Mohan Bahadur KC',     1, 1, 1, 'Sun',  'Experienced politician with 15 years in public service.'),
('Geeta Rana Magar',     2, 1, 1, 'Tree', 'Social worker and education activist.'),
('Nabin Adhikari',       4, 1, 1, NULL,   'Independent candidate, local businessman.'),
-- Lalitpur-1 candidates (Election 1)
('Prabha Khadka',        2, 3, 1, 'Tree', 'Former teacher and community leader.'),
('Raju Shrestha',        1, 3, 1, 'Sun',  'Youth leader and entrepreneur.'),
-- Kathmandu-2 candidates (Election 1)
('Hari Prasad Neupane',  3, 2, 1, 'Cow',  'Veteran politician and lawyer.'),
('Kamala Devi Thapa',    1, 2, 1, 'Sun',  'Women rights activist.'),
-- Pokhara-1 candidates (Election 1)
('Dipendra Gurung',      2, 5, 1, 'Tree', 'Tourism entrepreneur and local leader.'),
('Santosh Poudel',       1, 5, 1, 'Sun',  'Engineer and development worker.');

-- ─────────────────────────────────────────────
-- Some sample votes (to show existing data)
-- ─────────────────────────────────────────────
-- voter3 voted for candidate in Bhaktapur — but we have no Bhaktapur candidate
-- Let's insert valid votes for matching constituencies

-- voter1 (constituency 1) votes for candidate 1 (also constituency 1, election 1)
INSERT INTO Vote (voter_id, candidate_id, election_id) VALUES (1, 1, 1);
UPDATE Voter SET has_voted = TRUE WHERE voter_id = 1;

-- voter4 (constituency 1) votes for candidate 2
INSERT INTO Vote (voter_id, candidate_id, election_id) VALUES (4, 2, 1);
UPDATE Voter SET has_voted = TRUE WHERE voter_id = 4;

-- voter7 (constituency 1) votes for candidate 1
INSERT INTO Vote (voter_id, candidate_id, election_id) VALUES (7, 1, 1);
UPDATE Voter SET has_voted = TRUE WHERE voter_id = 7;

-- voter2 (constituency 3) votes for candidate 4
INSERT INTO Vote (voter_id, candidate_id, election_id) VALUES (2, 4, 1);
UPDATE Voter SET has_voted = TRUE WHERE voter_id = 2;

-- voter5 (constituency 5) votes for candidate 8
INSERT INTO Vote (voter_id, candidate_id, election_id) VALUES (5, 8, 1);
UPDATE Voter SET has_voted = TRUE WHERE voter_id = 5;

-- Audit log entries
INSERT INTO Audit_Log (user_type, user_id, action, detail) VALUES
('Voter', 1, 'VOTE_CAST', 'Voter cast vote for candidate_id=1 in election_id=1'),
('Voter', 4, 'VOTE_CAST', 'Voter cast vote for candidate_id=2 in election_id=1'),
('Admin', 1, 'ELECTION_CREATED', 'Admin created General Election 2025'),
('Admin', 1, 'ELECTION_STATUS_CHANGED', 'Election status set to Active');

SELECT 'Sample data inserted successfully!' AS status;
