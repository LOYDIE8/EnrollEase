#!/bin/bash
# Quick verification commands for the Argon2id upgrade
# Run these commands from the EnrollEase root directory

echo "=== EnrollEase Argon2id Upgrade Verification ==="
echo ""

# 1. Check PHP version and Argon2id support
echo "1. PHP Version and Argon2id Support:"
php -v | head -1
php -r "echo 'Argon2id available: ' . (defined('PASSWORD_ARGON2ID') ? 'YES' : 'NO') . PHP_EOL;"
echo ""

# 2. Test password hashing functions
echo "2. Test Password Hashing Functions:"
php test-argon2id.php | head -20
echo ""

# 3. Run verification script
echo "3. Database Hash Distribution (requires MySQL connection):"
php verify-argon2id.php 2>/dev/null | head -30 || echo "   (Note: MySQL connection required)"
echo ""

# 4. Show files that were updated
echo "4. Updated Files (9 total):"
echo "   Student API:"
echo "   - api/student/login.php"
echo "   - api/student/register.php"
echo "   - api/student/password.php"
echo "   Admin API:"
echo "   - api/admin/login.php"
echo "   - api/admin/common.php"
echo "   - api/admin/accounts.php"
echo "   - api/admin/students.php"
echo "   CLI Scripts:"
echo "   - database/create-first-admin.php"
echo "   - database/change-admin-password.php"
echo ""

# 5. Verify no PASSWORD_DEFAULT remains
echo "5. Verify PASSWORD_DEFAULT removed:"
if grep -r "PASSWORD_DEFAULT" api/ database/*.php 2>/dev/null | grep -v "password-hash.php" | wc -l | grep -q "^0"; then
    echo "   ✓ All PASSWORD_DEFAULT references removed"
else
    echo "   ! Some PASSWORD_DEFAULT references remain:"
    grep -r "PASSWORD_DEFAULT" api/ database/*.php 2>/dev/null | grep -v "password-hash.php"
fi
echo ""

echo "=== Upgrade Verification Complete ==="
