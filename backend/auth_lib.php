<?php
// KL Buddy (Sign in with Google) shared helpers.
// Included by nav.php / kl-buddy.php (page render) and by the auth/*.php endpoints.
// Expects admin/functions.php to be loaded first ($db, session_start()).

require_once __DIR__ . '/countries.php';

const KLB_SESSION_KEY     = 'klb_member_id';
const KLB_CSRF_KEY        = 'klb_csrf';
const KLB_MAX_AUTO_PROMPT = 2;          // Modal B auto-shows on first login and once more after one skip
const KLB_JWKS_URL        = 'https://www.googleapis.com/oauth2/v3/certs';
const KLB_JWKS_TTL        = 21600;      // 6 hours
const KLB_JWKS_MIN_REFRESH = 300;       // force-refresh (unknown kid) at most every 5 minutes
const KLB_GOOGLE_ISSUERS  = ['accounts.google.com', 'https://accounts.google.com'];

// ------------------------------------------------------------------
// Config
// ------------------------------------------------------------------

// GOOGLE_CLIENT_ID from the environment / root .env.
// Root pages load only the root vendor (no Dotenv), so fall back to reading .env directly.
function klb_client_id(): string
{
    static $id = null;
    if ($id !== null) return $id;

    $id = '';
    if (function_exists('envv')) {
        $id = (string)envv('GOOGLE_CLIENT_ID', '');
    }
    if ($id === '') {
        $file = dirname(__DIR__) . '/.env';
        if (is_readable($file)) {
            foreach (file($file, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
                if (preg_match('/^\s*GOOGLE_CLIENT_ID\s*=\s*(.*)$/', $line, $m)) {
                    $id = trim(trim($m[1]), "\"'");
                    break;
                }
            }
        }
    }
    return $id;
}

// ------------------------------------------------------------------
// Session / CSRF
// ------------------------------------------------------------------

function klb_csrf_token(): string
{
    if (session_status() !== PHP_SESSION_ACTIVE) {
        session_start();
    }
    if (empty($_SESSION[KLB_CSRF_KEY])) {
        $_SESSION[KLB_CSRF_KEY] = bin2hex(random_bytes(32));
    }
    return $_SESSION[KLB_CSRF_KEY];
}

function klb_json(array $data, int $code = 200): void
{
    while (ob_get_level()) ob_end_clean();
    http_response_code($code);
    header('Content-Type: application/json; charset=UTF-8');
    header('Cache-Control: no-store');
    echo json_encode($data);
    exit;
}

// POST only, same-origin, valid session CSRF token (X-CSRF-Token header or "csrf" field).
function klb_guard_post(): void
{
    if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
        klb_json(['ok' => false, 'error' => 'Method not allowed.'], 405);
    }

    $origin = $_SERVER['HTTP_ORIGIN'] ?? '';
    if ($origin !== '') {
        $originHost = parse_url($origin, PHP_URL_HOST);
        $originPort = parse_url($origin, PHP_URL_PORT);
        if ($originPort) $originHost .= ':' . $originPort;
        if (strcasecmp((string)$originHost, (string)($_SERVER['HTTP_HOST'] ?? '')) !== 0) {
            klb_json(['ok' => false, 'error' => 'Invalid request origin.'], 403);
        }
    }

    $sent = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? ($_POST['csrf'] ?? '');
    $real = $_SESSION[KLB_CSRF_KEY] ?? '';
    if (!is_string($sent) || $real === '' || !hash_equals($real, $sent)) {
        klb_json(['ok' => false, 'error' => 'Your session has expired. Please reload the page and try again.'], 403);
    }
}

// ------------------------------------------------------------------
// Members
// ------------------------------------------------------------------

function klb_current_member($db): ?array
{
    static $cache = false;
    if ($cache !== false) return $cache;
    $cache = null;

    $id = (int)($_SESSION[KLB_SESSION_KEY] ?? 0);
    if ($id <= 0 || !$db) return null;

    $stmt = mysqli_prepare($db, "SELECT * FROM members WHERE id = ? LIMIT 1");
    if (!$stmt) return null;   // migration not run yet
    mysqli_stmt_bind_param($stmt, 'i', $id);
    mysqli_stmt_execute($stmt);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt));
    mysqli_stmt_close($stmt);

    if (!$row) {
        unset($_SESSION[KLB_SESSION_KEY]);
        return null;
    }
    $cache = $row;
    return $row;
}

