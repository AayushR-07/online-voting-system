// voter.js — Voter Dashboard

let selectedCandidateId   = null;
let selectedCandidateName = null;
let selectedParty         = null;
let selectedSymbol        = null;
let currentVoter          = null;

document.addEventListener('DOMContentLoaded', function () {
    requireLogin('voter');
    currentVoter = JSON.parse(sessionStorage.getItem('user'));

    document.getElementById('welcomeMsg').textContent       = 'Welcome, ' + currentVoter.full_name.split(' ')[0];
    document.getElementById('voterName').textContent        = currentVoter.full_name;
    document.getElementById('constituencyName').textContent = currentVoter.constituency_name;
    document.getElementById('eligibilityStatus').innerHTML  = '✅ Eligible';
    document.getElementById('loginTime').textContent        = sessionStorage.getItem('loginTime') || 'Now';

    if (currentVoter.has_voted == 1 || currentVoter.has_voted === true) {
        document.getElementById('votingSection').style.display       = 'none';
        document.getElementById('alreadyVotedSection').style.display = 'block';
        document.getElementById('voteStatus').innerHTML = '✔ Voted';
    } else {
        document.getElementById('voteStatus').innerHTML = '⏳ Pending';
        renderCandidates();
    }
});

async function renderCandidates() {
    const grid = document.getElementById('candidateGrid');
    grid.innerHTML = '<p style="color:var(--muted);">Loading candidates...</p>';
    try {
        const res  = await fetch(BASE_URL + '/backend/get_candidates.php?constituency_id='
                                 + currentVoter.constituency_id + '&election_id=1');
        const data = await res.json();
        if (!data.candidates || data.candidates.length === 0) {
            grid.innerHTML = '<p style="color:var(--muted);">No candidates found for your constituency.</p>';
            return;
        }
        const icons = {'Sun':'☀️','Tree':'🌳','Cow':'🐄'};
        grid.innerHTML = data.candidates.map(c => `
            <div class="candidate-card" id="card_${c.candidate_id}"
                 onclick="selectCandidate(${c.candidate_id},'${c.full_name}','${c.party_name}','${c.symbol||'—'}')">
                <span class="selected-tick">✔</span>
                <div class="avatar">${icons[c.symbol]||'👤'}</div>
                <div class="name">${c.full_name}</div>
                <div class="party">${c.party_name} (${c.party_abbr})</div>
                <div class="symbol-badge">Symbol: ${c.symbol||'—'}</div>
                <p style="font-size:0.78rem;color:#888;margin-top:8px;">${c.bio||''}</p>
            </div>
        `).join('');
    } catch (err) {
        grid.innerHTML = '<p style="color:red;">Error loading candidates. Make sure server is running.</p>';
    }
}

function selectCandidate(candidateId, name, party, symbol) {
    document.querySelectorAll('.candidate-card').forEach(el => el.classList.remove('selected'));
    document.getElementById('card_' + candidateId).classList.add('selected');
    selectedCandidateId   = candidateId;
    selectedCandidateName = name;
    selectedParty         = party;
    selectedSymbol        = symbol;
    const confirmSection  = document.getElementById('confirmSection');
    confirmSection.style.display = 'block';
    confirmSection.scrollIntoView({behavior:'smooth', block:'start'});
    document.getElementById('confirmDetails').innerHTML = `
        <p style="margin-bottom:8px;"><strong>You are voting for:</strong></p>
        <p style="font-size:1.1rem;color:var(--primary);font-weight:600;">${name}</p>
        <p style="color:var(--muted);font-size:0.9rem;">${party} &nbsp;|&nbsp; Symbol: ${symbol}</p>
        <p style="color:var(--muted);font-size:0.85rem;margin-top:8px;">
            Constituency: ${currentVoter.constituency_name}</p>
        <p style="color:#c0392b;font-size:0.82rem;margin-top:10px;">
            ⚠️ This action cannot be undone. Please confirm carefully.</p>
    `;
}

function cancelSelection() {
    document.querySelectorAll('.candidate-card').forEach(el => el.classList.remove('selected'));
    document.getElementById('confirmSection').style.display = 'none';
    selectedCandidateId = null;
}

async function submitVote() {
    if (!selectedCandidateId) return;
    try {
        const res  = await fetch(BASE_URL + '/backend/cast_vote.php', {
            method: 'POST',
            headers: {'Content-Type':'application/json'},
            body: JSON.stringify({
                voter_id:     currentVoter.voter_id,
                candidate_id: selectedCandidateId,
                election_id:  1
            })
        });
        const data = await res.json();
        if (data.status === 'success') {
            currentVoter.has_voted = true;
            sessionStorage.setItem('user', JSON.stringify(currentVoter));
            document.getElementById('votingSection').style.display       = 'none';
            document.getElementById('confirmSection').style.display      = 'none';
            document.getElementById('alreadyVotedSection').style.display = 'block';
            document.getElementById('voteStatus').innerHTML = '✔ Voted';
            showAlert('mainAlert','success','🎉 Your vote has been recorded successfully!');
            addAuditRow('VOTE_CAST','Vote cast for ' + selectedCandidateName + ' (' + selectedParty + ')');
        } else {
            showAlert('mainAlert','danger', data.message);
        }
    } catch (err) {
        showAlert('mainAlert','danger','Cannot connect to server.');
    }
}

function addAuditRow(action, detail) {
    const tbody = document.getElementById('activityLog');
    const tr    = document.createElement('tr');
    tr.innerHTML = `<td>${action}</td><td>${detail}</td><td>${new Date().toLocaleTimeString()}</td>`;
    tbody.appendChild(tr);
}