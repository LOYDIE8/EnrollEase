<?php
declare(strict_types=1);

require_once __DIR__ . '/config/database.php';

header('Content-Type: text/html; charset=utf-8');
?>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>EnrollEase – Database Diagnostic</title>
  <style>
    body { font-family: system-ui, -apple-system, sans-serif; background: #0f172a; color: #f8fafc; padding: 40px 20px; }
    .box { max-width: 600px; margin: 0 auto; background: #1e293b; padding: 28px; border-radius: 12px; border: 1px solid #334155; }
    .ok { color: #34d399; font-weight: bold; font-size: 18px; margin-bottom: 12px; }
    .fail { color: #f87171; font-weight: bold; font-size: 18px; margin-bottom: 12px; }
    pre { background: #0f172a; padding: 14px; border-radius: 6px; font-size: 13px; color: #93c5fd; overflow-x: auto; }
    ul { font-size: 14px; color: #cbd5e1; }
  </style>
</head>
<body>
<div class="box">
  <h2>EnrollEase Database Diagnostic</h2>
  <?php
  try {
      $db = application_database();
      echo '<div class="ok">Connected Successfully!</div>';
      echo '<p>Connected to database using PDO.</p>';

      $stmt = $db->query('SHOW TABLES');
      $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);

      echo '<p><strong>Tables found (' . count($tables) . '):</strong></p>';
      if (empty($tables)) {
          echo '<p style="color: #fbbf24;">No tables found yet. Remember to import <code>database/infinityfree_setup.sql</code> in InfinityFree phpMyAdmin!</p>';
      } else {
          echo '<ul>';
          foreach ($tables as $t) {
              echo '<li>' . htmlspecialchars($t) . '</li>';
          }
          echo '</ul>';
      }
  } catch (Throwable $e) {
      echo '<div class="fail">Connection Failed</div>';
      echo '<pre>' . htmlspecialchars($e->getMessage()) . '</pre>';
  }
  ?>
</div>
</body>
</html>
