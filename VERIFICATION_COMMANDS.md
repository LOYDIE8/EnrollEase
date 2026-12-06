# Verification Commands for Argon2id Upgrade

## SQL Verification Queries

### 1. Check Hash Algorithm Distribution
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

**Expected Output (after some logins):**
```
+-----------+-------+
| algorithm | count |
+-----------+-------+
| Argon2id  |    5  |
| Bcrypt    |   10  |
+-----------+-------+
```

---

### 2. Show All Argon2id Hashes (First 10)
```sql
SELECT 
  username,
  email,
  account_type,
  SUBSTRING(password_hash, 1, 50) as hash_prefix,
  LENGTH(password_hash) as hash_length,
  created_at
FROM users
WHERE password_hash LIKE '$argon2id$%'
LIMIT 10;
```

**Expected Output:**
```
+-----------+------------------+-----------+--------------------------------------------------+-----------+---------------------+
| username  | email            | account   | hash_prefix                                      | length    | created_at          |
+-----------+------------------+-----------+--------------------------------------------------+-----------+---------------------+
| jdoe      | jdoe@example.com | student   | $argon2id$v=19$m=19456,t=2,p=1$...                | 97        | 2024-12-06 12:00:00 |
+-----------+------------------+-----------+--------------------------------------------------+-----------+---------------------+
```

---

### 3. Find Users With Old Bcrypt Hashes (For Tracking Progress)
```sql
SELECT 
  COUNT(*) as old_bcrypt_count,
  CONCAT(ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM users)), '%') as percentage_of_total
FROM users
WHERE password_hash LIKE '$2y$%';
```

**Expected:** Decreases over time as users log in

---

### 4. Find Users Who Never Logged In (Won't Auto-Upgrade)
```sql
SELECT 
  username,
  email,
  account_type,
  SUBSTRING(password_hash, 1, 20) as hash_prefix,
  created_at,
  last_login_at
FROM users
WHERE password_hash LIKE '$2y$%'
  AND (last_login_at IS NULL OR last_login_at < DATE_SUB(NOW(), INTERVAL 30 DAY))
ORDER BY last_login_at ASC;
```

**Note:** These need manual rehashing or batch upgrade script

---

### 5. Recently Upgraded Hashes (Last 24 Hours)
```sql
SELECT 
  username,
  email,
  SUBSTRING(password_hash, 1, 50) as hash_prefix,
  updated_at
FROM users
WHERE password_hash LIKE '$argon2id$%'
  AND updated_at > DATE_SUB(NOW(), INTERVAL 1 DAY)
ORDER BY updated_at DESC;
```

---

## PHP Command Verification

### 1. Quick Algorithm Check (One-liner)
```bash
php -r "require 'api/password-hash.php'; echo 'Algorithm: ' . app_password_algo() . PHP_EOL;"
```

**Expected Output:**
```
Algorithm: argon2id
```

---

### 2. Full Test Suite
```bash
php test-argon2id.php
```

**Expected Output:**
```
=== Argon2id Password Hashing Test ===

1. Algorithm Detection:
   Selected algorithm: PASSWORD_ARGON2ID
   Algorithm ID: argon2id

2. Hashing Options:
   Options: {
    "memory_cost": 19456,
    "time_cost": 2,
    "threads": 1
}

3. Hash Creation Test:
   Password: TestPassword123
   Hash prefix: $argon2id$v=19$m=194...
   Full hash length: 97 characters

4. Password Verification:
   password_verify() result: YES
   Wrong password result: NO (Correct)

5. Rehash Detection:
   Current hash needs rehash: NO (up to date)

6. Legacy Bcrypt Compatibility:
   Legacy bcrypt hash verification: YES (works)
   Legacy bcrypt needs upgrade: YES (should upgrade)

=== All tests completed successfully ===
```

---

### 3. Database Verification Script
```bash
php verify-argon2id.php
```

**Expected Output:**
```
=== Argon2id Password Hash Verification ===

1. Algorithm availability:
   ✓ PASSWORD_ARGON2ID is available on this server

2. Current hash counts by algorithm:
   Argon2id: 2
   Bcrypt:   8
   Other:    0

3. Sample Argon2id hashes (first 5):
   admin (admin@example.com): $argon2id$v=19$m=19456,t=2,p=1$...
   ...

Total users: 10
```

---

## Bash Verification Script
```bash
bash verify-upgrade.sh
```

Runs all checks automatically

---

## Manual Login Test

### 1. Test Student Login
1. Use web interface: http://localhost/EnrollEase/login.html
2. Enter valid student credentials
3. Check if login succeeds
4. Run SQL query to see if hash updated to Argon2id:
```sql
SELECT username, SUBSTRING(password_hash, 1, 20) as hash_prefix 
FROM users 
WHERE email = 'student@example.com' 
LIMIT 1;
```

---

### 2. Test Admin Login
1. Use web interface: http://localhost/EnrollEase/admin-login/admin-login.html
2. Enter valid admin credentials
3. Check if login succeeds
4. Run SQL query to see if hash updated to Argon2id:
```sql
SELECT username, SUBSTRING(password_hash, 1, 20) as hash_prefix 
FROM users 
WHERE username = 'admin' 
LIMIT 1;
```

---

## Troubleshooting

### "PASSWORD_ARGON2ID not available"
Your PHP version doesn't have Argon2id. The system will use bcrypt as fallback.
```bash
php -v  # Check PHP version (need 7.2+)
```

### Script errors with database
Make sure database connection is configured in `api/admin/database.php`

### Hash still shows Bcrypt after login
- Some servers may have Argon2id disabled
- Check PHP configuration: `php -i | grep -i argon`
- If disabled, ask server provider to enable libsodium

---

## Automated Monitoring

### Create a cron job to track progress (optional)
```bash
# Monitor hash distribution daily
0 1 * * * php verify-argon2id.php >> /var/log/enrollease-hashes.log 2>&1
```

### Sample monitoring script
```php
<?php
$database = admin_database();
$result = $database->query(
  'SELECT password_hash LIKE "$argon2id$%" as is_argon2id, COUNT(*) as count
   FROM users
   GROUP BY is_argon2id'
);
foreach ($result as $row) {
  $type = $row['is_argon2id'] ? 'Argon2id' : 'Other';
  error_log("Hashes: $type = " . $row['count']);
}
?>
```

---

## Expected Timeline

| Time | Expected State |
|------|-----------------|
| **Immediate** | 0% Argon2id (only new registrations in Argon2id if they happen) |
| **Week 1** | 5-20% Argon2id (users who logged in) |
| **Week 2** | 20-40% Argon2id (more users logging in) |
| **Week 4** | 50-80% Argon2id (most active users upgraded) |
| **Month 2+** | 90%+ Argon2id (most users upgraded) |

Inactive users keep old bcrypt hashes until they log in.

---

## Success Criteria

✅ All verification commands run successfully  
✅ Argon2id availability confirmed  
✅ Test passwords hash correctly  
✅ password_verify() works for both algorithms  
✅ Login functionality unchanged  
✅ Hashes start appearing in Argon2id format after login  
✅ No errors in PHP error log  
✅ Database updates work correctly  

---

**Last Updated:** 2024-12-06  
**Upgrade Version:** 1.0  
**Status:** ✅ Complete
