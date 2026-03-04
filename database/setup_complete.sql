-- ============================================================
-- FILE: setup_complete.sql
-- PROJECT: Online Voting System
-- DESC: Complete database setup — schema, data, triggers,
--       procedures, views — all in one file.
-- RUN: mysql -u root online_voting_db < "C:/xampp/htdocs/online-voting-system/database/setup_complete.sql"
-- ============================================================

USE online_voting_db;

-- ============================================================
-- PART 1: SCHEMA (Tables)
-- ============================================================

CREATE TABLE District (
    district_id   INT AUTO_INCREMENT PRIMARY KEY,
    district_name VARCHAR(100) NOT NULL,
    province      VARCHAR(100) NOT NULL
);

CREATE TABLE Constituency (
    constituency_id   INT AUTO_INCREMENT PRIMARY KEY,
    constituency_name VARCHAR(100) NOT NULL,
    district_id       INT NOT NULL,
    total_voters      INT DEFAULT 0,
    FOREIGN KEY (district_id) REFERENCES District(district_id) ON DELETE CASCADE
);

CREATE TABLE Party (
    party_id     INT AUTO_INCREMENT PRIMARY KEY,
    party_name   VARCHAR(150) NOT NULL UNIQUE,
    abbreviation VARCHAR(20),
    symbol       VARCHAR(100),
    founded_year YEAR
);

CREATE TABLE Voter (
    voter_id        INT AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(150) NOT NULL,
    dob             DATE NOT NULL,
    gender          ENUM('Male', 'Female', 'Other') NOT NULL,
    address         VARCHAR(255),
    email           VARCHAR(150) NOT NULL UNIQUE,
    phone           VARCHAR(15),
    password_hash   VARCHAR(255) NOT NULL,
    constituency_id INT NOT NULL,
    is_eligible     BOOLEAN DEFAULT TRUE,
    has_voted       BOOLEAN DEFAULT FALSE,
    registered_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (constituency_id) REFERENCES Constituency(constituency_id)
);

