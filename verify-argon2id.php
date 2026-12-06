<?php
/**
 * Verification script to check for Argon2id hashes in the database
 * Run after a successful login to verify password upgrading
 */
declare(strict_types=1);

require_once __DIR__ . '/api/admin/database.php';

try {
    $database = admin_database();
    
    echo "=== Argon2id Password Hash Verification ===\n\n";
    
    // Check algorithm availability
    echo "1. Algorithm availability:\n";
    if (defined('PASSWORD_ARGON2ID')) {
        echo "   ✓ PASSWORD_ARGON2ID is available on this server\n";
    } else {
        echo "   ✗ PASSWORD_ARGON2ID is NOT available; using PASSWORD_BCRYPT fallback\n";
    }
    echo "\n";
    
    // Count hashes by algorithm
    echo "2. Current hash counts by algorithm:\n";
    
    // Argon2id hashes (start with $argon2id$)
    $argon2Query = $database->prepare(
        'SELECT COUNT(*) as count FROM users WHERE password_hash LIKE \'$argon2id$%\''
    );
    $argon2Query->execute();
    $argon2Count = (int)$argon2Query->fetchColumn();
    echo "   Argon2id: $argon2Count\n";
    
    // Bcrypt hashes (start with $2y$)
    $bcryptQuery = $database->prepare(
        'SELECT COUNT(*) as count FROM users WHERE password_hash LIKE \'$2y$%\''
    );
    $bcryptQuery->execute();
    $bcryptCount = (int)$bcryptQuery->fetchColumn();
    echo "   Bcrypt:   $bcryptCount\n";
    
    // Other/legacy hashes
    $otherQuery = $database->prepare(
        'SELECT COUNT(*) as count FROM users WHERE password_hash NOT LIKE \'$argon2id$%\' AND password_hash NOT LIKE \'$2y$%\''
    );
    $otherQuery->execute();
    $otherCount = (int)$otherQuery->fetchColumn();
    echo "   Other:    $otherCount\n";
    echo "\n";
    
    // Show sample Argon2id hashes
    if ($argon2Count > 0) {
        echo "3. Sample Argon2id hashes (first 5):\n";
        $sampleQuery = $database->prepare(
            'SELECT username, email, LEFT(password_hash, 50) as hash_prefix FROM users WHERE password_hash LIKE \'$argon2id$%\' LIMIT 5'
        );
        $sampleQuery->execute();
        $samples = $sampleQuery->fetchAll();
        foreach ($samples as $sample) {
            echo "   {$sample['username']} ({$sample['email']}): {$sample['hash_prefix']}...\n";
        }
    } else {
        echo "3. No Argon2id hashes found yet. They will be created after first successful login.\n";
    }
    echo "\n";
    
    echo "Total users: " . ($argon2Count + $bcryptCount + $otherCount) . "\n";
    
} catch (Throwable $error) {
    fwrite(STDERR, "Error: " . $error->getMessage() . "\n");
    exit(1);
}
