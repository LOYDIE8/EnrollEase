<?php
declare(strict_types=1);

require_once __DIR__ . '/../admin/database.php';
require_once __DIR__ . '/../rate-limit.php';
require_once dirname(__DIR__) . '/enrollment-booking.php';

function student_session_start(): void
{
    if (session_status() === PHP_SESSION_ACTIVE) {
        return;
    }

    ini_set('session.use_strict_mode', '1');
    ini_set('session.use_only_cookies', '1');
    ini_set('session.gc_maxlifetime', '1800');
    session_name('ENROLLEASE_STUDENT');
    $https = isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== '' && $_SERVER['HTTPS'] !== 'off';
    session_set_cookie_params([
        'lifetime' => 0,
        'path' => '/',
        'secure' => $https,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();

    if (
        isset($_SESSION['student_user_id'], $_SESSION['student_last_activity']) &&
        time() - (int)$_SESSION['student_last_activity'] > 1800
    ) {
        unset($_SESSION['student_user_id'], $_SESSION['student_last_activity']);
        session_regenerate_id(true);
    }
    if (isset($_SESSION['student_user_id'])) {
        $_SESSION['student_last_activity'] = time();
    }

    if (!isset($_SESSION['student_csrf_token'])) {
        $_SESSION['student_csrf_token'] = bin2hex(random_bytes(32));
    }
}

function student_debug_enabled(): bool
{
    $configurationPath = dirname(__DIR__, 2) . '/config/app.php';
    if (!is_file($configurationPath)) {
        return false;
    }

    $configuration = require $configurationPath;
    return is_array($configuration) && ($configuration['debug'] ?? false) === true;
}

function student_debug_error_detail(array $payload, Throwable $error): array
{
    if (student_debug_enabled()) {
        $payload['detail'] = $error->getMessage();
    }
    return $payload;
}

function student_json_response(array $payload, int $status = 200): void
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    echo json_encode($payload, JSON_UNESCAPED_SLASHES | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

function student_require_method(string $method): void
{
    if (($_SERVER['REQUEST_METHOD'] ?? '') !== $method) {
        header('Allow: ' . $method);
        student_json_response(['success' => false, 'message' => 'Method not allowed.'], 405);
    }
}

function student_verify_origin(): void
{
    $origin = $_SERVER['HTTP_ORIGIN'] ?? '';
    if ($origin === '') {
        return;
    }
    $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
    $expected = $scheme . '://' . ($_SERVER['HTTP_HOST'] ?? '');
    if (!hash_equals($expected, $origin)) {
        student_json_response(['success' => false, 'message' => 'Request could not be verified.'], 403);
    }
}

function student_verify_csrf(): void
{
    $token = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? '';
    $known = $_SESSION['student_csrf_token'] ?? '';
    if (!is_string($token) || !is_string($known) || $known === '' || !hash_equals($known, $token)) {
        student_json_response(['success' => false, 'message' => 'Request could not be verified.'], 403);
    }
}

function student_read_json(): array
{
    $length = (int)($_SERVER['CONTENT_LENGTH'] ?? 0);
    if ($length > 8192) {
        student_json_response(['success' => false, 'message' => 'Request is too large.'], 413);
    }
    $data = json_decode((string)file_get_contents('php://input'), true);
    if (!is_array($data)) {
        student_json_response(['success' => false, 'message' => 'Invalid request.'], 400);
    }
    return $data;
}

function student_profile(PDO $database, int $userId): ?array
{
    $query = $database->prepare(
        'SELECT u.id AS user_id, u.email, u.first_name, u.last_name, u.is_active,
                u.phone,
                s.id AS student_id, s.student_number, s.program, s.year_level,
                s.middle_name, s.academic_status, s.student_status, s.campus_id,
                campuses.campus_name
         FROM users AS u
         INNER JOIN students AS s ON s.user_id = u.id
         LEFT JOIN campuses ON campuses.campus_id = s.campus_id
         WHERE u.id = ? AND u.account_type = \'student\' AND u.is_active = 1
           AND s.student_status = \'Active\'
         LIMIT 1'
    );
    $query->execute([$userId]);
    $profile = $query->fetch();
    return $profile ?: null;
}

function student_public_profile(array $profile): array
{
    $assignment = enrollment_year_assignment((string)($profile['year_level'] ?? ''));
    $name = trim(implode(' ', array_filter([
        $profile['first_name'] ?? '',
        $profile['middle_name'] ?? '',
        $profile['last_name'] ?? '',
    ], static fn($part): bool => trim((string)$part) !== '')));

    return [
        'name' => $name,
        'firstName' => $profile['first_name'] ?? '',
        'middleName' => $profile['middle_name'] ?? '',
        'lastName' => $profile['last_name'] ?? '',
        'sid' => $profile['student_number'],
        'email' => $profile['email'],
        'contact' => $profile['phone'] ?? '',
        'program' => $profile['program'],
        'year' => $profile['year_level'] ?: '',
        'yearLevel' => $profile['year_level'] ?: '',
        'status' => $profile['student_status'] ?? 'Inactive',
        'academicStatus' => $profile['academic_status'],
        'campus' => $profile['campus_name'] ?? '',
        'assignedEnrollmentWeek' => $assignment ? 'Week ' . $assignment['week_number'] : '',
        'assignedWeek' => $assignment ? 'Week ' . $assignment['week_number'] : '',
    ];
}

function student_require_profile(PDO $database): array
{
    $userId = filter_var($_SESSION['student_user_id'] ?? null, FILTER_VALIDATE_INT);
    $profile = $userId ? student_profile($database, (int)$userId) : null;
    if (!$profile) {
        unset($_SESSION['student_user_id'], $_SESSION['student_last_activity'], $_SESSION['student_csrf_token']);
        student_json_response(['success' => false, 'message' => 'Student sign-in is required.'], 401);
    }
    if (($profile['campus_name'] ?? null) !== 'Daanbantayan Campus') {
        student_campus_access_denied();
    }
    return $profile;
}

function student_campus_access_denied(): void
{
    student_json_response([
        'success' => false,
        'message' => 'Access denied. This enrollment system is exclusively for CTU Daanbantayan Campus students.',
    ], 403);
}

function student_mail_is_configured(): bool
{
    require_once dirname(__DIR__) . '/mailer.php';
    return enrollease_is_mail_configured();
}

function student_send_appointment_email(array $profile, array $appointment, string $event): bool
{
    require_once dirname(__DIR__) . '/mailer.php';
    $email = (string)($profile['email'] ?? '');
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        return false;
    }

    $firstName = (string)($profile['first_name'] ?? '');
    $lastName = (string)($profile['last_name'] ?? '');
    $studentNumber = (string)($profile['student_number'] ?? '');
    $yearLevel = (string)($profile['year_level'] ?? '');

    if ($event === 'confirmed') {
        return enrollease_notify_enrollment_confirmed($email, $firstName, $lastName, $studentNumber, $appointment, $yearLevel);
    }
    if ($event === 'cancelled') {
        return enrollease_notify_appointment_cancelled($email, $firstName, $lastName, $studentNumber, $appointment, $yearLevel);
    }
    if ($event === 'rescheduled') {
        return enrollease_notify_appointment_rescheduled($email, $firstName, $lastName, $studentNumber, $appointment, $yearLevel);
    }

    return enrollease_notify_appointment_booked($email, $firstName, $lastName, $studentNumber, $appointment, $yearLevel);
}
