# Password Hashing Upgrade Summary: bcrypt → Argon2id

## Overview
Upgraded EnrollEase from PASSWORD_DEFAULT (bcrypt) to PASSWORD_ARGON2ID with automatic bcrypt fallback for older PHP versions without Argon2id support.

---

## Files Changed

### 1. **api/password-hash.php** (NEW)
**Purpose:** Helper functions for consistent password hashing across the application
- `app_password_algo()` - Returns PASSWORD_ARGON2ID if available, otherwise PASSWORD_BCRYPT
- `app_password_options()` - Argon2id: memory_cost 19456, time_cost 2, threads 1; Bcrypt: cost 12
- `app_hash_password(string)` - Wraps password_hash() with app defaults
- `app_password_needs_rehash(string)` - Wraps password_needs_rehash() with app defaults

### 2. **api/student/login.php**
- Added: `require_once __DIR__ . '/../password-hash.php'`
- Changed: `password_needs_rehash($passwordHash, PASSWORD_DEFAULT)` → `app_password_needs_rehash($passwordHash)`
- Changed: `password_hash($password, PASSWORD_DEFAULT)` → `app_hash_password($password)`
- Automatic rehashing: Old bcrypt hashes are upgraded to Argon2id on successful login

### 3. **api/student/register.php**
- Added: `require_once __DIR__ . '/../password-hash.php'`
- Changed: `password_hash($password, PASSWORD_DEFAULT)` → `app_hash_password($password)`

### 4. **api/student/password.php**
- Added: `require_once __DIR__ . '/../password-hash.php'`
- Changed: `password_hash($newPassword, PASSWORD_DEFAULT)` → `app_hash_password($newPassword)`

### 5. **api/admin/login.php**
- Added: `require_once __DIR__ . '/../password-hash.php'`
- Changed: `password_hash($password, PASSWORD_DEFAULT)` (2 occurrences) → `app_hash_password($password)`
- Changed: `password_needs_rehash($storedPasswordHash, PASSWORD_DEFAULT)` → `app_password_needs_rehash($storedPasswordHash)`
- Automatic rehashing: Old bcrypt hashes are upgraded to Argon2id on successful login

### 6. **api/admin/common.php**
- Added: `require_once __DIR__ . '/../password-hash.php'`
- Changed: `password_hash('Admin-Enrollment-2026!', PASSWORD_DEFAULT)` → `app_hash_password('Admin-Enrollment-2026!')`

### 7. **api/admin/accounts.php**
- Added: `require_once __DIR__ . '/../password-hash.php'`
- Changed: `password_hash($password, PASSWORD_DEFAULT)` → `app_hash_password($password)` (2 occurrences)

### 8. **api/admin/students.php**
- Added: `require_once __DIR__ . '/../password-hash.php'`
- Changed: `password_hash($password, PASSWORD_DEFAULT)` → `app_hash_password($password)`

### 9. **database/create-first-admin.php** (CLI)
- Added: `require_once __DIR__ . '/../api/password-hash.php'`
- Changed: `password_hash($password, PASSWORD_DEFAULT)` → `app_hash_password($password)`

### 10. **database/change-admin-password.php** (CLI)
- Added: `require_once __DIR__ . '/../api/password-hash.php'`
- Changed: `password_hash($password, PASSWORD_DEFAULT)` → `app_hash_password($password)`

### 11. **verify-argon2id.php** (NEW - Utility)
Verification script to monitor password hash algorithm distribution

---

## Key Features

✅ **Automatic Algorithm Detection:** Server automatically uses Argon2id if available; bcrypt if not  
✅ **Backward Compatible:** Existing bcrypt hashes continue to work  
✅ **Progressive Upgrade:** Old bcrypt hashes are upgraded to Argon2id automatically after successful login  
✅ **Post-Verification Rehashing:** Rehashing only occurs AFTER password_verify() succeeds  
✅ **No Schema Changes:** Database structure remains unchanged  
✅ **Consistent API:** Single set of functions across all password operations  
✅ **Secure Defaults:** 
  - Argon2id: memory_cost 19456 (19 MiB), time_cost 2, threads 1
  - Bcrypt: cost 12
✅ **password_verify() Unchanged:** Works with both bcrypt and Argon2id hashes  
✅ **Password Policy Preserved:** 8-72 character requirement unchanged

---

## Verification Commands

### SQL Query: Check hash algorithm distribution
```sql
SELECT 
  CASE 
    WHEN password_hash LIKE '$argon2id$%' THEN 'Argon2id'
    WHEN password_hash LIKE '$2y$%' THEN 'Bcrypt'
    ELSE 'Other'
  END as algorithm,
  COUNT(*) as count
FROM users
GROUP BY algorithm
ORDER BY count DESC;
```

### PHP CLI: Run verification script
```bash
php verify-argon2id.php
```

### Quick verification after login (MySQL)
```sql
SELECT username, email, LEFT(password_hash, 20) as hash_prefix, password_hash 
FROM users 
WHERE password_hash LIKE '$argon2id$%'
LIMIT 5;
```

---

## Post-Upgrade Tasks

1. ✅ All PHP files updated
2. ✅ Helper functions created
3. ✅ Automatic rehashing implemented
4. ✅ No database schema changes
5. ⏭️ **Next:** Perform test logins to trigger automatic rehashing
   - Student login: triggers rehashing if Argon2id available
   - Admin login: triggers rehashing if Argon2id available
6. ⏭️ Monitor hash distribution with verification commands

---

## Rollback Plan (if needed)

Since all old code has been replaced, to rollback:
1. Restore previous git commit
2. No database cleanup needed—existing hashes work with any password hashing strategy
3. password_verify() will still validate both bcrypt and Argon2id hashes

---

## Notes

- **No breaking changes:** All existing functionality preserved
- **Progressive migration:** Hashes will gradually upgrade from bcrypt to Argon2id as users log in
- **CLI scripts included:** Both database setup and password change scripts support Argon2id
- **Utility script:** `verify-argon2id.php` available for monitoring progress

