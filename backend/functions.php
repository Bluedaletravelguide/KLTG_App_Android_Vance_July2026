<?php
include __DIR__ . '/vendor/autoload.php';

use Dotenv\Dotenv;
use PHPMailer\PHPMailer\SMTP;
use Minishlink\WebPush\Subscription;
use Minishlink\WebPush\WebPush;
use Minifier\TinyMinify;
use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

if (class_exists('Dotenv\\Dotenv')) {
    $root   = dirname(__DIR__);
    $envDir = is_file($root . '/.env') ? $root : __DIR__;
    Dotenv::createImmutable($envDir)->safeLoad();
}

session_start();

// ---- IMPROVED DB CONNECTION ----
mysqli_report(MYSQLI_REPORT_OFF);
error_reporting(E_ALL & ~E_NOTICE & ~E_WARNING);
ini_set('display_errors', 0);

// Helper function
function envv($k, $d = null)
{
    if (isset($_ENV[$k]) && $_ENV[$k] !== '') return $_ENV[$k];
    $v = getenv($k);
    return ($v !== false && $v !== '') ? $v : $d;
}

// First non-empty value among several env keys.
function envv_any(array $keys, $d = null)
{
    foreach ($keys as $k) {
        $v = envv($k);
        if ($v !== null && $v !== '') return $v;
    }
    return $d;
}

// The .env names the KLTG credentials DB_USER2/DB_PASSWORD2/DB_DATABASE2;
// DB_USER/DB_PASSWORD/DB_DATABASE belong to a different server, so they must
// never be mixed in. Read the *2 keys first, then the unsuffixed ones.
$db_host = envv_any(['DB_HOST'], 'localhost');
$db_user = envv_any(['DB_USER2', 'DB_USER'], '');
$db_pass = envv_any(['DB_PASSWORD2', 'DB_PASS', 'DB_PASSWORD'], '');
$db_name = envv_any(['DB_DATABASE2', 'DB_NAME', 'DB_DATABASE'], '');


// Fallback: detect environment if no env vars
if (!$db_host || !$db_user || !$db_name) {
    $is_local = isset($_SERVER['HTTP_HOST']) && (
        stripos($_SERVER['HTTP_HOST'], 'localhost') !== false ||
        stripos($_SERVER['HTTP_HOST'], '127.0.0.1') !== false
    );

    if ($is_local) {
        // LOCAL (XAMPP) SETTINGS
        $db_host = '127.0.0.1';
        $db_user = 'root';
        $db_pass = '';
        $db_name = 'kltheguide';  // change if your local DB name differs
    } else {
        // PRODUCTION SETTINGS
        // âš ï¸ REPLACE THESE WITH YOUR ACTUAL PRODUCTION CREDENTIALS âš ï¸
        $db_host = 'localhost';
        $db_user = 'YOUR_PRODUCTION_DB_USER';      // â† CHANGE THIS
        $db_pass = 'YOUR_PRODUCTION_DB_PASSWORD';  // â† CHANGE THIS
        $db_name = 'YOUR_PRODUCTION_DB_NAME';      // â† CHANGE THIS
    }
}

// Attempt connection
$db = @mysqli_connect($db_host, $db_user, $db_pass, $db_name);

// Handle connection failure gracefully
if (!$db) {
    error_log('DB Connection Failed: ' . mysqli_connect_error() . ' [Host: ' . $db_host . ', User: ' . $db_user . ']');

    // For AJAX/API requests, return JSON
    $is_ajax = !empty($_SERVER['HTTP_X_REQUESTED_WITH']) &&
        strtolower($_SERVER['HTTP_X_REQUESTED_WITH']) === 'xmlhttprequest';

    if ($is_ajax || isset($_POST['fetch_events']) || isset($_POST['appExploreKL_WTD'])) {
        http_response_code(503);
        header('Content-Type: application/json; charset=UTF-8');
        echo json_encode(['error' => 'Database unavailable. Please try again later.']);
    } else {
        http_response_code(503);
        echo '<!DOCTYPE html><html><head><meta charset="utf-8"><title>Maintenance</title></head><body>';
        echo '<h2>We\'re experiencing technical difficulties</h2>';
        echo '<p>Please try again in a few moments.</p></body></html>';
    }
    exit;
}

// Set charset
mysqli_set_charset($db, 'utf8mb4');

// initializing variables
$username = "";
$email = "";
$errors = array();
$errors2 = array();

// Rest of your functions.php code continues here...


function smtp_config_from_env()
{
    $get = function ($k, $d = null) {
        if (isset($_ENV[$k]) && $_ENV[$k] !== '') return $_ENV[$k];
        $v = getenv($k);
        return ($v !== false && $v !== '') ? $v : $d;
    };
    return [
        'host' => $get('MAIL_HOST4') ?: $get('MAIL_HOST1'),
        'user' => $get('MAIL_USER4') ?: $get('MAIL_USER1'),
        'pass' => $get('MAIL_PASS4') ?: $get('MAIL_PASS1'),
        'from' => $get('MAIL_FROM_ADDRESS') ?: ($get('MAIL_USER4') ?: $get('MAIL_USER1')),
        'name' => $get('MAIL_FROM_NAME', 'KL The Guide'),
        'port' => (int)($get('MAIL_PORT1', 465)),
    ];
}

function mailer_from_config()
{
    $cfg = smtp_config_from_env();
    $m = new PHPMailer(true);
    $m->isSMTP();
    $m->Host = $cfg['host'];
    $m->SMTPAuth = true;
    $m->Username = $cfg['user'];
    $m->Password = $cfg['pass'];
    $m->Port = $cfg['port'];
    $m->SMTPSecure = ($m->Port === 465) ? PHPMailer::ENCRYPTION_SMTPS : PHPMailer::ENCRYPTION_STARTTLS;
    $m->setFrom($cfg['from'], $cfg['name']);
    $m->Sender = $cfg['from']; // DMARC
    $m->CharSet = 'UTF-8';
    return $m;
}




function smtp_can_connect(string $host, int $port, int $timeout = 8)
{
    $errno = 0;
    $errstr = '';
    $fp = @fsockopen($host, $port, $errno, $errstr, $timeout);
    if (!$fp) {
        error_log("SMTP port check failed: $host:$port [$errno] $errstr");
        return false;
    }
    fclose($fp);
    return true;
}

function send_email_html(string $to, string $subject, string $html, ?string $fromName = null, array $headers = []): bool
{
    error_log("send_email_html to=$to subject=$subject fromName=" . ($fromName ?: 'default'));
    $mail = new PHPMailer(true);
    try {
        // Prioritas pakai akun website (it@bluedale.com.my)

        //$host = 'mail.bluedale.com.my' ?? 'mail.bluedale.com.my';
        //$user = 'marketing@bluedale.com.my' ?? 'marketing@bluedale.com.my';
        //$pass = 'BluedaleMarketing#001' ?? 'BluedaleMarketing#001';

        $host = $_ENV['MAIL_HOST4'] ?? 'mail.bluedale.com.my';
        $user = $_ENV['MAIL_USER4'] ?? 'marketing@bluedale.com.my';
        $pass = $_ENV['MAIL_PASS4'] ?? 'BluedaleMarketing#001';
        $port = (int)($_ENV['MAIL_PORT1'] ?? 465); // 465=SSL, 587=TLS

        if (!$host || !$user || !$pass) {
            error_log("PHPMailer: missing SMTP config (host=$host, user=$user, pass_set=" . (strlen($pass) ? 'yes' : 'no') . ")");
            return false;
        }

        $mail->isSMTP();
        $mail->Host       = $host;
        $mail->SMTPAuth   = true;
        $mail->Username   = $user;
        $mail->Password   = $pass;
        $mail->Port       = $port;
        $mail->SMTPSecure = ($port === 465) ? PHPMailer::ENCRYPTION_SMTPS : PHPMailer::ENCRYPTION_STARTTLS;

        // From/Reply-To konsisten dengan akun SMTP
        $fromEmail = getenv('MAIL_FROM_ADDRESS') ?: $user;
        $fromName  = $fromName ?: (getenv('MAIL_FROM_NAME') ?: 'KL The Guide');
        $mail->setFrom($fromEmail, $fromName);
        $mail->Sender = $fromEmail;
        $mail->addReplyTo($fromEmail, $fromName);
        $mail->addCC('annie@bluedale.com.my', 'KLTG New Subscriber Notification');
        $mail->addCC('lyndon@bluedale.com.my', 'KLTG New Subscriber Notification');

        // Debug optional
        if ((getenv('MAIL_DEBUG') ?: '0') === '1') {
            $mail->SMTPDebug   = SMTP::DEBUG_SERVER;
            $mail->Debugoutput = static function ($str, $level) {
                error_log("PHPMailer[$level]: $str");
            };
        }

        // Message
        $mail->isHTML(true);
        $mail->CharSet = 'UTF-8';
        $mail->Subject = $subject;
        $mail->Body    = $html;
        $mail->AltBody = trim(strip_tags($html));
        $mail->addAddress($to);
        foreach ($headers as $hName => $hValue) {
            $mail->addCustomHeader($hName, $hValue);
        }

        $ok = $mail->send();
        error_log("PHPMailer accepted: " . ($ok ? 'true' : 'false') . "; msg-id=" . $mail->getLastMessageID());
        return $ok;
    } catch (\Throwable $e) {
        error_log('PHPMailer send exception: ' . $e->getMessage());
        return false;
    }
}


function sendmail($subscriberemail, $content, $title)
{
    $mail = new PHPMailer(true);
    try {
        $mail->isSMTP();
        $mail->Host       = $_ENV['MAIL_HOST4'] ?? 'mail.bluedale.com.my';
        $mail->SMTPAuth   = false;
        $mail->Username   = $_ENV['MAIL_USER4'] ?? 'it@bluedale.com.my';
        $mail->Password   = $_ENV['MAIL_PASS4'] ?? '';
        $mail->Port       = (int)($_ENV['MAIL_PORT1'] ?? 465);
        $mail->SMTPSecure = ($mail->Port === 465) ? PHPMailer::ENCRYPTION_SMTPS : PHPMailer::ENCRYPTION_STARTTLS;

        $from = $_ENV['MAIL_FROM_ADDRESS'] ?: $mail->Username;
        $name = $_ENV['MAIL_FROM_NAME'] ?: 'KL The Guide';
        $mail->setFrom($from, $name);
        $mail->addReplyTo($from, $name);

        $mail->addAddress($subscriberemail, 'Subscriber');
        $mail->isHTML(true);
        $mail->Subject = $title;

        // TERPENTING: dukung path file ATAU html string
        $mail->Body = (is_file($content) ? file_get_contents($content) : $content);
        $mail->AltBody = strip_tags($title);

        $mail->send();
        $mail->clearAddresses();
        $mail->clearAttachments();
        return '1';
    } catch (Exception $e) {
        return "Message could not be sent. Mailer Error: {$mail->ErrorInfo}";
    }
}


