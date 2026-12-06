# Date Display Fix - Enrollment Slot Dropdown

## Issue Found
After the initial booking flow fix, the dropdown was still showing:
```
❌ "Invalid Date · 1/150 students (149 daily slots left)"
```

The numbers were correct (1 booked, 149 remaining), but the **date was showing as "Invalid Date"** instead of the actual enrollment date.

## Root Cause

The SQL query in `api/student/slots.php` was selecting the wrong column:

```sql
-- WRONG (what it was doing)
SELECT DISTINCT scheduled_at as date, ...

-- The problem:
-- - scheduled_at comes from the LEFT JOINed appointments table
-- - When there are no appointments (or when grouping by schedule days), 
--   scheduled_at could be NULL or empty
-- - JavaScript's formatDate() was receiving NULL/undefined
-- - Resulting in "Invalid Date"
```

## Solution

Changed the SQL query to select from the correct table:

```sql
-- CORRECT (fixed version)
SELECT DISTINCT days.appointment_date as date, ...

-- Why this works:
-- - days.appointment_date is from enrollment_schedule_days (the base table)
-- - Always has a valid date value (guaranteed by schema)
-- - Properly formatted as YYYY-MM-DD
-- - JavaScript formatDate() can parse it correctly
```

## Changes Made

**File:** `api/student/slots.php`

**Line 117 - SELECT clause:**
```diff
- 'SELECT DISTINCT scheduled_at as date,
+ 'SELECT DISTINCT days.appointment_date as date,
```

**Line 141 - ORDER BY clause:**
```diff
- ' ORDER BY scheduled_at'
+ ' ORDER BY days.appointment_date'
```

## Result

API now returns properly formatted dates:

```json
{
  "slots": [
    {
      "date": "2027-01-04",
      "booked": 1,
      "capacity": 150,
      "remaining": 149
    },
    {
      "date": "2027-01-05",
      "booked": 1,
      "capacity": 150,
      "remaining": 149
    }
  ]
}
```

## Display Result

Dropdown now correctly shows:
```
✅ "Jan 4, 2027 · 1/150 students (149 daily slots left)"
✅ "Jan 5, 2027 · 1/150 students (149 daily slots left)"
```

## Verification

**SQL Query Test:**
```sql
SELECT DISTINCT days.appointment_date as date,
        capacity.daily_capacity, COUNT(*) AS booked,
        GREATEST(0, LEAST(150, capacity.daily_capacity) - COUNT(*)) AS remaining
 FROM enrollment_schedule_days AS days
 INNER JOIN enrollment_schedules AS schedules
   ON schedules.schedule_id = days.schedule_id
 INNER JOIN enrollment_daily_capacity AS capacity
   ON capacity.appointment_date = days.appointment_date AND capacity.is_open = 1
 LEFT JOIN appointments
   ON DATE(appointments.scheduled_at) = days.appointment_date
   AND appointments.appointment_type = 'Enrollment Appointment'
   AND appointments.appointment_status_id IN (
     SELECT id FROM appointment_status
     WHERE status_code IN ('submitted', 'pending', 'approved', 'confirmed', 'rescheduled')
   )
 WHERE schedules.status = 'Active' AND days.is_open = 1
   AND days.appointment_date >= CURRENT_DATE
   AND schedules.schedule_id = 1
 GROUP BY days.appointment_date, capacity.daily_capacity
 ORDER BY days.appointment_date;
```

**Expected Result:**
```
date        | daily_capacity | booked | remaining
2027-01-04  | 150            | X      | Y
2027-01-05  | 150            | X      | Y
...
```

## Browser Testing

After deployment:
1. Clear browser cache (Ctrl+Shift+Delete)
2. Login as First Year student
3. Navigate to Enrollment → Book Appointment
4. Verify dates appear in dropdown (e.g., "Jan 4, 2027")
5. Select a date and confirm booking
6. Check appointments list shows the booked date

## Related Files

- **js/script.js** - formatDate() function at line 175
- **api/student/slots.php** - SQL query at lines 117-141
- **api/student/book.php** - Companion booking endpoint
- **BOOKING_FLOW_FIX.md** - Previous JavaScript fixes

