// auth.js — Login/Logout logic

function switchTab(tab) {
    document.getElementById('voterForm').style.display = tab === 'voter' ? 'block' : 'none';
    document.getElementById('adminForm').style.display = tab === 'admin' ? 'block' : 'none';
    document.querySelectorAll('.tab-switch button').forEach((btn, i) => {
        btn.classList.toggle('active', (tab==='voter'&&i===0)||(tab==='admin'&&i===1));
    });
}

async function voterLogin() {
    const email = document.getElementById('voterEmail').value.trim();
    const pass  = document.getElementById('voterPass').value;
    if (!email || !pass) { showAlert('alertBox','danger','Please enter email and password.'); return; }
    try {
        const res  = await fetch(BASE_URL + '/backend/login.php', {
            method: 'POST',
            headers: {'Content-Type':'application/json'},
            body: JSON.stringify({email, password: pass, role: 'voter'})
        });
        const data = await res.json();
        if (data.status === 'success') {
            sessionStorage.setItem('role', 'voter');
            sessionStorage.setItem('user', JSON.stringify(data.user));
            sessionStorage.setItem('loginTime', new Date().toLocaleTimeString());
            window.location.href = 'voter-dashboard.html';
        } else {
            showAlert('alertBox', 'danger', data.message);
        }
    } catch (err) {
        showAlert('alertBox', 'danger', 'Cannot connect to server. Make sure XAMPP is running.');
    }
}

async function adminLogin() {
    const email = document.getElementById('adminEmail').value.trim();
    const pass  = document.getElementById('adminPass').value;
    if (!email || !pass) { showAlert('alertBox','danger','Please enter admin credentials.'); return; }
    try {
        const res  = await fetch(BASE_URL + '/backend/login.php', {
            method: 'POST',
            headers: {'Content-Type':'application/json'},
            body: JSON.stringify({email, password: pass, role: 'admin'})
        });
        const data = await res.json();
        if (data.status === 'success') {
            sessionStorage.setItem('role', 'admin');
            sessionStorage.setItem('user', JSON.stringify(data.user));
            window.location.href = 'admin-dashboard.html';
        } else {
            showAlert('alertBox', 'danger', data.message);
        }
    } catch (err) {
        showAlert('alertBox', 'danger', 'Cannot connect to server. Make sure XAMPP is running.');
    }
}

function logout() {
    sessionStorage.clear();
    window.location.href = 'index.html';
}

function requireLogin(role) {
    const stored = sessionStorage.getItem('role');
    if (!stored || (role && stored !== role)) {
        window.location.href = 'index.html';
    }
}

function showAlert(boxId, type, message) {
    const box = document.getElementById(boxId);
    if (!box) return;
    box.style.display = 'block';
    box.className = 'alert alert-' + type;
    box.textContent = message;
    if (type === 'success') setTimeout(function() { box.style.display='none'; }, 4000);
}