function sendmail3($subscriberemail, $content, $title)
{
    $mail = new PHPMailer(true);
    try {
        $mail->isSMTP();
        $mail->Host       = $_ENV['MAIL_HOST4'] ?? 'mail.kltheguide.com.my';
        $mail->SMTPAuth   = true;
        $mail->Username   = $_ENV['MAIL_USER4'] ?? 'it@bluedale.com.my';
        $mail->Password   = $_ENV['MAIL_PASS4'] ?? '';
        $mail->Port       = (int)($_ENV['MAIL_PORT1'] ?? 465);
        $mail->SMTPSecure = ($mail->Port === 465) ? PHPMailer::ENCRYPTION_SMTPS : PHPMailer::ENCRYPTION_STARTTLS;

        $from = $_ENV['MAIL_FROM_ADDRESS'] ?: $mail->Username;
        $name = $_ENV['MAIL_FROM_NAME'] ?: 'KL The Guide';
        $mail->setFrom($from, $name);
        $mail->addReplyTo($from, $name);
        $mail->addAddress($subscriberemail, 'Subscriber');

        // optional embedded
        if (is_file('../assets/img/LogoNav.png'))      $mail->addEmbeddedImage('../assets/img/LogoNav.png', 'logoimg');
        if (is_file('../assets/img/email/6.jpg'))      $mail->addEmbeddedImage('../assets/img/email/6.jpg', 'footerimg', 'Sign');

        $mail->isHTML(true);
        $mail->Subject = $title;

        // dukung file template atau html langsung
        if (is_file($content)) {
            $mail->Body = file_get_contents($content);
        } else {
            // fallback: render via sendemail.php jika memang itu cara lama
            if (is_file('sendemail.php')) {
                ob_start();
                require 'sendemail.php';
                $output = ob_get_clean();
                $mail->Body = $output ?: $content;
            } else {
                $mail->Body = $content;
            }
        }
        $mail->AltBody = strip_tags($title);

        $mail->send();
        return true;
    } catch (Exception $e) {
        error_log("Mailer Error: {$mail->ErrorInfo}");
        return false;
    }
}


// Attempts to send immediately; if it fails, enqueue in mailqueue.
// Returns true if sent now, false if queued (or if sending failed but queue succeeded).
function queue_or_send_email(string $to_email, string $subject, string $html, ?string $from_name = null): bool
{
    try {
        $sent = send_email_html($to_email, $subject, $html, $from_name ?: brand_name());
        if ($sent) return true;

        // kalau gagal â†’ masukkan ke mailqueue
        global $db;
        $status = '0';
        $stmt = mysqli_prepare($db, "INSERT INTO mailqueue (sendstatus, sendto, sendtitle, sendbody) VALUES (?,?,?,?)");
        mysqli_stmt_bind_param($stmt, 'ssss', $status, $to_email, $subject, $html);
        mysqli_stmt_execute($stmt);
        mysqli_stmt_close($stmt);
        return false;
    } catch (\Throwable $e) {
        error_log('queue_or_send_email error: ' . $e->getMessage());
        return false;
    }
}


function sendmail2(string $subscriberemail, string $content, string $title, ?string $fromName = 'KL The Guide'): bool
{
    $mail = new PHPMailer(true);
    try {
        $mail->isSMTP();
        $mail->Host       = $_ENV['MAIL_HOST4'] ?? 'mail.kltheguide.com.my';
        $mail->SMTPAuth   = true;
        $mail->Username   = $_ENV['MAIL_USER4'] ?? 'it@bluedale.com.my';
        $mail->Password   = $_ENV['MAIL_PASS4'] ?? '';
        $mail->Port       = (int)($_ENV['MAIL_PORT1'] ?? 465);
        $mail->SMTPSecure = ($mail->Port === 465) ? PHPMailer::ENCRYPTION_SMTPS : PHPMailer::ENCRYPTION_STARTTLS;

        $fromEmail = $_ENV['MAIL_FROM_ADDRESS'] ?: $mail->Username;
        $mail->setFrom($fromEmail, $fromName ?: 'KL The Guide');
        $mail->addReplyTo($fromEmail, $fromName ?: 'KL The Guide');
        $mail->addAddress($subscriberemail, 'Subscriber');

        $mail->isHTML(true);
        $mail->CharSet = 'UTF-8';
        $mail->Subject = $title ?: 'Welcome';

        // embedded optional
        $logo   = __DIR__ . '/assets/img/LogoNav.png';
        $footer = __DIR__ . '/assets/img/email/6.jpg';
        if (is_file($logo))   $mail->addEmbeddedImage($logo, 'logoimg');
        if (is_file($footer)) $mail->addEmbeddedImage($footer, 'footerimg', 'Sign');

        // dukung file/HTML
        if (trim($content) !== '') {
            $mail->Body = is_file($content) ? file_get_contents($content) : $content;
        } else {
            ob_start();
            @require __DIR__ . '/welcomeemail.php';
            $out = ob_get_clean();
            $mail->Body = $out ?: '<p>Welcome!</p>';
        }
        $mail->AltBody = strip_tags($title) . "\n\n" . strip_tags($mail->Body);

        $mail->send();
        return true;
    } catch (\Throwable $e) {
        error_log('sendmail2 exception: ' . $e->getMessage());
        return false;
    }
}


function ensure_dir($dir)
{
    if (!is_dir($dir)) mkdir($dir, 0775, true);
}

function uploadimage($formname, $folder, $category)
{
    $dir = rtrim("../assets/img/$folder/$category", '/') . '/';
    ensure_dir($dir);

    $allowed_ext = ['jpg', 'jpeg', 'png', 'gif', 'webp'];

    // Sanitize filename
    $name = preg_replace('/[^a-zA-Z0-9._-]/', '', basename($formname['name']));
    $target = $dir . $name;

    // 1ï¸âƒ£ Validate extension
    $ext = strtolower(pathinfo($name, PATHINFO_EXTENSION));
    if (!in_array($ext, $allowed_ext)) {
        return false;
    }

    // 2ï¸âƒ£ Validate actual image (NO fileinfo)
    if (!getimagesize($formname['tmp_name'])) {
        return false;
    }

    // 3ï¸âƒ£ Check file size (5MB)
    if ($formname['size'] > 5 * 1024 * 1024) {
        return false;
    }

    // 4ï¸âƒ£ Prevent overwrite
    if (file_exists($target)) {
        return false;
    }

    // 5ï¸âƒ£ Move file
    return move_uploaded_file($formname['tmp_name'], $target) ? $name : false;
}


function uploadpdf($formname, $folder, $category)
{
    $dir = rtrim("../assets/pdf/$folder/$category", '/') . '/';
    ensure_dir($dir);

    // Sanitize filename
    $name = preg_replace('/[^a-zA-Z0-9._-]/', '', basename($formname['name']));
    $target = $dir . $name;

    // 1ï¸âƒ£ Validate extension
    $ext = strtolower(pathinfo($name, PATHINFO_EXTENSION));
    if ($ext !== 'pdf') {
        return false;
    }

    // 2ï¸âƒ£ Validate real PDF (magic header)
    $fh = fopen($formname['tmp_name'], 'rb');
    if (!$fh) return false;
    $header = fread($fh, 4);
    fclose($fh);

    if ($header !== '%PDF') {
        return false;
    }

    // 3ï¸âƒ£ Prevent overwrite
    if (file_exists($target)) {
        return false;
    }

    // 4ï¸âƒ£ File size limit (20MB)
    if ($formname['size'] > 20 * 1024 * 1024) {
        return false;
    }

    // 5ï¸âƒ£ Move file
    return move_uploaded_file($formname['tmp_name'], $target) ? $name : false;
}


// === INSERT HERE (near your other helpers) ===
function app_base_url(): string
{
    // APP_URL in .env wins (required for cron/CLI, where there is no HTTP_HOST).
    $env = envv('APP_URL');
    if ($env) return rtrim($env, '/');
    if (empty($_SERVER['HTTP_HOST'])) return 'https://www.kltheguide.com.my';
    $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
    return $scheme . '://' . $_SERVER['HTTP_HOST'];
}

function brand_name(): string
{
    return 'KL The Guide'; // or read from env/config if you have it
}

// === INSERT HERE (security helper) ===
function require_admin()
{
    if (!isset($_SESSION['username']) || empty($_SESSION['username'])) {
        http_response_code(403);
        echo json_encode(['error' => 'Unauthorized']);
        exit;
    }
    // If you have roles/levels, check here. For now, any logged-in user is "admin".
}

// True when an admin is logged in (for the global POST handlers below, which must not be public).
function kltg_is_admin(): bool
{
    return !empty($_SESSION['username']);
}

// Resolve a campaign file path (e.g. "email/newsletter.php") and return its real path only
// when it lives inside admin/email/. Anything else (../.env, absolute paths, ...) returns null.
function kltg_email_file(?string $path): ?string
{
    if ($path === null || $path === '') return null;
    $base = realpath(__DIR__ . '/email');
    $real = realpath(__DIR__ . '/' . ltrim($path, "/\\"));
    if ($base === false || $real === false || !is_file($real)) return null;
    $base = rtrim($base, "/\\") . DIRECTORY_SEPARATOR;
    return (strncmp($real, $base, strlen($base)) === 0) ? $real : null;
}


// ============================================================
// NEWSLETTER SIGN-UP: ANTI-BOT CHECKS
//
// Since 21 Nov 2026 a script on rented cloud servers has been posting straight to
// sub_handler.php?action=subscribe (email + consent only, no country). Every real
// form now prints sub_antibot_fields(): a hidden honeypot field plus a signed
// timestamp. A direct POST without them, a filled honeypot, a form sent faster than
// a human could, or too many sign-ups from one IP is refused.
// ============================================================

