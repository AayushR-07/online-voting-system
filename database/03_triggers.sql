-- ============================================================
-- FILE: 03_triggers.sql
-- PROJECT: Online Voting System
-- DESC: All triggers for data integrity and automation
-- ============================================================

USE online_voting_db;

DELIMITER $$

-- ─────────────────────────────────────────────
-- TRIGGER 1: Prevent duplicate voting
-- Fires BEFORE a vote is inserted.
-- Even though we have a UNIQUE constraint, this trigger
-- gives a clean, descriptive error message.
-- ─────────────────────────────────────────────
CREATE TRIGGER trg_prevent_duplicate_vote
BEFORE INSERT ON Vote
FOR EACH ROW
BEGIN
    DECLARE already_voted INT DEFAULT 0;

    SELECT COUNT(*) INTO already_voted
    FROM Vote
    WHERE voter_id = NEW.voter_id
      AND election_id = NEW.election_id;

    IF already_voted > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR: You have already cast your vote in this election.';
    END IF;
END$$

-- ─────────────────────────────────────────────
-- TRIGGER 2: Check voter eligibility before voting
-- ─────────────────────────────────────────────
CREATE TRIGGER trg_check_voter_eligibility
BEFORE INSERT ON Vote
FOR EACH ROW
BEGIN
    DECLARE eligible BOOLEAN DEFAULT FALSE;

    SELECT is_eligible INTO eligible
    FROM Voter
    WHERE voter_id = NEW.voter_id;

    IF eligible = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR: This voter is not eligible to vote.';
    END IF;
END$$

-- ─────────────────────────────────────────────
-- TRIGGER 3: Check election is ACTIVE before voting
-- ─────────────────────────────────────────────
CREATE TRIGGER trg_check_election_active
BEFORE INSERT ON Vote
FOR EACH ROW
BEGIN
    DECLARE election_status VARCHAR(20);

    SELECT status INTO election_status
    FROM Election
    WHERE election_id = NEW.election_id;

    IF election_status != 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR: Voting is not currently open for this election.';
    END IF;
END$$

-- ─────────────────────────────────────────────
-- TRIGGER 4: Auto-update has_voted flag after vote
-- Fires AFTER a vote is successfully inserted.
-- ─────────────────────────────────────────────
CREATE TRIGGER trg_update_has_voted
AFTER INSERT ON Vote
FOR EACH ROW
BEGIN
    UPDATE Voter
    SET has_voted = TRUE
    WHERE voter_id = NEW.voter_id;
END$$

-- ─────────────────────────────────────────────
-- TRIGGER 5: Auto-log every vote to Audit_Log
-- ─────────────────────────────────────────────
CREATE TRIGGER trg_audit_vote
AFTER INSERT ON Vote
FOR EACH ROW
BEGIN
    INSERT INTO Audit_Log (user_type, user_id, action, detail)
    VALUES (
        'Voter',
        NEW.voter_id,
        'VOTE_CAST',
        CONCAT('Vote cast for candidate_id=', NEW.candidate_id,
               ' in election_id=', NEW.election_id)
    );
END$$

-- ─────────────────────────────────────────────
-- TRIGGER 6: Prevent editing a vote (no update allowed)
-- ─────────────────────────────────────────────
CREATE TRIGGER trg_no_vote_update
BEFORE UPDATE ON Vote
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'ERROR: Votes cannot be modified once cast.';
END$$

-- ─────────────────────────────────────────────
-- TRIGGER 7: Update Constituency total_voters on new registration
-- ─────────────────────────────────────────────
CREATE TRIGGER trg_update_total_voters
AFTER INSERT ON Voter
FOR EACH ROW
BEGIN
    UPDATE Constituency
    SET total_voters = total_voters + 1
    WHERE constituency_id = NEW.constituency_id;
END$$

DELIMITER ;

SELECT 'Triggers created successfully!' AS status;
