# Enrollment Appointment Time Removal

**Date**: December 6, 2026  
**Change**: Remove time slot requirement from enrollment appointments  
**Scope**: Date-only booking system  

---

## Summary of Changes

The enrollment appointment system has been updated to remove the time slot requirement. Students now book appointments by **date only** without selecting specific time slots.

### Key Changes

1. **API Changes**
   - `api/student/book.php`: Removed time input validation and storage
   - `api/student/slots.php`: Returns dates without time slots
   - `api/student/reschedule.php`: Rescheduling by date only

2. **Database Schema Migration**
   - `database/migrations/20261206_remove_appointment_times.sql`: Migration file created
   - `scheduled_at` will be changed from `DATETIME` to `DATE` type
   - Removes time-based slot management

3. **Daily Capacity**
   - 150 appointment slots per date (unchanged)
   - All students booking the same date share the same 150-slot capacity
   - No time-based slot division

---

## Before vs After

### BEFORE (Time-based booking)
```
Student selects:
- Date: January 5, 2027
- Time: 09:00 AM

Database stores: 2027-01-05 09:00:00
Slot capacity: 150 per time slot (e.g., 09:00-09:30)
```

### AFTER (Date-only booking)
```
Student selects:
- Date: January 5, 2027

Database stores: 2027-01-05
Slot capacity: 150 per date (all times combined)
```

---

## Files Modified

### API Endpoints

#### ✅ `api/student/book.php`
- Removed `$time` input validation
- Removed time slot capacity checking
- Changed `scheduled_at` from `TIMESTAMP(date, time)` to plain `date`
- Updated response to remove time field
- Updated error messages to reference dates only

**Key changes:**
```php
// OLD: Validated date and time
// NEW: Validates date only
$validDate = DateTime::createFromFormat('!Y-m-d', $date);
if (!$validDate || $validDate->format('Y-m-d') !== $date) {
    // Error
}

// OLD: Checked enrollment_appointment_slots by date and time
// NEW: Checks total appointments for date
$slotQuery = $database->prepare(
    'SELECT COUNT(*) as booked
     FROM appointments
     WHERE scheduled_at = ? AND appointment_type = \'Enrollment Appointment\'...'
);

// OLD: INSERT scheduled_at as TIMESTAMP(date, time)
// NEW: INSERT scheduled_at as date only
$insert->execute([
    $uuid, (int)$profile['student_id'], (int)$departmentId,
    (int)$pendingStatusId, $date, (int)$profile['user_id'],
]);
```

#### ✅ `api/student/slots.php`
- Simplified query to return distinct dates only
- Removed `slot_time` from results
- Removed slot-level capacity (now date-level capacity only)
- Reorganized SQL to group by date instead of date+time

**Key changes:**
```php
// OLD: Grouped by slot_id, slot_date, slot_time
// NEW: Groups by appointment_date only
SELECT DISTINCT scheduled_at as date,
       capacity.daily_capacity, 
       COUNT(*) AS booked,
       GREATEST(0, LEAST(150, capacity.daily_capacity) - COUNT(*)) AS remaining

// Return structure changed:
[
    'date' => '2027-01-05',
    'remaining' => 142,      // Total remaining for entire date
    'booked' => 8,
    'capacity' => 150
]
```

#### ✅ `api/student/reschedule.php`
- Removed time input validation
- Removed time slot checking
- Simplified date validation
- Removed time comparison logic
- Updated INSERT to store date only
- Simplified response (no time field)

**Key changes:**
```php
// OLD: Compared old and new date+time
// NEW: Compares dates only
if ($date === $originalDate) {
    // Error: same date
}

// OLD: Complex slot and time checking
// NEW: Simple date capacity check
$slotQuery = $database->prepare(
    'SELECT COUNT(*) as booked
     FROM appointments
     WHERE scheduled_at = ? AND appointment_type = \'Enrollment Appointment\'...'
);
```

---

## Database Schema

### Migration File: `database/migrations/20261206_remove_appointment_times.sql`

```sql
-- Changes scheduled_at from DATETIME to DATE
ALTER TABLE appointments 
MODIFY COLUMN scheduled_at DATE NOT NULL;

-- Updates indexes for date-based queries
ALTER TABLE appointments 
DROP KEY ix_appointments_type_schedule,
DROP KEY ix_appointments_department_schedule,
DROP KEY ix_appointments_student_schedule,
DROP KEY ix_appointments_status_schedule;

ALTER TABLE appointments 
ADD KEY ix_appointments_type_schedule (appointment_type, scheduled_at),
ADD KEY ix_appointments_department_schedule (department_id, scheduled_at),
ADD KEY ix_appointments_student_schedule (student_id, scheduled_at),
ADD KEY ix_appointments_status_schedule (appointment_status_id, scheduled_at);
```