const SUB_ANTIBOT_ENFORCE = true;   // false = only log what would be blocked
const SUB_MIN_SECONDS     = 3;      // a person needs at least this long to fill the form
const SUB_MAX_TOKEN_AGE   = 86400;  // form token is valid for 24 hours
const SUB_RATE_LIMIT      = 5;      // sign-ups allowed per IP ...
const SUB_RATE_WINDOW     = 3600;   // ... per this many seconds

// Private folder outside the website root (home dir on cPanel), for the log and rate-limit files.
function sub_private_dir(): string
{
    return dirname(__DIR__, 2);
}

function sub_form_secret(): string
{
    global $db_pass;
    $s = envv('SUB_FORM_SECRET');
    return $s ?: hash('sha256', 'kltg-sub|' . __DIR__ . '|' . (string)$db_pass);
}

// Hidden fields to print inside every newsletter sign-up form.
function sub_antibot_fields(): string
{
    $ts  = (string)time();
    $sig = hash_hmac('sha256', $ts, sub_form_secret());
    return '<input type="hidden" name="sub_ts" value="' . $ts . '">'
         . '<input type="hidden" name="sub_sig" value="' . $sig . '">'
         . '<div style="position:absolute;left:-9999px;top:-9999px;" aria-hidden="true">'
         . '<label>Leave this empty<input type="text" name="sub_website" value="" tabindex="-1" autocomplete="off"></label>'
         . '</div>';
}

// Returns '' when the request looks human, otherwise a short reason code.
function sub_antibot_check(array $post): string
{
    if (trim((string)($post['sub_website'] ?? '')) !== '') return 'honeypot';
    $ts  = (string)($post['sub_ts'] ?? '');
    $sig = (string)($post['sub_sig'] ?? '');
    if ($ts === '' || $sig === '' || !ctype_digit($ts)) return 'no_token';
    if (!hash_equals(hash_hmac('sha256', $ts, sub_form_secret()), $sig)) return 'bad_token';
    $age = time() - (int)$ts;
    if ($age < SUB_MIN_SECONDS) return 'too_fast';
    if ($age > SUB_MAX_TOKEN_AGE) return 'expired';
    return '';
}

// Allows SUB_RATE_LIMIT sign-up attempts per IP per SUB_RATE_WINDOW. Fails open if the folder is not writable.
function sub_rate_limit_ok(string $ip): bool
{
    $dir = sub_private_dir() . '/kltg_sub_ratelimit';
    if (!is_dir($dir) && !@mkdir($dir, 0700, true)) return true;
    $file = $dir . '/' . md5($ip) . '.json';
    $now  = time();
    $fh = @fopen($file, 'c+');
    if (!$fh) return true;
    flock($fh, LOCK_EX);
    $hits = json_decode((string)stream_get_contents($fh), true);
    $hits = array_values(array_filter(is_array($hits) ? $hits : [], function ($t) use ($now) {
        return is_int($t) && $t > $now - SUB_RATE_WINDOW;
    }));
    $ok = count($hits) < SUB_RATE_LIMIT;
    if ($ok) $hits[] = $now;
    ftruncate($fh, 0);
    rewind($fh);
    fwrite($fh, json_encode($hits));
    flock($fh, LOCK_UN);
    fclose($fh);
    return $ok;
}

// One line per sign-up attempt (accepted or refused), kept outside the website root.
function sub_debug_log(string $result, string $email, string $country): void
{
    $line = sprintf(
        "%s\t%s\t%s\t%s\t%s\t%s\n",
        date('Y-m-d H:i:s'),
        $_SERVER['REMOTE_ADDR'] ?? '-',
        $result,
        $email,
        $country,
        substr(str_replace(["\t", "\n"], ' ', $_SERVER['HTTP_USER_AGENT'] ?? '-'), 0, 200)
    );
    @file_put_contents(sub_private_dir() . '/kltg_subscribe_debug.log', $line, FILE_APPEND | LOCK_EX);
}

// ============================================================
// MONTHLY FOLLOW-UP EMAILS (see db_migration_email_followups.sql)
//
// Each subscriber with consent=1 gets one email per month on their signup
// day-of-month. Content follows the "Month N" templates (1..12); after the
// highest published month it loops back to Month 1.
// ============================================================

const FOLLOWUP_MAX_SLOTS = 12;          // Month 1..12 in the template editor
const FOLLOWUP_MISSING_GRACE_DAYS = 7;  // hold a subscriber this long when their month's template is missing
const FOLLOWUP_MAX_ATTEMPTS = 3;        // SMTP retries (one per cron run) before giving up on that month

// True once db_migration_email_followups.sql has been run (code stays safe before that).
function followup_ready(mysqli $db): bool
{
    static $ready = null;
    if ($ready === null) {
        $res = mysqli_query($db, "SHOW COLUMNS FROM emailsub LIKE 'followup_next'");
        $ready = ($res && mysqli_num_rows($res) > 0);
    }
    return $ready;
}

// anchor + N months, clamped to the end of short months.
// Always computed from the original anchor, so 31 Jan -> 28/29 Feb -> 31 Mar.
function followup_add_months(string $anchor, int $months): string
{
    $y = (int)substr($anchor, 0, 4);
    $m = (int)substr($anchor, 5, 2) + $months;
    $d = (int)substr($anchor, 8, 2);
    $y += intdiv($m - 1, 12);
    $m = (($m - 1) % 12) + 1;
    $last = (int)date('t', mktime(0, 0, 0, $m, 1, $y));
    return sprintf('%04d-%02d-%02d', $y, $m, min($d, $last));
}

// First month index whose due date is after $today (used to skip missed months, never to send them in bulk).
function followup_next_idx_after(string $anchor, int $idx, string $today): int
{
    while (followup_add_months($anchor, $idx) <= $today) {
        $idx++;
    }
    return $idx;
}

function followup_new_token(): string
{
    return bin2hex(random_bytes(32));
}

function followup_unsub_url(string $token): string
{
    return app_base_url() . '/unsubscribe.php?t=' . rawurlencode($token);
}

// RFC 8058 one-click unsubscribe headers (Gmail / Yahoo bulk-sender requirement).
function followup_unsub_headers(string $url): array
{
    return [
        'List-Unsubscribe'      => '<' . $url . '>',
        'List-Unsubscribe-Post' => 'List-Unsubscribe=One-Click',
    ];
}

// Returns the subscriber's unsubscribe token, creating one if missing.
function followup_ensure_token(mysqli $db, int $emailsubId): ?string
{
    if (!followup_ready($db)) return null;
    $stmt = mysqli_prepare($db, "SELECT unsub_token FROM emailsub WHERE emailsub_id = ?");
    mysqli_stmt_bind_param($stmt, 'i', $emailsubId);
    mysqli_stmt_execute($stmt);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt));
    mysqli_stmt_close($stmt);
    if (!$row) return null;
    if (!empty($row['unsub_token'])) return $row['unsub_token'];

    $token = followup_new_token();
    $stmt = mysqli_prepare($db, "UPDATE emailsub SET unsub_token = ? WHERE emailsub_id = ? AND unsub_token IS NULL");
    mysqli_stmt_bind_param($stmt, 'si', $token, $emailsubId);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);
    return $token;
}

// (Re)start the monthly schedule for a subscriber from $anchorDate (Y-m-d).
function followup_start(mysqli $db, int $emailsubId, string $anchorDate): void
{
    if (!followup_ready($db)) return;
    $next = followup_add_months($anchorDate, 1);
    $stmt = mysqli_prepare($db, "
        UPDATE emailsub
           SET emailsub_status = 'active', unsubscribed_at = NULL,
               followup_anchor = ?, followup_month_idx = 1, followup_step = 0, followup_next = ?
         WHERE emailsub_id = ?");
    mysqli_stmt_bind_param($stmt, 'ssi', $anchorDate, $next, $emailsubId);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);
}

// Length of the loop = highest published Month N template (0 = feature idle, nothing is sent).
function followup_cycle_length(mysqli $db): int
{
    $max = FOLLOWUP_MAX_SLOTS;
    $res = mysqli_query($db, "
        SELECT MAX(followup_step) AS n FROM email_templates
         WHERE template_type = 'followup' AND draft = 0 AND followup_step BETWEEN 1 AND $max");
    $row = $res ? mysqli_fetch_assoc($res) : null;
    return (int)($row['n'] ?? 0);
}

// Month slot (1..cycle) for a subscriber who has already had $stepsDone follow-ups.
function followup_slot_for(int $stepsDone, int $cycle): int
{
    return $cycle > 0 ? ($stepsDone % $cycle) + 1 : 0;
}

// Published template for a month slot, or null when missing/draft.
function followup_template_for_slot(mysqli $db, int $slot): ?array
{
    $stmt = mysqli_prepare($db, "
        SELECT * FROM email_templates
         WHERE template_type = 'followup' AND followup_step = ? AND draft = 0
         LIMIT 1");
    mysqli_stmt_bind_param($stmt, 'i', $slot);
    mysqli_stmt_execute($stmt);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt));
    mysqli_stmt_close($stmt);
    return $row ?: null;
}

// Make sure a follow-up always carries an unsubscribe link, even if the template forgot it.
function followup_footer_with_unsub(?string $footerHtml, string $bodyHtml): string
{
    $footer = (string)$footerHtml;
    if (strpos($bodyHtml . $footer, '{{unsubscribe_url}}') === false) {
        $footer .= '<p style="margin-top:12px">Don\'t want these monthly emails? '
                 . '<a href="{{unsubscribe_url}}">Unsubscribe</a>.</p>';
    }
    return $footer;
}


// === INSERT HERE (DB helpers) ===
function get_template_by_slug(mysqli $db, string $slug): ?array
{
    $stmt = $db->prepare("SELECT * FROM email_templates WHERE slug = ? LIMIT 1");
    $stmt->bind_param('s', $slug);
    $stmt->execute();
    $res = $stmt->get_result();
    $row = $res->fetch_assoc();
    $stmt->close();
    return $row ?: null;
}