// ------------------------------------------------------------------
// "New announcements" indicator for the KL Buddy nav tab
// Needs members.last_seen_news_at (db_migration_members_last_seen_news.sql).
// ------------------------------------------------------------------

// Called by buddy.php: the member has now seen all announcements.
function klb_mark_news_seen($db, array $m): void
{
    $GLOBALS['klb_news_seen_now'] = true;   // hide the dot on this very page load
    if (!$db || !array_key_exists('last_seen_news_at', $m)) return;   // migration not run yet
    try {
        $stmt = mysqli_prepare($db, "UPDATE members SET last_seen_news_at = NOW() WHERE id = ?");
        if (!$stmt) return;
        $id = (int)$m['id'];
        mysqli_stmt_bind_param($stmt, 'i', $id);
        mysqli_stmt_execute($stmt);
        mysqli_stmt_close($stmt);
    } catch (Throwable $e) { /* never break the page over the indicator */ }
}

// True when there is news (publish_date up to today) newer than the member's last visit to buddy.php.
// publish_date is a DATE, so news dated the same day as the last visit does not count.
function klb_has_unseen_news($db, ?array $m): bool
{
    if (!$m || !$db || !empty($GLOBALS['klb_news_seen_now'])) return false;
    if (!array_key_exists('last_seen_news_at', $m)) return false;   // migration not run yet

    static $latest = false;   // one query per request
    if ($latest === false) {
        $latest = null;
        try {
            $res = mysqli_query($db, "SELECT MAX(publish_date) FROM news WHERE publish_date <= CURDATE()");
            if ($res) $latest = mysqli_fetch_row($res)[0] ?? null;
        } catch (Throwable $e) { /* ignore */ }
    }
    if ($latest === null) return false;

    $seen = (string)($m['last_seen_news_at'] ?? '');
    if ($seen === '') return true;   // never opened buddy.php
    return (string)$latest > substr($seen, 0, 10);   // 'Y-m-d' strings compare correctly
}

function klb_first_name(string $name, string $email = ''): string
{
    $name = trim($name);
    if ($name === '') return $email !== '' ? strstr($email, '@', true) : 'there';
    return preg_split('/\s+/u', $name)[0];
}

function klb_initials(string $name, string $email = ''): string
{
    $parts = preg_split('/\s+/u', trim($name), -1, PREG_SPLIT_NO_EMPTY);
    if (!$parts) return mb_strtoupper(mb_substr($email ?: '?', 0, 1));
    $ini = mb_substr($parts[0], 0, 1);
    if (count($parts) > 1) $ini .= mb_substr(end($parts), 0, 1);
    return mb_strtoupper($ini);
}

// Newsletter subscriber row for an email (null when not subscribed / table missing).
function klb_emailsub_row($db, string $email): ?array
{
    $hasStatus = function_exists('followup_ready') && followup_ready($db);
    $cols = 'emailsub_id, emailsub_consent' . ($hasStatus ? ', emailsub_status' : '');
    $stmt = mysqli_prepare($db, "SELECT $cols FROM emailsub WHERE emailsub_email = ? LIMIT 1");
    if (!$stmt) return null;
    mysqli_stmt_bind_param($stmt, 's', $email);
    mysqli_stmt_execute($stmt);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt));
    mysqli_stmt_close($stmt);
    return $row ?: null;
}

function klb_emailsub_has_consent(?array $row): bool
{
    if (!$row || (int)$row['emailsub_consent'] !== 1) return false;
    return !isset($row['emailsub_status']) || $row['emailsub_status'] === 'active';
}

// Data passed to the browser (never includes google_sub).
function klb_member_public(array $m, $db): array
{
    $name = (string)$m['display_name'];
    $email = (string)$m['email'];
    $newsletter = (int)$m['newsletter_opt_in'] === 1;
    if (!$newsletter && !(int)$m['profile_completed']) {
        // Pre-tick "Send me monthly KL updates" when this email already subscribed with consent.
        $newsletter = klb_emailsub_has_consent(klb_emailsub_row($db, $email));
    }
    return [
        'display_name'      => $name,
        'first_name'        => klb_first_name($name, $email),
        'initials'          => klb_initials($name, $email),
        'email'             => $email,
        'picture'           => (string)($m['picture_url'] ?? ''),
        'profile_completed' => (int)$m['profile_completed'] === 1,
        'age_group'         => $m['age_group'],
        'country'           => $m['country'],
        'state'             => $m['state'],
        'interests'         => $m['interests'] ? explode(',', $m['interests']) : [],
        'newsletter_opt_in' => $newsletter,
        'has_new_news'      => klb_has_unseen_news($db, $m),
    ];
}

