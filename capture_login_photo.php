<?php
/**
 * Login Photo Capture Endpoint
 * Called asynchronously via fetch() after successful login.
 * Receives base64 webcam image, encrypts and stores it.
 */

session_start();
require_once __DIR__ . '/includes/config.php';

header('Content-Type: application/json');

// Only accept POST from logged-in session
if ($_SERVER['REQUEST_METHOD'] !== 'POST' || empty($_SESSION['user_id'])) {
    echo json_encode(['success' => false, 'error' => 'Unauthorized']);
    exit;
}

// Only capture once per session
if (!empty($_SESSION['login_photo_captured'])) {
    echo json_encode(['success' => true, 'msg' => 'Already captured']);
    exit;
}

$raw = file_get_contents('php://input');
$data = json_decode($raw, true);

if (empty($data['photo'])) {
    echo json_encode(['success' => false, 'error' => 'No photo data']);
    exit;
}

// ── Validate base64 image ─────────────────────────────────────────────────────
$photo_data = $data['photo'];
if (!preg_match('/^data:image\/(jpeg|png|webp);base64,/', $photo_data)) {
    echo json_encode(['success' => false, 'error' => 'Invalid image format']);
    exit;
}

// Strip the data URI prefix
$base64 = preg_replace('/^data:image\/\w+;base64,/', '', $photo_data);
$image_binary = base64_decode($base64);

if (!$image_binary || strlen($image_binary) < 1000) {
    echo json_encode(['success' => false, 'error' => 'Image too small or invalid']);
    exit;
}

// ── Encrypt the image ─────────────────────────────────────────────────────────
$key    = hash('sha256', LOGIN_PHOTO_ENCRYPT_KEY, true); // 32-byte key
$iv     = random_bytes(16);
$encrypted = openssl_encrypt($image_binary, 'AES-256-CBC', $key, OPENSSL_RAW_DATA, $iv);
$stored = base64_encode($iv . $encrypted); // prepend IV for decryption later

// ── Save to file ──────────────────────────────────────────────────────────────
$uid        = (int)$_SESSION['user_id'];
$username   = preg_replace('/[^a-zA-Z0-9_]/', '', $_SESSION['username'] ?? 'user');
$sess_id    = session_id();
$filename   = 'lp_' . $uid . '_' . time() . '_' . bin2hex(random_bytes(4)) . '.enc';
$filepath   = __DIR__ . '/uploads/login_photos/' . $filename;

if (file_put_contents($filepath, $stored) === false) {
    echo json_encode(['success' => false, 'error' => 'Failed to save photo']);
    exit;
}

// ── Hash for integrity verification ──────────────────────────────────────────
$photo_hash = hash('sha256', $image_binary);

// ── Save record to database ───────────────────────────────────────────────────
$conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
$conn->set_charset('utf8mb4');

$role       = $conn->real_escape_string($_SESSION['role'] ?? '');
$uname      = $conn->real_escape_string($username);
$ip         = $conn->real_escape_string($_SERVER['REMOTE_ADDR'] ?? '');
$ua         = $conn->real_escape_string(substr($_SERVER['HTTP_USER_AGENT'] ?? '', 0, 255));
$sess_esc   = $conn->real_escape_string($sess_id);
$fname_esc  = $conn->real_escape_string($filename);
$hash_esc   = $conn->real_escape_string($photo_hash);
$expires    = date('Y-m-d H:i:s', strtotime('+' . LOGIN_PHOTO_RETENTION_DAYS . ' days'));

$conn->query("INSERT INTO login_photos (user_id, username, role, session_id, photo_path, photo_hash, ip_address, user_agent, expires_at)
              VALUES ($uid, '$uname', '$role', '$sess_esc', '$fname_esc', '$hash_esc', '$ip', '$ua', '$expires')");

// Mark session so we don't capture again
$_SESSION['login_photo_captured'] = true;

// ── Auto-cleanup expired photos (runs 1 in 20 requests to avoid slowdown) ────
if (rand(1, 20) === 1) {
    $expired = $conn->query("SELECT photo_path FROM login_photos WHERE expires_at < NOW()");
    while ($row = $expired->fetch_assoc()) {
        $old_file = __DIR__ . '/uploads/login_photos/' . $row['photo_path'];
        if (file_exists($old_file)) unlink($old_file);
    }
    $conn->query("DELETE FROM login_photos WHERE expires_at < NOW()");
}

$conn->close();

echo json_encode(['success' => true]);
