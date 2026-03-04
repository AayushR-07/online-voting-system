// results.js — Live Results

document.addEventListener('DOMContentLoaded', function () {
    loadResults();
});

async function loadResults() {
    try {
        const res  = await fetch(BASE_URL + '/backend/get_results.php?election_id=1');
        const data = await res.json();

        if (data.status !== 'success' || !data.results.length) {
            document.getElementById('resultsContainer').innerHTML =
                '<div class="card"><p style="color:var(--muted);">No results available yet.</p></div>';
            return;
        }

        const grouped = {};
        data.results.forEach(row => {
            if (!grouped[row.constituency_name]) grouped[row.constituency_name] = [];
            grouped[row.constituency_name].push(row);
        });

        let grandTotalVotes = 0;
        Object.values(grouped).forEach(candidates => {
            candidates.forEach(c => { grandTotalVotes += parseInt(c.total_votes); });
        });

        document.getElementById('totalVotesCast').textContent     = grandTotalVotes;
        document.getElementById('totalCandidates').textContent    = data.results.length;
        document.getElementById('totalConstituencies').textContent = Object.keys(grouped).length;

        const res2   = await fetch(BASE_URL + '/backend/admin/get_voters.php');
        const vdata  = await res2.json();
        const totalVoters = vdata.voters ? vdata.voters.length : 1;
        const turnout = Math.round(grandTotalVotes / totalVoters * 100);
        document.getElementById('turnout').textContent = turnout + '%';

        const container = document.getElementById('resultsContainer');
        let html = '';
        Object.entries(grouped).forEach(([constName, candidates]) => {
            const totalVotes = candidates.reduce((s,c) => s + parseInt(c.total_votes), 0);
            const sorted     = [...candidates].sort((a,b) => b.total_votes - a.total_votes);
            const rows = sorted.map((c, i) => {
                const votes  = parseInt(c.total_votes);
                const pct    = totalVotes > 0 ? Math.round(votes/totalVotes*100) : 0;
                const isWinner = i === 0 && totalVotes > 0;
                return `
                    <div style="margin-bottom:14px;">
                        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:4px;">
                            <div>
                                ${isWinner?'🏆 ':''}<strong>${c.candidate_name}</strong>
                                <span style="font-size:0.82rem;color:#7f8c8d;margin-left:8px;">
                                    ${c.party_name||'Independent'} (${c.party_abbr||'IND'})
                                </span>
                            </div>
                            <div style="font-weight:600;color:var(--primary);">${votes} votes (${pct}%)</div>
                        </div>
                        <div class="progress-bar-wrap">
                            <div class="progress-bar-bg">
                                <div class="progress-bar-fill" style="width:${pct}%;
                                    background:${isWinner
                                        ?'linear-gradient(90deg,#1e8449,#2ecc71)'
                                        :'linear-gradient(90deg,#1a5276,#2e86c1)'}">
                                </div>
                            </div>
                        </div>
                    </div>`;
            }).join('');
            html += `
                <div class="card" style="margin-bottom:18px;">
                    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:16px;">
                        <h2 style="border:none;margin:0;padding:0;">📍 ${constName}</h2>
                        <span style="font-size:0.82rem;background:#eafaf1;color:#1e8449;
                                     padding:4px 12px;border-radius:20px;font-weight:600;">
                            Total: ${totalVotes} votes
                        </span>
                    </div>
                    ${totalVotes===0
                        ?'<p style="color:var(--muted);font-style:italic;">No votes cast yet.</p>'
                        :rows}
                </div>`;
        });
        container.innerHTML = html;

        const partyMap = {};
        data.results.forEach(c => {
            const key = c.party_abbr||'IND';
            if (!partyMap[key]) partyMap[key] = {name:c.party_name||'Independent',abbr:key,votes:0,leading:0};
            partyMap[key].votes += parseInt(c.total_votes);
        });
        Object.entries(grouped).forEach(([,candidates]) => {
            const sorted = [...candidates].sort((a,b) => b.total_votes - a.total_votes);
            if (parseInt(sorted[0].total_votes) > 0) {
                const key = sorted[0].party_abbr||'IND';
                if (partyMap[key]) partyMap[key].leading++;
            }
        });
        document.getElementById('partyTable').innerHTML = Object.values(partyMap)
            .sort((a,b) => b.votes-a.votes)
            .map(p => `
                <tr>
                    <td><strong>${p.name}</strong></td>
                    <td>${p.abbr}</td>
                    <td><strong style="color:var(--primary);">${p.votes}</strong></td>
                    <td>${p.leading>0?'<span style="color:green;">Leading in '+p.leading+'</span>':'—'}</td>
                </tr>`).join('');

    } catch (err) {
        document.getElementById('resultsContainer').innerHTML =
            '<div class="card"><p style="color:red;">Error loading results.</p></div>';
    }
}
