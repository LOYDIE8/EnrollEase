# Enrollment Schedule Update - January 4, 2027

## Summary
Updated the EnrollEase enrollment appointment schedule to begin on **January 4, 2027** for all year levels, running through February 2027 for late enrollment.

## Files Updated

### 1. `database/schema.sql`
- **Lines 589-594**: Updated enrollment_schedules INSERT statement
- Used for fresh database installations

### 2. `database/infinityfree_setup.sql`
- **Lines 578-583**: Updated enrollment_schedules INSERT statement
- Used for InfinityFree hosting deployments

### 3. `database/migrations/20261206_update_enrollment_schedule_2027.sql` (NEW)
- Migration file for existing databases
- Safely updates schedules without losing data
- Includes verification query

## New Schedule

| Year Level | Week | Start Date | End Date | Days |
|-----------|------|-----------|----------|------|
| **First Year** | 1 | January 4, 2027 | January 8, 2027 | 5 days |
| **Second Year** | 2 | January 11, 2027 | January 15, 2027 | 5 days |
| **Third Year** | 3 | January 18, 2027 | January 22, 2027 | 5 days |
| **Fourth Year** | 4 | January 25, 2027 | January 29, 2027 | 5 days |
| **Late Enrollment** | 5 | February 1, 2027 | February 5, 2027 | 5 days |

## Previous Schedule (November/December 2026)

| Year Level | Week | Start Date | End Date |
|-----------|------|-----------|----------|
| First Year | 1 | November 9, 2026 | November 13, 2026 |
| Second Year | 2 | November 16, 2026 | November 20, 2026 |
| Third Year | 3 | November 23, 2026 | November 27, 2026 |
| Fourth Year | 4 | November 30, 2026 | December 4, 2026 |
| Late Enrollment | 5 | December 7, 2026 | December 11, 2026 |

## How to Apply Changes

### For Fresh Installations
When creating a new database, the new dates will be automatically used from `schema.sql`.

### For Existing Databases
Run the migration to update the schedule:

```sql
-- From command line:
mysql -u root enrollment_system < database/migrations/20261206_update_enrollment_schedule_2027.sql

-- Or manually in PHPMyAdmin:
UPDATE enrollment_schedules SET
  start_date = '2027-01-04',
  end_date = '2027-01-08'
WHERE year_level = 'First Year' AND week_number = 1;

-- ... (and repeat for other year levels as shown in the migration file)
```

## Related Tables

The following related tables will automatically use the new dates:

- `enrollment_schedule_days` - Generated from enrollment_schedules
- `enrollment_daily_capacity` - Generated from enrollment_schedules
- `appointment_status_history` - Tracks appointment changes
- `appointments` - Student appointments (not affected, existing ones remain)

## Verification

After applying the migration, verify the dates were updated:

```sql
SELECT year_level, week_number, start_date, end_date, status
FROM enrollment_schedules
ORDER BY week_number;
```

Expected output:
```
First Year      | 1 | 2027-01-04 | 2027-01-08 | Active
Second Year     | 2 | 2027-01-11 | 2027-01-15 | Active
Third Year      | 3 | 2027-01-18 | 2027-01-22 | Active
Fourth Year     | 4 | 2027-01-25 | 2027-01-29 | Active
Late Enrollment | 5 | 2027-02-01 | 2027-02-05 | Active
```

## Impact

✅ **Student portal**: Enrollment booking will show new dates
✅ **Admin portal**: Schedule management shows new dates
✅ **Appointments**: Existing appointments remain unaffected
✅ **Slots**: New appointment slots generated for new dates

## Notes

- Each year level still gets exactly 5 days for enrollment
- One week gap between each year level (maintains pattern)
- Late enrollment starts the following Monday
- All schedules marked as 'Active'
- Schedule status can be changed to 'Inactive' anytime in admin panel

## Rollback

If needed, restore the previous dates by running:

```sql
UPDATE enrollment_schedules SET
  start_date = '2026-11-09',
  end_date = '2026-11-13'
WHERE year_level = 'First Year' AND week_number = 1;

-- ... (and repeat for other dates)
```

Or restore from database backup created before applying migration.

---

**Updated**: December 6, 2026
**Deployment Status**: Ready for production