CREATE TABLE Admin (
    admin_id      INT AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(150) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role          ENUM('SuperAdmin', 'ElectionOfficer') DEFAULT 'ElectionOfficer',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Election (
    election_id   INT AUTO_INCREMENT PRIMARY KEY,
    election_name VARCHAR(200) NOT NULL,
    election_type ENUM('General', 'Local', 'ByElection') NOT NULL,
    start_date    DATETIME NOT NULL,
    end_date      DATETIME NOT NULL,
    status        ENUM('Upcoming', 'Active', 'Closed') DEFAULT 'Upcoming',
    created_by    INT,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES Admin(admin_id),
    CHECK (end_date > start_date)
);

CREATE TABLE Candidate (
    candidate_id    INT AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(150) NOT NULL,
    party_id        INT,
    constituency_id INT NOT NULL,
    election_id     INT NOT NULL,
    symbol          VARCHAR(100),
    bio             TEXT,
    photo_url       VARCHAR(255),
    FOREIGN KEY (party_id) REFERENCES Party(party_id),
    FOREIGN KEY (constituency_id) REFERENCES Constituency(constituency_id),
    FOREIGN KEY (election_id) REFERENCES Election(election_id) ON DELETE CASCADE
);

CREATE TABLE Vote (
    vote_id      INT AUTO_INCREMENT PRIMARY KEY,
    voter_id     INT NOT NULL,
    candidate_id INT NOT NULL,
    election_id  INT NOT NULL,
    voted_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (voter_id) REFERENCES Voter(voter_id),
    FOREIGN KEY (candidate_id) REFERENCES Candidate(candidate_id),
    FOREIGN KEY (election_id) REFERENCES Election(election_id),
    UNIQUE KEY unique_voter_election (voter_id, election_id)
);

CREATE TABLE Result (
    result_id     INT AUTO_INCREMENT PRIMARY KEY,
    election_id   INT NOT NULL,
    candidate_id  INT NOT NULL,
    total_votes   INT DEFAULT 0,
    rank_position INT,
    declared_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (election_id) REFERENCES Election(election_id),
    FOREIGN KEY (candidate_id) REFERENCES Candidate(candidate_id),
    UNIQUE KEY unique_result (election_id, candidate_id)
);

CREATE TABLE Audit_Log (
    log_id     INT AUTO_INCREMENT PRIMARY KEY,
    user_type  ENUM('Voter', 'Admin') NOT NULL,
    user_id    INT NOT NULL,
    action     VARCHAR(255) NOT NULL,
    detail     TEXT,
    ip_address VARCHAR(45),
    logged_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

SELECT 'PART 1: Tables created successfully!' AS status;

-- ============================================================
-- PART 2: SAMPLE DATA
-- ============================================================

INSERT INTO District (district_name, province) VALUES
('Kathmandu', 'Bagmati Province'),
('Lalitpur',  'Bagmati Province'),
('Bhaktapur', 'Bagmati Province'),
('Chitwan',   'Bagmati Province'),
('Kaski',     'Gandaki Province');

INSERT INTO Constituency (constituency_name, district_id, total_voters) VALUES
('Kathmandu-1', 1, 15000),
('Kathmandu-2', 1, 14500),
('Lalitpur-1',  2, 12000),
('Bhaktapur-1', 3, 11000),
('Pokhara-1',   5, 13000);

INSERT INTO Party (party_name, abbreviation, symbol, founded_year) VALUES
('Nepal Communist Party',       'NCP', 'Sun',  1949),
('Nepali Congress',             'NC',  'Tree', 1950),
('Rastriya Prajatantra Party',  'RPP', 'Cow',  1990),
('Independent',                 'IND',  NULL,  NULL);

INSERT INTO Admin (full_name, email, password_hash, role) VALUES
('Rajesh Sharma', 'admin@election.gov.np',   MD5('admin123'),   'SuperAdmin'),
('Sunita Gurung', 'officer@election.gov.np', MD5('officer123'), 'ElectionOfficer');

INSERT INTO Voter (full_name, dob, gender, address, email, phone, password_hash, constituency_id, is_eligible, has_voted) VALUES
('Ram Prasad Thapa',   '1990-05-12', 'Male',   'Bouddha, KTM',     'voter1@example.com', '9841000001', MD5('password123'), 1, TRUE,  FALSE),
('Sita Devi Shrestha', '1992-08-20', 'Female', 'Patan, Lalitpur',  'voter2@example.com', '9841000002', MD5('password123'), 3, TRUE,  FALSE),
('Bikash Karmacharya', '1988-03-15', 'Male',   'Bhaktapur Tole',   'voter3@example.com', '9841000003', MD5('password123'), 4, TRUE,  FALSE),
('Anita Maharjan',     '1995-11-30', 'Female', 'Kirtipur, KTM',    'voter4@example.com', '9841000004', MD5('password123'), 1, TRUE,  FALSE),
('Suresh Rai',         '1985-07-07', 'Male',   'Lakeside, Pokhara','voter5@example.com', '9841000005', MD5('password123'), 5, TRUE,  FALSE),
('Manisha Tamang',     '1993-01-25', 'Female', 'Baneshwor, KTM',   'voter6@example.com', '9841000006', MD5('password123'), 2, TRUE,  FALSE),
('Deepak Adhikari',    '1980-09-10', 'Male',   'Koteshwor, KTM',   'voter7@example.com', '9841000007', MD5('password123'), 1, TRUE,  FALSE),
('Priya Basnet',       '1998-04-18', 'Female', 'New Baneshwor',    'voter8@example.com', '9841000008', MD5('password123'), 2, FALSE, FALSE);

INSERT INTO Election (election_name, election_type, start_date, end_date, status, created_by) VALUES
('General Election 2025',    'General', '2025-11-20 06:00:00', '2025-11-20 18:00:00', 'Active',   1),
('Local Body Election 2025', 'Local',   '2025-12-15 06:00:00', '2025-12-15 18:00:00', 'Upcoming', 1);

INSERT INTO Candidate (full_name, party_id, constituency_id, election_id, symbol, bio) VALUES
('Mohan Bahadur KC',     1, 1, 1, 'Sun',  'Experienced politician with 15 years in public service.'),
('Geeta Rana Magar',     2, 1, 1, 'Tree', 'Social worker and education activist.'),
('Nabin Adhikari',       4, 1, 1, NULL,   'Independent candidate, local businessman.'),
('Prabha Khadka',        2, 3, 1, 'Tree', 'Former teacher and community leader.'),
('Raju Shrestha',        1, 3, 1, 'Sun',  'Youth leader and entrepreneur.'),
('Hari Prasad Neupane',  3, 2, 1, 'Cow',  'Veteran politician and lawyer.'),
('Kamala Devi Thapa',    1, 2, 1, 'Sun',  'Women rights activist.'),
('Dipendra Gurung',      2, 5, 1, 'Tree', 'Tourism entrepreneur and local leader.'),
('Santosh Poudel',       1, 5, 1, 'Sun',  'Engineer and development worker.');

INSERT INTO Audit_Log (user_type, user_id, action, detail) VALUES
('Admin', 1, 'ELECTION_CREATED',        'Admin created General Election 2025'),
('Admin', 1, 'ELECTION_STATUS_CHANGED', 'Election status set to Active');

SELECT 'PART 2: Sample data inserted successfully!' AS status;

-- ============================================================
-- PART 3: TRIGGERS
-- ============================================================

DELIMITER $$

CREATE TRIGGER trg_prevent_duplicate_vote
BEFORE INSERT ON Vote
FOR EACH ROW
BEGIN
    DECLARE already_voted INT DEFAULT 0;
    SELECT COUNT(*) INTO already_voted
    FROM Vote
    WHERE voter_id = NEW.voter_id AND election_id = NEW.election_id;
    IF already_voted > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR: You have already cast your vote in this election.';
    END IF;
END$$

CREATE TRIGGER trg_check_voter_eligibility
BEFORE INSERT ON Vote
FOR EACH ROW
BEGIN
    DECLARE eligible BOOLEAN DEFAULT FALSE;
    SELECT is_eligible INTO eligible FROM Voter WHERE voter_id = NEW.voter_id;
    IF eligible = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR: This voter is not eligible to vote.';
    END IF;
END$$

CREATE TRIGGER trg_check_election_active
BEFORE INSERT ON Vote
FOR EACH ROW
BEGIN
    DECLARE election_status VARCHAR(20);
    SELECT status INTO election_status FROM Election WHERE election_id = NEW.election_id;
    IF election_status != 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR: Voting is not currently open for this election.';
    END IF;
END$$

CREATE TRIGGER trg_update_has_voted
AFTER INSERT ON Vote
FOR EACH ROW
BEGIN
    UPDATE Voter SET has_voted = TRUE WHERE voter_id = NEW.voter_id;
END$$

CREATE TRIGGER trg_audit_vote
AFTER INSERT ON Vote
FOR EACH ROW
BEGIN
    INSERT INTO Audit_Log (user_type, user_id, action, detail)
    VALUES (
        'Voter', NEW.voter_id, 'VOTE_CAST',
        CONCAT('Vote cast for candidate_id=', NEW.candidate_id,
               ' in election_id=', NEW.election_id)
    );
END$$

CREATE TRIGGER trg_no_vote_update
BEFORE UPDATE ON Vote
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'ERROR: Votes cannot be modified once cast.';
END$$

CREATE TRIGGER trg_update_total_voters
AFTER INSERT ON Voter
FOR EACH ROW
BEGIN
    UPDATE Constituency SET total_voters = total_voters + 1
    WHERE constituency_id = NEW.constituency_id;
END$$

DELIMITER ;

SELECT 'PART 3: Triggers created successfully!' AS status;

-- ============================================================
-- PART 4: STORED PROCEDURES
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_RegisterVoter(
    IN p_full_name       VARCHAR(150),
    IN p_dob             DATE,
    IN p_gender          ENUM('Male', 'Female', 'Other'),
    IN p_address         VARCHAR(255),
    IN p_email           VARCHAR(150),
    IN p_phone           VARCHAR(15),
    IN p_password        VARCHAR(255),
    IN p_constituency_id INT,
    OUT p_message        VARCHAR(255)
)
BEGIN
    DECLARE age_years    INT;
    DECLARE email_exists INT;
    SET p_message = '';

    SELECT COUNT(*) INTO email_exists FROM Voter WHERE email = p_email;
    IF email_exists > 0 THEN
        SET p_message = 'ERROR: Email already registered.';
    ELSE
        SET age_years = TIMESTAMPDIFF(YEAR, p_dob, CURDATE());
        IF age_years < 18 THEN
            SET p_message = 'ERROR: Voter must be at least 18 years old.';
        ELSE
            INSERT INTO Voter (full_name, dob, gender, address, email, phone, password_hash, constituency_id, is_eligible)
            VALUES (p_full_name, p_dob, p_gender, p_address, p_email, p_phone, MD5(p_password), p_constituency_id, TRUE);
            INSERT INTO Audit_Log (user_type, user_id, action, detail)
            VALUES ('Voter', LAST_INSERT_ID(), 'VOTER_REGISTERED', CONCAT('New voter registered: ', p_email));
            SET p_message = 'SUCCESS: Voter registered successfully.';
        END IF;
    END IF;
END$$

CREATE PROCEDURE sp_VoterLogin(
    IN  p_email     VARCHAR(150),
    IN  p_password  VARCHAR(255),
    OUT p_voter_id  INT,
    OUT p_message   VARCHAR(255)
)
BEGIN
    DECLARE v_id       INT     DEFAULT 0;
    DECLARE v_eligible BOOLEAN DEFAULT FALSE;

    SELECT voter_id, is_eligible INTO v_id, v_eligible
    FROM Voter
    WHERE email = p_email AND password_hash = MD5(p_password);

    IF v_id = 0 THEN
        SET p_voter_id = 0;
        SET p_message  = 'ERROR: Invalid email or password.';
    ELSEIF v_eligible = FALSE THEN
        SET p_voter_id = 0;
        SET p_message  = 'ERROR: Your account is not eligible to vote.';
    ELSE
        SET p_voter_id = v_id;
        SET p_message  = 'SUCCESS: Login successful.';
        INSERT INTO Audit_Log (user_type, user_id, action, detail)
        VALUES ('Voter', v_id, 'LOGIN', CONCAT('Voter logged in: ', p_email));
    END IF;
END$$

CREATE PROCEDURE sp_CastVote(
    IN  p_voter_id     INT,
    IN  p_candidate_id INT,
    IN  p_election_id  INT,
    OUT p_message      VARCHAR(255)
)
BEGIN
    DECLARE v_const_voter INT;
    DECLARE v_const_cand  INT;

    SELECT constituency_id INTO v_const_voter FROM Voter     WHERE voter_id     = p_voter_id;
    SELECT constituency_id INTO v_const_cand  FROM Candidate WHERE candidate_id = p_candidate_id;

    IF v_const_voter != v_const_cand THEN
        SET p_message = 'ERROR: Candidate does not belong to your constituency.';
    ELSE
        INSERT INTO Vote (voter_id, candidate_id, election_id)
        VALUES (p_voter_id, p_candidate_id, p_election_id);
        SET p_message = 'SUCCESS: Your vote has been recorded. Thank you!';
    END IF;
END$$

CREATE PROCEDURE sp_GenerateResults(
    IN  p_election_id INT,
    OUT p_message     VARCHAR(255)
)
BEGIN
    DECLARE el_status VARCHAR(20);

    SELECT status INTO el_status FROM Election WHERE election_id = p_election_id;

    IF el_status = 'Active' THEN
        SET p_message = 'ERROR: Election is still active. Close it before generating results.';
    ELSE
        DELETE FROM Result WHERE election_id = p_election_id;
        INSERT INTO Result (election_id, candidate_id, total_votes, rank_position)
        SELECT
            p_election_id,
            c.candidate_id,
            COUNT(v.vote_id) AS total_votes,
            RANK() OVER (ORDER BY COUNT(v.vote_id) DESC) AS rank_position
        FROM Candidate c
        LEFT JOIN Vote v ON c.candidate_id = v.candidate_id
                        AND v.election_id  = p_election_id
        WHERE c.election_id = p_election_id
        GROUP BY c.candidate_id;
        SET p_message = 'SUCCESS: Results generated and stored.';
    END IF;
END$$

CREATE PROCEDURE sp_GetVoterStatus(
    IN p_voter_id INT
)
BEGIN
    SELECT v.voter_id, v.full_name, v.email, v.is_eligible, v.has_voted,
           c.constituency_name, d.district_name
    FROM Voter v
    JOIN Constituency c ON v.constituency_id = c.constituency_id
    JOIN District     d ON c.district_id     = d.district_id
    WHERE v.voter_id = p_voter_id;
END$$

CREATE PROCEDURE sp_ChangeElectionStatus(
    IN  p_election_id INT,
    IN  p_new_status  ENUM('Upcoming', 'Active', 'Closed'),
    IN  p_admin_id    INT,
    OUT p_message     VARCHAR(255)
)
BEGIN
    UPDATE Election SET status = p_new_status WHERE election_id = p_election_id;
    INSERT INTO Audit_Log (user_type, user_id, action, detail)
    VALUES ('Admin', p_admin_id, 'ELECTION_STATUS_CHANGED',
            CONCAT('Election ', p_election_id, ' status changed to ', p_new_status));
    SET p_message = CONCAT('SUCCESS: Election status updated to ', p_new_status);
END$$

DELIMITER ;

SELECT 'PART 4: Stored procedures created successfully!' AS status;

-- ============================================================
-- PART 5: VIEWS
-- ============================================================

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
    con.constituency_id,
    COUNT(v.vote_id) AS total_votes,
    RANK() OVER (
        PARTITION BY e.election_id, con.constituency_id
        ORDER BY COUNT(v.vote_id) DESC
    ) AS current_rank
FROM Election  e
JOIN Candidate    c   ON c.election_id     = e.election_id
JOIN Constituency con ON c.constituency_id = con.constituency_id
LEFT JOIN Party   p   ON c.party_id        = p.party_id
LEFT JOIN Vote    v   ON v.candidate_id    = c.candidate_id
                     AND v.election_id     = e.election_id
GROUP BY e.election_id, c.candidate_id, con.constituency_id;

CREATE OR REPLACE VIEW vw_VoterActivity AS
SELECT
    v.voter_id, v.full_name, v.email, v.phone,
    v.is_eligible, v.has_voted, v.registered_at,
    c.constituency_name, d.district_name
FROM Voter        v
JOIN Constituency c ON v.constituency_id = c.constituency_id
JOIN District     d ON c.district_id     = d.district_id
ORDER BY v.has_voted DESC, v.full_name;

CREATE OR REPLACE VIEW vw_CandidateList AS
SELECT
    c.candidate_id,
    c.full_name    AS candidate_name,
    p.party_name,
    p.abbreviation AS party_abbr,
    c.symbol, c.bio,
    con.constituency_name,
    e.election_name,
    e.status AS election_status
FROM Candidate    c
JOIN Election     e   ON c.election_id     = e.election_id
JOIN Constituency con ON c.constituency_id = con.constituency_id
LEFT JOIN Party   p   ON c.party_id        = p.party_id
WHERE e.status IN ('Active', 'Upcoming')
ORDER BY con.constituency_name, c.full_name;

CREATE OR REPLACE VIEW vw_ElectionSummary AS
SELECT
    e.election_id, e.election_name, e.election_type,
    e.start_date, e.end_date, e.status,
    COUNT(DISTINCT c.candidate_id)  AS total_candidates,
    COUNT(DISTINCT v.vote_id)       AS total_votes_cast,
    COUNT(DISTINCT voter.voter_id)  AS registered_voters
FROM Election e
LEFT JOIN Candidate c     ON c.election_id    = e.election_id
LEFT JOIN Vote      v     ON v.election_id    = e.election_id
LEFT JOIN Voter     voter ON voter.is_eligible = TRUE
GROUP BY e.election_id;

CREATE OR REPLACE VIEW vw_AuditTrail AS
SELECT
    l.log_id, l.user_type, l.user_id,
    CASE
        WHEN l.user_type = 'Voter' THEN (SELECT full_name FROM Voter WHERE voter_id = l.user_id)
        WHEN l.user_type = 'Admin' THEN (SELECT full_name FROM Admin WHERE admin_id = l.user_id)
    END AS user_name,
    l.action, l.detail, l.logged_at
FROM Audit_Log l
ORDER BY l.logged_at DESC;

SELECT 'PART 5: Views created successfully!' AS status;

-- ============================================================
-- ALL DONE
-- ============================================================
SELECT '✓ Database setup complete! All tables, data, triggers, procedures and views are ready.' AS final_status;
