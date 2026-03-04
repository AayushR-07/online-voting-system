// admin.js — Admin Dashboard (connected to backend)

document.addEventListener('DOMContentLoaded', function () {
    requireLogin('admin');
    showTab('elections');
    loadVoters();
    loadCandidates();
    loadAuditLog();
});

function showTab(tabName) {
    ['elections', 'voters', 'candidates', 'audit'].forEach(t => {
        const el = document.getElementById('tab_' + t);
        if (el) el.style.display = 'none';
    });
    const target = document.getElementById('tab_' + tabName);
    if (target) target.style.display = 'block';

    if (tabName === 'candidates') loadCandidates();
    if (tabName === 'voters')     loadVoters();
    if (tabName === 'audit')      loadAuditLog();
}

async function loadVoters() {
    try {
        const res  = await fetch(BASE_URL + '/backend/admin/get_voters.php');
        const data = await res.json();
        if (data.status !== 'success') return;

        const tbody = document.getElementById('voterTable');
        tbody.innerHTML = data.voters.map(v => `
            <tr>
                <td>${v.voter_id}</td>
                <td>${v.full_name}</td>
                <td>${v.email}</td>
                <td>${v.constituency_name}</td>
                <td>${v.is_eligible == 1
                    ? '<span style="color:green;">✔ Yes</span>'
                    : '<span style="color:red;">✘ No</span>'}</td>
                <td>${v.has_voted == 1
                    ? '<span style="color:green;">✔ Voted</span>'
                    : '<span style="color:#d68910;">⏳ Pending</span>'}</td>
                <td>
                    ${v.is_eligible == 1
                        ? `<button class="btn btn-sm btn-danger" onclick="toggleEligibility(${v.voter_id}, 0)">Revoke</button>`
                        : `<button class="btn btn-sm btn-success" onclick="toggleEligibility(${v.voter_id}, 1)">Restore</button>`
                    }
                </td>
            </tr>
        `).join('');

        document.getElementById('stat_voters').textContent = data.voters.length;
        const voted = data.voters.filter(v => v.has_voted == 1).length;
        document.getElementById('stat_voted').textContent  = voted;
        const pct = data.voters.length > 0 ? Math.round(voted / data.voters.length * 100) : 0;
        document.getElementById('stat_turnout').textContent = pct + '%';

    } catch (err) {
        console.error('Error loading voters:', err);
    }
}

async function loadAuditLog() {
    try {
        const res  = await fetch(BASE_URL + '/backend/admin/get_audit.php');
        const data = await res.json();
        if (data.status !== 'success') return;

        const tbody = document.getElementById('auditTable');
        tbody.innerHTML = data.logs.map(l => `
            <tr>
                <td>${l.log_id}</td>
                <td>${l.user_type}</td>
                <td>${l.user_name || '—'}</td>
                <td><strong>${l.action}</strong></td>
                <td>${l.detail}</td>
                <td>${l.logged_at}</td>
            </tr>
        `).join('');
    } catch (err) {
        console.error('Error loading audit log:', err);
    }
}

async function loadCandidates() {
    try {
        const res  = await fetch(BASE_URL + '/backend/admin/manage_candidates.php');
        const data = await res.json();
        if (data.status !== 'success') return;

        const partySelect = document.getElementById('c_party');
        const constSelect = document.getElementById('c_constituency');
        const elecSelect  = document.getElementById('c_election');

        if (partySelect) {
            partySelect.innerHTML = '<option value="0">-- Independent --</option>' +
                data.parties.map(p =>
                    `<option value="${p.party_id}">${p.party_name} (${p.abbreviation})</option>`
                ).join('');
        }
        if (constSelect) {
            constSelect.innerHTML = '<option value="0">-- Select Constituency --</option>' +
                data.constituencies.map(c =>
                    `<option value="${c.constituency_id}">${c.constituency_name}</option>`
                ).join('');
        }
        if (elecSelect) {
            elecSelect.innerHTML = '<option value="0">-- Select Election --</option>' +
                data.elections.map(e =>
                    `<option value="${e.election_id}">${e.election_name} (${e.status})</option>`
                ).join('');
        }

        const tbody = document.getElementById('candidateTable');
        if (tbody) {
            tbody.innerHTML = data.candidates.map(c => `
                <tr>
                    <td>${c.candidate_id}</td>
                    <td>${c.full_name}</td>
                    <td>${c.party} (${c.party_abbr})</td>
                    <td>${c.constituency_name}</td>
                    <td>${c.election_name}</td>
                    <td>${c.symbol || '—'}</td>
                    <td>
                        <button class="btn btn-sm btn-danger"
                            onclick="deleteCandidate(${c.candidate_id}, '${c.full_name}')">
                            🗑 Remove
                        </button>
                    </td>
                </tr>
            `).join('');
            document.getElementById('stat_candidates').textContent = data.candidates.length;
        }

    } catch (err) {
        console.error('Error loading candidates:', err);
    }
}