// Official multi-colour Google "G" logo (inline SVG, per Google sign-in branding guidelines).
function klb_google_g_svg(): string
{
    return '<svg class="klb-g" viewBox="0 0 48 48" width="18" height="18" aria-hidden="true"><path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/><path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/><path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/><path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/></svg>';
}

// Sign the member out of KL Buddy only (Book Shop basket, admin login etc. stay).
function klb_end_member_session(): void
{
    unset($_SESSION[KLB_SESSION_KEY]);
    session_regenerate_id(true);
    $_SESSION[KLB_CSRF_KEY] = bin2hex(random_bytes(32));
}

// One-time message shown as a toast on the next page load.
function klb_flash_set(string $msg): void
{
    $_SESSION['klb_flash'] = $msg;
}

function klb_flash_take(): string
{
    $msg = (string)($_SESSION['klb_flash'] ?? '');
    unset($_SESSION['klb_flash']);
    return $msg;
}

// ------------------------------------------------------------------
// Profile form (shared by complete-profile.php and update-profile.php)
// ------------------------------------------------------------------

// Returns [$data, $errors]. $errors is field => message (empty when valid).
function klb_validate_profile(array $post): array
{
    $errors = [];

    $display_name = trim(preg_replace('/\s+/u', ' ', (string)($post['display_name'] ?? '')));
    $display_name = mb_substr(strip_tags($display_name), 0, 100);
    if ($display_name === '') {
        $errors['display_name'] = 'Please enter a display name';
    }

    $age_group = (string)($post['age_group'] ?? '');
    if (!array_key_exists($age_group, KLB_AGE_GROUPS)) {
        $errors['age_group'] = 'Please choose your age group';
    }

    $country = (string)($post['country'] ?? '');
    if (!in_array($country, KLB_COUNTRIES, true)) {
        $errors['country'] = 'Please select your country';
    }

    $state = null;
    if ($country === 'Malaysia') {
        $s = (string)($post['state'] ?? '');
        if ($s !== '') {
            if (!in_array($s, KLB_MY_STATES, true)) {
                $errors['state'] = 'Please select a valid state';
            } else {
                $state = $s;
            }
        }
    }

    $interests = array_values(array_intersect(array_keys(KLB_INTERESTS), (array)($post['interests'] ?? [])));

    return [[
        'display_name' => $display_name,
        'age_group'    => $age_group,
        'country'      => $country,
        'state'        => $state,
        'interests'    => $interests ? implode(',', $interests) : null,
        // null = field not in the form (Modal B hides it): leave the newsletter untouched.
        'newsletter'   => array_key_exists('newsletter', $post) ? (!empty($post['newsletter']) ? 1 : 0) : null,
    ], $errors];
}

// True when an active, consenting subscriber has no monthly schedule (e.g. subscribed before follow-ups existed).
function klb_followup_missing($db, int $emailsubId): bool
{
    $stmt = mysqli_prepare($db, "SELECT followup_next FROM emailsub WHERE emailsub_id = ?");
    mysqli_stmt_bind_param($stmt, 'i', $emailsubId);
    mysqli_stmt_execute($stmt);
    $r = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt));
    mysqli_stmt_close($stmt);
    return $r && $r['followup_next'] === null;
}

