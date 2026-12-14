<?php
// ---------------------------------------------------------------------------
// App API actions for the KLTG mobile app.
//
// These handlers exist in the app repo but not on the live server, which is why
// the app's home screen, Highlights, About/Contact and Travel Buddy come back
// empty. They live in their own include so that admin/functions.php — which is
// shared with the website's admin panel — only needs a single new line:
//
//     include 'pagefunctions/app-api.php';
//
// Add that alongside the other pagefunctions includes, anywhere AFTER the
// database connection is established ($db). Nothing else in functions.php
// changes.
//
// Requires (see backend/app_tables.sql): siteinfo, home_highlights,
// home_recommendations, highlights_transport, highlights_traveltips,
// travel_buddy_qa, medical_tourism_ps.
// ---------------------------------------------------------------------------

// Read via the envv() helper already defined in functions.php. Set these in the
// server .env — never commit real values.
$gemini_api_key         = envv('GEMINI_API_KEY', '');          // appTravelBuddyAI
$onesignal_app_id       = envv('ONESIGNAL_APP_ID', '');        // send_push_notification
$onesignal_rest_api_key = envv('ONESIGNAL_REST_API_KEY', '');
$push_admin_secret      = envv('PUSH_ADMIN_SECRET', '');


// --- Medical Tourism: Plastic Surgery -------------------------------------
// The app requests this (lib/medicaltourism.dart) but the live server has no
// handler for it, so the 5th tab is empty today.
if (isset($_POST['appMedicalT_ps'])) {
    $myArray = array();
    $query = "SELECT medical_tourism_ps_title as title,medical_tourism_ps_location as location , medical_tourism_ps_image as image , medical_tourism_ps_content as content , medical_tourism_ps_locationurl as locationurl , medical_tourism_ps_hours as hours , medical_tourism_ps_hours as hours FROM medical_tourism_ps ORDER BY medical_tourism_ps_order DESC ";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {

            $myArray[] = [
                'title' => urldecode($row['title']),
                'content' => urldecode($row['content']),
                'image' => 'https://www.kltheguide.com.my/' . 'assets/img/medical_tourism/ps/' . urldecode($row['image']),
                'location' => urldecode($row['location']),
                'locationurl' => urldecode($row['locationurl']),
                'hours' => urldecode($row['hours']),
                'phone' => urldecode($row['phone']),
            ];
        }
    }
    echo json_encode($myArray);
}


// --- Push notifications (guarded by PUSH_ADMIN_SECRET) ---------------------
function sendOneSignalNotification($onesignal_app_id, $onesignal_rest_api_key, $title, $message)
{
    $payload = [
        'app_id' => $onesignal_app_id,
        'included_segments' => ['Subscribed Users'],
        'headings' => ['en' => $title],
        'contents' => ['en' => $message],
    ];

    $ch = curl_init('https://onesignal.com/api/v1/notifications');
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, [
        'Content-Type: application/json; charset=utf-8',
        'Authorization: Basic ' . $onesignal_rest_api_key,
    ]);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($payload));
    curl_setopt($ch, CURLOPT_TIMEOUT, 15);
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);

    if ($response === false || $httpCode >= 300) {
        error_log('sendOneSignalNotification failed [' . $httpCode . '] ' . $curlError . ' ' . $response);
        return ['error' => 'OneSignal request failed'];
    }

    return json_decode($response, true);
}

if (isset($_POST['send_push_notification'])) {
    if (!$push_admin_secret || !hash_equals($push_admin_secret, (string)($_POST['admin_secret'] ?? ''))) {
        http_response_code(403);
        echo json_encode(['error' => 'Forbidden']);
        exit;
    }

    $title = urldecode($_POST['title'] ?? 'KL The Guide');
    $message = urldecode($_POST['message'] ?? '');

    if ($message === '') {
        http_response_code(400);
        echo json_encode(['error' => 'message is required']);
        exit;
    }

    $result = sendOneSignalNotification($onesignal_app_id, $onesignal_rest_api_key, $title, $message);
    echo json_encode($result);
}