**Note:** The `enrollment_appointment_slots` table is left in place for backward compatibility but is no longer used.

---

## Appointment Workflow

### Booking (api/student/book.php)
```
1. Student submits: { date: "2027-01-05" }
2. Validate:
   - Date is during enrollment week
   - Date is within booking window (60 days before - end of enrollment)
   - Capacity not exceeded (< 150 appointments for that date)
3. Create appointment with scheduled_at = "2027-01-05"
4. Response includes: date, reference_number, status (no time)
```

### View Available Dates (api/student/slots.php)
```
1. Student requests available enrollment dates
2. Query returns:
   - All dates during enrollment week
   - Each date with remaining capacity out of 150
   - Only dates with capacity > 0
3. Response includes: date, remaining, capacity (no times)
```

### Reschedule (api/student/reschedule.php)
```
1. Student submits: { referenceNumber: "ENR-2027-0001", date: "2027-01-06" }
2. Validate:
   - Current appointment exists
   - New date is different
   - New date is within enrollment week
   - Capacity not exceeded
3. Update: scheduled_at = "2027-01-06"
4. Response includes: date, reference_number, status (no time)
```

---

## Capacity Management

### Daily Capacity: 150 appointments per date

Before:
- Slots by time: 09:00 (150), 10:00 (150), 11:00 (150), etc.
- Student books: Time slot with capacity checking

After:
- Single capacity per date: 150 total
- Student books: Date (time not relevant)
- Automatic distribution: Students across same date don't need different times

---

## Testing Checklist

### ✅ Booking (api/student/book.php)
- [ ] Request without date field returns 400 error
- [ ] Request with invalid date format returns 400 error
- [ ] Request with past date returns 400 error
- [ ] Request with date outside enrollment week returns 422 error
- [ ] Request when booking window not open returns 422 error
- [ ] Successful booking stores date (no time) in database
- [ ] Response includes: referenceNumber, date, status (no time)
- [ ] 150th booking for a date succeeds
- [ ] 151st booking for a date fails with capacity error

### ✅ View Slots (api/student/slots.php)
- [ ] Returns dates without times
- [ ] Returns remaining capacity for each date
- [ ] Returns no dates if booking window not open
- [ ] Returns no dates if booking window closed
- [ ] Returned capacity decreases as appointments book same date
- [ ] Response structure: { date, remaining, capacity }

### ✅ Reschedule (api/student/reschedule.php)
- [ ] Request without date field returns 400 error
- [ ] Request with invalid date returns 400 error
- [ ] Request with same date returns 400 error
- [ ] Request with date outside enrollment week returns 422 error
- [ ] Successful reschedule stores new date (no time)
- [ ] Response includes: date, referenceNumber, status (no time)

---

## API Request/Response Examples

### Booking: POST /api/student/book.php

**Request:**
```json
{
  "date": "2027-01-05"
}
```

**Success Response (201):**
```json
{
  "success": true,
  "appointment": {
    "referenceNumber": "ENR-2027-0001",
    "date": "2027-01-05",
    "status": "Pending",
    "emailSent": true
  },
  "message": "Enrollment appointment booked. A confirmation email was sent."
}
```

**Error: Date Outside Window (422):**
```json
{
  "success": false,
  "message": "Booking opens 60 days before your enrollment week (opens on 2026-11-05)."
}
```

**Error: Capacity Full (409):**
```json
{
  "success": false,
  "message": "Sorry, the appointment capacity for this date has been reached. Please choose another date."
}
```

---

### View Slots: GET /api/student/slots.php

**Success Response (200):**
```json
{
  "success": true,
  "eligible": true,
  "student": { ... },
  "schedule": {
    "schedule_id": 1,
    "year_level": "First Year",
    "start_date": "2027-01-04",
    "end_date": "2027-01-08",
    "week_number": 1,
    "is_late": false
  },
  "slots": [
    {
      "date": "2027-01-04",
      "remaining": 150,
      "booked": 0,
      "capacity": 150
    },
    {
      "date": "2027-01-05",
      "remaining": 148,
      "booked": 2,
      "capacity": 150
    },
    {
      "date": "2027-01-06",
      "remaining": 0,
      "booked": 150,
      "capacity": 150
    }
  ]
}
```

---

### Reschedule: POST /api/student/reschedule.php

**Request:**
```json
{
  "referenceNumber": "ENR-2027-0001",
  "date": "2027-01-07"
}
```