// Apply "Send me monthly KL updates" to the newsletter (emailsub). Returns the linked emailsub_id (or null).
//  ticked   -> subscribe with consent / restart monthly follow-ups (same as re-subscribing in admin/sub_handler.php)
//  unticked -> stop monthly emails for a consenting subscriber (same as unsubscribe.php)
function klb_sync_newsletter($db, array $member, int $optIn, string $country): ?int
{
    $email = (string)$member['email'];
    $emailsub_id = $member['emailsub_id'] !== null ? (int)$member['emailsub_id'] : null;
    $fu_ready = function_exists('followup_ready') && followup_ready($db);
    $today = date('Y-m-d');
    $row = klb_emailsub_row($db, $email);

    if ($optIn === 1) {
        if ($row) {
            $emailsub_id = (int)$row['emailsub_id'];
            if (!klb_emailsub_has_consent($row) || ($fu_ready && klb_followup_missing($db, $emailsub_id))) {
                $stmt = mysqli_prepare($db, "UPDATE emailsub SET emailsub_consent = 1 WHERE emailsub_id = ?");
                mysqli_stmt_bind_param($stmt, 'i', $emailsub_id);
                mysqli_stmt_execute($stmt);
                mysqli_stmt_close($stmt);
                followup_ensure_token($db, $emailsub_id);
                followup_start($db, $emailsub_id, $today);
            }
        } else {
            if ($fu_ready) {
                $source = 'website';
                $stmt = mysqli_prepare($db, "INSERT IGNORE INTO emailsub (emailsub_email, emailsub_country, emailsub_consent, emailsub_source, emailsub_date) VALUES (?, ?, 1, ?, NOW())");
                if ($stmt) mysqli_stmt_bind_param($stmt, 'sss', $email, $country, $source);
            } else {
                $stmt = mysqli_prepare($db, "INSERT IGNORE INTO emailsub (emailsub_email, emailsub_country, emailsub_consent, emailsub_date) VALUES (?, ?, 1, NOW())");
                if ($stmt) mysqli_stmt_bind_param($stmt, 'ss', $email, $country);
            }
            if ($stmt && mysqli_stmt_execute($stmt) && mysqli_stmt_insert_id($stmt)) {
                $emailsub_id = (int)mysqli_stmt_insert_id($stmt);
                followup_ensure_token($db, $emailsub_id);
                followup_start($db, $emailsub_id, $today);
            }
            if ($stmt) mysqli_stmt_close($stmt);
        }
    } elseif ($row && klb_emailsub_has_consent($row)) {
        $emailsub_id = (int)$row['emailsub_id'];
        if ($fu_ready) {
            $stmt = mysqli_prepare($db, "UPDATE emailsub SET emailsub_status = 'unsubscribed', unsubscribed_at = NOW(), followup_next = NULL WHERE emailsub_id = ? AND emailsub_status <> 'unsubscribed'");
        } else {
            $stmt = mysqli_prepare($db, "UPDATE emailsub SET emailsub_consent = 0 WHERE emailsub_id = ?");
        }
        mysqli_stmt_bind_param($stmt, 'i', $emailsub_id);
        mysqli_stmt_execute($stmt);
        mysqli_stmt_close($stmt);
    } elseif ($row) {
        $emailsub_id = (int)$row['emailsub_id'];
    }

    return $emailsub_id;
}