function save_template_version(mysqli $db, int $templateId, array $tpl, ?string $user)
{
    $stmt = $db->prepare("
        INSERT INTO email_template_versions
        (template_id, subject, preheader, from_name, body_html, footer_html, saved_by)
        VALUES (?,?,?,?,?,?,?)
    ");
    $subject = $tpl['subject'] ?? '';
    $preheader = $tpl['preheader'] ?? null;
    $from_name = $tpl['from_name'] ?? null;
    $body_html = $tpl['body_html'] ?? '';
    $footer_html = $tpl['footer_html'] ?? null;
    $stmt->bind_param('issssss', $templateId, $subject, $preheader, $from_name, $body_html, $footer_html, $user);
    $stmt->execute();
    $stmt->close();
}


// === INSERT HERE (renderer) ===
function replace_placeholders(string $html, array $context): string
{
    $map = [
        '{{email}}' => htmlspecialchars($context['email'] ?? '', ENT_QUOTES, 'UTF-8'),
        '{{date}}' => htmlspecialchars($context['date'] ?? date('d M Y'), ENT_QUOTES, 'UTF-8'),
        '{{site_name}}' => htmlspecialchars($context['site_name'] ?? brand_name(), ENT_QUOTES, 'UTF-8'),
        '{{unsubscribe_url}}' => htmlspecialchars($context['unsubscribe_url'] ?? '#', ENT_QUOTES, 'UTF-8'),
    ];
    return strtr($html, $map);
}

function absoluteize_urls(string $html): string
{
    $base = rtrim(app_base_url(), '/');
    // Convert src/href that start with /assets or relative to absolute
    $html = preg_replace_callback(
        '/\b(src|href)=(["\'])(?!https?:\/\/|data:|mailto:)([^"\']+)\2/i',
        function ($m) use ($base) {
            $attr = $m[1];
            $q = $m[2];
            $path = $m[3];
            if (strpos($path, '/') === 0) {
                return $attr . '=' . $q . $base . $path . $q;
            } else {
                return $attr . '=' . $q . $base . '/' . ltrim($path, '/') . $q;
            }
        },
        $html
    );
    return $html;
}

function render_email_html(
    string $subject,
    ?string $preheader,
    ?string $from_name,
    string $body_html,
    ?string $footer_html,
    array $context = []
): string {

    $body = replace_placeholders($body_html, $context);
    $footer = $footer_html ? replace_placeholders($footer_html, $context) : '';

    $preheader_text = $preheader ? htmlspecialchars($preheader, ENT_QUOTES, 'UTF-8') : '';
    $brand = htmlspecialchars($from_name ?: brand_name(), ENT_QUOTES, 'UTF-8');

    $shell = '
<!doctype html>
<html>
<head>

  <meta name="viewport" content="width=device-width">
  <title>' . htmlspecialchars($subject, ENT_QUOTES, 'UTF-8') . '</title>
  <style>
    body{margin:0;background:#f4f4f7}
    .wrapper{width:100%;padding:24px 0}
    .container{width:100%;max-width:600px;margin:0 auto;background:#ffffff;border-radius:8px;overflow:hidden}
    .brand{padding:20px 24px;font-family:Arial,Helvetica,sans-serif;font-size:18px;font-weight:700;background:#fafafa;border-bottom:1px solid #eee}
    .content{padding:24px;font-family:Arial,Helvetica,sans-serif;font-size:14px;line-height:1.6;color:#111}
    .footer{padding:20px 24px;font-family:Arial,Helvetica,sans-serif;font-size:12px;color:#666;background:#fafafa;border-top:1px solid #eee}
    .preheader{display:none!important;visibility:hidden;opacity:0;color:transparent;height:0;width:0;max-height:0;max-width:0;overflow:hidden;mso-hide:all}
    img{max-width:100%;height:auto;border:0}
  </style>
</head>
<body>
  <span class="preheader">' . $preheader_text . '</span>
  <div class="wrapper">
    <div class="container">
      <div class="brand">' . $brand . '</div>
      <div class="content">' . $body . '</div>
      ' . ($footer ? '<div class="footer">' . $footer . '</div>' : '') . '
    </div>
  </div>
</body>
</html>';
    return absoluteize_urls($shell);
}






// === INSERT HERE (upload helper) ===
function upload_email_asset(array $file, string $subdir, ?string $username, mysqli $db)
{
    if ($file['error'] !== UPLOAD_ERR_OK) {
        throw new RuntimeException('Upload error');
    }

    // 1ï¸âƒ£ Validate real image (NO fileinfo)
    $dim = @getimagesize($file['tmp_name']);
    if ($dim === false) {
        throw new RuntimeException('Invalid image file');
    }

    // 2ï¸âƒ£ Validate extension
    $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
    $allowed_ext = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
    if (!in_array($ext, $allowed_ext, true)) {
        throw new RuntimeException('Invalid file type');
    }

    // Normalize extension
    $extMap = [
        'jpg'  => '.jpg',
        'jpeg' => '.jpg',
        'png'  => '.png',
        'gif'  => '.gif',
        'webp' => '.webp',
    ];
    $ext = $extMap[$ext] ?? '.bin';

    // 3ï¸âƒ£ Directory structure
    $y = date('Y');
    $m = date('m');
    $relDir = "assets/email/$y/$m";
    $absDir = realpath(__DIR__ . '/../') . "/$relDir";
    if (!is_dir($absDir)) {
        mkdir($absDir, 0775, true);
    }

    // 4ï¸âƒ£ Generate safe filename
    $name = bin2hex(random_bytes(8)) . $ext;
    $absPath = "$absDir/$name";

    // 5ï¸âƒ£ Store file
    if (!move_uploaded_file($file['tmp_name'], $absPath)) {
        throw new RuntimeException('Failed to store file');
    }

    // 6ï¸âƒ£ Optional: strip EXIF for JPEG
    if ($ext === '.jpg' && function_exists('exif_read_data')) {
        $img = @imagecreatefromjpeg($absPath);
        if ($img) {
            imagejpeg($img, $absPath, 88);
            imagedestroy($img);
        }
    }

    $url  = app_base_url() . "/$relDir/$name";
    $size = filesize($absPath);

    // Width & height already known
    $w = $dim[0] ?? null;
    $h = $dim[1] ?? null;

    // 7ï¸âƒ£ Save to DB
    $stmt = $db->prepare("
        INSERT INTO email_assets
        (path, url, filename, size, width, height, uploaded_by)
        VALUES (?,?,?,?,?,?,?)
    ");
    $stmt->bind_param('ssssiis', $relDir, $url, $name, $size, $w, $h, $username);
    $stmt->execute();
    $id = $stmt->insert_id;
    $stmt->close();

    return [
        'id'       => $id,
        'url'      => $url,
        'filename' => $name,
        'width'    => $w,
        'height'   => $h,
        'size'     => $size
    ];
}




function mail_from_email(): string
{
    // From email must stay in .env per your requirement
    return getenv('MAIL_FROM_ADDRESS') ?: 'it@bluedale.com.my';
}


function sendpushnotification($db, $pushtitle, $pushcontent)
{


    $notifications = [];

    $query = "SELECT * FROM pushsub";

    $result = mysqli_query($db, $query);
    while ($row = mysqli_fetch_assoc($result)) {

        $endpoint = $row['endpoint'];
        $p256dh = $row['p256dh'];
        $auth = $row['auth'];

        $sub = [
            'subscription' => Subscription::create([
                'endpoint' => $endpoint,
                // Firefox 43+,
                'publicKey' => $p256dh,
                // base 64 encoded, should be 88 chars
                'authToken' => $auth, // base 64 encoded, should be 24 chars
            ])
        ];
        array_push($notifications, $sub);
        // var_dump($notifications);

    }
    $push = new WebPush([
        "VAPID" => [
            "subject" => "mailto: <izmeera2000@gmail.com>",
            "publicKey" => $_ENV['VAPID_PUBLIC_KEY'],
            "privateKey" => $_ENV['VAPID_PRIVATE_KEY']
        ]
    ]);
    foreach ($notifications as $notification) {

        $push->queueNotification($notification['subscription'], json_encode([
            "title" => $pushtitle,
            "body" => $pushcontent,
            "icon" => "../assets/img/android-chrome-192x192.png",
            "image" => "../assets/img/sign.jpg"
        ]));
    }

    foreach ($push->flush() as $report) {
        $endpoint = $report->getRequest()->getUri()->__toString();

        if ($report->isSuccess()) {
            echo "<br>[v] Message sent successfully for subscription {$endpoint}.";
            // array_push($errors2, "Message sent successfully for subscription");

        } else {
            echo "<br>[x] Message failed to sent for subscription {$endpoint}: {$report->getReason()}";
            // array_push($errors2, "{$endpoint}: {$report->getReason()}");

        }
    }
}


// REGISTER USER
if (isset($_POST['reg_user'])) {
    // receive all input values from the form
    $username = mysqli_real_escape_string($db, $_POST['username']);
    $email = mysqli_real_escape_string($db, $_POST['email']);
    $password_1 = mysqli_real_escape_string($db, $_POST['password_1']);
    $password_2 = mysqli_real_escape_string($db, $_POST['password_2']);
    $passbd = mysqli_real_escape_string($db, $_POST['passbd']);
    // form validation: ensure that the form is correctly filled ...
    // by adding (array_push()) corresponding error unto $errors array

    if (empty($username)) {
        array_push($errors, "Username is required");
    }
    if (empty($email)) {
        array_push($errors, "Email is required");
    }
    if (empty($password_1)) {
        array_push($errors, "Password is required");
    }
    if ($password_1 != $password_2) {
        array_push($errors, "The two passwords do not match");
    }
    if ($passbd != $_ENV['PASSBD']) {
        array_push($errors, "Password BD is wrong");
    }


    // first check the database to make sure
    // a user does not already exist with the same username and/or email
    $user_check_query = "SELECT * FROM users WHERE username='$username' OR email='$email' LIMIT 1";
    $result = mysqli_query($db, $user_check_query);
    $user = mysqli_fetch_assoc($result);

    if ($user) { // if user exists
        if ($user['username'] === $username) {
            array_push($errors, "Username already exists");
        }

        if ($user['email'] === $email) {
            array_push($errors, "email already exists");
        }
    }

    // Finally, register user if there are no errors in the form
    if (count($errors) == 0) {
        $password = md5($password_1); //encrypt the password before saving in the database

        $query = "INSERT INTO users (username, email, password)
  			  VALUES('$username', '$email', '$password')";
        mysqli_query($db, $query);
        $_SESSION['username'] = $username;
        $_SESSION['success'] = "You are now logged in";
        header('location: index.php');
    }
}


// LOGIN USER
if (isset($_POST['login_user'])) {
    $username = trim($_POST['username'] ?? '');
    $password = (string)($_POST['password'] ?? '');

    if (empty($username)) {
        array_push($errors, "Username is required");
    }
    if (empty($password)) {
        array_push($errors, "Password is required");
    }

    if (count($errors) == 0) {
        $stmt = mysqli_prepare($db, "SELECT password FROM users WHERE username = ?");
        mysqli_stmt_bind_param($stmt, 's', $username);
        mysqli_stmt_execute($stmt);
        $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt));
        mysqli_stmt_close($stmt);

        // The users table holds a mix of hash formats: bcrypt (60 chars, from
        // password_hash) and legacy md5. Older md5 rows hashed the *escaped*
        // password, so that variant is accepted too.
        $stored = $row['password'] ?? '';
        if ($stored === '') {
            $matches = false;
        } elseif (strlen($stored) === 32) {
            $matches = hash_equals($stored, md5($password))
                || hash_equals($stored, md5(mysqli_real_escape_string($db, $password)));
        } else {
            $matches = password_verify($password, $stored);
        }

        if ($matches) {
            $_SESSION['username'] = $username;
            $_SESSION['success'] = "You are now logged in";
            header('location: index.php');
            exit;
        } else {
            array_push($errors, "Wrong username/password combination");
        }
    }
}



// Old public sign-up handler (isset($_POST['subscribe'])) removed on 30 Nov 2026:
// it ran on every page that includes this file, with no bot protection.
// All sign-ups now go through sub_handler.php?action=subscribe.

//email send
if (isset($_POST['sendmail']) && kltg_is_admin()) {

    $emailcontent = $_POST['emailcontent'];
    $emailtitle = $_POST['emailtitle'];

    $query = "SELECT * FROM emailsub  ";
    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {



        sendmail3($row['emailsub_email'], $emailcontent, $emailtitle);
    }
}
if (isset($_POST['sendinternal']) && kltg_is_admin() && kltg_email_file($_POST['file'] ?? '')) {



    $file = kltg_email_file($_POST['file'] ?? '');
    ob_start();
    require_once $file;

    $output = ob_get_clean();

    $output = TinyMinify::html($output);
    $output = urlencode($output);
    $output = preg_replace('/[\x00-\x1F\x7F]/u', '', $output);
    $output2 = urldecode($output);
    // echo $output2;

    $query = "SELECT * FROM internal";
    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {

        $sendto = $row['internal_email'];
        if (isset($_POST['checkbox_name'])) {
            $emailtitle = $sendto . " - " . $_POST['emailtitle'];
        } else {
            $emailtitle = $_POST['emailtitle'];
        }
        $stmt4 = mysqli_prepare($db, "INSERT INTO mailqueue (sendstatus, sendto, sendtitle, sendbody) VALUES ('0', ?, ?, ?)");
        mysqli_stmt_bind_param($stmt4, 'sss', $sendto, $emailtitle, $output);
        $result4 = mysqli_stmt_execute($stmt4);
        mysqli_stmt_close($stmt4);
        if (!empty($result4)) {
            // echo "ok";
        } else {
            // throw new Exception("Value must be 1 or below");
            echo ("Error description: " . mysqli_error($db));
        }
    }
}


if (isset($_POST['queuemail']) && kltg_is_admin() && kltg_email_file($_POST['file'] ?? '')) {



    $file = $_POST['file'];
    // ob_start();
    // require_once $file;

    // $output = ob_get_clean();
    $emailtitle = $_POST['emailtitle'];


    $emailcontent = $_POST['emailcontent'];

    $stmt4 = mysqli_prepare($db, "INSERT INTO emailcampaign (name, file, title) VALUES (?, ?, ?)");
    mysqli_stmt_bind_param($stmt4, 'sss', $emailcontent, $file, $emailtitle);
    $result4 = mysqli_stmt_execute($stmt4);
    mysqli_stmt_close($stmt4);
    if (!empty($result4)) {
        // echo "ok";

    } else {
        // throw new Exception("Value must be 1 or below");
        echo ("Error description: " . mysqli_error($db));
    }


    $query = "SELECT * FROM emailsub";
    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {

        $sendto = $row['emailsub_email'];
        if (isset($_POST['checkbox_name'])) {
            $emailtitle = $sendto . " - " . $_POST['emailtitle'];
        } else {
            $emailtitle = $_POST['emailtitle'];
        }
        $stmt4 = mysqli_prepare($db, "INSERT INTO mailqueue (sendstatus, sendto, sendtitle, sendbody) VALUES ('0', ?, ?, ?)");
        mysqli_stmt_bind_param($stmt4, 'sss', $sendto, $emailtitle, $file);
        $result4 = mysqli_stmt_execute($stmt4);
        mysqli_stmt_close($stmt4);
        if (!empty($result4)) {
            // echo "ok";
        } else {
            // throw new Exception("Value must be 1 or below");
            echo ("Error description: " . mysqli_error($db));
        }
    }
}

//pushnotification
if (isset($_POST['sendpushnotification'])) {


    $pushtitle = $_POST['pushtitle'];
    $pushcontent = $_POST['pushcontent'];

    $notifications = [];

    $query = "SELECT * FROM pushsub";

    $result = mysqli_query($db, $query);
    while ($row = mysqli_fetch_assoc($result)) {

        $endpoint = $row['endpoint'];
        $p256dh = $row['p256dh'];
        $auth = $row['auth'];

        $sub = [
            'subscription' => Subscription::create([
                'endpoint' => $endpoint,
                // Firefox 43+,
                'publicKey' => $p256dh,
                // base 64 encoded, should be 88 chars
                'authToken' => $auth, // base 64 encoded, should be 24 chars
            ])
        ];
        array_push($notifications, $sub);
        // var_dump($notifications);

    }

    $defaultOptions = [
        "TTL" => 0,
        // defaults to 4 weeks
        "urgency" => "normal",
        // protocol defaults to "normal". (very-low, low, normal, or high)
        "topic" => "newEvent",
        // not defined by default. Max. 32 characters from the URL or filename-safe Base64 characters sets
        "batchSize" => 200, // defaults to 1000
    ];
    $push = new WebPush([
        "VAPID" => [
            "subject" => "mailto: <izmeera2000@gmail.com>",
            "publicKey" => $_ENV['VAPID_PUBLIC_KEY'],
            "privateKey" => $_ENV['VAPID_PRIVATE_KEY']
        ]
    ], $defaultOptions);
    $push->setDefaultOptions($defaultOptions);

    foreach ($notifications as $notification) {

        $push->queueNotification($notification['subscription'], json_encode([
            "title" => $pushtitle,
            "body" => $pushcontent,
            "icon" => "../assets/img/android-chrome-192x192.png",
            "image" => "../assets/img/sign.jpg",
            "badge" => "../assets/img/android-chrome-192x192.png",
            "data" => ["url" => "ebook.php#ebook"],
        ]));
    }

    foreach ($push->flush() as $report) {
        $endpoint = $report->getRequest()->getUri()->__toString();

        if ($report->isSuccess()) {
            // echo "<br>[v] Message sent successfully for subscription {$endpoint}.";
            array_push($errors2, "Message sent successfully for subscription");
        } else {
            // echo $report->getReason();
            // echo $endpoint;

            $query = "DELETE FROM pushsub WHERE endpoint='$endpoint'";
            mysqli_query($db, $query);

            // array_push($errors2, "{$endpoint}: {$report->getReason()}");


        }
    }
}
//post user sub data to db
if (isset($_POST['sub'])) {

    $p256dh = json_decode($_POST["sub"])->keys->p256dh;
    $auth = json_decode($_POST["sub"])->keys->auth;
    $endpoint = json_decode($_POST["sub"])->endpoint;
    var_dump(json_decode($_POST["sub"], true));


    $query = "INSERT INTO pushsub (endpoint, p256dh, auth)
    VALUES('$endpoint', '$p256dh', '$auth')";
    mysqli_query($db, $query);
}


include 'pagefunctions/sub.php';

include 'pagefunctions/app-api.php';

include 'pagefunctions/edit-index.php';
include 'pagefunctions/edit-pageviews.php';
include 'pagefunctions/edit-blog.php';
include 'pagefunctions/edit-ebook.php';


include 'pagefunctions/edit-explorekl-wte.php';
include 'pagefunctions/edit-explorekl-wtd.php';
include 'pagefunctions/edit-explorekl-ss.php';
include 'pagefunctions/edit-explorekl-nl.php';
include 'pagefunctions/edit-explorekl-pwor.php';
include 'pagefunctions/edit-explorekl-p.php';
include 'pagefunctions/edit-explorekl-kl4k.php';
include 'pagefunctions/edit-explorekl-hs.php';

include 'pagefunctions/edit-beyondkl-es.php';
include 'pagefunctions/edit-beyondkl-h.php';
include 'pagefunctions/edit-beyondkl-hs.php';
include 'pagefunctions/edit-beyondkl-w.php';
include 'pagefunctions/edit-beyondkl-i.php';

include 'pagefunctions/edit-highlights-1.php';

include 'pagefunctions/edit-accomodation.php';

include 'pagefunctions/edit-pts.php';

include 'pagefunctions/edit-spa.php';

include 'pagefunctions/edit-mt.php';
include 'pagefunctions/edit-ev.php';


if (isset($_POST['fetch_events'])) {
    $myArray = array();
    $currentMonth = date('n'); // Current month as number (1-12)
    $currentYear = date('Y');  // Current year

    // Fetch events for the current month and year or January of the next year
    $query = "
        SELECT event_title, event_content, event_location, event_image, event_day, event_month, event_year
        FROM event
        WHERE
            (event_year = $currentYear AND event_month >= $currentMonth)
            OR (event_year = $currentYear + 1 AND event_month = 1)
    ";

    $result = mysqli_query($db, $query);

    if (!$result) {
        error_log("Database Query Failed: " . mysqli_error($db));
        echo json_encode(["error" => "Database query failed"]);
        exit;
    }

    while ($row = mysqli_fetch_assoc($result)) {
        $myArray[] = [
            'event_title' => urldecode($row['event_title']),
            'event_content' => urldecode($row['event_content']),
            'event_location' => urldecode($row['event_location']),
            'event_image' => 'https://www.kltheguide.com.my/assets/img/event/' . urldecode($row['event_image']),
            'event_day' => urldecode($row['event_day']),
            'event_month' => urldecode($row['event_month']),
            'event_year' => urldecode($row['event_year'])
        ];
    }

    echo json_encode($myArray);
}

if (isset($_POST['fetch_vouchers'])) {
    $myArray = array();

    // Select all vouchers from the voucher table
    $query = "SELECT voucher, voucher_title, voucher_image, voucher_expiry_date
              FROM voucher
              ORDER BY voucher_expiry_date ASC";

    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {
        $myArray[] = [
            'voucher' => urldecode($row['voucher']),
            'voucher_title' => urldecode($row['voucher_title']),
            'voucher_image' => 'https://www.kltheguide.com.my/assets/img/voucher/' . urldecode($row['voucher_image']),
            'voucher_expiry_date' => $row['voucher_expiry_date'],
        ];
    }

    echo json_encode($myArray);
}

if (isset($_POST['appExploreKL_WTD'])) {
    $myArray = array();
    $query = "SELECT explorekl_wtd_title as title,explorekl_wtd_content as content, explorekl_wtd_image as image  FROM explorekl_wtd ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/explorekl/wtd/' . urldecode($row['image']),
        ];
    }
    echo json_encode($myArray);
}



if (isset($_POST['appExploreKL_HS'])) {
    $myArray = array();
    $query = "SELECT explorekl_hs_title as title,explorekl_hs_content as content, explorekl_hs_image as image  ,explorekl_hs_location as location , explorekl_hs_locationurl as locationurl, explorekl_hs_hours as hours , explorekl_hs_phone as phone FROM explorekl_hs ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/explorekl/hs/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),

        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appExploreKL_P'])) {
    $myArray = array();
    $query = "SELECT explorekl_p_title as title,explorekl_p_content as content,explorekl_p_content2 as content2, explorekl_p_image as image , explorekl_p_location as location ,explorekl_p_locationurl as locationurl ,explorekl_p_website as website , explorekl_p_hours as hours , explorekl_p_phone as phone  FROM explorekl_p ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'content2' => urldecode($row['content2']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/explorekl/p/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
            'website' => urldecode($row['website']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appExploreKL_KL4K'])) {
    $myArray = array();
    $query = "SELECT explorekl_kl4k_title as title,explorekl_kl4k_content as content,explorekl_kl4k_content2 as content2, explorekl_kl4k_image as image , explorekl_kl4k_location as location ,explorekl_kl4k_locationurl as locationurl ,explorekl_kl4k_website as website , explorekl_kl4k_hours as hours , explorekl_kl4k_phone as phone  FROM explorekl_kl4k ";
    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'content2' => urldecode($row['content2']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/explorekl/kl4k/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
            'website' => urldecode($row['website']),
        ];
    }
    echo json_encode($myArray);
}



if (isset($_POST['appExploreKL_PWOR'])) {
    $myArray = array();
    $category = $_POST['category'];
    $query = "SELECT explorekl_pwor_title as title,explorekl_pwor_content as content,explorekl_pwor_image as image , explorekl_pwor_website as website ,explorekl_pwor_location as location,explorekl_pwor_locationurl as locationurl , explorekl_pwor_hours as hours FROM explorekl_pwor WHERE explorekl_pwor_category='$category'";
    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/explorekl/pwor/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
            'website' => urldecode($row['website']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appExploreKL_WTE_SF'])) {
    $myArray = array();
    $query = "SELECT explorekl_wte_sf_title as title,explorekl_wte_sf_content as content, explorekl_wte_sf_image as image , explorekl_wte_sf_location as location , explorekl_wte_sf_locationurl as locationurl FROM explorekl_wte_sf ";
    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/explorekl/wte/sf/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),

        ];
    }
    echo json_encode($myArray);
}



if (isset($_POST['appExploreKL_WTE_C'])) {
    $myArray = array();
    $query = "SELECT explorekl_wte_c_title as title,explorekl_wte_c_location as location , explorekl_wte_c_image as image , explorekl_wte_c_content as content ,explorekl_wte_c_locationurl as locationurl , explorekl_wte_c_hours as hours , explorekl_wte_c_hours as hours ,explorekl_wte_c_website as website  FROM explorekl_wte_c ";
    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [

            'title' => urldecode($row['title']),
            'content' => '',
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/explorekl/wte/c/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
            'website' => urldecode($row['website']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appExploreKL_WTE_R'])) {
    $myArray = array();
    $query = "SELECT explorekl_wte_r_title as title,explorekl_wte_r_location as location , explorekl_wte_r_image as image , explorekl_wte_r_content as content ,explorekl_wte_r_locationurl as locationurl , explorekl_wte_r_hours as hours , explorekl_wte_r_hours as hours,  explorekl_wte_r_website as website  FROM explorekl_wte_r ";
    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => '',
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/explorekl/wte/r/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
            'website' => urldecode($row['website']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appExploreKL_NL'])) {
    $myArray = array();
    $category = $_POST['category'];
    $query = "SELECT explorekl_nl_title as title,explorekl_nl_location as location , explorekl_nl_image as image , explorekl_nl_content as content ,explorekl_nl_locationurl as locationurl , explorekl_nl_hours as hours , explorekl_nl_hours as hours,  explorekl_nl_website as website  FROM explorekl_nl WHERE explorekl_nl_category='$category'";
    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/explorekl/nl/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
            'website' => urldecode($row['website']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appExploreKL_SS'])) {
    $myArray = array();
    $category = $_POST['category'];
    $query = "SELECT explorekl_ss_title as title,explorekl_ss_location as location , explorekl_ss_image as image , explorekl_ss_content as content , explorekl_ss_content2 as content2,explorekl_ss_locationurl as locationurl , explorekl_ss_hours as hours , explorekl_ss_hours as hours,  explorekl_ss_website as website  FROM explorekl_ss WHERE explorekl_ss_category='$category'";
    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'content2' => urldecode($row['content2']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/explorekl/ss/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
            'website' => urldecode($row['website']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appShop'])) {
    $myArray = array();
    $query = "SELECT place_shop_title as title,place_shop_location as location , place_shop_image as image , place_shop_content as content ,place_shop_locationurl as locationurl , place_shop_hours as hours , place_shop_hours as hours,  place_shop_website as website  FROM place_shop ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/place_to_shop/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
            'website' => urldecode($row['website']),
        ];
    }
    echo json_encode($myArray);
}

if (isset($_POST['appSpa'])) {
    $myArray = array();
    $query = "SELECT spa_title as title,spa_location as location , spa_image as image , spa_content as content , spa_locationurl as locationurl , spa_hours as hours , spa_phone as phone  FROM spa ORDER BY spa_order DESC";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/spa/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => (string)$row['hours'], // stored as plain text
            'phone' => (string)$row['phone'], // stored as plain text (urldecode would turn "+603" into " 603")
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appMedicalT_hc'])) {
    $myArray = array();
    $query = "SELECT medical_tourism_hc_title as title,medical_tourism_hc_location as location , medical_tourism_hc_image as image , medical_tourism_hc_content as content , medical_tourism_hc_locationurl as locationurl , medical_tourism_hc_hours as hours , medical_tourism_hc_hours as hours FROM medical_tourism_hc ORDER BY medical_tourism_hc_order DESC ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/medical_tourism/hc/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appMedicalT_dtl'])) {
    $myArray = array();
    $query = "SELECT medical_tourism_dtl_title as title,medical_tourism_dtl_location as location , medical_tourism_dtl_image as image , medical_tourism_dtl_content as content , medical_tourism_dtl_locationurl as locationurl , medical_tourism_dtl_hours as hours , medical_tourism_dtl_hours as hours FROM medical_tourism_dtl ORDER BY medical_tourism_dtl_order DESC ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/medical_tourism/dtl/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
        ];
    }
    echo json_encode($myArray);
}

if (isset($_POST['appMedicalT_der'])) {
    $myArray = array();
    $query = "SELECT medical_tourism_der_title as title,medical_tourism_der_location as location , medical_tourism_der_image as image , medical_tourism_der_content as content , medical_tourism_der_locationurl as locationurl , medical_tourism_der_hours as hours , medical_tourism_der_hours as hours FROM medical_tourism_der ORDER BY medical_tourism_der_order DESC ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/medical_tourism/der/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
        ];
    }
    echo json_encode($myArray);
}

if (isset($_POST['appMedicalT_oph'])) {
    $myArray = array();
    $query = "SELECT medical_tourism_oph_title as title,medical_tourism_oph_location as location , medical_tourism_oph_image as image , medical_tourism_oph_content as content , medical_tourism_oph_locationurl as locationurl , medical_tourism_oph_hours as hours , medical_tourism_oph_hours as hours FROM medical_tourism_oph ORDER BY medical_tourism_oph_order DESC ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/medical_tourism/oph/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
        ];
    }
    echo json_encode($myArray);
}




