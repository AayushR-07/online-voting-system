-- ============================================================
-- FILE: 01_schema.sql
-- PROJECT: Online Voting System
-- AUTHORS: NCE080BCT003, BCT005, BCT011, BCT021, BCT024
-- DATE: 2025
-- DESC: Create all tables with constraints (DDL)
-- ============================================================

-- Drop and recreate database cleanly
DROP DATABASE IF EXISTS online_voting_db;
CREATE DATABASE online_voting_db;
USE online_voting_db;

-- ─────────────────────────────────────────────
-- TABLE: District
-- ─────────────────────────────────────────────
CREATE TABLE District (
    district_id   INT AUTO_INCREMENT PRIMARY KEY,
    district_name VARCHAR(100) NOT NULL,
    province      VARCHAR(100) NOT NULL
);

-- ─────────────────────────────────────────────
-- TABLE: Constituency
-- ─────────────────────────────────────────────
CREATE TABLE Constituency (
    constituency_id   INT AUTO_INCREMENT PRIMARY KEY,
    constituency_name VARCHAR(100) NOT NULL,
    district_id       INT NOT NULL,
    total_voters      INT DEFAULT 0,
    FOREIGN KEY (district_id) REFERENCES District(district_id)
        ON DELETE CASCADE
);

-- ─────────────────────────────────────────────
-- TABLE: Party
-- ─────────────────────────────────────────────
CREATE TABLE Party (
    party_id     INT AUTO_INCREMENT PRIMARY KEY,
    party_name   VARCHAR(150) NOT NULL UNIQUE,
    abbreviation VARCHAR(20),
    symbol       VARCHAR(100),
    founded_year YEAR
);

-- ─────────────────────────────────────────────
-- TABLE: Voter
-- ─────────────────────────────────────────────
CREATE TABLE Voter (
    voter_id         INT AUTO_INCREMENT PRIMARY KEY,
    full_name        VARCHAR(150) NOT NULL,
    dob              DATE NOT NULL,
    gender           ENUM('Male', 'Female', 'Other') NOT NULL,
    address          VARCHAR(255),
    email            VARCHAR(150) NOT NULL UNIQUE,
    phone            VARCHAR(15),
    password_hash    VARCHAR(255) NOT NULL,
    constituency_id  INT NOT NULL,
    is_eligible      BOOLEAN DEFAULT TRUE,
    has_voted        BOOLEAN DEFAULT FALSE,
    registered_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (constituency_id) REFERENCES Constituency(constituency_id)
);

-- ─────────────────────────────────────────────
-- TABLE: Admin
-- ─────────────────────────────────────────────
CREATE TABLE Admin (
    admin_id      INT AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(150) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role          ENUM('SuperAdmin', 'ElectionOfficer') DEFAULT 'ElectionOfficer',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────────
-- TABLE: Election
-- ─────────────────────────────────────────────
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

-- ─────────────────────────────────────────────
-- TABLE: Candidate
-- ─────────────────────────────────────────────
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
    FOREIGN KEY (election_id) REFERENCES Election(election_id)
        ON DELETE CASCADE
);

-- ─────────────────────────────────────────────
-- TABLE: Vote
-- This is the most critical table.
-- UNIQUE on (voter_id, election_id) ensures one vote per election.
-- ─────────────────────────────────────────────
CREATE TABLE Vote (
    vote_id      INT AUTO_INCREMENT PRIMARY KEY,
    voter_id     INT NOT NULL,
    candidate_id INT NOT NULL,
    election_id  INT NOT NULL,
    voted_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (voter_id) REFERENCES Voter(voter_id),
    FOREIGN KEY (candidate_id) REFERENCES Candidate(candidate_id),
    FOREIGN KEY (election_id) REFERENCES Election(election_id),
    -- ★ KEY CONSTRAINT: prevents duplicate voting
    UNIQUE KEY unique_voter_election (voter_id, election_id)
);

-- ─────────────────────────────────────────────
-- TABLE: Result
-- Stores computed final results after election closes.
-- ─────────────────────────────────────────────
CREATE TABLE Result (
    result_id    INT AUTO_INCREMENT PRIMARY KEY,
    election_id  INT NOT NULL,
    candidate_id INT NOT NULL,
    total_votes  INT DEFAULT 0,
    rank_position INT,
    declared_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (election_id) REFERENCES Election(election_id),
    FOREIGN KEY (candidate_id) REFERENCES Candidate(candidate_id),
    UNIQUE KEY unique_result (election_id, candidate_id)
);

-- ─────────────────────────────────────────────
-- TABLE: Audit_Log
-- Records every important action for transparency.
-- ─────────────────────────────────────────────
CREATE TABLE Audit_Log (
    log_id     INT AUTO_INCREMENT PRIMARY KEY,
    user_type  ENUM('Voter', 'Admin') NOT NULL,
    user_id    INT NOT NULL,
    action     VARCHAR(255) NOT NULL,
    detail     TEXT,
    ip_address VARCHAR(45),
    logged_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Done!
SELECT 'Schema created successfully!' AS status;