// Validate + newsletter sync + save (marks the profile completed). Ends the request with JSON.
function klb_handle_profile_post($db, array $member): void
{
    [$data, $errors] = klb_validate_profile($_POST);
    if ($errors) {
        klb_json(['ok' => false, 'errors' => $errors, 'error' => 'Please check the highlighted fields.'], 422);
    }

    $id = (int)$member['id'];
    if ($data['newsletter'] === null) {
        // Newsletter field not sent: keep newsletter_opt_in, emailsub_id and emailsub exactly as they are.
        $data['newsletter'] = (int)$member['newsletter_opt_in'];
        $emailsub_id = $member['emailsub_id'] !== null ? (int)$member['emailsub_id'] : null;
    } else {
        $emailsub_id = klb_sync_newsletter($db, $member, $data['newsletter'], $data['country']);
    }

    $stmt = mysqli_prepare($db, "
        UPDATE members
           SET display_name = ?, age_group = ?, country = ?, state = ?, interests = ?,
               newsletter_opt_in = ?, emailsub_id = ?, profile_completed = 1
         WHERE id = ?");
    mysqli_stmt_bind_param($stmt, 'sssssiii', $data['display_name'], $data['age_group'], $data['country'],
        $data['state'], $data['interests'], $data['newsletter'], $emailsub_id, $id);
    if (!mysqli_stmt_execute($stmt)) {
        klb_log('profile update failed: ' . mysqli_stmt_error($stmt));
        klb_json(['ok' => false, 'error' => 'We could not save your details. Please try again.'], 500);
    }
    mysqli_stmt_close($stmt);

    $member = array_merge($member, [
        'display_name'      => $data['display_name'],
        'age_group'         => $data['age_group'],
        'country'           => $data['country'],
        'state'             => $data['state'],
        'interests'         => $data['interests'],
        'newsletter_opt_in' => $data['newsletter'],
        'emailsub_id'       => $emailsub_id,
        'profile_completed' => 1,
    ]);

    klb_json(['ok' => true, 'member' => klb_member_public($member, $db)]);
}

// ------------------------------------------------------------------
// Google ID token verification (firebase/php-jwt + Google JWKS)
// ------------------------------------------------------------------

function klb_jwt_available(): bool
{
    if (!class_exists('Firebase\\JWT\\JWT')) {
        $autoload = dirname(__DIR__) . '/admin/vendor/autoload.php';
        if (is_file($autoload)) require_once $autoload;
    }
    return class_exists('Firebase\\JWT\\JWT') && class_exists('Firebase\\JWT\\JWK');
}

function klb_http_get(string $url): ?string
{
    if (function_exists('curl_init')) {
        $ch = curl_init($url);
        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT        => 6,
            CURLOPT_CONNECTTIMEOUT => 4,
            CURLOPT_SSL_VERIFYPEER => true,
            CURLOPT_SSL_VERIFYHOST => 2,
        ]);
        $body  = curl_exec($ch);
        $code  = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $errno = curl_errno($ch);
        $err   = curl_error($ch);
        curl_close($ch);
        if ($body === false || $code !== 200) {
            // errno 60 / 77 = CA bundle problem: set curl.cainfo + openssl.cafile in php.ini.
            klb_log("cert fetch failed: url=$url http=$code curl_errno=$errno curl_error=" . ($err ?: '-')
                . ' curl.cainfo=' . (ini_get('curl.cainfo') ?: '(not set)'));
            return null;
        }
        return $body;
    }
    $ctx = stream_context_create(['http' => ['timeout' => 6]]);
    $body = @file_get_contents($url, false, $ctx);
    if ($body === false) {
        $e = error_get_last();
        klb_log("cert fetch failed (no curl): url=$url error=" . ($e['message'] ?? '-')
            . ' openssl.cafile=' . (ini_get('openssl.cafile') ?: '(not set)'));
        return null;
    }
    return $body;
}

// Server-side diagnostics only; never sent to the browser.
// Goes to PHP's error log (XAMPP: D:\xampp\apache\logs\error.log). Search for "KLB:".
function klb_log(string $msg): void
{
    error_log('KLB: ' . $msg);
}

function klb_jwks_cache_file(): string
{
    $dir = dirname(__DIR__) . '/cache';
    if (!is_dir($dir) || !is_writable($dir)) $dir = sys_get_temp_dir();
    return rtrim($dir, '/\\') . '/klb_google_jwks.json';
}

// Google's signing keys, cached on disk. $force refreshes (rate-limited) for key rotation.
function klb_google_jwks(bool $force = false): ?array
{
    $file = klb_jwks_cache_file();
    $cached = null;
    $age = PHP_INT_MAX;
    if (is_readable($file)) {
        $cached = json_decode((string)file_get_contents($file), true);
        $age = time() - (int)filemtime($file);
    }

    $fresh = is_array($cached) && !empty($cached['keys']) && $age < KLB_JWKS_TTL;
    if ($fresh && (!$force || $age < KLB_JWKS_MIN_REFRESH)) {
        return $cached;
    }

    $body = klb_http_get(KLB_JWKS_URL);
    $jwks = $body ? json_decode($body, true) : null;
    if (is_array($jwks) && !empty($jwks['keys'])) {
        if (@file_put_contents($file, $body, LOCK_EX) === false) {
            klb_log("could not write cert cache $file (keys will be re-fetched each time)");
        }
        return $jwks;
    }
    if ($body) klb_log('cert fetch returned unexpected body: ' . substr($body, 0, 200));
    if (is_array($cached) && !empty($cached['keys'])) {
        klb_log('using stale cached certs from ' . $file);
        return $cached;
    }
    return null;
}

