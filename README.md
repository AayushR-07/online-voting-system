# 🗳️ Online Voting System — DBMS Project

**Course:** Database Management System (DBMS)  
**Department:** Electronics and Computer Engineering  
**Group Members:**
- Aayush Ranjitkar [NCE080BCT003]
- Aditya Bajracharya [NCE080BCT005]
- Biraj Karki [NCE080BCT011]
- Kushal Acharya [NCE080BCT021]
- Nitesh Pant [NCE080BCT024]

---

## 📁 Project Structure

```
online-voting-system/
│
├── database/
│   ├── 01_schema.sql          ← Create all tables (DDL)
│   ├── 02_sample_data.sql     ← Insert sample records (DML)
│   ├── 03_triggers.sql        ← All triggers
│   ├── 04_procedures.sql      ← Stored procedures
│   ├── 05_views.sql           ← Views for reporting
│   └── 06_queries.sql         ← Sample queries / reports
│
├── frontend/
│   ├── index.html             ← Login / Landing page
│   ├── voter-dashboard.html   ← Voter: view candidates & vote
│   ├── admin-dashboard.html   ← Admin: manage elections
│   ├── results.html           ← Public results page
│   ├── css/
│   │   └── style.css          ← Global stylesheet
│   └── js/
│       ├── auth.js            ← Login / logout logic
│       ├── voter.js           ← Voter dashboard logic
│       ├── admin.js           ← Admin dashboard logic
│       └── results.js         ← Results page logic
│
├── backend/
│   └── db_config.php          ← Database connection config (PHP)
│
├── docs/
│   └── ER_Diagram_Description.md  ← ER Diagram description
│
└── README.md                  ← This file
```

---

## 🚀 Deployment Steps

### Prerequisites
- [XAMPP](https://www.apachefriends.org/) (includes Apache + MySQL + PHP) — free & easy
- A web browser

### Step 1 — Install XAMPP
1. Download XAMPP from https://www.apachefriends.org/
2. Install it (default settings are fine)
3. Open XAMPP Control Panel
4. Click **Start** next to **Apache** and **MySQL**

### Step 2 — Set Up the Database
1. Open your browser → go to `http://localhost/phpmyadmin`
2. Click **New** in the left sidebar
3. Create a database named: `online_voting_db`
4. Select the new database
5. Click the **SQL** tab
6. Open and copy the content of `database/01_schema.sql` → paste → click **Go**
7. Repeat for `02_sample_data.sql`, `03_triggers.sql`, `04_procedures.sql`, `05_views.sql`

### Step 3 — Copy Project to XAMPP
1. Copy the entire `online-voting-system/` folder into:
   - **Windows:** `C:\xampp\htdocs\`
   - **Mac/Linux:** `/opt/lampp/htdocs/`

### Step 4 — Run the Project
1. Open browser → go to: `http://localhost/online-voting-system/frontend/`
2. Login with sample credentials:
   - **Voter:** `voter1@example.com` / `password123`
   - **Admin:** `admin@election.gov.np` / `admin123`

---

## 🔑 Sample Login Credentials

| Role  | Email                    | Password   |
|-------|--------------------------|------------|
| Voter | voter1@example.com       | password123|
| Voter | voter2@example.com       | password123|
| Admin | admin@election.gov.np    | admin123   |

---

## 📌 Features Implemented
- Voter registration & login
- Admin login and election management
- Secure vote casting (one person, one vote)
- Duplicate vote prevention via trigger
- Real-time vote count via stored procedure
- Public results page
- Role-based access (Voter vs Admin)