if (isset($_POST['appStay_top'])) {
    $myArray = array();
    $query = "SELECT accommodation_top_title as title,accommodation_top_location as location , accommodation_top_image as image , accommodation_top_content as content , accommodation_top_locationurl as locationurl , accommodation_top_hours as hours , accommodation_top_hours as hours  FROM accommodation_top ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/accommodation/top/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
        ];
    }
    echo json_encode($myArray);
}

if (isset($_POST['appStay_h'])) {
    $myArray = array();
    $query = "SELECT accommodation_h_title as title,accommodation_h_location as location , accommodation_h_image as image , accommodation_h_content as content , accommodation_h_locationurl as locationurl , accommodation_h_hours as hours , accommodation_h_hours as hours  FROM accommodation_h ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/accommodation/h/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
        ];
    }
    echo json_encode($myArray);
}



if (isset($_POST['appStay_bh'])) {
    $myArray = array();
    $query = "SELECT accommodation_bh_title as title,accommodation_bh_location as location , accommodation_bh_image as image , accommodation_bh_content as content , accommodation_bh_locationurl as locationurl , accommodation_bh_hours as hours , accommodation_bh_hours as hours  FROM accommodation_bh ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/accommodation/bh/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appStay_bks'])) {
    $myArray = array();
    $query = "SELECT accommodation_bks_title as title,accommodation_bks_location as location , accommodation_bks_image as image , accommodation_bks_content as content , accommodation_bks_locationurl as locationurl , accommodation_bks_hours as hours , accommodation_bks_hours as hours  FROM accommodation_bks ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/accommodation/bks/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
            'locationurl' => urldecode($row['locationurl']),
            'hours' => urldecode($row['hours']),
            'phone' => urldecode($row['phone']),
        ];
    }
    echo json_encode($myArray);
}



