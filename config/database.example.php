<?php
declare(strict_types=1);

/**
 * EnrollEase Database Connection (Template)
 * Automatically detects whether running locally on XAMPP or live on InfinityFree.
 */

// --- INFINITYFREE LIVE SETTINGS ---
$infinityfree_host = 'sql302.infinityfree.com';      // Your MySQL Hostname from InfinityFree
$infinityfree_database = 'if0_43445986_enrollment';  // Your MySQL Database Name
$infinityfree_username = 'if0_43445986';              // Your MySQL Username
$infinityfree_password = 'YOUR_DB_PASSWORD_HERE';    // Your vPanel/MySQL Password
$infinityfree_port = '3306';

function application_database(): PDO
{
    static $connection = null;
    if ($connection instanceof PDO) {
        return $connection;
    }

    global $infinityfree_host, $infinityfree_database, $infinityfree_username, $infinityfree_password, $infinityfree_port;

    $httpHost = strtolower($_SERVER['HTTP_HOST'] ?? '');
    $serverName = strtolower($_SERVER['SERVER_NAME'] ?? '');
    $serverAddr = $_SERVER['SERVER_ADDR'] ?? '';

    $isLocal = (
        $httpHost === 'localhost' ||
        str_starts_with($httpHost, 'localhost:') ||
        $httpHost === '127.0.0.1' ||
        str_starts_with($httpHost, '127.0.0.1:') ||
        $serverName === 'localhost' ||
        $serverAddr === '127.0.0.1' ||
        $serverAddr === '::1' ||
        php_sapi_name() === 'cli'
    );

    if ($isLocal) {
        // Local XAMPP settings
        $host = getenv('DB_HOST') ?: '127.0.0.1';
        $port = getenv('DB_PORT') ?: '3306';
        $name = getenv('DB_NAME') ?: 'enrollment_system';
        $user = getenv('DB_USER') ?: 'root';
        $password = getenv('DB_PASSWORD') !== false ? (string)getenv('DB_PASSWORD') : '';
    } else {
        // InfinityFree hosting (enrollease.wuaze.com)
        $host = $infinityfree_host;
        $port = $infinityfree_port;
        $name = $infinityfree_database;
        $user = $infinityfree_username;
        $password = (string)$infinityfree_password;
    }

    $dsn = sprintf(
        'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
        $host,
        $port,
        $name
    );

    $connection = new PDO($dsn, $user, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);

    return $connection;
}
