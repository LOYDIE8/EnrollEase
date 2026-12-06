<?php
// Debug version of admin login
declare(strict_types=1);

error_reporting(E_ALL);
ini_set('display_errors', '0');
ini_set('log_errors', '1');

// Log to file
ini_set('error_log', __DIR__ . '/admin_login_debug.log');

try {
    require_once __DIR__ . '/common.php';
    require_once __DIR__ . '/../password-hash.php';
    
    error_log("Step 1: Includes loaded");
    
    start_admin_session();
    error_log("Step 2: Session started");
    
    require_http_method('POST');
    error_log("Step 3: HTTP method verified");
    
    verify_request_origin();
    error_log("Step 4: Origin verified");
    
    $request = read_json_request();
    error_log("Step 5: JSON request parsed");
    
    verify_csrf_token($request['csrf_token'] ?? null);
    error_log("Step 6: CSRF token verified");
    
    $usernameInput = $request['username'] ?? ($request['loginId'] ?? ($request['email'] ?? null));
    $username = is_string($usernameInput) ? trim($usernameInput) : '';
    $password = $request['password'] ?? null;
    error_log("Step 7: Username='$username', Password length=" . strlen($password ?? ''));
    
    if (
        $username === '' ||
        strlen($username) > 190 ||
        !is_string($password) ||
        strlen($password) > 72 ||
        $password === ''
    ) {
        error_log("Step 8a: Validation failed");
        admin_json_response(['success' => false, 'message' => 'Enter a valid username or email and password.'], 400);
    }
    
    error_log("Step 8b: Validation passed");
    
    $database = admin_database();
    error_log("Step 9: Database connection obtained");
    
    ensure_default_admin_exists($database);
    error_log("Step 10: Default admin ensured");
    
    error_log("Login debug steps completed successfully");
    
} catch (Throwable $error) {
    error_log("EXCEPTION: " . get_class($error) . ": " . $error->getMessage());
    error_log("FILE: " . $error->getFile() . ":" . $error->getLine());
    error_log("TRACE: " . $error->getTraceAsString());
    
    if (!headers_sent()) {
        http_response_code(503);
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(['success' => false, 'message' => 'Debug: ' . $error->getMessage()]);
    }
}