if (isset($_POST['appBeyondKL_i'])) {
    $myArray = array();
    $query = "SELECT beyondkl_i_title as title,beyondkl_i_content as content, beyondkl_i_image as image , beyondkl_i_location as location FROM beyondkl_i ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/beyondkl/i/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
        ];
    }
    echo json_encode($myArray);
}



if (isset($_POST['appBeyondKL_hs'])) {
    $myArray = array();
    $query = "SELECT beyondkl_hs_title as title,beyondkl_hs_content as content, beyondkl_hs_image as image , beyondkl_hs_location as location FROM beyondkl_hs ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/beyondkl/hs/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appBeyondKL_w'])) {
    $myArray = array();
    $query = "SELECT beyondkl_w_title as title,beyondkl_w_content as content, beyondkl_w_image as image , beyondkl_w_location as location FROM beyondkl_w ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/beyondkl/w/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
        ];
    }
    echo json_encode($myArray);
}



if (isset($_POST['appBeyondKL_h'])) {
    $myArray = array();
    $query = "SELECT beyondkl_h_title as title,beyondkl_h_content as content, beyondkl_h_image as image , beyondkl_h_location as location FROM beyondkl_h ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/beyondkl/h/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appBeyondKL_es'])) {
    $myArray = array();
    $query = "SELECT beyondkl_es_title as title,beyondkl_es_content as content, beyondkl_es_image as image  , beyondkl_es_location as location FROM beyondkl_es ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => 'https://www.kltheguide.com.my/' . 'assets/img/beyondkl/es/' . urldecode($row['image']),
            'location' => urldecode($row['location']),
        ];
    }
    echo json_encode($myArray);
}


