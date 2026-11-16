<?php
declare(strict_types=1);

/**
 * EnrollEase Zero-Composer Emailer
 * Pure PHP HTTP/cURL email dispatcher. Does NOT require Composer or raw SMTP sockets.
 * Fully compatible with InfinityFree, shared hosting, and local XAMPP.
 */

function enrollease_get_mail_config(): array
{
    $configFile = dirname(__DIR__) . '/config/mail.php';
    if (is_file($configFile)) {
        $cfg = require $configFile;
        if (is_array($cfg)) {
            return $cfg;
        }
    }
    return [
        'provider' => 'none',
        'from_email' => 'enrollease@ctu.edu.ph',
        'from_name' => 'EnrollEase - CTU Daanbantayan',
        'resend_api_key' => '',
        'brevo_api_key' => '',
        'emailjs_service_id' => '',
        'emailjs_template_id' => '',
        'emailjs_public_key' => '',
        'emailjs_private_key' => '',
    ];
}

function enrollease_is_mail_configured(): bool
{
    $cfg = enrollease_get_mail_config();
    $p = strtolower($cfg['provider'] ?? 'none');
    if ($p === 'resend') {
        return !empty($cfg['resend_api_key']);
    }
    if ($p === 'brevo') {
        return !empty($cfg['brevo_api_key']);
    }
    if ($p === 'emailjs') {
        return !empty($cfg['emailjs_service_id']) && !empty($cfg['emailjs_template_id']);
    }
    if ($p === 'php_mail') {
        return function_exists('mail');
    }
    return false;
}

/**
 * Core transport dispatcher using pure cURL (port 443 HTTPS - never blocked)
 */
function enrollease_dispatch_email(string $toEmail, string $toName, string $subject, string $htmlBody, string $textBody = ''): bool
{
    if (!filter_var($toEmail, FILTER_VALIDATE_EMAIL)) {
        return false;
    }

    $cfg = enrollease_get_mail_config();
    $provider = strtolower($cfg['provider'] ?? 'none');
    $fromEmail = !empty($cfg['from_email']) ? $cfg['from_email'] : 'onboarding@resend.dev';
    $fromName = !empty($cfg['from_name']) ? $cfg['from_name'] : 'EnrollEase - CTU Daanbantayan';

    if ($textBody === '') {
        $textBody = strip_tags($htmlBody);
    }

    // 1. Resend API (Most reliable, free 3,000 emails/mo)
    if ($provider === 'resend' && !empty($cfg['resend_api_key'])) {
        $ch = curl_init('https://api.resend.com/emails');
        $payload = json_encode([
            'from' => "{$fromName} <{$fromEmail}>",
            'to' => [$toEmail],
            'subject' => $subject,
            'html' => $htmlBody,
            'text' => $textBody,
        ]);
        curl_setopt_array($ch, [
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => $payload,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 10,
            CURLOPT_HTTPHEADER => [
                'Authorization: Bearer ' . trim((string)$cfg['resend_api_key']),
                'Content-Type: application/json',
            ],
        ]);
        $res = curl_exec($ch);
        $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $curlErr = curl_error($ch);
        curl_close($ch);
        if ($code < 200 || $code >= 300) {
            error_log("[EnrollEase Mailer] Resend API error (HTTP {$code}): {$res} | cURL: {$curlErr}");
            return false;
        }
        return true;
    }

    // 2. Brevo API (Free 300 emails/day)
    if ($provider === 'brevo' && !empty($cfg['brevo_api_key'])) {
        $ch = curl_init('https://api.brevo.com/v3/smtp/email');
        $payload = json_encode([
            'sender' => ['name' => $fromName, 'email' => $fromEmail],
            'to' => [['email' => $toEmail, 'name' => $toName]],
            'subject' => $subject,
            'htmlContent' => $htmlBody,
            'textContent' => $textBody,
        ]);
        curl_setopt_array($ch, [
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => $payload,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 10,
            CURLOPT_HTTPHEADER => [
                'api-key: ' . trim((string)$cfg['brevo_api_key']),
                'Content-Type: application/json',
                'Accept: application/json',
            ],
        ]);
        $res = curl_exec($ch);
        $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $curlErr = curl_error($ch);
        curl_close($ch);
        if ($code < 200 || $code >= 300) {
            error_log("[EnrollEase Mailer] Resend API error (HTTP {$code}): {$res} | cURL: {$curlErr}");
            return false;
        }
        return true;
    }

    // 3. EmailJS REST API
    if ($provider === 'emailjs' && !empty($cfg['emailjs_service_id']) && !empty($cfg['emailjs_template_id'])) {
        $ch = curl_init('https://api.emailjs.com/api/v1.0/email/send');
        $payload = [
            'service_id' => $cfg['emailjs_service_id'],
            'template_id' => $cfg['emailjs_template_id'],
            'user_id' => $cfg['emailjs_public_key'] ?? '',
            'template_params' => [
                'to_email' => $toEmail,
                'to_name' => $toName,
                'subject' => $subject,
                'message' => $htmlBody,
                'html_content' => $htmlBody,
            ],
        ];
        if (!empty($cfg['emailjs_private_key'])) {
            $payload['accessToken'] = $cfg['emailjs_private_key'];
        }
        curl_setopt_array($ch, [
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => json_encode($payload),
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 10,
            CURLOPT_HTTPHEADER => ['Content-Type: application/json'],
        ]);
        $res = curl_exec($ch);
        $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $curlErr = curl_error($ch);
        curl_close($ch);
        if ($code < 200 || $code >= 300) {
            error_log("[EnrollEase Mailer] Resend API error (HTTP {$code}): {$res} | cURL: {$curlErr}");
            return false;
        }
        return true;
    }

    // 4. Native PHP mail() function
    if ($provider === 'php_mail') {
        $headers = [
            'MIME-Version: 1.0',
            'Content-type: text/html; charset=UTF-8',
            "From: {$fromName} <{$fromEmail}>",
            "Reply-To: {$fromEmail}",
            'X-Mailer: PHP/' . phpversion(),
        ];
        return @mail($toEmail, $subject, $htmlBody, implode("\r\n", $headers));
    }

    return false;
}

