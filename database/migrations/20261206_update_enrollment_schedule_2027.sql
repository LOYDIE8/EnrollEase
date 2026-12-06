-- Migration: Update enrollment schedule dates to January 4, 2027
-- Date: 2026-12-06
-- Description: Changes enrollment schedule dates from November/December 2026 to January/February 2027
-- For all year levels (First Year through Late Enrollment)

-- Backup existing schedules (optional, can be removed)
-- SELECT * FROM enrollment_schedules WHERE start_date >= '2026-11-09' AND start_date <= '2026-12-11';

-- Update enrollment schedules
UPDATE enrollment_schedules SET
  start_date = '2027-01-04',
  end_date = '2027-01-08'
WHERE year_level = 'First Year' AND week_number = 1;

UPDATE enrollment_schedules SET
  start_date = '2027-01-11',
  end_date = '2027-01-15'
WHERE year_level = 'Second Year' AND week_number = 2;

UPDATE enrollment_schedules SET
  start_date = '2027-01-18',
  end_date = '2027-01-22'
WHERE year_level = 'Third Year' AND week_number = 3;

UPDATE enrollment_schedules SET
  start_date = '2027-01-25',
  end_date = '2027-01-29'
WHERE year_level = 'Fourth Year' AND week_number = 4;

UPDATE enrollment_schedules SET
  start_date = '2027-02-01',
  end_date = '2027-02-05'
WHERE year_level = 'Late Enrollment' AND week_number = 5;

-- Note: If enrollment_schedule_days or enrollment_daily_capacity tables have existing data,
-- they may need to be regenerated from the updated enrollment_schedules.
-- This depends on how your application populates those tables.

-- Verify the update
SELECT year_level, week_number, start_date, end_date, status
FROM enrollment_schedules
ORDER BY week_number;