if (isset($_POST['appEbook'])) {
    $myArray = [];
    $category = mysqli_real_escape_string($db, $_POST['category'] ?? '');

    $query = "
        SELECT ebook_id, ebook_name, ebook_filename, ebook_image, stock_quantity
        FROM ebook
        WHERE ebook_category='$category'
        ORDER BY ebook_name DESC
    ";

    $result = mysqli_query($db, $query);

    while ($row = mysqli_fetch_assoc($result)) {
        $myArray[] = [
            'ebook_id' => (int) $row['ebook_id'],
            'title' => urldecode($row['ebook_name']),
            'content' => $row['ebook_filename']
                ? 'https://www.kltheguide.com.my/assets/pdf/ebook/' .
                    $category . '/' . urldecode($row['ebook_filename'])
                : '',
            'image' => 'https://www.kltheguide.com.my/assets/img/ebook/' .
                $category . '/' . urldecode($row['ebook_image']),
            'stock_quantity' => max(0, (int)($row['stock_quantity'] ?? 0)),
        ];
    }

    header('Content-Type: application/json; charset=UTF-8');
    echo json_encode($myArray);
    exit;
}

if (isset($_POST['appBookOrder'])) {
    header('Content-Type: application/json; charset=UTF-8');

    $transactionStarted = false;
    $receiptPath = null;

    try {
        $product = trim($_POST['product'] ?? '');
        $quantity = filter_var(
            $_POST['quantity'] ?? null,
            FILTER_VALIDATE_INT
        );
        $receipt = $_FILES['receipt'] ?? null;

        if (
            $product === '' ||
            $quantity === false ||
            $quantity < 1 ||
            !$receipt
        ) {
            throw new RuntimeException('Missing order details');
        }

        if (
            $receipt['error'] !== UPLOAD_ERR_OK ||
            $receipt['size'] > 8 * 1024 * 1024
        ) {
            throw new RuntimeException('Invalid receipt upload');
        }

        $extension = strtolower(
            pathinfo($receipt['name'], PATHINFO_EXTENSION)
        );

        if (!in_array($extension, ['jpg', 'jpeg', 'png', 'pdf'], true)) {
            throw new RuntimeException(
                'Receipt must be JPG, PNG, or PDF'
            );
        }

        if (
            $extension !== 'pdf' &&
            @getimagesize($receipt['tmp_name']) === false
        ) {
            throw new RuntimeException('Invalid receipt image');
        }

        $productEscaped = mysqli_real_escape_string($db, $product);

        mysqli_begin_transaction($db);
        $transactionStarted = true;

        $result = mysqli_query(
            $db,
            "SELECT *
             FROM ebook
             WHERE ebook_name='$productEscaped'
             LIMIT 1
             FOR UPDATE"
        );

        $row = $result ? mysqli_fetch_assoc($result) : null;

        if (!$row) {
            throw new RuntimeException('Book not found');
        }

        $stockColumn = null;

        foreach ($row as $column => $value) {
            $columnName = strtolower($column);

            if (
                (
                    str_contains($columnName, 'stock') ||
                    str_contains($columnName, 'quantity') ||
                    str_contains($columnName, 'qty')
                ) &&
                is_numeric($value)
            ) {
                $stockColumn = $column;
                $stock = (int)$value;
                break;
            }
        }

        if ($stockColumn === null || $stock < $quantity) {
            throw new RuntimeException('Insufficient stock');
        }

        $safeColumn = str_replace('`', '``', $stockColumn);
        $newStock = $stock - $quantity;

        $update = $db->prepare(
            "UPDATE ebook
             SET `$safeColumn`=?
             WHERE ebook_name=?"
        );

        if (!$update) {
            throw new RuntimeException('Could not prepare stock update');
        }

        $update->bind_param('is', $newStock, $product);
        $update->execute();
        $update->close();

        $directory = __DIR__ .
            '/../assets/payment_receipts/' .
            date('Y/m');

        if (!is_dir($directory) &&
            !mkdir($directory, 0775, true)) {
            throw new RuntimeException(
                'Could not create receipt directory'
            );
        }

        $savedExtension = $extension === 'jpeg'
            ? 'jpg'
            : $extension;

        $filename = bin2hex(random_bytes(12)) .
            '.' .
            $savedExtension;

        $receiptPath = $directory . '/' . $filename;

        if (!move_uploaded_file(
            $receipt['tmp_name'],
            $receiptPath
        )) {
            throw new RuntimeException('Could not save receipt');
        }

        $safeProduct = htmlspecialchars(
            $product,
            ENT_QUOTES,
            'UTF-8'
        );

        $customerName = htmlspecialchars(
            trim($_POST['name'] ?? ''),
            ENT_QUOTES,
            'UTF-8'
        );

        $customerEmail = trim($_POST['email'] ?? '');

        $customerPhone = htmlspecialchars(
            trim($_POST['phone'] ?? ''),
            ENT_QUOTES,
            'UTF-8'
        );

        $customerAddress = nl2br(
            htmlspecialchars(
                trim($_POST['address'] ?? ''),
                ENT_QUOTES,
                'UTF-8'
            )
        );

        $unitPrice = number_format(
            (float)($_POST['unit_price'] ?? 0),
            2
        );

        $totalPrice = number_format(
            (float)($_POST['unit_price'] ?? 0) * $quantity,
            2
        );

        $mail = mailer_from_config();

        $mail->addAddress(
            $_ENV['BOOK_ORDER_EMAIL'] ??
            'enquiry@bluedale.com.my'
        );

        if (filter_var(
            $customerEmail,
            FILTER_VALIDATE_EMAIL
        )) {
            $mail->addReplyTo(
                $customerEmail,
                $customerName
            );
        }

        $mail->Subject = 'Book Order - ' . $product;
        $mail->isHTML(true);

        $mail->Body = "
            <h2>New Book Order</h2>
            <p><strong>Book:</strong> {$safeProduct}</p>
            <p><strong>Quantity:</strong> {$quantity}</p>
            <p><strong>Unit price:</strong> RM {$unitPrice}</p>
            <p><strong>Total:</strong> RM {$totalPrice}</p>
            <p><strong>Name:</strong> {$customerName}</p>
            <p><strong>Email:</strong> {$customerEmail}</p>
            <p><strong>Phone:</strong> {$customerPhone}</p>
            <p>
                <strong>Address:</strong><br>
                {$customerAddress}
            </p>
        ";

        $mail->AltBody = strip_tags($mail->Body);

        $mail->addAttachment(
            $receiptPath,
            'payment-receipt.' . $savedExtension
        );

        $mail->send();

        mysqli_commit($db);

        echo json_encode([
            'success' => true,
            'remaining_stock' => $newStock,
        ]);
    } catch (Throwable $error) {
        if ($transactionStarted) {
            mysqli_rollback($db);
        }

        http_response_code(400);

        echo json_encode([
            'success' => false,
            'message' => $error->getMessage(),
        ]);
    }

    exit;
}


if (isset($_POST['appAdsSettings'])) {
    $myArray = [];
    $query = "SELECT * FROM adsettings ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {
        $myArray[$row['settingname']] = $row['value'];
    }

    echo json_encode($myArray);
}


if (isset($_POST['appAdsURL'])) {
    $myArray = [];
    $query = "SELECT * FROM banner ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {
        if ($row['banner_filename2']) {


            $myArray[] = [
                'imageURL' => 'https://www.kltheguide.com.my/assets/img/banner/' . urldecode($row['banner_filename2']),
                'URL' => urlencode($row['banner_url']),

            ];
        }
    }

    echo json_encode($myArray);
}

if (isset($_POST['appHighlights'])) {
    $myArray = array();
    $category = $_POST['category'];
    $query = "SELECT highlights_title as title,highlights_content as content, highlights_image as image,  highlights_location as location FROM highlights WHERE highlights_category='$category' ORDER BY highlights_id ASC ";
    $result = mysqli_query($db, $query);
    $counter = 0;

    while ($row = mysqli_fetch_assoc($result)) {

        $myArray[] = [
            'title' => urldecode($row['title']),
            'content' => urldecode($row['content']),
            'image' => urldecode($row['image']),
            'location' => urldecode($row['location']),
        ];
    }
    echo json_encode($myArray);
}



