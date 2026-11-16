<?php
declare(strict_types=1);

require_once __DIR__ . '/api/mailer.php';

$cfg = enrollease_get_mail_config();
$provider = $cfg['provider'] ?? 'none';
$resendKey = $cfg['resend_api_key'] ?? '';
$fromEmail = $cfg['from_email'] ?? 'onboarding@resend.dev';

$result = null;
$error = null;
$targetEmail = trim((string)($_POST['test_email'] ?? $_GET['to'] ?? ''));

if ($targetEmail !== '') {
    if (!filter_var($targetEmail, FILTER_VALIDATE_EMAIL)) {
        $error = 'Please enter a valid email address.';
    } elseif ($provider === 'none' || empty($resendKey)) {
        $error = 'Resend is not enabled yet in config/mail.php. Set provider to "resend" and add your API key.';
    } else {
        $ch = curl_init('https://api.resend.com/emails');
        $payload = json_encode([
            'from' => "EnrollEase Test <{$fromEmail}>",
            'to' => [$targetEmail],
            'subject' => 'EnrollEase - Test Notification',
            'html' => '<h3>EnrollEase Email System Test</h3><p>Congratulations! Your Resend API integration is working perfectly.</p><p>Sent from CTU Daanbantayan Campus enrollment portal.</p>',
            'text' => 'EnrollEase Email System Test - Congratulations! Your Resend API integration is working perfectly.',
        ]);
        curl_setopt_array($ch, [
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => $payload,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 15,
            CURLOPT_HTTPHEADER => [
                'Authorization: Bearer ' . trim((string)$resendKey),
                'Content-Type: application/json',
            ],
        ]);
        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $curlErr = curl_error($ch);
        curl_close($ch);

        $result = [
            'http_code' => $httpCode,
            'response' => json_decode((string)$response, true) ?: $response,
            'curl_error' => $curlErr,
            'success' => ($httpCode >= 200 && $httpCode < 300),
        ];
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>EnrollEase – Email System Tester</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #0f172a; color: #f8fafc; padding: 40px 20px; }
    .card { max-width: 580px; margin: 0 auto; background: #1e293b; border-radius: 12px; padding: 32px; box-shadow: 0 10px 25px rgba(0,0,0,0.4); border: 1px solid #334155; }
    h1 { margin-top: 0; font-size: 22px; color: #38bdf8; }
    p { color: #94a3b8; font-size: 14px; line-height: 1.6; }
    .status-badge { display: inline-block; padding: 4px 10px; border-radius: 6px; font-size: 12px; font-weight: 600; text-transform: uppercase; margin-bottom: 20px; }
    .status-active { background: #065f46; color: #34d399; }
    .status-disabled { background: #7f1d1d; color: #fca5a5; }
    label { display: block; font-size: 13px; font-weight: 600; color: #cbd5e1; margin-bottom: 8px; }
    input[type="email"] { width: 100%; box-sizing: border-box; padding: 12px; border-radius: 6px; border: 1px solid #475569; background: #0f172a; color: #fff; font-size: 14px; margin-bottom: 16px; }
    button { width: 100%; background: #0284c7; color: white; border: none; padding: 12px; border-radius: 6px; font-size: 14px; font-weight: 600; cursor: pointer; transition: 0.2s; }
    button:hover { background: #0369a1; }
    .alert-success { background: #064e3b; border: 1px solid #059669; color: #a7f3d0; padding: 14px; border-radius: 6px; margin-bottom: 20px; font-size: 14px; }
    .alert-error { background: #450a0a; border: 1px solid #dc2626; color: #fecaca; padding: 14px; border-radius: 6px; margin-bottom: 20px; font-size: 14px; }
    pre { background: #0f172a; padding: 12px; border-radius: 6px; overflow-x: auto; font-size: 12px; color: #e2e8f0; }
    .note { margin-top: 24px; padding-top: 16px; border-top: 1px solid #334155; font-size: 12px; color: #64748b; }
  </style>
</head>
<body>
  <div class="card">
    <h1>EnrollEase Email Tester</h1>
    <p>Test your Resend integration to ensure registration and booking emails will deliver seamlessly.</p>

    <?php if ($provider === 'resend' && !empty($resendKey)): ?>
      <span class="status-badge status-active">Resend Configured (Active)</span>
    <?php else: ?>
      <span class="status-badge status-disabled">Provider is currently: <?= htmlspecialchars($provider) ?></span>
    <?php endif; ?>

    <?php if ($error): ?>
      <div class="alert-error"><?= htmlspecialchars($error) ?></div>
    <?php endif; ?>

    <?php if ($result): ?>
      <?php if (!empty($result['success'])): ?>
        <div class="alert-success">
          <strong>Email dispatched successfully!</strong> (HTTP <?= $result['http_code'] ?>)<br>
          Check the inbox (and spam folder) of <strong><?= htmlspecialchars($targetEmail) ?></strong>.
        </div>
      <?php else: ?>
        <div class="alert-error">
          <strong>Delivery failed!</strong> (HTTP <?= $result['http_code'] ?>)<br>
          <pre><?= htmlspecialchars(print_r($result['response'], true)) ?></pre>
          <?php if (strpos(json_encode($result['response']), 'only send testing emails to your own email') !== false): ?>
            <p style="color: #fca5a5; margin: 8px 0 0;">
              <strong>Note:</strong> On Resend's free tier with <code>onboarding@resend.dev</code>, Resend only permits test emails to be sent to the <strong>email address you used to register on Resend</strong>.
            </p>
          <?php endif; ?>
        </div>
      <?php endif; ?>
    <?php endif; ?>

    <form method="POST">
      <label for="test_email">Recipient Email Address:</label>
      <input type="email" id="test_email" name="test_email" value="<?= htmlspecialchars($targetEmail) ?>" placeholder="your-email@example.com" required>
      <button type="submit">Send Test Email</button>
    </form>

    <div class="note">
      <strong>File location:</strong> <code>config/mail.php</code><br>
      <strong>Sender:</strong> <code><?= htmlspecialchars($fromEmail) ?></code>
    </div>
  </div>
</body>
</html>
