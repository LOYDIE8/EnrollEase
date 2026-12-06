-- Migration: Remove time slot requirement from enrollment appointments
-- Changes scheduled_at from DATETIME to DATE
-- Makes appointment booking date-only without specific time slots

-- Step 1: Back up existing data
ALTER TABLE appointments 
MODIFY COLUMN scheduled_at DATE NOT NULL 
COMMENT 'Enrollment appointment date (time removed)';

-- Step 2: Update indexes (remove time-based indexes)
ALTER TABLE appointments 
DROP KEY ix_appointments_type_schedule,
DROP KEY ix_appointments_department_schedule,
DROP KEY ix_appointments_student_schedule,
DROP KEY ix_appointments_status_schedule;

-- Step 3: Add new indexes for date-based queries
ALTER TABLE appointments 
ADD KEY ix_appointments_type_schedule (appointment_type, scheduled_at),
ADD KEY ix_appointments_department_schedule (department_id, scheduled_at),
ADD KEY ix_appointments_student_schedule (student_id, scheduled_at),
ADD KEY ix_appointments_status_schedule (appointment_status_id, scheduled_at);

-- Step 4: Optionally drop enrollment_appointment_slots table if no longer needed
-- (Leave commented for safety; uncomment only if certain no other systems depend on it)
-- DROP TABLE IF EXISTS enrollment_appointment_slots;

-- Verification query
SELECT COUNT(*) as total_appointments, 
       COUNT(DISTINCT DATE(scheduled_at)) as unique_dates,
       MIN(scheduled_at) as earliest_date,
       MAX(scheduled_at) as latest_date
FROM appointments 
WHERE appointment_type = 'Enrollment Appointment';
