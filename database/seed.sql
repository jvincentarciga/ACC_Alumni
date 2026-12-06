-- ============================================================================
-- ACC Alumni Management System - optional demo data
-- Run AFTER schema.sql. Safe to run on a fresh database.
-- Demo alumni login : maria.santos@example.com / Alumni@123
-- Admin login       : admin / Admin@123
-- ============================================================================

USE acc_alumni;

INSERT INTO alumni_accounts (email, password_hash)
SELECT 'maria.santos@example.com',
       '$2y$10$ZS3wkZnprunUmGOsxHhWzeG9zsOdRabF0wRSyZkU2PUL.lNk.Y5zO'
WHERE NOT EXISTS (SELECT 1 FROM alumni_accounts WHERE email = 'maria.santos@example.com');

INSERT INTO alumni
  (reference_no, last_name, first_name, middle_name, suffix, gender, civil_status,
   date_of_birth, street_address, city_name, state_name, zip_code, country_code, country_name,
   contact_number, email, school_id, education_level,
   grade_level, strand, course, year_graduated, graduation_period,
   employment_status, job_title, employer_name, employment_updated_at, added_by)
VALUES
  ('ACC-2026-10001', 'Santos', 'Maria Clara', 'Reyes', NULL, 'Female', 'Single',
   '1998-05-14', 'Andagao', 'Kalibo', 'Aklan', '5600', 'PH', 'Philippines',
   '09171234567', 'maria.santos@example.com',
   'ACC-ELEM-2012-0145', 'Elementary', 'Grade 6', NULL, NULL, 2012, NULL,
   NULL, NULL, NULL, NULL, 'Alumni'),
  ('ACC-2026-10002', 'Santos', 'Maria Clara', 'Reyes', NULL, 'Female', 'Single',
   '1998-05-14', 'Andagao', 'Kalibo', 'Aklan', '5600', 'PH', 'Philippines',
   '09171234567', 'maria.santos@example.com',
   'ACC-COLL-2020-0231', 'College', NULL, NULL, 'BS Information Technology', 2020, '1st Semester',
   'Employed', 'Software Developer', 'Aklan Digital Solutions', NOW(), 'Alumni'),
  ('ACC-2026-10003', 'Reyes', 'John', 'Dela Cruz', 'Jr.', 'Male', 'Married',
   '1990-11-02', 'Poblacion', 'New Washington', 'Aklan', '5610', 'PH', 'Philippines',
   '09289876543', 'john.reyes@example.com',
   'ACC-JHS-2007-0088', 'Junior High School', 'Grade 10', NULL, NULL, 2007, NULL,
   NULL, NULL, NULL, NULL, 'Admin'),
  ('ACC-2026-10004', 'Dela Torre', 'Angela', NULL, NULL, 'Female', 'Single',
   '1995-02-20', 'Poblacion', 'Malinao', 'Aklan', '5606', 'PH', 'Philippines',
   '09051239876', 'angela.delatorre@example.com',
   'ACC-COLL-2017-0190', 'College', NULL, NULL, 'BS Accountancy', 2017, '2nd Semester',
   'Self-employed', 'Accounting Services Owner', 'DT Accounting Services', NOW(), 'Admin')
ON DUPLICATE KEY UPDATE reference_no = VALUES(reference_no);

INSERT INTO announcements (title, body, is_published, admin_id)
SELECT * FROM (
  SELECT 'Homecoming 2026: Save the Date' AS title,
         'The Aklan Catholic College Alumni Homecoming will be held on December 19, 2026 at the ACC Main Campus. Registration starts at 8:00 AM. Batch representatives may contact the Office of Student Affairs for table reservations. We look forward to welcoming you home.' AS body,
         1 AS is_published, 1 AS admin_id
  UNION ALL
  SELECT 'Alumni ID and Records Updating',
         'Alumni are encouraged to review their records in the system and upload a recent photo. Keeping your contact details and employment information current helps the college reach you for events and important announcements.',
         1, 1
) AS seed_announcements
WHERE NOT EXISTS (SELECT 1 FROM announcements);

INSERT INTO events (title, description, category, start_date, end_date, start_time, location, is_published, admin_id)
SELECT * FROM (
  SELECT 'Alumni Homecoming 2026' AS title,
         'A day of reunion, thanksgiving Mass, campus tour and a fellowship dinner for all ACC alumni from Kindergarten to College.' AS description,
         'Alumni Event' AS category,
         '2026-12-19' AS start_date,
         '2026-12-19' AS end_date,
         '08:00:00' AS start_time,
         'ACC Main Campus, GM Reyes Street, Kalibo' AS location,
         1 AS is_published, 1 AS admin_id
  UNION ALL
  SELECT 'Grand Alumni Career Talk',
         'Successful alumni share their career journeys with graduating students of the Senior High School and College departments.',
         'School Event',
         '2027-01-22',
         '2027-01-22',
         '13:30:00',
         'ACC Gymnasium',
         1, 1
) AS seed_events
WHERE NOT EXISTS (SELECT 1 FROM events);

INSERT INTO messages (account_id, sender, body, is_read, created_at)
SELECT a.id, 'Alumni', 'Good day! How can I request an official transcript of my records?', 0, NOW() - INTERVAL 2 HOUR
FROM alumni_accounts a
WHERE a.email = 'maria.santos@example.com'
  AND NOT EXISTS (SELECT 1 FROM messages m WHERE m.account_id = a.id);

INSERT INTO messages (account_id, sender, body, is_read, created_at)
SELECT a.id, 'Admin', 'Good day, Maria! Please visit the Registrar and bring one valid ID. You may also message us here for the requirements.', 1, NOW() - INTERVAL 1 HOUR
FROM alumni_accounts a
WHERE a.email = 'maria.santos@example.com'
  AND (SELECT COUNT(*) FROM messages m WHERE m.account_id = a.id) = 1;

INSERT INTO activity_logs (admin_id, action, alumni_id, created_at)
SELECT 1, 'Added alumni record for John Reyes (Junior High School)', a.id, NOW() - INTERVAL 3 DAY
FROM alumni a
WHERE a.reference_no = 'ACC-2026-10003'
  AND NOT EXISTS (SELECT 1 FROM activity_logs);

INSERT INTO activity_logs (admin_id, action, alumni_id, created_at)
SELECT 1, 'Posted announcement: Homecoming 2026: Save the Date', NULL, NOW() - INTERVAL 2 DAY
WHERE NOT EXISTS (SELECT 1 FROM activity_logs WHERE action LIKE 'Posted announcement:%');

INSERT INTO edit_history
  (account_id, email, record_id, field_label, old_value, new_value, edited_by, admin_id, created_at)
SELECT acc.id, a.email, a.id, 'Job Title', NULL, 'Software Developer', 'Alumni', NULL, NOW() - INTERVAL 5 DAY
FROM alumni a
LEFT JOIN alumni_accounts acc ON acc.email = a.email
WHERE a.reference_no = 'ACC-2026-10002'
  AND NOT EXISTS (SELECT 1 FROM edit_history);