/**
 * Standard CTU HTML Email Layout
 */
function enrollease_build_html_email(string $title, string $greeting, string $leadText, array $details, string $footerNotice = ''): string
{
    $rows = '';
    foreach ($details as $label => $value) {
        $escLabel = htmlspecialchars((string)$label, ENT_QUOTES, 'UTF-8');
        $escVal = htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
        $rows .= "<tr>
            <td style=\"padding: 8px 12px; font-weight: 600; color: #4b5563; border-bottom: 1px solid #e5e7eb; width: 38%;\">{$escLabel}</td>
            <td style=\"padding: 8px 12px; color: #111827; border-bottom: 1px solid #e5e7eb;\">{$escVal}</td>
        </tr>";
    }

    $escTitle = htmlspecialchars($title, ENT_QUOTES, 'UTF-8');
    $escGreeting = htmlspecialchars($greeting, ENT_QUOTES, 'UTF-8');
    $escLead = htmlspecialchars($leadText, ENT_QUOTES, 'UTF-8');
    $escNotice = htmlspecialchars($footerNotice, ENT_QUOTES, 'UTF-8');

    return <<<HTML
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>{$escTitle}</title>
</head>
<body style="margin: 0; padding: 24px; background-color: #f3f4f6; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;">
  <table align="center" width="100%" cellpadding="0" cellspacing="0" style="max-width: 600px; background-color: #ffffff; border-radius: 12px; overflow: hidden; box-shadow: 0 4px 12px rgba(0,0,0,0.08); border: 1px solid #e5e7eb;">
    <!-- Header -->
    <tr>
      <td style="background: linear-gradient(135deg, #1e3a8a 0%, #1e40af 100%); padding: 28px 24px; text-align: center; color: #ffffff;">
        <h1 style="margin: 0; font-size: 22px; font-weight: 700; letter-spacing: 0.5px;">Cebu Technological University</h1>
        <p style="margin: 4px 0 0; font-size: 13px; opacity: 0.9; text-transform: uppercase; letter-spacing: 1px;">Daanbantayan Campus • EnrollEase</p>
      </td>
    </tr>
    <!-- Content -->
    <tr>
      <td style="padding: 28px 24px;">
        <h2 style="margin: 0 0 12px; font-size: 18px; color: #1e3a8a;">{$escGreeting}</h2>
        <p style="margin: 0 0 20px; font-size: 15px; color: #374151; line-height: 1.5;">{$escLead}</p>
        
        <table width="100%" cellpadding="0" cellspacing="0" style="background-color: #f9fafb; border-radius: 8px; border: 1px solid #e5e7eb; font-size: 14px; margin-bottom: 24px;">
          {$rows}
        </table>

        {$escNotice}
      </td>
    </tr>
    <!-- Footer -->
    <tr>
      <td style="background-color: #f9fafb; padding: 18px 24px; text-align: center; font-size: 12px; color: #6b7280; border-top: 1px solid #e5e7eb;">
        <p style="margin: 0;">This is an automated dispatch from the EnrollEase Enrollment System.</p>
        <p style="margin: 4px 0 0;">Cebu Technological University – Daanbantayan Campus, Cebu, Philippines</p>
      </td>
    </tr>
  </table>
</body>
</html>
HTML;
}

