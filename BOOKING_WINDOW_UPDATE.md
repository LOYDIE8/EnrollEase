# Enrollment Booking Window Updated

## Change Summary
Updated the enrollment booking system to allow students to book appointments **30 days before** their enrollment week starts, instead of requiring them to wait until the enrollment week begins.

## What Changed

### Previous Behavior
- Students could only book appointments **during** their enrollment week
- Error message: "Booking has not opened yet for your year level (opens on [enrollment start date])"
- Example: First Year couldn't book until Jan 4, 2027 (when enrollment starts)

### New Behavior
- Students can book appointments **30 days before** their enrollment week starts
- More flexible scheduling window
- Less rush/congestion during the actual enrollment period
- Example: First Year can now book starting Dec 5, 2026 (30 days before Jan 4, 2027)

## New Booking Windows

| Year Level | Enrollment Period | Booking Opens |
|-----------|------------------|---------------|
| **First Year** | Jan 4-8, 2027 | Dec 5, 2026 |
| **Second Year** | Jan 11-15, 2027 | Dec 12, 2026 |
| **Third Year** | Jan 18-22, 2027 | Dec 19, 2026 |
| **Fourth Year** | Jan 25-29, 2027 | Dec 26, 2026 |
| **Late Enrollment** | Feb 1-5, 2027 | Jan 2, 2027 |

## Files Updated

✅ **api/student/book.php** (lines 108-118)
   - Calculates 30-day booking window before enrollment starts
   - Updates error message to reflect new booking open date
   - Allows booking to open early

✅ **api/student/slots.php** (lines 50-71)
   - Shows available slots with new booking window
   - Prevents showing slots before booking window opens
   - Updates error message for user clarity

✅ **api/student/reschedule.php** (lines 87-103)
   - Applies same 30-day booking window for rescheduling appointments
   - Ensures consistency across all booking operations

## Technical Details

### Implementation
The booking window is calculated using:
```php
$scheduleStartDate = new DateTime($schedule['start_date']);
$bookingOpenDate = $scheduleStartDate->sub(new DateInterval('P30D'))->format('Y-m-d');
```

This subtracts exactly 30 days from the enrollment start date.

### Appointment Validation
Students can still only book appointments within their assigned enrollment week:
- Minimum date: Enrollment week start date (e.g., Jan 4)
- Maximum date: Enrollment week end date (e.g., Jan 8)
- Booking window: Opens 30 days before (e.g., Dec 5)

## User Impact

✅ **More flexible booking** - 30 days to schedule an appointment
✅ **Better planning** - Students have more time to coordinate
✅ **Reduced congestion** - Staggered bookings across a wider timeframe
✅ **Same enrollment dates** - Actual enrollment still happens as scheduled
✅ **Clearer messaging** - User-friendly dates in error messages

## Testing

To verify the changes work correctly:

1. Check the current date and your year level
2. Try to access the booking page
3. Should see available slots if within the 30-day booking window
4. Should see message with correct booking open date if before that

Example for First Year (Jan 4-8 enrollment):
- Before Dec 5: "Booking opens 30 days before your enrollment week (opens on 2026-12-05)"
- Dec 5 - Jan 8: Can book appointments
- After Jan 8: "The enrollment booking window has ended"

## Configuration

To change the booking window (currently 30 days):

Edit the booking window in the three files:
1. `api/student/book.php` - Line 112
2. `api/student/slots.php` - Line 54
3. `api/student/reschedule.php` - Line 92

Change `P30D` to a different value:
- `P7D` = 7 days before
- `P14D` = 14 days before
- `P60D` = 60 days before
- etc.

---

**Updated**: December 6, 2026
**Deployment Status**: Ready for production
**Testing**: Recommended
