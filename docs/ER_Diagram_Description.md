# ER Diagram Description — Online Voting System

## Entities and Attributes

### 1. District
- district_id (PK)
- district_name
- province

### 2. Constituency
- constituency_id (PK)
- constituency_name
- district_id (FK → District)
- total_voters

### 3. Party
- party_id (PK)
- party_name
- abbreviation
- symbol
- founded_year

### 4. Voter
- voter_id (PK)
- full_name
- dob
- gender
- address
- email (UNIQUE)
- phone
- password_hash
- constituency_id (FK → Constituency)
- is_eligible
- has_voted
- registered_at

### 5. Admin
- admin_id (PK)
- full_name
- email (UNIQUE)
- password_hash
- role (SuperAdmin / ElectionOfficer)
- created_at

### 6. Election
- election_id (PK)
- election_name
- election_type (General / Local / ByElection)
- start_date
- end_date
- status (Upcoming / Active / Closed)
- created_by (FK → Admin)

### 7. Candidate
- candidate_id (PK)
- full_name
- party_id (FK → Party)
- constituency_id (FK → Constituency)
- election_id (FK → Election)
- symbol
- bio

### 8. Vote
- vote_id (PK)
- voter_id (FK → Voter)
- candidate_id (FK → Candidate)
- election_id (FK → Election)
- voted_at
- UNIQUE (voter_id, election_id) ← prevents duplicate voting

### 9. Result
- result_id (PK)
- election_id (FK → Election)
- candidate_id (FK → Candidate)
- total_votes
- rank_position
- declared_at

### 10. Audit_Log
- log_id (PK)
- user_type (Voter / Admin)
- user_id
- action
- detail
- logged_at

---

## Relationships

| Relationship         | Type  | Description                                      |
|----------------------|-------|--------------------------------------------------|
| Voter — Constituency | N:1   | Many voters belong to one constituency           |
| Constituency—District| N:1   | Many constituencies in one district              |
| Voter — Vote         | 1:1   | One voter casts one vote per election (UNIQUE)   |
| Vote — Candidate     | N:1   | Many votes for one candidate                     |
| Vote — Election      | N:1   | Many votes in one election                       |
| Candidate — Party    | N:1   | Many candidates from one party                   |
| Candidate—Constituency| N:1  | Many candidates in one constituency              |
| Candidate — Election | N:1   | Many candidates in one election                  |
| Result — Election    | N:1   | Many results belong to one election              |
| Admin — Election     | 1:N   | One admin creates many elections                 |

---

## Key Integrity Constraints

1. UNIQUE (voter_id, election_id) in Vote table → One person, one vote
2. CHECK (end_date > start_date) in Election → Valid election period
3. Voter.is_eligible must be TRUE to vote (enforced by trigger)
4. Election.status must be 'Active' to accept votes (enforced by trigger)
5. Voter.has_voted auto-updated by AFTER INSERT trigger on Vote

---

## Recommended Tool to Draw ER Diagram
- **dbdiagram.io** (free, paste SQL to auto-generate)
- **draw.io** (free, use Crow's Foot notation)
- **Lucidchart** (free tier available)
