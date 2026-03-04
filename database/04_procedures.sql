-- ============================================================
-- FILE: 04_procedures.sql
-- PROJECT: Online Voting System
-- DESC: Stored procedures for core operations
-- ============================================================

USE online_voting_db;

DELIMITER $$

-- ─────────────────────────────────────────────
-- PROCEDURE 1: Register a new voter
-- ─────────────────────────────────────────────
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
    DECLARE age_years INT;
    DECLARE email_exists INT;

    -- Check if email already registered
    SELECT COUNT(*) INTO email_exists FROM Voter WHERE email = p_email;
    IF email_exists > 0 THEN
        SET p_message = 'ERROR: Email already registered.';
        LEAVE sp_RegisterVoter;  -- exit the procedure
    END IF;

    -- Check minimum voting age (18 years)
    SET age_years = TIMESTAMPDIFF(YEAR, p_dob, CURDATE());
    IF age_years < 18 THEN
        SET p_message = 'ERROR: Voter must be at least 18 years old.';
        LEAVE sp_RegisterVoter;
    END IF;

    -- Insert the voter
    INSERT INTO Voter (full_name, dob, gender, address, email, phone, password_hash, constituency_id, is_eligible)
    VALUES (p_full_name, p_dob, p_gender, p_address, p_email, p_phone, MD5(p_password), p_constituency_id, TRUE);

    -- Log the registration
    INSERT INTO Audit_Log (user_type, user_id, action, detail)
    VALUES ('Voter', LAST_INSERT_ID(), 'VOTER_REGISTERED', CONCAT('New voter registered: ', p_email));

    SET p_message = 'SUCCESS: Voter registered successfully.';
END$$

-- ─────────────────────────────────────────────
-- PROCEDURE 2: Voter Login
-- ─────────────────────────────────────────────
CREATE PROCEDURE sp_VoterLogin(
    IN  p_email       VARCHAR(150),
    IN  p_password    VARCHAR(255),
    OUT p_voter_id    INT,
    OUT p_message     VARCHAR(255)
)
BEGIN
    DECLARE v_id        INT DEFAULT 0;
    DECLARE v_eligible  BOOLEAN DEFAULT FALSE;

    SELECT voter_id, is_eligible
    INTO v_id, v_eligible
    FROM Voter
    WHERE email = p_email AND password_hash = MD5(p_password);

    IF v_id = 0 THEN
        SET p_voter_id = 0;
        SET p_message = 'ERROR: Invalid email or password.';
    ELSEIF v_eligible = FALSE THEN
        SET p_voter_id = 0;
        SET p_message = 'ERROR: Your account is not eligible to vote.';
    ELSE
        SET p_voter_id = v_id;
        SET p_message = 'SUCCESS: Login successful.';
        -- Log the login
        INSERT INTO Audit_Log (user_type, user_id, action, detail)
        VALUES ('Voter', v_id, 'LOGIN', CONCAT('Voter logged in: ', p_email));
    END IF;
END$$

-- ─────────────────────────────────────────────
-- PROCEDURE 3: Cast a Vote
-- ─────────────────────────────────────────────
CREATE PROCEDURE sp_CastVote(
    IN  p_voter_id     INT,
    IN  p_candidate_id INT,
    IN  p_election_id  INT,
    OUT p_message      VARCHAR(255)
)
BEGIN
    DECLARE v_const_voter INT;
    DECLARE v_const_cand  INT;

    -- Check constituency match
    SELECT constituency_id INTO v_const_voter FROM Voter     WHERE voter_id     = p_voter_id;
    SELECT constituency_id INTO v_const_cand  FROM Candidate WHERE candidate_id = p_candidate_id;

    IF v_const_voter != v_const_cand THEN
        SET p_message = 'ERROR: Candidate does not belong to your constituency.';
        LEAVE sp_CastVote;
    END IF;

    -- Attempt to insert vote (triggers will catch duplicates, ineligibility, inactive election)
    INSERT INTO Vote (voter_id, candidate_id, election_id)
    VALUES (p_voter_id, p_candidate_id, p_election_id);

    SET p_message = 'SUCCESS: Your vote has been recorded. Thank you!';
END$$

-- ─────────────────────────────────────────────
-- PROCEDURE 4: Generate and store results
-- Called by admin after election closes.
-- ─────────────────────────────────────────────
CREATE PROCEDURE sp_GenerateResults(
    IN  p_election_id INT,
    OUT p_message     VARCHAR(255)
)
BEGIN
    DECLARE el_status VARCHAR(20);

    SELECT status INTO el_status FROM Election WHERE election_id = p_election_id;

    IF el_status = 'Active' THEN
        SET p_message = 'ERROR: Election is still active. Close it before generating results.';
        LEAVE sp_GenerateResults;
    END IF;

    -- Clear any old results for this election
    DELETE FROM Result WHERE election_id = p_election_id;

    -- Insert fresh results with ranking
    INSERT INTO Result (election_id, candidate_id, total_votes, rank_position)
    SELECT
        p_election_id,
        c.candidate_id,
        COUNT(v.vote_id) AS total_votes,
        RANK() OVER (ORDER BY COUNT(v.vote_id) DESC) AS rank_position
    FROM Candidate c
    LEFT JOIN Vote v
        ON c.candidate_id = v.candidate_id
       AND v.election_id  = p_election_id
    WHERE c.election_id = p_election_id
    GROUP BY c.candidate_id;

    SET p_message = 'SUCCESS: Results generated and stored.';
END$$

-- ─────────────────────────────────────────────
-- PROCEDURE 5: Get voter status
-- ─────────────────────────────────────────────
CREATE PROCEDURE sp_GetVoterStatus(
    IN p_voter_id INT
)
BEGIN
    SELECT
        v.voter_id,
        v.full_name,
        v.email,
        v.is_eligible,
        v.has_voted,
        c.constituency_name,
        d.district_name
    FROM Voter v
    JOIN Constituency c ON v.constituency_id = c.constituency_id
    JOIN District     d ON c.district_id     = d.district_id
    WHERE v.voter_id = p_voter_id;
END$$

-- ─────────────────────────────────────────────
-- PROCEDURE 6: Admin changes election status
-- ─────────────────────────────────────────────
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

SELECT 'Stored procedures created successfully!' AS status;
