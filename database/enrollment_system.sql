-- Local test fixtures for the canonical schema in database/schema.sql.
-- 30 BSIT 3rd Year test accounts with realistic collegiate grades (1.00 - 2.25 scale).
-- Note: 10 unregistered BSIT students remain in enrolled_student_registry for live demo registration.
-- Default password for all student accounts: Student123!
USE enrollment_system;

START TRANSACTION;

-- Default administrator account for local development:
-- Username: admin / Password: Admin123! or Admin-Enrollment-2026!
INSERT INTO users (username, email, password_hash, first_name, last_name, account_type)
SELECT 'admin', 'admin@example.com', '$2y$10$B6Z/MigPBf.OrFRE8osmAOpk0YoKFUoYy82DI892YfaMh3V.q0Bk.', 'System', 'Admin', 'admin'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM users WHERE username = 'admin' OR email = 'admin@example.com');

INSERT INTO admins (user_id, role_id, department_id, is_active)
SELECT u.id, r.id, NULL, 1 FROM users u JOIN roles r ON r.role_key = 'SHARED_ADMIN'
WHERE u.username = 'admin' AND NOT EXISTS (SELECT 1 FROM admins WHERE user_id = u.id);

-- 30 BSIT 3rd Year Student User Accounts
INSERT INTO users (email, password_hash, first_name, last_name, phone, account_type)
VALUES
  ('nean.abenasa.859@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Nean', 'Abenasa', '09123456789', 'student'),
  ('johnneil.alarde.541@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'John Neil', 'Alarde', '09123456789', 'student'),
  ('christine.alcantara.897@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Christine', 'Alcantara', '09123456789', 'student'),
  ('cyvincejade.arreglo.154@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Cyvince Jade', 'Arreglo', '09123456789', 'student'),
  ('marioiii.arreglo.972@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Mario III', 'Arreglo', '09123456789', 'student'),
  ('ronaliza.arreglo.986@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Ronaliza', 'Arreglo', '09123456789', 'student'),
  ('ashleyjen.arriesgado.545@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Ashley Jen', 'Arriesgado', '09123456789', 'student'),
  ('julles.asis.834@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Julles', 'Asis', '09123456789', 'student'),
  ('trisha.bacia.033@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Trisha', 'Bacia', '09123456789', 'student'),
  ('elaisa.baquir.060@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Elaisa', 'Baquir', '09123456789', 'student'),
  ('dustinramech.bensig.300@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Dustin Ramech', 'Bensig', '09123456789', 'student'),
  ('lyramae.bersales.745@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Lyra Mae', 'Bersales', '09123456789', 'student'),
  ('jelinaanne.bokingkito.129@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Jelina Anne', 'Bokingkito', '09123456789', 'student'),
  ('lhiracassandra.brion.025@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Lhira Cassandra', 'Brion', '09123456789', 'student'),
  ('lloyd.capecenio.339@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Lloyd', 'Capecenio', '09123456789', 'student'),
  ('jhonlester.casinillo.124@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Jhon Lester', 'Casinillo', '09123456789', 'student'),
  ('jea.diaz.514@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Jea', 'Diaz', '09123456789', 'student'),
  ('samuelmasahide.dormentes.960@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Samuel Masahide', 'Dormentes', '09123456789', 'student'),
  ('elaizamae.flores.454@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Elaiza Mae', 'Flores', '09123456789', 'student'),
  ('vinceahron.gulfan.675@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Vince Ahron', 'Gulfan', '09123456789', 'student'),
  ('lorence.inot.426@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Lorence', 'Inot', '09123456789', 'student'),
  ('jico.limbago.349@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Jico', 'Limbago', '09123456789', 'student'),
  ('ianelfred.maquilan.799@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Ian Elfred', 'Maquilan', '09123456789', 'student'),
  ('eugenioiv.milla.988@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Eugenio IV', 'Milla', '09123456789', 'student'),
  ('earljasper.monio.170@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Earl Jasper', 'Moniño', '09123456789', 'student'),
  ('ashtonjhuroid.notarte.556@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Ashton Jhuroid', 'Notarte', '09123456789', 'student'),
  ('rj.olinares.132@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Rj', 'Olinares', '09123456789', 'student'),
  ('reigner.pepito.677@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Reigner', 'Pepito', '09123456789', 'student'),
  ('christian.potot.365@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Christian', 'Potot', '09123456789', 'student'),
  ('alexander.resula.185@ctu.edu.ph', '$2y$10$1gA7abQrerXI/in0rYsLFOhFOgXazPGUGAKEfopA7k.t6.fLlfUWq', 'Alexander', 'Resula', '09123456789', 'student')
ON DUPLICATE KEY UPDATE first_name = VALUES(first_name), last_name = VALUES(last_name), email = VALUES(email);

-- Student Profiles linked to CodeTech Department & Daanbantayan Campus
INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8245859', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'nean.abenasa.859@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8244541', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'johnneil.alarde.541@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8248897', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'christine.alcantara.897@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8249154', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'cyvincejade.arreglo.154@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8245972', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'marioiii.arreglo.972@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8248986', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'ronaliza.arreglo.986@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8249545', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'ashleyjen.arriesgado.545@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8245834', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'julles.asis.834@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8245033', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'trisha.bacia.033@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8249060', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'elaisa.baquir.060@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8248300', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'dustinramech.bensig.300@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8243745', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'lyramae.bersales.745@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8247129', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'jelinaanne.bokingkito.129@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8247025', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'lhiracassandra.brion.025@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8244339', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'lloyd.capecenio.339@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8243124', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'jhonlester.casinillo.124@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8248514', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'jea.diaz.514@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8246960', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'samuelmasahide.dormentes.960@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8248454', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'elaizamae.flores.454@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8243675', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'vinceahron.gulfan.675@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8247426', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'lorence.inot.426@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8248349', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'jico.limbago.349@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8247799', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'ianelfred.maquilan.799@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8244988', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'eugenioiv.milla.988@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8247170', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'earljasper.monio.170@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8243556', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'ashtonjhuroid.notarte.556@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8246132', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'rj.olinares.132@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8246677', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'reigner.pepito.677@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8243365', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'christian.potot.365@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

INSERT INTO students (user_id, student_number, middle_name, program, year_level, campus_id, department_id, academic_status, student_status)
SELECT users.id, '8247185', NULL, 'BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY', '3rd Year', 1, 1, 'Regular', 'Active'
FROM users WHERE users.email = 'alexander.resula.185@ctu.edu.ph'
ON DUPLICATE KEY UPDATE program = VALUES(program), year_level = VALUES(year_level);

-- Required BSIT 3rd Year Subjects: PC315, PC315L, PC316, PC317, PC3180, GEE-FE
INSERT INTO student_enrollment_subjects (student_id, subject, is_required)
SELECT s.id, subj.subject, 1
FROM students s
CROSS JOIN (
  SELECT 'PC315' AS subject UNION ALL SELECT 'PC315L' UNION ALL SELECT 'PC316' UNION ALL
  SELECT 'PC317' UNION ALL SELECT 'PC3180' UNION ALL SELECT 'GEE-FE'
) AS subj
WHERE s.student_number LIKE '824%' AND CAST(s.student_number AS UNSIGNED) >= 8243000
ON DUPLICATE KEY UPDATE is_required = 1;

-- Collegiate Grades (1.00 - 2.25 scale)
INSERT INTO grades (student_id, subject, grade, grade_status)
SELECT s.id, g_data.subject, g_data.grade, g_data.grade_status
FROM (
  SELECT '8243124' AS student_number, 'GEE-FE' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243124' AS student_number, 'PC315' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243124' AS student_number, 'PC315L' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243124' AS student_number, 'PC316' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243124' AS student_number, 'PC317' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243124' AS student_number, 'PC3180' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243365' AS student_number, 'GEE-FE' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243365' AS student_number, 'PC315' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243365' AS student_number, 'PC315L' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243365' AS student_number, 'PC316' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243365' AS student_number, 'PC317' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243365' AS student_number, 'PC3180' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243556' AS student_number, 'GEE-FE' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243556' AS student_number, 'PC315' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243556' AS student_number, 'PC315L' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243556' AS student_number, 'PC316' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243556' AS student_number, 'PC317' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243556' AS student_number, 'PC3180' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243675' AS student_number, 'GEE-FE' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243675' AS student_number, 'PC315' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243675' AS student_number, 'PC315L' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243675' AS student_number, 'PC316' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243675' AS student_number, 'PC317' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243675' AS student_number, 'PC3180' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243745' AS student_number, 'GEE-FE' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243745' AS student_number, 'PC315' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243745' AS student_number, 'PC315L' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243745' AS student_number, 'PC316' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243745' AS student_number, 'PC317' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8243745' AS student_number, 'PC3180' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244339' AS student_number, 'GEE-FE' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244339' AS student_number, 'PC315' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244339' AS student_number, 'PC315L' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244339' AS student_number, 'PC316' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244339' AS student_number, 'PC317' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244339' AS student_number, 'PC3180' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244541' AS student_number, 'GEE-FE' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244541' AS student_number, 'PC315' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244541' AS student_number, 'PC315L' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244541' AS student_number, 'PC316' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244541' AS student_number, 'PC317' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244541' AS student_number, 'PC3180' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244988' AS student_number, 'GEE-FE' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244988' AS student_number, 'PC315' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244988' AS student_number, 'PC315L' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244988' AS student_number, 'PC316' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244988' AS student_number, 'PC317' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8244988' AS student_number, 'PC3180' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245033' AS student_number, 'GEE-FE' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245033' AS student_number, 'PC315' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245033' AS student_number, 'PC315L' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245033' AS student_number, 'PC316' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245033' AS student_number, 'PC317' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245033' AS student_number, 'PC3180' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245834' AS student_number, 'GEE-FE' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245834' AS student_number, 'PC315' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245834' AS student_number, 'PC315L' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245834' AS student_number, 'PC316' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245834' AS student_number, 'PC317' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245834' AS student_number, 'PC3180' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245859' AS student_number, 'GEE-FE' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245859' AS student_number, 'PC315' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245859' AS student_number, 'PC315L' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245859' AS student_number, 'PC316' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245859' AS student_number, 'PC317' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245859' AS student_number, 'PC3180' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245972' AS student_number, 'GEE-FE' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245972' AS student_number, 'PC315' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245972' AS student_number, 'PC315L' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245972' AS student_number, 'PC316' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245972' AS student_number, 'PC317' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8245972' AS student_number, 'PC3180' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246132' AS student_number, 'GEE-FE' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246132' AS student_number, 'PC315' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246132' AS student_number, 'PC315L' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246132' AS student_number, 'PC316' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246132' AS student_number, 'PC317' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246132' AS student_number, 'PC3180' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246677' AS student_number, 'GEE-FE' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246677' AS student_number, 'PC315' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246677' AS student_number, 'PC315L' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246677' AS student_number, 'PC316' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246677' AS student_number, 'PC317' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246677' AS student_number, 'PC3180' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246960' AS student_number, 'GEE-FE' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246960' AS student_number, 'PC315' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246960' AS student_number, 'PC315L' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246960' AS student_number, 'PC316' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246960' AS student_number, 'PC317' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8246960' AS student_number, 'PC3180' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247025' AS student_number, 'GEE-FE' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247025' AS student_number, 'PC315' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247025' AS student_number, 'PC315L' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247025' AS student_number, 'PC316' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247025' AS student_number, 'PC317' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247025' AS student_number, 'PC3180' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247129' AS student_number, 'GEE-FE' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247129' AS student_number, 'PC315' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247129' AS student_number, 'PC315L' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247129' AS student_number, 'PC316' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247129' AS student_number, 'PC317' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247129' AS student_number, 'PC3180' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247170' AS student_number, 'GEE-FE' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247170' AS student_number, 'PC315' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247170' AS student_number, 'PC315L' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247170' AS student_number, 'PC316' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247170' AS student_number, 'PC317' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247170' AS student_number, 'PC3180' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247185' AS student_number, 'GEE-FE' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247185' AS student_number, 'PC315' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247185' AS student_number, 'PC315L' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247185' AS student_number, 'PC316' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247185' AS student_number, 'PC317' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247185' AS student_number, 'PC3180' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247426' AS student_number, 'GEE-FE' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247426' AS student_number, 'PC315' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247426' AS student_number, 'PC315L' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247426' AS student_number, 'PC316' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247426' AS student_number, 'PC317' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247426' AS student_number, 'PC3180' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247799' AS student_number, 'GEE-FE' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247799' AS student_number, 'PC315' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247799' AS student_number, 'PC315L' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247799' AS student_number, 'PC316' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247799' AS student_number, 'PC317' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8247799' AS student_number, 'PC3180' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248300' AS student_number, 'GEE-FE' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248300' AS student_number, 'PC315' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248300' AS student_number, 'PC315L' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248300' AS student_number, 'PC316' AS subject, NULL AS grade, 'incomplete' AS grade_status UNION ALL
  SELECT '8248300' AS student_number, 'PC317' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248300' AS student_number, 'PC3180' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248349' AS student_number, 'GEE-FE' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248349' AS student_number, 'PC315' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248349' AS student_number, 'PC315L' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248349' AS student_number, 'PC316' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248349' AS student_number, 'PC317' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248349' AS student_number, 'PC3180' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248454' AS student_number, 'GEE-FE' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248454' AS student_number, 'PC315' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248454' AS student_number, 'PC315L' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248454' AS student_number, 'PC316' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248454' AS student_number, 'PC317' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248454' AS student_number, 'PC3180' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248514' AS student_number, 'GEE-FE' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248514' AS student_number, 'PC315' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248514' AS student_number, 'PC315L' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248514' AS student_number, 'PC316' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248514' AS student_number, 'PC317' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248514' AS student_number, 'PC3180' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248897' AS student_number, 'GEE-FE' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248897' AS student_number, 'PC315' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248897' AS student_number, 'PC315L' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248897' AS student_number, 'PC316' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248897' AS student_number, 'PC317' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248897' AS student_number, 'PC3180' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248986' AS student_number, 'GEE-FE' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248986' AS student_number, 'PC315' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248986' AS student_number, 'PC315L' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248986' AS student_number, 'PC316' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248986' AS student_number, 'PC317' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8248986' AS student_number, 'PC3180' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249060' AS student_number, 'GEE-FE' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249060' AS student_number, 'PC315' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249060' AS student_number, 'PC315L' AS subject, 2.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249060' AS student_number, 'PC316' AS subject, 2.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249060' AS student_number, 'PC317' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249060' AS student_number, 'PC3180' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249154' AS student_number, 'GEE-FE' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249154' AS student_number, 'PC315' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249154' AS student_number, 'PC315L' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249154' AS student_number, 'PC316' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249154' AS student_number, 'PC317' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249154' AS student_number, 'PC3180' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249545' AS student_number, 'GEE-FE' AS subject, 1.75 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249545' AS student_number, 'PC315' AS subject, 1.00 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249545' AS student_number, 'PC315L' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249545' AS student_number, 'PC316' AS subject, 1.25 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249545' AS student_number, 'PC317' AS subject, 1.50 AS grade, 'complete' AS grade_status UNION ALL
  SELECT '8249545' AS student_number, 'PC3180' AS subject, 1.50 AS grade, 'complete' AS grade_status
) AS g_data
JOIN students s ON s.student_number = g_data.student_number
ON DUPLICATE KEY UPDATE grade = VALUES(grade), grade_status = VALUES(grade_status);

-- Financial Records: Cleared (0.00) except Cyvince Jade Arreglo (8249154: ₱3,500 unpaid)
INSERT INTO financial_records (student_id, balance, payment_status, description)
SELECT s.id, 0.00, 'paid', 'Tuition & Fees Clearance'
FROM students s
WHERE s.student_number LIKE '824%' AND CAST(s.student_number AS UNSIGNED) >= 8243000 AND s.student_number <> '8249154';

INSERT INTO financial_records (student_id, balance, payment_status, description)
SELECT s.id, 3500.00, 'unpaid', 'Laboratory & Tuition Balance - 2nd Sem'
FROM students s WHERE s.student_number = '8249154';

-- Document Verifications (All verified except Ashley Jen Arriesgado 8249545)
INSERT INTO student_enrollment_documents (student_id, document_type_id, status)
SELECT s.id, dt.id, CASE WHEN s.student_number = '8249545' AND dt.id = 1 THEN 'missing' ELSE 'verified' END
FROM students s
CROSS JOIN enrollment_document_types dt
WHERE s.student_number LIKE '824%' AND CAST(s.student_number AS UNSIGNED) >= 8243000 AND dt.is_active = 1 AND dt.is_required = 1
ON DUPLICATE KEY UPDATE status = VALUES(status);

-- Unresolved Requirement for Ashley Jen Arriesgado (8249545)
INSERT INTO student_enrollment_requirements (student_id, requirement_name, status, blocks_enrollment)
SELECT s.id, 'Official Transcript of Records (TOR)', 'unresolved', 1
FROM students s WHERE s.student_number = '8249545';

-- Active Administrative Hold for John Neil Alarde (8244541)
INSERT INTO enrollment_holds (student_id, reason, status)
SELECT s.id, 'Registrar Clearance: Outstanding Library Property & Clearance Deficiencies', 'active'
FROM students s WHERE s.student_number = '8244541';

COMMIT;
