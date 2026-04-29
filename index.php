<?php
session_start();
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/auth.php';

if (isLoggedIn()) {
    $user = currentUser();
    if ($user['role'] === 'main_admin') {
        redirect('/foya_system/main_admin/dashboard.php');
    } else {
        redirect(getBorderDashboardUrl($user['border_code']));
    }
}

$error      = '';
$do_capture = false;
$redirect   = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = sanitize($_POST['username'] ?? '');
    $password = $_POST['password'] ?? '';
    $result   = login($username, $password, $conn);
    if ($result) {
        // Set redirect destination
        $redirect = $result['role'] === 'main_admin'
            ? '/foya_system/main_admin/dashboard.php'
            : getBorderDashboardUrl($result['border_code']);
        // Signal JS to capture photo before redirecting
        $do_capture = true;
    } else {
        $error = 'Invalid username or password. Please try again.';
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Login | Foya District Immigration Management System</title>
<link rel="icon" href="/foya_system/assets/images/logo.webp" type="image/webp">
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">
<link href="/foya_system/assets/css/style.css" rel="stylesheet">
</head>
<body class="login-page">

<div class="login-card">
    <div class="login-header">
        <img src="/foya_system/assets/images/logo.webp" alt="Immigration Logo">
        <h2>Republic of Liberia<br>Immigration Service</h2>
        <p>Foya District Management System</p>
    </div>

    <div class="login-body">

        <?php if ($error): ?>
        <div class="alert-custom" style="background:#fee2e2;color:#991b1b;">
            <i class="fas fa-exclamation-circle"></i> <?= htmlspecialchars($error) ?>
        </div>
        <?php endif; ?>

        <?php if (isset($_GET['timeout'])): ?>
        <div class="alert-custom" style="background:#fef3c7;color:#92400e;">
            <i class="fas fa-clock"></i> Your session expired due to inactivity. Please log in again.
        </div>
        <?php endif; ?>

        <?php if (!$do_capture): ?>
        <!-- ── SECURITY NOTICE ──────────────────────────────────────────── -->
        <div style="background:#e8f0fe;border-left:4px solid #1a3a5c;border-radius:8px;padding:10px 14px;margin-bottom:16px;font-size:0.78rem;color:#1a3a5c">
            <i class="fas fa-camera me-1"></i>
            <strong>Security Notice:</strong> A photo will be captured via your webcam upon successful login for security and auditing purposes.
        </div>

        <form method="POST" autocomplete="off" id="loginForm">
            <div class="mb-3">
                <label class="form-label"><i class="fas fa-user me-1"></i> Username</label>
                <input type="text" name="username" class="form-control" placeholder="Enter your username" required autofocus>
            </div>
            <div class="mb-4">
                <label class="form-label"><i class="fas fa-lock me-1"></i> Password</label>
                <div class="input-group">
                    <input type="password" name="password" id="passwordField" class="form-control" placeholder="Enter your password" required>
                    <button type="button" class="btn btn-outline-secondary" onclick="togglePwd()">
                        <i class="fas fa-eye" id="eyeIcon"></i>
                    </button>
                </div>
            </div>
            <button type="submit" class="btn-login">
                <i class="fas fa-sign-in-alt me-2"></i> Sign In
            </button>
        </form>
        <?php endif; ?>

        <?php if ($do_capture): ?>
        <!-- ── CAPTURE SCREEN ───────────────────────────────────────────── -->
        <div id="captureScreen" style="text-align:center">
            <div style="background:#d1fae5;border-left:4px solid #065f46;border-radius:8px;padding:10px 14px;margin-bottom:16px;font-size:0.82rem;color:#065f46;text-align:left">
                <i class="fas fa-check-circle me-1"></i>
                <strong>Login successful.</strong> Please look at your camera. A security photo is being captured...
            </div>

            <!-- Hidden video for webcam -->
            <video id="webcam" autoplay playsinline muted
                style="width:100%;max-width:300px;border-radius:10px;border:3px solid #1a3a5c;display:block;margin:0 auto 12px"></video>
            <canvas id="snapshot" style="display:none"></canvas>

            <div id="captureStatus" style="font-size:0.82rem;color:#1a3a5c;margin-top:8px">
                <i class="fas fa-spinner fa-spin me-1"></i> Initializing camera...
            </div>
        </div>
        <?php endif; ?>

        <div class="text-center mt-4" style="font-size:0.75rem;color:#aaa;">
            <i class="fas fa-shield-alt me-1"></i>
            Secured System &mdash; Authorized Personnel Only<br>
            &copy; <?= date('Y') ?> Foya District Immigration Service
        </div>
    </div>
</div>

<script>
function togglePwd() {
    const f = document.getElementById('passwordField');
    const i = document.getElementById('eyeIcon');
    if (f.type === 'password') { f.type = 'text'; i.classList.replace('fa-eye','fa-eye-slash'); }
    else { f.type = 'password'; i.classList.replace('fa-eye-slash','fa-eye'); }
}

<?php if ($do_capture): ?>
const REDIRECT = <?= json_encode($redirect) ?>;

(async function() {
    const statusEl = document.getElementById('captureStatus');
    const video    = document.getElementById('webcam');
    const canvas   = document.getElementById('snapshot');

    function redirectNow() {
        statusEl.innerHTML = '<i class="fas fa-check-circle me-1" style="color:#065f46"></i> Done. Redirecting...';
        setTimeout(() => { window.location.href = REDIRECT; }, 600);
    }

    let stream = null;
    try {
        // Request webcam — if denied, just redirect without capturing
        stream = await navigator.mediaDevices.getUserMedia({ video: true, audio: false });
    } catch (e) {
        // Camera not available or denied — proceed silently
        redirectNow();
        return;
    }

    video.srcObject = stream;
    statusEl.innerHTML = '<i class="fas fa-camera me-1"></i> Capturing security photo...';

    // Wait 1.5s for camera to warm up then capture
    await new Promise(r => setTimeout(r, 1500));

    try {
        canvas.width  = video.videoWidth  || 320;
        canvas.height = video.videoHeight || 240;
        canvas.getContext('2d').drawImage(video, 0, 0, canvas.width, canvas.height);
        const photoData = canvas.toDataURL('image/jpeg', 0.7);

        // Stop camera immediately after capture
        stream.getTracks().forEach(t => t.stop());
        video.style.display = 'none';

        // Send to server asynchronously — non-blocking
        await fetch('/foya_system/capture_login_photo.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ photo: photoData }),
            keepalive: true
        });
    } catch (e) {
        // Any error — just redirect, never block login
        if (stream) stream.getTracks().forEach(t => t.stop());
    }

    redirectNow();
})();
<?php endif; ?>
</script>
</body>
</html>