if (isset($_POST["testqueue"])) {


    // $emailtitle = $_POST['emailtitle'];
    $datenow = date('H:00:00');
    // echo $datenow;

    $dateworkstart = date('09:00:00');


    $dateworkend = date('19:00:00');

    if (($datenow >= $dateworkstart) & ($datenow <= $dateworkend)) {

        $limitsend = 0;
    } else {
        $limitsend = 80;
    }




    $query4 = "SELECT * FROM mailqueue WHERE sendstatus='0' LIMIT $limitsend ";
    $result4 = mysqli_query($db, $query4);
    $counter = 0;
    while ($row4 = mysqli_fetch_assoc($result4)) {

        $id = $row4['id'];
        $date = date('Y-m-d H:i:s');
        // echo "send";

        $filename = $row4['sendbody'];
        $response = '0';

        if (($datenow >= $dateworkstart) & ($datenow <= $dateworkend)) {
        } else {
            $safeFile = kltg_email_file($filename);
            $html = $safeFile ? file_get_contents($safeFile) : $filename;
            $response = send_email_html($row4['sendto'], $row4['sendtitle'], $html, 'KL The Guide') ? '1' : '0';

            if ($counter == 0) {
                sendmail('annie@bluedale.com.my', $safeFile ?: $filename, $row4['sendtitle']);
            }
        }

        $stmtq = mysqli_prepare($db, "UPDATE mailqueue SET sendstatus = ?, send_time = ? WHERE id = ?");
        $idInt = (int)$id;
        mysqli_stmt_bind_param($stmtq, 'ssi', $response, $date, $idInt);
        $update = mysqli_stmt_execute($stmtq);
        mysqli_stmt_close($stmtq);


        $counter++;
    }
}

if (isset($_POST["clearqueue"])) {
    // echo "sucess";

    $query4 = "DELETE FROM  mailqueue WHERE sendstatus=1 ";
    $result4 = mysqli_query($db, $query4);
}

function ip_info($ip = NULL, $purpose = "location", $deep_detect = TRUE)
{
    $output = NULL;
    if (filter_var($ip, FILTER_VALIDATE_IP) === FALSE) {
        $ip = $_SERVER["REMOTE_ADDR"];
        if ($deep_detect) {
            if (filter_var(@$_SERVER['HTTP_X_FORWARDED_FOR'], FILTER_VALIDATE_IP))
                $ip = $_SERVER['HTTP_X_FORWARDED_FOR'];
            if (filter_var(@$_SERVER['HTTP_CLIENT_IP'], FILTER_VALIDATE_IP))
                $ip = $_SERVER['HTTP_CLIENT_IP'];
        }
    }
    $purpose = str_replace(array("name", "\n", "\t", " ", "-", "_"), "", strtolower(trim($purpose)));
    $support = array("country", "countrycode", "state", "region", "city", "location", "address");
    $continents = array(
        "AF" => "Africa",
        "AN" => "Antarctica",
        "AS" => "Asia",
        "EU" => "Europe",
        "OC" => "Australia (Oceania)",
        "NA" => "North America",
        "SA" => "South America"
    );
    if (filter_var($ip, FILTER_VALIDATE_IP) && in_array($purpose, $support)) {
        $ipdat = @json_decode(file_get_contents("http://www.geoplugin.net/json.gp?ip=" . $ip));
        if ($ipdat != '') {
            if (@strlen(trim($ipdat->geoplugin_countryCode)) == 2) {
                switch ($purpose) {
                    case "location":
                        $output = array(
                            "city" => @$ipdat->geoplugin_city,
                            "state" => @$ipdat->geoplugin_regionName,
                            "country" => @$ipdat->geoplugin_countryName,
                            "country_code" => @$ipdat->geoplugin_countryCode,
                            "continent" => @$continents[strtoupper($ipdat->geoplugin_continentCode)],
                            "continent_code" => @$ipdat->geoplugin_continentCode
                        );
                        break;
                    case "address":
                        $address = array($ipdat->geoplugin_countryName);
                        if (@strlen($ipdat->geoplugin_regionName) >= 1)
                            $address[] = $ipdat->geoplugin_regionName;
                        if (@strlen($ipdat->geoplugin_city) >= 1)
                            $address[] = $ipdat->geoplugin_city;
                        $output = implode(", ", array_reverse($address));
                        break;
                    case "city":
                        $output = @$ipdat->geoplugin_city;
                        break;
                    case "state":
                        $output = @$ipdat->geoplugin_regionName;
                        break;
                    case "region":
                        $output = @$ipdat->geoplugin_regionName;
                        break;
                    case "country":
                        $output = @$ipdat->geoplugin_countryName;
                        break;
                    case "countrycode":
                        $output = @$ipdat->geoplugin_countryCode;
                        break;
                }
            }
        }
    }
    return $output;
}

if (isset($_POST["banner"]) && $_SERVER['REQUEST_METHOD'] === 'POST') {
    // Log the entire POST data
    error_log("Full POST data: " . print_r($_POST, true));

    $filename = isset($_POST['banner_filename']) ? trim(urldecode($_POST['banner_filename'])) : '';
    $name = isset($_POST['banner_name']) ? trim(urldecode($_POST['banner_name'])) : '';
    $clicks = isset($_POST['clicks']) ? (int)$_POST['clicks'] : 0;

    error_log("Parsed data - filename: '{$filename}', name: '{$name}', clicks: {$clicks}");

    if (empty($filename) || empty($name)) {
        error_log("Missing required data");
        exit('Missing data');
    }

    // Use prepared statement to prevent SQL injection
    $stmt = mysqli_prepare($db, "SELECT banner_name FROM banner WHERE banner_name = ?");
    mysqli_stmt_bind_param($stmt, "s", $name);
    mysqli_stmt_execute($stmt);
    $result = mysqli_stmt_get_result($stmt);

    if (mysqli_num_rows($result) == 0) {
        error_log("No banner found with name: {$name}");
        mysqli_stmt_close($stmt);
        exit('Banner not found');
    }
    mysqli_stmt_close($stmt);


    $ins = mysqli_prepare($db, "INSERT INTO banner_reach (banner_name, banner_filename, clicks) VALUES (?, ?, ?)");
    mysqli_stmt_bind_param($ins, "ssi", $name, $filename, $clicks);
    if (!mysqli_stmt_execute($ins)) {
        error_log("banner_reach insert failed: " . mysqli_stmt_error($ins));
    }
    mysqli_stmt_close($ins);

    // Only increment if clicks = 1
    if ($clicks == 1) {
        $stmt = mysqli_prepare($db, "UPDATE banner SET click_count = click_count + 1 WHERE banner_name = ?");
        mysqli_stmt_bind_param($stmt, "s", $name);

        if (mysqli_stmt_execute($stmt)) {
            $affected_rows = mysqli_stmt_affected_rows($stmt);
            error_log("Update successful - rows affected: {$affected_rows}, banner name: {$name}");
        } else {
            error_log("Update failed: " . mysqli_stmt_error($stmt));
        }
        mysqli_stmt_close($stmt);
    }

    exit('OK');
}


if (isset($_POST['contribute'])) {
    // echo json_decode($_POST,true);

    $data = json_decode($_POST['contribute'], true);
    // print_r($data);

    $ops = ($data['formdata']);




    $image = new \nadar\quill\listener\Image;
    $image->wrapper = "<img  src='cid:$id' class='my-image' />";
    $lexer->registerListener($image);
    // override the default listener behavior for image color:
    $lexer = new \nadar\quill\Lexer($ops);

    $html = $lexer->render();
    // print_r($html);

    preg_match_all('@src="([^"]+)"@', $html, $match);
    // print_r(array_filter($match));
    $src = array_pop($match);
    // print_r($src[0]);
    $i = 1;

    // foreach ($src as $as) {
    //     print_r(str_replace("data:image/jpeg;base64,", "", $as));

    // }

    $errors2 = array();
    $title = "Article Contribution";
    $mail = new PHPMailer(true);
    try {

        $mail->isSMTP();
        $mail->Host       = '127.0.0.1'; // not "localhost"
        $mail->Port       = 1025;
        $mail->SMTPAuth   = false;       // no username/password
        $mail->Username   = '';
        $mail->Password   = '';
        $mail->SMTPSecure = false;       // IMPORTANT: no SSL/TLS
        $mail->SMTPAutoTLS = false;      // don't upgrade to TLS

        $mail->isHTML(true); //Set email format to HTML
        $mail->Subject = $title;

        $mail->Body = $html . "<br>";
        $mail->AltBody = $title;
        print_r($bodytest);
        $mail->send();

        $mail->clearAddresses();
        $mail->clearAttachments();
        return '1';
    } catch (Exception $e) {
        return "Message could not be sent. Mailer Error: {$mail->ErrorInfo}";
    }
}
if (isset($_POST['advertise'])) {
    $email   = $_POST['email']   ?? '';
    $name    = $_POST['name']    ?? '';
    $company = $_POST['company'] ?? '';
    $phone   = $_POST['phone']   ?? '';
    $subject = $_POST['subject'] ?? '';
    $message = $_POST['message'] ?? '';

    $toEmail   = 'enquiry@bluedale.com.my';
    $fromName  = 'Advertise With Us - ' . $company;

    $htmlContent =
        '<h2>' . htmlspecialchars($subject) . '</h2>' .
        '<p><b>Name:</b> '    . htmlspecialchars($name)    . '</p>' .
        '<p><b>Email:</b> '   . htmlspecialchars($email)   . '</p>' .
        '<p><b>Company:</b> ' . htmlspecialchars($company) . '</p>' .
        '<p><b>Phone:</b> '   . htmlspecialchars($phone)   . '</p>' .
        '<p><b>Message:</b><br/>' . nl2br(htmlspecialchars($message)) . '</p>';

    $mail = mailer_from_config();
    $mail->addAddress($toEmail);
    $mail->Subject = $fromName;
    $mail->isHTML(true);
    $mail->Body    = $htmlContent;
    $mail->AltBody = strip_tags($htmlContent);
    $mail->send();

    header('Location: advertisewithus.php');
    exit;
}