/**
 * 1. Notification: Student Account Created
 */
function enrollease_notify_account_created(string $toEmail, string $firstName, string $lastName, string $studentNumber, string $program, string $yearLevel): bool
{
    $subject = "Welcome to EnrollEase – Account Created ({$studentNumber})";
    $fullName = trim("{$firstName} {$lastName}");
    $details = [
        'Student ID' => $studentNumber,
        'Student Name' => $fullName,
        'Degree Program' => $program,
        'Year Level' => $yearLevel,
        'Account Status' => 'Active / Registered',
    ];
    $notice = '<div style="background-color: #eff6ff; border-left: 4px solid #2563eb; padding: 12px 16px; border-radius: 4px; font-size: 13px; color: #1e40af;">
        <strong>Next Step:</strong> You may now sign in using your Student ID (<strong>' . htmlspecialchars($studentNumber) . '</strong>) and password to check your academic clearance and book your enrollment appointment.
    </div>';

    $html = enrollease_build_html_email(
        $subject,
        "Welcome, {$firstName}!",
        "Your official student account for the CTU Daanbantayan Campus enrollment appointment portal has been successfully created.",
        $details,
        $notice
    );

    return enrollease_dispatch_email($toEmail, $fullName, $subject, $html);
}

/**
 * 2. Notification: Enrollment Appointment Booked
 */
function enrollease_notify_appointment_booked(string $toEmail, string $firstName, string $lastName, string $studentNumber, array $appointment, string $yearLevel = ''): bool
{
    $ref = $appointment['reference_number'] ?? $appointment['referenceNumber'] ?? 'N/A';
    $subject = "Enrollment Appointment Confirmed [{$ref}]";
    $fullName = trim("{$firstName} {$lastName}");

    $dateStr = isset($appointment['scheduled_at'])
        ? date('F j, Y', strtotime($appointment['scheduled_at']))
        : ($appointment['date'] ?? 'N/A');
    $timeStr = isset($appointment['scheduled_at'])
        ? date('g:i A', strtotime($appointment['scheduled_at']))
        : ($appointment['time'] ?? 'N/A');

    $details = [
        'Reference Number' => $ref,
        'Student ID' => $studentNumber,
        'Student Name' => $fullName,
        'Scheduled Date' => $dateStr,
        'Scheduled Time' => $timeStr,
        'Venue' => 'Campus Registrar Office, CTU Daanbantayan',
    ];

    $notice = '<div style="background-color: #fefce8; border-left: 4px solid #ca8a04; padding: 12px 16px; border-radius: 4px; font-size: 13px; color: #854d0e;">
        <strong>Important Reminder:</strong> Please arrive 15 minutes before your schedule. Bring your verified enrollment documents, Form 137 / TOR, and CTU Student ID card.
    </div>';

    $html = enrollease_build_html_email(
        $subject,
        "Appointment Confirmed",
        "Your enrollment appointment has been successfully scheduled. Please keep your reference number for verification upon arrival.",
        $details,
        $notice
    );

    return enrollease_dispatch_email($toEmail, $fullName, $subject, $html);
}

/**
 * 3. Notification: Officially Enrolled / Confirmed
 */