// --- New app content actions ----------------------------------------------
if (isset($_POST['appSiteInfo'])) {
    $myArray = [];
    $query = "SELECT settingname, value FROM siteinfo";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[$row['settingname']] = $row['value'];
        }
    } else {
        error_log('appSiteInfo query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


if (isset($_POST['appHomeHighlights'])) {
    $myArray = [];
    $query = "SELECT contentkey, image FROM home_highlights";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[$row['contentkey']] = $row['image'];
        }
    } else {
        error_log('appHomeHighlights query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


if (isset($_POST['appHomeRecommendations'])) {
    $myArray = [];
    $query = "SELECT contentkey, image FROM home_recommendations";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[$row['contentkey']] = $row['image'];
        }
    } else {
        error_log('appHomeRecommendations query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


if (isset($_POST['appHighlightsTransport'])) {
    $myArray = [];
    $query = "SELECT contentkey, image FROM highlights_transport";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[$row['contentkey']] = $row['image'];
        }
    } else {
        error_log('appHighlightsTransport query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


if (isset($_POST['appHighlightsTravelTips'])) {
    $myArray = [];
    $query = "SELECT contentkey, image, link FROM highlights_traveltips";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[$row['contentkey']] = [
                'image' => $row['image'],
                'link' => $row['link'],
            ];
        }
    } else {
        error_log('appHighlightsTravelTips query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


if (isset($_POST['appTravelBuddyQA'])) {
    $myArray = [];
    $query = "SELECT patterns, answer, quick FROM travel_buddy_qa ORDER BY id ASC";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[] = [
                'patterns' => json_decode($row['patterns'], true),
                'answer' => $row['answer'],
                'quick' => json_decode($row['quick'], true),
            ];
        }
    } else {
        error_log('appTravelBuddyQA query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


// Real conversational AI for Travel Buddy, backed by the Gemini API and
// grounded in the same travel_buddy_qa content used by the keyword-matching
// fallback (lib/services/travel_buddy.dart) so facts stay consistent between
// the two, and admins editing the DB updates both.
if (isset($_POST['appTravelBuddyAI'])) {
    $userMessage = isset($_POST['message']) ? trim(substr($_POST['message'], 0, 2000)) : '';

    if ($userMessage === '') {
        http_response_code(400);
        echo json_encode(['error' => 'message is required']);
        exit;
    }

    $history = [];
    if (isset($_POST['history'])) {
        $decodedHistory = json_decode($_POST['history'], true);
        if (is_array($decodedHistory)) {
            $history = array_slice($decodedHistory, -8);
        }
    }

    $context = '';
    $qaResult = mysqli_query($db, "SELECT answer FROM travel_buddy_qa ORDER BY id ASC");
    while ($row = mysqli_fetch_assoc($qaResult)) {
        $context .= "- " . $row['answer'] . "\n\n";
    }

    $systemInstruction = "You are KL Buddy, a friendly, upbeat travel assistant for tourists visiting "
        . "Kuala Lumpur and Malaysia. Use the reference facts below as your source of truth for prices, "
        . "hours, locations, and recommendations — don't invent details that contradict them, but you "
        . "can use general travel knowledge for anything they don't cover. Keep replies conversational, "
        . "warm, and concise (under 120 words), use emojis sparingly like the reference examples, and "
        . "occasionally mention 'KL The Guide' when it naturally fits. Always propose 2-3 short "
        . "quickReplies relevant to your answer.\n\nReference facts:\n\n" . $context;

    $contents = [];
    foreach ($history as $turn) {
        if (!isset($turn['role'], $turn['text'])) continue;
        $contents[] = [
            'role' => $turn['role'] === 'bot' ? 'model' : 'user',
            'parts' => [['text' => (string) $turn['text']]],
        ];
    }
    $contents[] = ['role' => 'user', 'parts' => [['text' => $userMessage]]];

    $payload = [
        'systemInstruction' => ['parts' => [['text' => $systemInstruction]]],
        'contents' => $contents,
        'generationConfig' => [
            'responseMimeType' => 'application/json',
            'responseSchema' => [
                'type' => 'OBJECT',
                'properties' => [
                    'answer' => ['type' => 'STRING'],
                    'quickReplies' => [
                        'type' => 'ARRAY',
                        'items' => ['type' => 'STRING'],
                    ],
                ],
                'required' => ['answer', 'quickReplies'],
            ],
        ],
    ];

    $url = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=' . $gemini_api_key;

    $ch = curl_init($url);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($payload));
    curl_setopt($ch, CURLOPT_TIMEOUT, 20);
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);

    if ($response === false || $httpCode !== 200) {
        error_log('appTravelBuddyAI: Gemini call failed [' . $httpCode . '] ' . $curlError . ' ' . $response);
        http_response_code(502);
        echo json_encode(['error' => 'AI request failed']);
        exit;
    }

    $decoded = json_decode($response, true);
    $text = $decoded['candidates'][0]['content']['parts'][0]['text'] ?? null;

    if ($text === null) {
        error_log('appTravelBuddyAI: malformed Gemini response ' . $response);
        http_response_code(502);
        echo json_encode(['error' => 'AI response malformed']);
        exit;
    }

    $inner = json_decode($text, true);
    if (!is_array($inner) || !isset($inner['answer'])) {
        echo json_encode(['answer' => $text, 'quickReplies' => []]);
        exit;
    }

    echo json_encode($inner);
}

// --- Bookshop checkout  ----------------------------------------
function app_checkout_fail(string $message, int $code = 400): void
{
    http_response_code($code);
    echo json_encode(['success' => false, 'message' => $message]);
    exit;
}

function app_handle_checkout($db): void
{
    header('Content-Type: application/json');

    // $orderEmail = 'enquiry@bluedale.com.my';
    $orderEmail = 'marliantimufpiarlis01@gmail.com';
 
    $siteRoot = dirname(__DIR__, 2);
    $eastRanges = [[87000, 87999], [88000, 91999], [93000, 98999]];

    $customerName     = trim($_POST['name'] ?? '');
    $customerEmail    = trim($_POST['email'] ?? '');
    $customerPhone    = trim($_POST['phone'] ?? '');
    $customerAddress  = trim($_POST['address'] ?? '');
    $customerState    = trim($_POST['state'] ?? '');
    $customerPostcode = trim($_POST['postcode'] ?? '');

    $posted = json_decode($_POST['items'] ?? '[]', true);
    $orderQuantities = [];
    foreach (is_array($posted) ? $posted : [] as $it) {
        $id = (int) ($it['ebook_id'] ?? 0);
        $qty = max(1, (int) ($it['quantity'] ?? 1));
        if ($id > 0) {
            $orderQuantities[$id] = ($orderQuantities[$id] ?? 0) + $qty;
        }
    }
    if (!$orderQuantities) {
        app_checkout_fail('Your basket is empty.');
    }

    if ($customerName === '' || !filter_var($customerEmail, FILTER_VALIDATE_EMAIL)
        || $customerPhone === '' || $customerAddress === '' || $customerState === '') {
        app_checkout_fail('Please complete all customer details.');
    }
    if (!preg_match('/^\d{5}$/', $customerPostcode)) {
        app_checkout_fail('Please enter a valid 5-digit postcode.');
    }
    $isEast = false;
    foreach ($eastRanges as [$min, $max]) {
        if ((int) $customerPostcode >= $min && (int) $customerPostcode <= $max) {
            $isEast = true;
        }
    }
    $regionLabel = $isEast ? 'East Malaysia' : 'Peninsular';

    $receipt = $_FILES['receipt'] ?? null;
    $receiptType = $receipt && is_file($receipt['tmp_name'] ?? '') ? mime_content_type($receipt['tmp_name']) : '';
    $extMap = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'application/pdf' => 'pdf'];
    if (!$receipt || $receipt['error'] !== UPLOAD_ERR_OK || !isset($extMap[$receiptType]) || $receipt['size'] > 5 * 1024 * 1024) {
        app_checkout_fail('Please upload a JPG, PNG, or PDF payment receipt up to 5 MB.');
    }

    $orderBooks = [];
    $stmt = mysqli_prepare($db, "SELECT ebook_id, ebook_name, ebook_category, stock_quantity FROM ebook WHERE ebook_id = ? LIMIT 1");
    foreach ($orderQuantities as $id => $qty) {
        mysqli_stmt_bind_param($stmt, 'i', $id);
        mysqli_stmt_execute($stmt);
        $row = mysqli_stmt_get_result($stmt)->fetch_assoc();
        if (!$row) {
            app_checkout_fail('A book in your basket is no longer available.');
        }
        $available = max(0, (int) $row['stock_quantity']);
        if ($qty > $available) {
            app_checkout_fail($available < 1
                ? $row['ebook_name'] . ' is sold out.'
                : 'Only ' . $available . ' copy/copies of ' . $row['ebook_name'] . ' are available.');
        }
        $orderBooks[$id] = $row;
    }
    mysqli_stmt_close($stmt);

    $orderTotal = 0.0;
    $unitPrices = [];
    foreach ($orderBooks as $id => $b) {
        $other = $b['ebook_category'] === 'OtherBooks';
        $unit = $other ? ($isEast ? 179.90 : 159.90) : ($isEast ? 22.90 : 17.90);
        $unitPrices[$id] = $unit;
        $orderTotal += $unit * $orderQuantities[$id];
    }

    $orderNumber = date('Ymd') . '-' . strtoupper(bin2hex(random_bytes(4)));
    $receiptRelative = 'assets/payment_receipts/' . date('Y/m') . '/' . bin2hex(random_bytes(16)) . '.' . $extMap[$receiptType];
    $receiptAbsolute = $siteRoot . '/' . $receiptRelative;

    mysqli_begin_transaction($db);
    $stockUpdate = mysqli_prepare($db, "UPDATE ebook SET stock_quantity = stock_quantity - ? WHERE ebook_id = ? AND stock_quantity >= ?");
    foreach ($orderQuantities as $id => $qty) {
        mysqli_stmt_bind_param($stockUpdate, 'iii', $qty, $id, $qty);
        mysqli_stmt_execute($stockUpdate);
        if (mysqli_stmt_affected_rows($stockUpdate) !== 1) {
            mysqli_rollback($db);
            app_checkout_fail('Some requested quantities are no longer available. Please review your basket.');
        }
    }
    mysqli_stmt_close($stockUpdate);

    try {
        $dir = dirname($receiptAbsolute);
        if (!is_dir($dir) && !mkdir($dir, 0775, true)) {
            throw new RuntimeException('Could not create the payment receipt directory.');
        }
        if (!move_uploaded_file($receipt['tmp_name'], $receiptAbsolute)) {
            throw new RuntimeException('Could not store the payment receipt.');
        }

        $orderInsert = mysqli_prepare($db, "INSERT INTO bookshop_orders (order_number, customer_name, customer_email, customer_phone, delivery_address, postcode, state, delivery_region, total_amount, receipt_path, order_status, payment_status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Confirmed', 'Receipt Submitted')");
        if (!$orderInsert) {
            throw new RuntimeException('Could not prepare the order record.');
        }
        $totalDecimal = number_format($orderTotal, 2, '.', '');
        mysqli_stmt_bind_param($orderInsert, 'ssssssssds', $orderNumber, $customerName, $customerEmail, $customerPhone, $customerAddress, $customerPostcode, $customerState, $regionLabel, $totalDecimal, $receiptRelative);
        mysqli_stmt_execute($orderInsert);
        $orderId = mysqli_insert_id($db);
        mysqli_stmt_close($orderInsert);

        $itemInsert = mysqli_prepare($db, "INSERT INTO bookshop_order_items (order_id, ebook_id, book_name, book_category, quantity, unit_price, line_total) VALUES (?, ?, ?, ?, ?, ?, ?)");
        if (!$itemInsert) {
            throw new RuntimeException('Could not prepare the order items.');
        }
        $rows = '<table border="1" cellpadding="6" cellspacing="0"><tr><th>Book</th><th>Quantity</th><th>Unit price</th><th>Line total</th></tr>';
        foreach ($orderBooks as $id => $b) {
            $qty = $orderQuantities[$id];
            $unit = number_format($unitPrices[$id], 2, '.', '');
            $line = number_format($unitPrices[$id] * $qty, 2, '.', '');
            mysqli_stmt_bind_param($itemInsert, 'iissidd', $orderId, $id, $b['ebook_name'], $b['ebook_category'], $qty, $unit, $line);
            mysqli_stmt_execute($itemInsert);
            $rows .= '<tr><td>' . htmlspecialchars($b['ebook_name'], ENT_QUOTES, 'UTF-8') . '</td><td>' . $qty
                . '</td><td>RM ' . $unit . ' (' . $regionLabel . ')</td><td>RM ' . $line . '</td></tr>';
        }
        $rows .= '</table>';
        mysqli_stmt_close($itemInsert);
        mysqli_commit($db);
    } catch (Throwable $e) {
        mysqli_rollback($db);
        if (is_file($receiptAbsolute)) {
            unlink($receiptAbsolute);
        }
        error_log('appCheckout order storage failed: ' . $e->getMessage());
        app_checkout_fail('We could not record your order. Please try again or contact us.', 500);
    }

    $notificationSent = false;
    try {
        $esc = function ($v) {
        return htmlspecialchars($v, ENT_QUOTES, 'UTF-8');
};       $html = '<h2>Book payment</h2>' . $rows
            . '<p><strong>Order total:</strong> RM ' . number_format($orderTotal, 2) . '</p>'
            . '<p><strong>Order number:</strong> ' . $esc($orderNumber) . '</p>'
            . '<p><strong>Name:</strong> ' . $esc($customerName) . '<br>'
            . '<strong>Email:</strong> ' . $esc($customerEmail) . '<br>'
            . '<strong>Phone:</strong> ' . $esc($customerPhone) . '<br>'
            . '<strong>Postcode:</strong> ' . $esc($customerPostcode) . '<br>'
            . '<strong>State:</strong> ' . $esc($customerState) . '<br>'
            . '<strong>Delivery address:</strong><br>' . nl2br($esc($customerAddress)) . '</p>';
        $mail = mailer_from_config();
        $mail->addAddress($orderEmail);
        $mail->addReplyTo($customerEmail, $customerName);
        $mail->isHTML(true);
        $mail->Subject = 'Book payment Order Number: ' . $orderNumber;
        $mail->Body = $html;
        $mail->AltBody = strip_tags(str_replace('<br>', "\n", $html));
        $mail->addAttachment($receiptAbsolute, basename($receiptAbsolute));
        $mail->send();
        $notificationSent = true;
    } catch (Throwable $e) {
        error_log('appCheckout notification failed: ' . $e->getMessage());
    }

    echo json_encode([
        'success' => true,
        'message' => 'Order ' . $orderNumber . ' was recorded. '
            . ($notificationSent
                ? 'Your payment receipt was sent successfully.'
                : 'Your order is saved; the email notification could not be sent.'),
    ]);
    exit;
}

if (isset($_POST['appCheckout'])) {
    app_handle_checkout($db);
}


// --- Nearby places ("near me" search) -------------------------------------
// Read-only endpoint. Uses the {table}_mapcoords column ("lat,lng") that the
// place tables already have. Does not touch functions.php or any existing
// endpoint, so the website is unaffected.
//
// POST: appNearbyPlaces=1, lat, lng, category (optional), radius_km (optional,
//       default 5, max 50), limit (optional, default 20, max 50)

if (!function_exists('app_nearby_config')) {
    // table => [category key, image folder]
    // Edit the category keys here to match the app.
    function app_nearby_config(): array
    {
        return [
            'explorekl_hs'        => ['historical', 'assets/img/explorekl/hs/'],
            'explorekl_p'         => ['explore',    'assets/img/explorekl/p/'],
            'explorekl_kl4k'      => ['kids',       'assets/img/explorekl/kl4k/'],
            'explorekl_pwor'      => ['worship',    'assets/img/explorekl/pwor/'],
            'explorekl_nl'        => ['nightlife',  'assets/img/explorekl/nl/'],
            'explorekl_ss'        => ['explore',    'assets/img/explorekl/ss/'],
            'explorekl_wte_sf'    => ['food',       'assets/img/explorekl/wte/sf/'],
            'explorekl_wte_c'     => ['food',       'assets/img/explorekl/wte/c/'],
            'explorekl_wte_r'     => ['food',       'assets/img/explorekl/wte/r/'],
            'place_shop'          => ['shop',       'assets/img/place_to_shop/'],
            'spa'                 => ['spa',        'assets/img/spa/'],
            'medical_tourism_hc'  => ['medical',    'assets/img/medical_tourism/hc/'],
            'medical_tourism_dtl' => ['medical',    'assets/img/medical_tourism/dtl/'],
            'medical_tourism_der' => ['medical',    'assets/img/medical_tourism/der/'],
            'medical_tourism_oph' => ['medical',    'assets/img/medical_tourism/oph/'],
            'medical_tourism_ps'  => ['medical',    'assets/img/medical_tourism/ps/'],
            'accommodation_top'   => ['stay',       'assets/img/accommodation/top/'],
            'accommodation_h'     => ['stay',       'assets/img/accommodation/h/'],
            'accommodation_bh'    => ['stay',       'assets/img/accommodation/bh/'],
            'accommodation_bks'   => ['stay',       'assets/img/accommodation/bks/'],
            'beyondkl_es'         => ['beyond',     'assets/img/beyondkl/es/'],
            'beyondkl_h'          => ['beyond',     'assets/img/beyondkl/h/'],
            'beyondkl_hs'         => ['beyond',     'assets/img/beyondkl/hs/'],
            'beyondkl_w'          => ['beyond',     'assets/img/beyondkl/w/'],
            'beyondkl_i'          => ['beyond',     'assets/img/beyondkl/i/'],
        ];
    }
}

if (!function_exists('app_nearby_parse_coords')) {
    // "3.5719401,101.6950891" -> ['lat' => 3.57.., 'lng' => 101.69..] or null
    function app_nearby_parse_coords($value): ?array
    {
        if ($value === null) return null;
        $v = trim(urldecode((string) $value));
        if (!preg_match('/^(-?\d{1,3}(?:\.\d+)?)\s*,\s*(-?\d{1,3}(?:\.\d+)?)$/', $v, $m)) {
            return null;
        }
        $lat = (float) $m[1];
        $lng = (float) $m[2];
        if ($lat < 0.8 || $lat > 7.5 || $lng < 99.5 || $lng > 119.5) {
            return null; // outside Malaysia
        }
        return ['lat' => $lat, 'lng' => $lng];
    }
}

if (!function_exists('app_nearby_distance_km')) {
    // Haversine distance in km
    function app_nearby_distance_km(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        $r = 6371.0;
        $dLat = deg2rad($lat2 - $lat1);
        $dLng = deg2rad($lng2 - $lng1);
        $a = sin($dLat / 2) ** 2
            + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;
        return $r * 2 * atan2(sqrt($a), sqrt(1 - $a));
    }
}

if (!function_exists('app_nearby_table_columns')) {
    function app_nearby_table_columns(mysqli $db, string $table): array
    {
        $cols = [];
        $res = mysqli_query($db, "SHOW COLUMNS FROM `" . str_replace('`', '``', $table) . "`");
        if (!$res) return $cols;
        while ($r = mysqli_fetch_assoc($res)) {
            $cols[$r['Field']] = true;
        }
        mysqli_free_result($res);
        return $cols;
    }
}

if (!function_exists('app_nearby_text')) {
    function app_nearby_text($v): ?string
    {
        if ($v === null) return null;
        $s = trim(urldecode((string) $v));
        return $s === '' ? null : $s;
    }
}

if (isset($_POST['appNearbyPlaces'])) {
    header('Content-Type: application/json; charset=UTF-8');

    try {
        // --- Validate input ---
        $userLat = filter_var($_POST['lat'] ?? null, FILTER_VALIDATE_FLOAT);
        $userLng = filter_var($_POST['lng'] ?? null, FILTER_VALIDATE_FLOAT);

        if (
            $userLat === false || $userLng === false ||
            $userLat < 0.8 || $userLat > 7.5 ||
            $userLng < 99.5 || $userLng > 119.5
        ) {
            http_response_code(400);
            echo json_encode(['error' => 'Invalid or missing location (must be within Malaysia)']);
            exit;
        }

        $radius = filter_var($_POST['radius_km'] ?? 5, FILTER_VALIDATE_FLOAT);
        if ($radius === false || $radius <= 0) $radius = 5;
        $radius = min($radius, 50);

        $limit = (int) ($_POST['limit'] ?? 20);
        if ($limit < 1) $limit = 20;
        $limit = min($limit, 50);

        $config = app_nearby_config();
        $validCategories = array_values(array_unique(array_column($config, 0)));

        $category = strtolower(trim((string) ($_POST['category'] ?? '')));
        if ($category !== '' && !in_array($category, $validCategories, true)) {
            http_response_code(400);
            echo json_encode([
                'error' => 'Unknown category',
                'valid_categories' => $validCategories,
            ]);
            exit;
        }

        // --- Collect places (SELECT only, table names come from config) ---
        $places = [];
        $skipped = [];
        $fields = ['title', 'location', 'locationurl', 'image', 'mapcoords', 'hours', 'phone', 'website'];

        foreach ($config as $table => [$cat, $folder]) {
            if ($category !== '' && $cat !== $category) continue;

            $cols = app_nearby_table_columns($db, $table);
            $p = $table . '_';

            if (!$cols || !isset($cols[$p . 'mapcoords']) || !isset($cols[$p . 'title'])) {
                $skipped[] = $table;
                continue;
            }

            $select = [];
            foreach ($fields as $f) {
                if (isset($cols[$p . $f])) {
                    $select[] = "`{$p}{$f}` AS `{$f}`";
                }
            }

            $sql = "SELECT " . implode(', ', $select)
                . " FROM `{$table}`"
                . " WHERE `{$p}mapcoords` IS NOT NULL AND `{$p}mapcoords` <> ''";

            $res = mysqli_query($db, $sql);
            if (!$res) {
                error_log("appNearbyPlaces query failed on {$table}: " . mysqli_error($db));
                $skipped[] = $table;
                continue;
            }

            while ($row = mysqli_fetch_assoc($res)) {
                $coords = app_nearby_parse_coords($row['mapcoords'] ?? null);
                if (!$coords) continue;

                $image = app_nearby_text($row['image'] ?? null);

                $places[] = [
                    'title'       => app_nearby_text($row['title'] ?? null) ?? '',
                    'category'    => $cat,
                    'image'       => $image ? 'https://www.kltheguide.com.my/' . $folder . $image : null,
                    'location'    => app_nearby_text($row['location'] ?? null),
                    'locationurl' => app_nearby_text($row['locationurl'] ?? null),
                    'hours'       => app_nearby_text($row['hours'] ?? null),
                    'phone'       => app_nearby_text($row['phone'] ?? null),
                    'website'     => app_nearby_text($row['website'] ?? null),
                    'lat'         => $coords['lat'],
                    'lng'         => $coords['lng'],
                    'distance_km' => app_nearby_distance_km($userLat, $userLng, $coords['lat'], $coords['lng']),
                ];
            }
            mysqli_free_result($res);
        }

        // --- Sort and filter ---
        usort($places, function ($a, $b) {
            return $a['distance_km'] <=> $b['distance_km'];
        });

        $within = array_values(array_filter($places, function ($pl) use ($radius) {
            return $pl['distance_km'] <= $radius;
        }));

        $fallback = false;
        if (!$within && $places) {
            // Nothing inside the radius: return the nearest places instead
            $within = $places;
            $fallback = true;
        }

        $results = array_slice($within, 0, $limit);
        foreach ($results as &$r) {
            $r['distance_km'] = round($r['distance_km'], 1);
        }
        unset($r);

        echo json_encode([
            'fallback'       => $fallback,
            'radius_km'      => $radius,
            'count'          => count($results),
            'results'        => $results,
            'skipped_tables' => $skipped,
        ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    } catch (\Throwable $e) {
        error_log('appNearbyPlaces error: ' . $e->getMessage());
        http_response_code(500);
        echo json_encode(['error' => 'Could not load nearby places']);
    }

    exit;
}

if (isset($_POST['appHomeBanners'])) {
    header('Content-Type: application/json; charset=UTF-8');

    try {
        $baseImageUrl = 'https://www.kltheguide.com.my/assets/img/banner/';
        $siteUrl      = 'https://www.kltheguide.com.my/';

        $res = mysqli_query($db, "SELECT * FROM banner");
        if (!$res) {
            error_log('appHomeBanners query failed: ' . mysqli_error($db));
            echo json_encode([]);
            exit;
        }

        $banners = [];
        while ($row = mysqli_fetch_assoc($res)) {
            $mobile  = trim(urldecode((string) ($row['banner_filename2'] ?? '')));
            $desktop = trim(urldecode((string) ($row['banner_filename'] ?? '')));
            $file    = $mobile !== '' ? $mobile : $desktop;

            if ($file === '') continue;

            $url = trim(urldecode((string) ($row['banner_url'] ?? '')));
            if ($url !== '' && !preg_match('~^https?://~i', $url)) {
                // Relative link on the website, e.g. "ebook.php"
                $url = $siteUrl . ltrim($url, '/');
            }

            $banners[] = [
                'name'     => (string) ($row['banner_name'] ?? ''),
                'filename' => $file,
                'image'    => $baseImageUrl . rawurlencode($file),
                'url'      => $url !== '' ? $url : null,
            ];
        }
        mysqli_free_result($res);

        echo json_encode($banners, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    } catch (\Throwable $e) {
        error_log('appHomeBanners error: ' . $e->getMessage());
        http_response_code(500);
        echo json_encode(['error' => 'Could not load banners']);
    }

    exit;
}

// ===========================================================================
// APP AUTH (KL Buddy members) 
//
// Actions (all POST):
//   appAuthRegister  email, password, display_name, device?
//   appAuthLogin     email, password, device?
//   appAuthGoogle    id_token, device?
//   appAuthMe        (token)
//   appAuthProfile   (token) display_name, age_group, country, state?, interests[]?, newsletter?
//   appAuthLogout    (token)
//
// Token: send as header "Authorization: Bearer <token>"
//        (fallback: POST field "token", for hosts that strip the header).
//
// Reuses auth/auth_lib.php from the website (Google verification, member
// JSON, newsletter link, profile form) so website and app stay consistent.
// Uses tables: members, member_tokens.
// ===========================================================================

const KLA_TOKEN_DAYS = 90;

// Loads the website's KL Buddy helpers only when an auth action is called,
// so normal app/website requests are not affected.
// Path assumes: <site root>/admin/pagefunctions/app-api.php
//               <site root>/auth/auth_lib.php
// Adjust if your folders differ.
function kla_boot(): void
{
    require_once dirname(__DIR__, 2) . '/auth/auth_lib.php';
}

function kla_device(): ?string
{
    $d = trim((string)($_POST['device'] ?? ''));
    return $d === '' ? null : mb_substr($d, 0, 100);
}

// Creates a session token for the member. Only the SHA-256 hash is stored.
function kla_issue_token($db, int $memberId): string
{
    $token  = bin2hex(random_bytes(32));
    $hash   = hash('sha256', $token);
    $device = kla_device();
    $days   = KLA_TOKEN_DAYS;

    $stmt = mysqli_prepare($db, "INSERT INTO member_tokens (member_id, token_hash, device, expires_at)
                                 VALUES (?, ?, ?, DATE_ADD(NOW(), INTERVAL ? DAY))");
    mysqli_stmt_bind_param($stmt, 'issi', $memberId, $hash, $device, $days);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);
    return $token;
}

function kla_request_token(): string
{
    $h = $_SERVER['HTTP_AUTHORIZATION'] ?? ($_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '');
    if (preg_match('/^Bearer\s+([a-f0-9]{64})$/i', trim($h), $m)) return strtolower($m[1]);
    $p = (string)($_POST['token'] ?? '');
    return preg_match('/^[a-f0-9]{64}$/i', $p) ? strtolower($p) : '';
}

// Returns the member row for a valid, unexpired token, or null.
function kla_member_from_token($db): ?array
{
    $token = kla_request_token();
    if ($token === '') return null;
    $hash = hash('sha256', $token);

    $stmt = mysqli_prepare($db, "SELECT m.*, t.id AS token_id
                                   FROM member_tokens t
                                   JOIN members m ON m.id = t.member_id
                                  WHERE t.token_hash = ?
                                    AND (t.expires_at IS NULL OR t.expires_at > NOW())
                                  LIMIT 1");
    mysqli_stmt_bind_param($stmt, 's', $hash);
    mysqli_stmt_execute($stmt);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
    mysqli_stmt_close($stmt);
    if (!$row) return null;

    $tid = (int)$row['token_id'];
    $stmt = mysqli_prepare($db, "UPDATE member_tokens SET last_used_at = NOW() WHERE id = ?");
    mysqli_stmt_bind_param($stmt, 'i', $tid);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);

    unset($row['token_id']);
    return $row;
}

function kla_require_member($db): array
{
    $m = kla_member_from_token($db);
    if (!$m) klb_json(['ok' => false, 'error' => 'Please log in again.'], 401);
    return $m;
}

function kla_member_by_id($db, int $id): ?array
{
    $stmt = mysqli_prepare($db, "SELECT * FROM members WHERE id = ? LIMIT 1");
    mysqli_stmt_bind_param($stmt, 'i', $id);
    mysqli_stmt_execute($stmt);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
    mysqli_stmt_close($stmt);
    return $row;
}

// Same newsletter link as the website's auth/google.php.
function kla_link_emailsub($db, int $id, string $email): void
{
    $row = klb_emailsub_row($db, $email);
    if (!$row) return;
    $eid = (int)$row['emailsub_id'];
    $stmt = mysqli_prepare($db, "UPDATE members SET emailsub_id = ? WHERE id = ?");
    mysqli_stmt_bind_param($stmt, 'ii', $eid, $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);
}

// Issues a token and ends the request with the member's public data.
function kla_login_response($db, int $id): void
{
    $member = kla_member_by_id($db, $id);
    if (!$member) klb_json(['ok' => false, 'error' => 'Sign-in is temporarily unavailable.'], 500);

    $token = kla_issue_token($db, $id);
    $completed = (int)$member['profile_completed'] === 1;

    klb_json([
        'ok'                => true,
        'token'             => $token,
        'profile_completed' => $completed,
        'show_profile'      => !$completed && (int)$member['profile_skips'] < KLB_MAX_AUTO_PROMPT,
        'member'            => klb_member_public($member, $db),
    ]);
}

function kla_touch_login($db, int $id): void
{
    $stmt = mysqli_prepare($db, "UPDATE members SET last_login = NOW() WHERE id = ?");
    mysqli_stmt_bind_param($stmt, 'i', $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);
}


// --- Register (email + password) -------------------------------------------
if (isset($_POST['appAuthRegister'])) {
    kla_boot();

    $email    = strtolower(trim((string)($_POST['email'] ?? '')));
    $password = (string)($_POST['password'] ?? '');
    $name     = trim(preg_replace('/\s+/u', ' ', strip_tags((string)($_POST['display_name'] ?? ''))));

    if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 255) {
        klb_json(['ok' => false, 'error' => 'Please enter a valid email address.'], 422);
    }
    if (strlen($password) < 8 || strlen($password) > 72) {
        klb_json(['ok' => false, 'error' => 'Password must be more than 8 characters.'], 422);
    }
    if ($name === '') $name = strstr($email, '@', true);
    $name = mb_substr($name, 0, 100);

    $hash = password_hash($password, PASSWORD_DEFAULT);

    try {
        $stmt = mysqli_prepare($db, "INSERT INTO members (email, password_hash, display_name, signup_source, created_at, last_login)
                                     VALUES (?, ?, ?, 'app', NOW(), NOW())");
        mysqli_stmt_bind_param($stmt, 'sss', $email, $hash, $name);
        $ok = mysqli_stmt_execute($stmt);
        $errno = mysqli_stmt_errno($stmt);
        $id = (int)mysqli_stmt_insert_id($stmt);
        mysqli_stmt_close($stmt);
    } catch (mysqli_sql_exception $e) {
        $ok = false;
        $errno = $e->getCode();
    }

    if (!$ok) {
        if ((int)$errno === 1062) {
            klb_json(['ok' => false, 'error' => 'This email is already registered. Please log in or continue with Google.'], 409);
        }
        klb_log('app register failed: errno=' . $errno);
        klb_json(['ok' => false, 'error' => 'Registration is temporarily unavailable.'], 500);
    }

    kla_link_emailsub($db, $id, $email);
    kla_login_response($db, $id);
}


// --- Login (email + password) ----------------------------------------------
if (isset($_POST['appAuthLogin'])) {
    kla_boot();

    $email    = strtolower(trim((string)($_POST['email'] ?? '')));
    $password = (string)($_POST['password'] ?? '');

    $stmt = mysqli_prepare($db, "SELECT id, password_hash, google_sub FROM members WHERE email = ? LIMIT 1");
    mysqli_stmt_bind_param($stmt, 's', $email);
    mysqli_stmt_execute($stmt);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
    mysqli_stmt_close($stmt);

    if ($row && empty($row['password_hash']) && !empty($row['google_sub'])) {
        klb_json(['ok' => false, 'error' => 'This account uses Google sign-in. Please continue with Google.'], 401);
    }
    if (!$row || empty($row['password_hash']) || !password_verify($password, $row['password_hash'])) {
        klb_json(['ok' => false, 'error' => 'Incorrect email or password.'], 401);
    }

    $id = (int)$row['id'];

    if (password_needs_rehash($row['password_hash'], PASSWORD_DEFAULT)) {
        $new = password_hash($password, PASSWORD_DEFAULT);
        $stmt = mysqli_prepare($db, "UPDATE members SET password_hash = ? WHERE id = ?");
        mysqli_stmt_bind_param($stmt, 'si', $new, $id);
        mysqli_stmt_execute($stmt);
        mysqli_stmt_close($stmt);
    }

    kla_touch_login($db, $id);
    kla_login_response($db, $id);
}


// --- Google sign-in (ID token from the app's google_sign_in) ---------------
// The app must request the ID token with serverClientId = the same
// GOOGLE_CLIENT_ID (Web client) the website uses, so the audience matches.
if (isset($_POST['appAuthGoogle'])) {
    kla_boot();

    $credential = (string)($_POST['id_token'] ?? '');
    if ($credential === '' || strlen($credential) > 4096) {
        klb_json(['ok' => false, 'error' => 'Missing Google credential.'], 400);
    }

    try {
        $claims = klb_verify_google_id_token($credential);
    } catch (Throwable $e) {
        klb_log('App Google token rejected: ' . $e->getMessage());
        klb_json(['ok' => false, 'error' => 'We could not verify your Google sign-in. Please try again.'], 401);
    }

    $sub     = substr((string)$claims['sub'], 0, 64);
    $email   = strtolower(trim((string)$claims['email']));
    $name    = trim((string)($claims['name'] ?? ($claims['given_name'] ?? '')));
    if ($name === '') $name = strstr($email, '@', true);
    $name    = mb_substr($name, 0, 100);
    $picture = substr((string)($claims['picture'] ?? ''), 0, 512);
    $picture = preg_match('#^https://#i', $picture) ? $picture : null;

    // 1) by google_sub, 2) fallback by email (same as the website).
    $member = null;
    foreach ([['google_sub', $sub], ['email', $email]] as [$col, $val]) {
        $stmt = mysqli_prepare($db, "SELECT * FROM members WHERE $col = ? LIMIT 1");
        mysqli_stmt_bind_param($stmt, 's', $val);
        mysqli_stmt_execute($stmt);
        $member = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
        mysqli_stmt_close($stmt);
        if ($member) break;
    }

    if ($member) {
        $id = (int)$member['id'];
        // When Google is linked to an email/password account for the first time
        // (google_sub still NULL), clear the password: the email was never
        // verified, so whoever set that password may not own the email.
        // password_hash must be set BEFORE google_sub in this statement.
        try {
            $stmt = mysqli_prepare($db, "UPDATE members
                                            SET password_hash = IF(google_sub IS NULL, NULL, password_hash),
                                                google_sub = ?, email = ?, picture_url = ?, last_login = NOW()
                                          WHERE id = ?");
            mysqli_stmt_bind_param($stmt, 'sssi', $sub, $email, $picture, $id);
            $ok = mysqli_stmt_execute($stmt);
            mysqli_stmt_close($stmt);
        } catch (mysqli_sql_exception $e) {
            $ok = false;
        }
        if (!$ok) kla_touch_login($db, $id);
    } else {
        try {
            $stmt = mysqli_prepare($db, "INSERT INTO members (google_sub, email, display_name, picture_url, signup_source, created_at, last_login)
                                         VALUES (?, ?, ?, ?, 'app', NOW(), NOW())");
            mysqli_stmt_bind_param($stmt, 'ssss', $sub, $email, $name, $picture);
            $ok = mysqli_stmt_execute($stmt);
            $id = (int)mysqli_stmt_insert_id($stmt);
            mysqli_stmt_close($stmt);
        } catch (mysqli_sql_exception $e) {
            $ok = false;
        }
        if (!$ok) {
            klb_log('app google insert failed');
            klb_json(['ok' => false, 'error' => 'Sign-in is temporarily unavailable.'], 500);
        }
    }

    kla_link_emailsub($db, $id, $email);
    kla_login_response($db, $id);
}


// --- Current member ---------------------------------------------------------
if (isset($_POST['appAuthMe'])) {
    kla_boot();
    $member = kla_require_member($db);
    klb_json(['ok' => true, 'member' => klb_member_public($member, $db)]);
}


// --- Complete / update profile (same rules as the website) ------------------
if (isset($_POST['appAuthProfile'])) {
    kla_boot();
    $member = kla_require_member($db);
    klb_handle_profile_post($db, $member);   // validates, syncs newsletter, ends with JSON
}


// --- Logout (this device only) ---------------------------------------------
if (isset($_POST['appAuthLogout'])) {
    kla_boot();
    $token = kla_request_token();
    if ($token !== '') {
        $hash = hash('sha256', $token);
        $stmt = mysqli_prepare($db, "DELETE FROM member_tokens WHERE token_hash = ?");
        mysqli_stmt_bind_param($stmt, 's', $hash);
        mysqli_stmt_execute($stmt);
        mysqli_stmt_close($stmt);
    }
    klb_json(['ok' => true]);
}

// ===========================================================================
// APP AUTH — Sign in with Apple
//
// Needs:
//   - APPLE_BUNDLE_ID in the server .env, e.g. APPLE_BUNDLE_ID=com.bluedale.kltheguide
//     (comma-separated list allowed, e.g. "com.bluedale.kltheguide,com.bluedale.kltheguide.signin"
//      if a Services ID is added later for Android/web)
//   - firebase/php-jwt (already used by the website's Google sign-in)
//
// Action (POST):
//   appAuthApple  identity_token, nonce (raw nonce), given_name?, family_name?, device?
//
// Apple only sends the user's name on the FIRST sign-in, so the app must
// forward given_name / family_name from that first credential.
// ===========================================================================

const KLA_APPLE_ISSUER   = 'https://appleid.apple.com';
const KLA_APPLE_JWKS_URL = 'https://appleid.apple.com/auth/keys';
const KLA_APPLE_JWKS_TTL = 21600;   // 6 hours
const KLA_APPLE_JWKS_MIN_REFRESH = 300;

function kla_apple_audiences(): array
{
    $raw = function_exists('envv') ? (string)envv('APPLE_BUNDLE_ID', '') : '';
    return array_values(array_filter(array_map('trim', explode(',', $raw))));
}

function kla_apple_jwks(bool $force = false): ?array
{
    $dir = dirname(__DIR__, 2) . '/cache';
    if (!is_dir($dir) || !is_writable($dir)) $dir = sys_get_temp_dir();
    $file = rtrim($dir, '/\\') . '/kla_apple_jwks.json';

    $cached = null;
    $age = PHP_INT_MAX;
    if (is_readable($file)) {
        $cached = json_decode((string)file_get_contents($file), true);
        $age = time() - (int)filemtime($file);
    }
    $fresh = is_array($cached) && !empty($cached['keys']) && $age < KLA_APPLE_JWKS_TTL;
    if ($fresh && (!$force || $age < KLA_APPLE_JWKS_MIN_REFRESH)) return $cached;

    $body = klb_http_get(KLA_APPLE_JWKS_URL);
    $jwks = $body ? json_decode($body, true) : null;
    if (is_array($jwks) && !empty($jwks['keys'])) {
        @file_put_contents($file, $body, LOCK_EX);
        return $jwks;
    }
    if (is_array($cached) && !empty($cached['keys'])) {
        klb_log('apple: using stale cached keys');
        return $cached;
    }
    return null;
}

// Returns verified claims or throws RuntimeException with a log-safe reason.
function kla_verify_apple_identity_token(string $idToken, string $rawNonce): array
{
    $audiences = kla_apple_audiences();
    if (!$audiences) throw new RuntimeException('config: APPLE_BUNDLE_ID is empty in .env');
    if (!klb_jwt_available()) throw new RuntimeException('config: firebase/php-jwt not found');

    $parts = explode('.', $idToken);
    if (count($parts) !== 3) throw new RuntimeException('token: malformed');

    $header = json_decode(\Firebase\JWT\JWT::urlsafeB64Decode($parts[0]), true);
    if (!is_array($header) || ($header['alg'] ?? '') !== 'RS256' || empty($header['kid'])) {
        throw new RuntimeException('token: unexpected header');
    }
    $kid = (string)$header['kid'];

    $kids = function ($set) {
        return array_map(function ($k) { return (string)($k['kid'] ?? ''); }, $set['keys'] ?? []);
    };
    $jwks = kla_apple_jwks();
    if (!$jwks || !in_array($kid, $kids($jwks), true)) $jwks = kla_apple_jwks(true);
    if (!$jwks || !in_array($kid, $kids($jwks), true)) {
        throw new RuntimeException("certs: apple kid not found: $kid");
    }

    \Firebase\JWT\JWT::$leeway = 60;
    $keys = \Firebase\JWT\JWK::parseKeySet($jwks, 'RS256');

    try {
        $claims = (array)\Firebase\JWT\JWT::decode($idToken, $keys);   // signature, exp, nbf, iat
    } catch (Throwable $e) {
        throw new RuntimeException('jwt: ' . get_class($e) . ': ' . $e->getMessage());
    }

    if (($claims['iss'] ?? '') !== KLA_APPLE_ISSUER) {
        throw new RuntimeException('iss mismatch: ' . ($claims['iss'] ?? '-'));
    }
    $aud = $claims['aud'] ?? '';
    $audList = is_array($aud) ? $aud : [$aud];
    if (!array_intersect($audList, $audiences)) {
        throw new RuntimeException('aud mismatch: actual=' . implode(',', $audList) . ' expected=' . implode(',', $audiences));
    }
    if (empty($claims['sub'])) throw new RuntimeException('token: missing sub');

    // Nonce: the app sends sha256(rawNonce) to Apple and rawNonce to us.
    if ($rawNonce === '' || !hash_equals(hash('sha256', $rawNonce), (string)($claims['nonce'] ?? ''))) {
        throw new RuntimeException('nonce mismatch');
    }

    return $claims;
}


if (isset($_POST['appAuthApple'])) {
    kla_boot();

    $token = (string)($_POST['identity_token'] ?? '');
    $rawNonce = (string)($_POST['nonce'] ?? '');
    if ($token === '' || strlen($token) > 4096) {
        klb_json(['ok' => false, 'error' => 'Missing Apple credential.'], 400);
    }

    try {
        $claims = kla_verify_apple_identity_token($token, $rawNonce);
    } catch (Throwable $e) {
        klb_log('App Apple token rejected: ' . $e->getMessage());
        klb_json(['ok' => false, 'error' => 'We could not verify your Apple sign-in. Please try again.'], 401);
    }

    $sub = substr((string)$claims['sub'], 0, 64);

    // Email may be a private relay address (…@privaterelay.appleid.com). Apple
    // marks it verified; treat it like any other verified email.
    $email = strtolower(trim((string)($claims['email'] ?? '')));
    $verified = $claims['email_verified'] ?? false;
    $emailOk = $email !== '' && ($verified === true || $verified === 'true');

    $given  = trim(strip_tags((string)($_POST['given_name'] ?? '')));
    $family = trim(strip_tags((string)($_POST['family_name'] ?? '')));
    $name   = trim($given . ' ' . $family);

    // 1) by apple_sub, 2) fallback by verified email.
    $member = null;
    $lookups = [['apple_sub', $sub]];
    if ($emailOk) $lookups[] = ['email', $email];
    foreach ($lookups as [$col, $val]) {
        $stmt = mysqli_prepare($db, "SELECT * FROM members WHERE $col = ? LIMIT 1");
        mysqli_stmt_bind_param($stmt, 's', $val);
        mysqli_stmt_execute($stmt);
        $member = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
        mysqli_stmt_close($stmt);
        if ($member) break;
    }

    if ($member) {
        $id = (int)$member['id'];
        // First link to an email/password-only account: clear the unverified
        // password (same rule as Google). password_hash must come BEFORE apple_sub.
        // The email is left as is (Apple may give a relay address).
        try {
            $stmt = mysqli_prepare($db, "UPDATE members
                                            SET password_hash = IF(google_sub IS NULL AND apple_sub IS NULL, NULL, password_hash),
                                                apple_sub = ?, last_login = NOW()
                                          WHERE id = ?");
            mysqli_stmt_bind_param($stmt, 'si', $sub, $id);
            $ok = mysqli_stmt_execute($stmt);
            mysqli_stmt_close($stmt);
        } catch (mysqli_sql_exception $e) {
            $ok = false;
        }
        if (!$ok) kla_touch_login($db, $id);
    } else {
        if (!$emailOk) {
            // Can happen if the user revoked and re-added the app without sharing an email.
            klb_log('App Apple sign-in: new user without verified email, sub=' . $sub);
            klb_json(['ok' => false, 'error' => 'Apple did not share an email address. Please try again or use another sign-in method.'], 422);
        }
        if ($name === '') $name = strstr($email, '@', true);
        $name = mb_substr($name, 0, 100);

        try {
            $stmt = mysqli_prepare($db, "INSERT INTO members (apple_sub, email, display_name, signup_source, created_at, last_login)
                                         VALUES (?, ?, ?, 'app', NOW(), NOW())");
            mysqli_stmt_bind_param($stmt, 'sss', $sub, $email, $name);
            $ok = mysqli_stmt_execute($stmt);
            $id = (int)mysqli_stmt_insert_id($stmt);
            mysqli_stmt_close($stmt);
        } catch (mysqli_sql_exception $e) {
            $ok = false;
        }
        if (!$ok) {
            klb_log('app apple insert failed');
            klb_json(['ok' => false, 'error' => 'Sign-in is temporarily unavailable.'], 500);
        }
    }

    if ($emailOk) kla_link_emailsub($db, $id, $email);
    kla_login_response($db, $id);
}

