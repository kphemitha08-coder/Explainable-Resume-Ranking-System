<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Login — ResumeAI</title>
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet"/>
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

    body {
      font-family: 'Poppins', sans-serif;
      background: #c026a0;
      background-image: url('/static/bg-new.png');
      background-size: cover;
      background-position: center;
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .card {
      display: flex;
      width: 860px;
      min-height: 520px;
      border-radius: 20px;
      overflow: hidden;
      box-shadow: 0 20px 60px rgba(0,0,0,0.15);
    }

    .left {
      flex: 1;
      background: rgba(120, 0, 160, 0.35); backdrop-filter: blur(8px);
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 40px 30px;
    }

    .scene { width: 100%; height: 320px; }

    .right {
      flex: 1;
      background: #fff;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      padding: 50px;
    }

    h1 {
      font-size: 2rem;
      font-weight: 700;
      color: #c026d3;
      margin-bottom: 8px;
      text-align: center;
    }

    .subtitle {
      font-size: 0.85rem;
      color: #888;
      margin-bottom: 28px;
      text-align: center;
    }

    .error-msg {
      background: rgba(254,226,226,0.9);
      color: #dc2626;
      border-radius: 8px;
      padding: 10px 14px;
      font-size: 0.82rem;
      font-weight: 500;
      width: 100%;
      margin-bottom: 14px;
      display: none;
    }

    .input-group {
      position: relative;
      width: 100%;
      margin-bottom: 16px;
    }

    .input-group svg {
      position: absolute;
      left: 14px;
      top: 50%;
      transform: translateY(-50%);
    }

    .input-group input {
      width: 100%;
      padding: 13px 14px 13px 42px;
      border: 1.5px solid #e0e0e0;
      border-radius: 8px;
      font-size: 0.88rem;
      font-family: 'Poppins', sans-serif;
      color: #333;
      outline: none;
      transition: border-color 0.2s;
    }

    .input-group input:focus { border-color: #c026d3; }
    .input-group input::placeholder { color: #bbb; }

    .trouble {
      font-size: 0.78rem;
      color: #999;
      align-self: flex-start;
      margin-bottom: 18px;
    }

    .btn-login {
      width: 100%;
      padding: 13px;
      background: linear-gradient(135deg, #ff2d78, #c026d3);
      color: #fff;
      border: none;
      border-radius: 8px;
      font-size: 1rem;
      font-weight: 600;
      font-family: 'Poppins', sans-serif;
      cursor: pointer;
      transition: background 0.2s;
      margin-bottom: 24px;
    }

    .btn-login:hover { background: linear-gradient(135deg, #e91e63, #a21caf); }
    .btn-login:disabled { opacity: 0.7; cursor: not-allowed; }

    .divider {
      font-size: 0.82rem;
      color: #aaa;
      margin-bottom: 14px;
    }

    .social-btns {
      display: flex;
      gap: 12px;
      margin-bottom: 24px;
    }

    .btn-social {
      display: flex;
      align-items: center;
      gap: 8px;
      padding: 9px 20px;
      border: 1.5px solid #e0e0e0;
      border-radius: 8px;
      background: #fff;
      font-size: 0.85rem;
      font-family: 'Poppins', sans-serif;
      cursor: pointer;
      font-weight: 500;
      color: #333;
      transition: background 0.15s;
    }

    .btn-social:hover { background: #f5f5f5; }

    .signup-text { font-size: 0.8rem; color: #aaa; }
    .signup-text a { color: #c026d3; font-weight: 600; text-decoration: none; }
    .signup-text a:hover { text-decoration: underline; }
  </style>
</head>
<body>

<div class="card">
  <!-- Left: Illustration -->
  <div class="left">
    <svg class="scene" viewBox="0 0 340 320" fill="none" xmlns="http://www.w3.org/2000/svg">
      <!-- Squiggles -->
      <path d="M30 110 Q45 100 60 110 Q75 120 90 110" stroke="#333" stroke-width="2.5" stroke-linecap="round" fill="none"/>
      <path d="M170 200 Q185 190 200 200 Q215 210 230 200" stroke="#333" stroke-width="2.5" stroke-linecap="round" fill="none"/>
      <!-- Dots -->
      <circle cx="55" cy="75" r="5" stroke="#333" stroke-width="2" fill="none"/>
      <circle cx="235" cy="175" r="5" stroke="#333" stroke-width="2" fill="none"/>
      <!-- Clock -->
      <circle cx="215" cy="72" r="28" stroke="#333" stroke-width="2.5" fill="white"/>
      <line x1="215" y1="72" x2="215" y2="55" stroke="#333" stroke-width="2" stroke-linecap="round"/>
      <line x1="215" y1="72" x2="227" y2="79" stroke="#333" stroke-width="2" stroke-linecap="round"/>
      <!-- Ground line -->
      <line x1="80" y1="252" x2="272" y2="252" stroke="#333" stroke-width="2"/>
      <!-- Short dotted bar -->
      <rect x="100" y="200" width="50" height="52" rx="3" fill="#b0c8e8"/>
      <circle cx="112" cy="212" r="3" fill="white"/>
      <circle cx="125" cy="212" r="3" fill="white"/>
      <circle cx="138" cy="212" r="3" fill="white"/>
      <circle cx="112" cy="224" r="3" fill="white"/>
      <circle cx="125" cy="224" r="3" fill="white"/>
      <circle cx="138" cy="224" r="3" fill="white"/>
      <circle cx="112" cy="236" r="3" fill="white"/>
      <circle cx="125" cy="236" r="3" fill="white"/>
      <circle cx="138" cy="236" r="3" fill="white"/>
      <!-- Tall blue bar (person sits on this) -->
      <rect x="158" y="165" width="60" height="87" rx="3" fill="#7aaee8"/>
      <!-- Person: legs -->
      <path d="M175 162 Q182 175 195 178" stroke="#222" stroke-width="2.5" stroke-linecap="round" fill="none"/>
      <path d="M195 178 Q205 182 208 195" stroke="#222" stroke-width="2.5" stroke-linecap="round" fill="none"/>
      <ellipse cx="207" cy="197" rx="7" ry="4" fill="#111" transform="rotate(-10 207 197)"/>
      <!-- Person: body -->
      <rect x="163" y="130" width="38" height="36" rx="6" fill="#1a1a1a"/>
      <circle cx="172" cy="138" r="2" fill="white"/>
      <circle cx="180" cy="143" r="2" fill="white"/>
      <circle cx="191" cy="138" r="2" fill="white"/>
      <circle cx="172" cy="152" r="2" fill="white"/>
      <circle cx="188" cy="153" r="2" fill="white"/>
      <!-- Person: head -->
      <ellipse cx="182" cy="118" rx="16" ry="15" fill="#f5c9a0"/>
      <!-- Person: hair bun -->
      <path d="M168 110 Q175 90 195 105" stroke="#222" stroke-width="3" stroke-linecap="round" fill="#222"/>
      <circle cx="189" cy="101" r="8" fill="#222"/>
      <!-- Laptop -->
      <rect x="190" y="150" width="40" height="26" rx="3" fill="#7aaee8"/>
      <rect x="192" y="152" width="36" height="20" rx="2" fill="#c8dcf5"/>
      <!-- Arm -->
      <path d="M195 145 Q205 148 205 158" stroke="#f5c9a0" stroke-width="4" stroke-linecap="round" fill="none"/>
    </svg>
  </div>

  <!-- Right: Login Form -->
  <div class="right">
    <h1>Student Login</h1>
    <p class="subtitle">Hey enter your details to sign in to your account</p>

    <div class="error-msg" id="errorMsg"></div>

    <div class="input-group">
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#aaa" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
        <circle cx="12" cy="7" r="4"/>
      </svg>
      <input type="text" id="username" placeholder="Enter your username/email" autocomplete="username"/>
    </div>

    <div class="input-group">
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#aaa" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/>
        <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
      </svg>
      <input type="password" id="password" placeholder="Enter your password" autocomplete="current-password"/>
    </div>

    <p class="trouble">Having Trouble in sign in?</p>

    <button class="btn-login" id="loginBtn">Login In</button>

    <p class="divider">Or Sign in with</p>

    <div class="social-btns">
      <button class="btn-social" type="button">
        <svg width="18" height="18" viewBox="0 0 48 48">
          <path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>
          <path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>
          <path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/>
          <path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>
        </svg>
        Google
      </button>
      <button class="btn-social" type="button">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="#1877F2">
          <path d="M24 12.073C24 5.404 18.627 0 12 0S0 5.404 0 12.073C0 18.1 4.388 23.094 10.125 24v-8.437H7.078v-3.49h3.047V9.41c0-3.025 1.792-4.697 4.532-4.697 1.312 0 2.686.236 2.686.236v2.97h-1.513c-1.491 0-1.956.93-1.956 1.886v2.268h3.328l-.532 3.49h-2.796V24C19.612 23.094 24 18.1 24 12.073z"/>
        </svg>
        Facebook
      </button>
    </div>

    <p class="signup-text">Don't have an account? <a href="#">Signup Now</a></p>
  </div>
</div>

<script>
  var loginBtn = document.getElementById('loginBtn');

  // Allow Enter key to trigger login
  document.addEventListener('keydown', function(e) {
    if (e.key === 'Enter') doLogin();
  });

  // Button click
  loginBtn.addEventListener('click', doLogin);

  function doLogin() {
    var username = document.getElementById('username').value.trim();
    var password = document.getElementById('password').value;
    var err = document.getElementById('errorMsg');

    if (!username || !password) {
      showError('Please enter both username and password.');
      return;
    }

    loginBtn.disabled = true;
    loginBtn.textContent = 'Signing in...';
    err.style.display = 'none';

    fetch('/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify({ username: username, password: password })
    })
    .then(function(res) { return res.json(); })
    .then(function(data) {
      if (data.success) {
        loginBtn.textContent = 'Success! ✓';
        loginBtn.style.background = '#00b894';
        setTimeout(function() { window.location.href = '/'; }, 600);
      } else {
        showError(data.error || 'Invalid credentials. Please try again.');
      }
    })
    .catch(function() {
      showError('Connection error. Is the server running?');
    });
  }

  function showError(msg) {
    var err = document.getElementById('errorMsg');
    err.textContent = msg;
    err.style.display = 'block';
    loginBtn.disabled = false;
    loginBtn.textContent = 'Login In';
    loginBtn.style.background = '#1a3c8f';
  }
</script>

</body>
</html>