async function addCandidate() {
    const name         = document.getElementById('c_name').value.trim();
    const party_id     = document.getElementById('c_party').value;
    const constituency = document.getElementById('c_constituency').value;
    const election     = document.getElementById('c_election').value;
    const symbol       = document.getElementById('c_symbol').value.trim();
    const bio          = document.getElementById('c_bio').value.trim();

    if (!name || constituency === '0' || election === '0') {
        showAlert('mainAlert', 'danger', 'Please fill in Name, Constituency and Election.');
        return;
    }

    try {
        const res  = await fetch(BASE_URL + '/backend/admin/manage_candidates.php', {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({
                action:          'add',
                full_name:       name,
                party_id:        parseInt(party_id),
                constituency_id: parseInt(constituency),
                election_id:     parseInt(election),
                symbol:          symbol,
                bio:             bio
            })
        });
        const data = await res.json();
        if (data.status === 'success') {
            showAlert('mainAlert', 'success', '✔ ' + data.message);
            document.getElementById('c_name').value   = '';
            document.getElementById('c_symbol').value = '';
            document.getElementById('c_bio').value    = '';
            loadCandidates();
        } else {
            showAlert('mainAlert', 'danger', data.message);
        }
    } catch (err) {
        showAlert('mainAlert', 'danger', 'Cannot connect to server.');
    }
}

async function deleteCandidate(candidateId, name) {
    if (!confirm('Remove candidate "' + name + '"? This cannot be undone.')) return;
    try {
        const res  = await fetch(BASE_URL + '/backend/admin/manage_candidates.php', {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({action: 'delete', candidate_id: candidateId})
        });
        const data = await res.json();
        if (data.status === 'success') {
            showAlert('mainAlert', 'success', '✔ ' + data.message);
            loadCandidates();
        } else {
            showAlert('mainAlert', 'danger', data.message);
        }
    } catch (err) {
        showAlert('mainAlert', 'danger', 'Cannot connect to server.');
    }
}

async function toggleEligibility(voterId, value) {
    try {
        const res  = await fetch(BASE_URL + '/backend/admin/toggle_eligibility.php', {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({voter_id: voterId, is_eligible: value})
        });
        const data = await res.json();
        showAlert('mainAlert', value ? 'success' : 'warning', data.message);
        loadVoters();
    } catch (err) {
        showAlert('mainAlert', 'danger', 'Cannot connect to server.');
    }
}

async function changeStatus(electionId, newStatus) {
    const confirmed = confirm('Change election status to "' + newStatus + '"?');
    if (!confirmed) return;
    try {
        const user = JSON.parse(sessionStorage.getItem('user'));
        const res  = await fetch(BASE_URL + '/backend/admin/change_status.php', {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({election_id: electionId, status: newStatus, admin_id: user.admin_id})
        });
        const data = await res.json();
        showAlert('mainAlert', 'success', data.message);
    } catch (err) {
        showAlert('mainAlert', 'danger', 'Cannot connect to server.');
    }
}

async function generateResults(electionId) {
    try {
        const res  = await fetch(BASE_URL + '/backend/admin/generate_results.php', {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({election_id: electionId})
        });
        const data = await res.json();
        showAlert('mainAlert', 'info', data.message);
    } catch (err) {
        showAlert('mainAlert', 'danger', 'Cannot connect to server.');
    }
}