function enrollease_notify_enrollment_confirmed(string $toEmail, string $firstName, string $lastName, string $studentNumber, array $appointment, string $yearLevel = ''): bool
{
    $ref = $appointment['reference_number'] ?? 'N/A';
    $subject = "Enrollment Confirmed – Officially Enrolled! ({$studentNumber})";
    $fullName = trim("{$firstName} {$lastName}");

    $details = [
        'Student ID' => $studentNumber,
        'Student Name' => $fullName,
        'Official Status' => 'Officially Enrolled',
        'Academic Semester' => '1st Semester, A.Y. 2026–2027',
        'Reference Number' => $ref,
    ];

    $notice = '<div style="background-color: #f0fdf4; border-left: 4px solid #16a34a; padding: 12px 16px; border-radius: 4px; font-size: 13px; color: #166534;">
        <strong>Congratulations!</strong> Your enrollment documents and requirements have been officially verified and approved. Your Certificate of Registration (COR) / study load is now recorded with the Campus Registrar.
    </div>';

    $html = enrollease_build_html_email(
        $subject,
        "Congratulations, {$firstName}!",
        "You are now officially enrolled at Cebu Technological University – Daanbantayan Campus for the upcoming semester.",
        $details,
        $notice
    );

    return enrollease_dispatch_email($toEmail, $fullName, $subject, $html);
}

/**
 * 4. Notification: Appointment Rescheduled
 */
function enrollease_notify_appointment_rescheduled(string $toEmail, string $firstName, string $lastName, string $studentNumber, array $appointment, string $yearLevel = ''): bool
{
    $ref = $appointment['reference_number'] ?? 'N/A';
    $subject = "Enrollment Appointment Rescheduled [{$ref}]";
    $fullName = trim("{$firstName} {$lastName}");

    $dateStr = isset($appointment['scheduled_at'])
        ? date('F j, Y', strtotime($appointment['scheduled_at']))
        : ($appointment['date'] ?? 'N/A');
    $timeStr = isset($appointment['scheduled_at'])
        ? date('g:i A', strtotime($appointment['scheduled_at']))
        : ($appointment['time'] ?? 'N/A');

    $details = [
        'Reference Number' => $ref,
        'Student ID' => $studentNumber,
        'Student Name' => $fullName,
        'New Scheduled Date' => $dateStr,
        'New Scheduled Time' => $timeStr,
        'Venue' => 'Campus Registrar Office, CTU Daanbantayan',
    ];

    $notice = '<div style="background-color: #eff6ff; border-left: 4px solid #2563eb; padding: 12px 16px; border-radius: 4px; font-size: 13px; color: #1e40af;">
        <strong>Notice:</strong> Your enrollment appointment date and time have been successfully updated. Please arrive 15 minutes before your new schedule.
    </div>';

    $html = enrollease_build_html_email(
        $subject,
        "Appointment Rescheduled",
        "Your enrollment appointment has been rescheduled. Please review the updated schedule below.",
        $details,
        $notice
    );

    return enrollease_dispatch_email($toEmail, $fullName, $subject, $html);
}

/**
 * 5. Notification: Appointment Cancelled
 */
function enrollease_notify_appointment_cancelled(string $toEmail, string $firstName, string $lastName, string $studentNumber, array $appointment, string $yearLevel = ''): bool
{
    $ref = $appointment['reference_number'] ?? 'N/A';
    $subject = "Enrollment Appointment Cancelled [{$ref}]";
    $fullName = trim("{$firstName} {$lastName}");

    $dateStr = isset($appointment['scheduled_at'])
        ? date('F j, Y', strtotime($appointment['scheduled_at']))
        : ($appointment['date'] ?? 'N/A');

    $details = [
        'Reference Number' => $ref,
        'Student ID' => $studentNumber,
        'Student Name' => $fullName,
        'Previous Date' => $dateStr,
        'Status' => 'Cancelled',
    ];

    $notice = '<div style="background-color: #fef2f2; border-left: 4px solid #ef4444; padding: 12px 16px; border-radius: 4px; font-size: 13px; color: #991b1b;">
        <strong>Notice:</strong> Your previous enrollment appointment has been cancelled. If you still need to enroll, you may book a new slot through the enrollment portal.
    </div>';

    $html = enrollease_build_html_email(
        $subject,
        "Appointment Cancelled",
        "Your enrollment appointment has been cancelled.",
        $details,
        $notice
    );

    return enrollease_dispatch_email($toEmail, $fullName, $subject, $html);
}