// Returns the verified claims, or throws RuntimeException with a log-safe reason.
function klb_verify_google_id_token(string $idToken): array
{
    $clientId = klb_client_id();
    if ($clientId === '') {
        throw new RuntimeException('config: GOOGLE_CLIENT_ID is empty (check GOOGLE_CLIENT_ID= in ' . dirname(__DIR__) . DIRECTORY_SEPARATOR . '.env)');
    }
    if (!klb_jwt_available()) {
        throw new RuntimeException('config: firebase/php-jwt not found (expected ' . dirname(__DIR__) . '/admin/vendor/firebase/php-jwt; run: composer require firebase/php-jwt:^6.10 --working-dir=admin)');
    }

    $parts = explode('.', $idToken);
    if (count($parts) !== 3) throw new RuntimeException('token: malformed (' . count($parts) . ' parts)');

    $header = json_decode(\Firebase\JWT\JWT::urlsafeB64Decode($parts[0]), true);
    if (!is_array($header) || ($header['alg'] ?? '') !== 'RS256' || empty($header['kid'])) {
        throw new RuntimeException('token: unexpected header alg=' . ($header['alg'] ?? '-') . ' kid=' . ($header['kid'] ?? '-'));
    }
    $kid = (string)$header['kid'];

    $jwks = klb_google_jwks();
    $kids = function ($set) {
        return array_map(function ($k) { return (string)($k['kid'] ?? ''); }, $set['keys'] ?? []);
    };
    if (!$jwks || !in_array($kid, $kids($jwks), true)) $jwks = klb_google_jwks(true);
    if (!$jwks) {
        throw new RuntimeException('certs: could not load Google certs (see the "cert fetch failed" line above)');
    }
    if (!in_array($kid, $kids($jwks), true)) {
        throw new RuntimeException("certs: kid not found: token kid=$kid, known kids=" . implode(',', $kids($jwks)));
    }

    // RSA / RS256 keys only.
    $jwks['keys'] = array_values(array_filter($jwks['keys'], function ($k) {
        return ($k['kty'] ?? '') === 'RSA' && (($k['alg'] ?? 'RS256') === 'RS256') && !empty($k['kid']);
    }));

    // Allow 60 s clock skew between this server and Google (exp / nbf / iat).
    \Firebase\JWT\JWT::$leeway = 60;
    $keys = \Firebase\JWT\JWK::parseKeySet($jwks, 'RS256');

    $raw = json_decode(\Firebase\JWT\JWT::urlsafeB64Decode($parts[1]), true) ?: [];
    $timeInfo = sprintf(' (server time=%s, iat=%s, exp=%s, leeway=60s)',
        date('c'),
        isset($raw['iat']) ? date('c', (int)$raw['iat']) : '-',
        isset($raw['exp']) ? date('c', (int)$raw['exp']) : '-');

    try {
        $claims = (array)\Firebase\JWT\JWT::decode($idToken, $keys);   // signature, exp, nbf, iat
    } catch (\Firebase\JWT\ExpiredException $e) {
        throw new RuntimeException('jwt: expired: ' . $e->getMessage() . $timeInfo);
    } catch (\Firebase\JWT\BeforeValidException $e) {
        throw new RuntimeException('jwt: not yet valid (check the server clock): ' . $e->getMessage() . $timeInfo);
    } catch (\Firebase\JWT\SignatureInvalidException $e) {
        throw new RuntimeException('jwt: signature invalid: ' . $e->getMessage());
    } catch (Throwable $e) {
        throw new RuntimeException('jwt: ' . get_class($e) . ': ' . $e->getMessage());
    }

    $aud = $claims['aud'] ?? null;
    $audOk = is_array($aud) ? in_array($clientId, $aud, true) : ($aud === $clientId);
    if (!$audOk) {
        throw new RuntimeException('aud mismatch: expected=' . $clientId . ' actual=' . (is_array($aud) ? implode(',', $aud) : (string)$aud));
    }
    if (!in_array($claims['iss'] ?? '', KLB_GOOGLE_ISSUERS, true)) {
        throw new RuntimeException('iss mismatch: actual=' . ($claims['iss'] ?? '-') . ' expected one of ' . implode(', ', KLB_GOOGLE_ISSUERS));
    }
    if (empty($claims['exp']) || (int)$claims['exp'] < time() - 60) throw new RuntimeException('jwt: expired' . $timeInfo);
    $verified = $claims['email_verified'] ?? false;
    if ($verified !== true && $verified !== 'true') {
        throw new RuntimeException('email_verified is ' . var_export($verified, true) . ' for ' . ($claims['email'] ?? '-'));
    }
    if (empty($claims['sub']) || empty($claims['email'])) throw new RuntimeException('token: missing sub/email claim');

    return $claims;
}