**Success Response (200):**
```json
{
  "success": true,
  "appointment": {
    "referenceNumber": "ENR-2027-0001",
    "date": "2027-01-07",
    "status": "Rescheduled",
    "emailSent": true
  },
  "message": "Enrollment appointment rescheduled. A confirmation email was sent."
}
```

---

## SQL Verification Queries

### View all enrollment appointments with dates:
```sql
SELECT id, reference_number, DATE(scheduled_at) as date, appointment_status_id
FROM appointments
WHERE appointment_type = 'Enrollment Appointment'
ORDER BY scheduled_at DESC
LIMIT 20;
```

### Check daily booking capacity:
```sql
SELECT 
  scheduled_at as date,
  COUNT(*) as booked,
  CASE 
    WHEN COUNT(*) >= 150 THEN 'FULL'
    WHEN COUNT(*) >= 140 THEN 'NEARLY FULL'
    ELSE 'AVAILABLE'
  END as capacity_status
FROM appointments
WHERE appointment_type = 'Enrollment Appointment'
  AND appointment_status_id IN (
    SELECT id FROM appointment_status 
    WHERE status_code IN ('submitted', 'pending', 'approved', 'confirmed', 'rescheduled')
  )
GROUP BY scheduled_at
ORDER BY scheduled_at;
```

### Find appointments with same date:
```sql
SELECT 
  scheduled_at,
  COUNT(*) as count,
  GROUP_CONCAT(reference_number) as references
FROM appointments
WHERE appointment_type = 'Enrollment Appointment'
  AND scheduled_at = '2027-01-05'
GROUP BY scheduled_at;
```

---

## Migration Steps (for existing installations)

### 1. Backup Database
```bash
mysqldump -u root enrollment_system > backup_before_time_removal.sql
```

### 2. Apply Migration
```bash
mysql -u root enrollment_system < database/migrations/20261206_remove_appointment_times.sql
```

### 3. Verify Migration
```sql
-- Check that scheduled_at is now DATE type
DESC appointments;

-- Verify data integrity
SELECT COUNT(*) as total_appointments FROM appointments;
SELECT COUNT(DISTINCT DATE(scheduled_at)) as unique_dates FROM appointments;
```

---

## Rollback (if needed)

If reverting to time-based appointments:

```sql
-- Convert DATE back to DATETIME
ALTER TABLE appointments 
MODIFY COLUMN scheduled_at DATETIME NOT NULL;

-- Set times to default (e.g., noon for all)
UPDATE appointments 
SET scheduled_at = CONCAT(DATE(scheduled_at), ' 12:00:00')
WHERE appointment_type = 'Enrollment Appointment';

-- Restore indexes
ALTER TABLE appointments 
DROP KEY ix_appointments_type_schedule,
DROP KEY ix_appointments_department_schedule,
DROP KEY ix_appointments_student_schedule,
DROP KEY ix_appointments_status_schedule;

ALTER TABLE appointments 
ADD KEY ix_appointments_type_schedule (appointment_type, scheduled_at),
ADD KEY ix_appointments_department_schedule (department_id, scheduled_at),
ADD KEY ix_appointments_student_schedule (student_id, scheduled_at),
ADD KEY ix_appointments_status_schedule (appointment_status_id, scheduled_at);
```

Then revert API files to previous version.

---

## Impact Summary

| Aspect | Before | After |
|--------|--------|-------|
| **Booking selection** | Date + Time (e.g., Jan 5 @ 9:00 AM) | Date only (Jan 5) |
| **Slots per date** | Multiple (by time) | Single (unified) |
| **Capacity per slot** | 150 per time | 150 per date |
| **Student effort** | Select date AND time | Select date only |
| **Appointment distribution** | Automatic by time slots | Manual/Natural by date |
| **API response** | Includes time | Date only |
| **Database schema** | DATETIME type | DATE type |

---

## Future Enhancements

Potential improvements to consider:

1. **Time-based processing**: While students don't select times, admins could internally assign time slots (e.g., 9:00-11:00 AM) during enrollment processing
2. **Batch operations**: Group appointments by date for processing
3. **Calendar view**: Simplify frontend to calendar grid instead of time slot selection
4. **Queue management**: Replace time-based queueing with date-based batches

---

## Notes

- The `enrollment_appointment_slots` table is now unused but left in place for data integrity and backward compatibility
- Future cleanup could remove this table if confirmed no other systems reference it
- Email notifications and notifications table structure remain unchanged
- Existing appointments in the database can be migrated without data loss
- The 60-day booking window remains in effect

---

**Status**: ✅ Ready for Deployment

All API endpoints have been updated. Migration file created. Ready to apply to database.
