-- ============================================================================
-- ACC Alumni Management System
-- Database schema (MySQL 5.7+ / MariaDB 10.4+)
-- Database: acc_alumni
-- ============================================================================

CREATE DATABASE IF NOT EXISTS acc_alumni
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE acc_alumni;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- Table 4.0 courses
-- Official undergraduate programs. This table is the single source of truth
-- for every Course / Program dropdown and for backend validation. Alumni rows
-- store the canonical `name` in their `course` column.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS courses (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  code VARCHAR(20) NOT NULL,
  name VARCHAR(150) NOT NULL,
  sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uq_courses_code (code),
  UNIQUE KEY uq_courses_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO courses (code, name, sort_order) VALUES
  ('BSED-ENG',   'Bachelor of Secondary Education - Major in English', 1),
  ('BSED-FIL',   'Bachelor of Secondary Education - Major in Filipino', 2),
  ('BSED-MATH',  'Bachelor of Secondary Education - Major in Mathematics', 3),
  ('BSED-SCI',   'Bachelor of Secondary Education - Major in Science', 4),
  ('BEED',       'Bachelor of Elementary Education', 5),
  ('AB-ENG',     'Bachelor of Arts in English Language', 6),
  ('AB-POLSSCI', 'Bachelor of Arts in Political Science', 7),
  ('BS-CRIM',    'BS Criminology', 8),
  ('BS-NURS',    'BS Nursing', 9),
  ('BSBA-MM',    'BS Business Administration - Major in Marketing Management', 10),
  ('BSBA-HRM',   'BS Business Administration - Major in Human Resource Management', 11),
  ('BSBA-OM',    'BS Business Administration - Major in Operations Management', 12),
  ('BSBA-FM',    'BS Business Administration - Major in Financial Management', 13),
  ('BSHM',       'BS Hospitality Management', 14),
  ('BSHM-CUL',   'BS Hospitality Management (Culinary Arts)', 15),
  ('BSTM',       'BS Tourism Management', 16),
  ('BSA',        'BS Accountancy', 17),
  ('BS-AIS',     'BS Accounting Information System', 18),
  ('BSCS',       'BS Computer Science', 20),
  ('BSIT',       'BS Information Technology', 21),
  ('MAED',       'Master of Arts in Education', 22),
  ('MBA',        'Master in Business Administration', 23),
  ('JD',         'Juris Doctor', 24),
  ('TECP',       'Teacher Education Certificate Program', 25);

-- ----------------------------------------------------------------------------
-- Table 4.0a countries / states / cities
-- Global location directory imported from GeoNames (see database/locations).
-- `states` holds first-level regions; for the Philippines it holds provinces
-- (admin2) so the address hierarchy reads City -> Province -> Country.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS countries (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  iso2 CHAR(2) NOT NULL,
  iso3 CHAR(3) DEFAULT NULL,
  name VARCHAR(100) NOT NULL,
  phone_code VARCHAR(20) DEFAULT NULL,
  postal_code_format VARCHAR(100) DEFAULT NULL,
  postal_code_regex VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_countries_iso2 (iso2),
  KEY idx_countries_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS states (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  country_id SMALLINT UNSIGNED NOT NULL,
  code VARCHAR(20) NOT NULL,
  name VARCHAR(150) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_states_code (code),
  UNIQUE KEY uq_states_country_name (country_id, name),
  KEY idx_states_country (country_id, name),
  CONSTRAINT fk_states_country FOREIGN KEY (country_id)
    REFERENCES countries (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cities (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  state_id INT UNSIGNED NOT NULL,
  name VARCHAR(150) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_cities_state_name (state_id, name),
  KEY idx_cities_state (state_id, name),
  KEY idx_cities_name (name),
  CONSTRAINT fk_cities_state FOREIGN KEY (state_id)
    REFERENCES states (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.1 alumni
-- One row per education level completed by a person. Personal information is
-- repeated across the records that share the same email address.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS alumni (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  reference_no VARCHAR(30) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  first_name VARCHAR(100) NOT NULL,
  middle_name VARCHAR(100) DEFAULT NULL,
  suffix VARCHAR(20) DEFAULT NULL,
  gender VARCHAR(20) NOT NULL,
  civil_status VARCHAR(20) DEFAULT NULL,
  date_of_birth DATE NOT NULL,
  street_address VARCHAR(255) DEFAULT NULL,
  city_name VARCHAR(150) DEFAULT NULL,
  state_name VARCHAR(150) DEFAULT NULL,
  zip_code VARCHAR(20) DEFAULT NULL,
  country_code CHAR(2) DEFAULT NULL,
  country_name VARCHAR(100) DEFAULT NULL,
  contact_number VARCHAR(20) DEFAULT NULL,
  email VARCHAR(150) DEFAULT NULL,
  school_id VARCHAR(30) DEFAULT NULL,
  education_level VARCHAR(30) NOT NULL,
  grade_level VARCHAR(20) DEFAULT NULL,
  strand VARCHAR(50) DEFAULT NULL,
  course VARCHAR(150) DEFAULT NULL,
  year_graduated YEAR NOT NULL,
  graduation_period VARCHAR(30) DEFAULT NULL,
  profile_picture VARCHAR(255) DEFAULT NULL,
  employment_status VARCHAR(30) DEFAULT NULL,
  job_title VARCHAR(100) DEFAULT NULL,
  employer_name VARCHAR(150) DEFAULT NULL,
  employment_updated_at DATETIME DEFAULT NULL,
  added_by VARCHAR(20) NOT NULL DEFAULT 'Alumni',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_alumni_reference (reference_no),
  UNIQUE KEY uq_alumni_email_level (email, education_level),
  UNIQUE KEY uq_alumni_school_level (school_id, education_level),
  KEY idx_alumni_email (email),
  KEY idx_alumni_name (last_name, first_name),
  KEY idx_alumni_school_id (school_id),
  KEY idx_alumni_level (education_level),
  KEY idx_alumni_year (year_graduated),
  KEY idx_alumni_employment (employment_status),
  KEY idx_alumni_country (country_name),
  KEY idx_alumni_city (city_name),
  KEY idx_alumni_zip (zip_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.2 alumni_accounts
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS alumni_accounts (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  email VARCHAR(150) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_accounts_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.3 email_verifications
-- Pending registration / password-reset data, kept only until the code is
-- confirmed or expires. purpose = registration | reset
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS email_verifications (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  email VARCHAR(150) NOT NULL,
  code_hash VARCHAR(255) NOT NULL,
  form_data TEXT NOT NULL,
  picture_path VARCHAR(255) DEFAULT NULL,
  purpose VARCHAR(20) NOT NULL DEFAULT 'registration',
  expires_at DATETIME NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_verifications_email (email, purpose)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.8 admins
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS admins (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  username VARCHAR(50) NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(150) DEFAULT NULL,
  avatar_path VARCHAR(255) DEFAULT NULL,
  password_hash VARCHAR(255) NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_admins_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.10 profile_claims
-- Manual profile-claim requests (and their one-time access tokens) submitted
-- when biographical matching does not identify an unclaimed record.
-- status = pending | approved | rejected | used
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS profile_claims (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  matched_alumni_id INT UNSIGNED DEFAULT NULL,
  first_name VARCHAR(100) NOT NULL,
  middle_name VARCHAR(100) DEFAULT NULL,
  last_name VARCHAR(100) NOT NULL,
  suffix VARCHAR(20) DEFAULT NULL,
  date_of_birth DATE NOT NULL,
  education_level VARCHAR(40) DEFAULT NULL,
  course VARCHAR(150) DEFAULT NULL,
  strand VARCHAR(100) DEFAULT NULL,
  year_graduated YEAR NOT NULL,
  student_id_hint VARCHAR(30) DEFAULT NULL,
  email VARCHAR(150) NOT NULL,
  contact_number VARCHAR(20) DEFAULT NULL,
  notes TEXT DEFAULT NULL,
  document_path VARCHAR(255) DEFAULT NULL,
  document_name VARCHAR(150) DEFAULT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'pending',
  review_notes TEXT DEFAULT NULL,
  token_hash CHAR(64) DEFAULT NULL,
  token_expires_at DATETIME DEFAULT NULL,
  reviewed_by INT UNSIGNED DEFAULT NULL,
  reviewed_at DATETIME DEFAULT NULL,
  used_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_claims_status (status, created_at),
  KEY idx_claims_email (email),
  KEY idx_claims_token (token_hash),
  CONSTRAINT fk_claims_alumni FOREIGN KEY (matched_alumni_id) REFERENCES alumni (id) ON DELETE SET NULL,
  CONSTRAINT fk_claims_admin FOREIGN KEY (reviewed_by) REFERENCES admins (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.4 messages
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS messages (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id INT UNSIGNED NOT NULL,
  sender VARCHAR(20) NOT NULL,
  body TEXT NOT NULL,
  attachment_path VARCHAR(255) DEFAULT NULL,
  is_read TINYINT(1) NOT NULL DEFAULT 0,
  edited_at DATETIME DEFAULT NULL,
  deleted_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_messages_account (account_id, created_at),
  KEY idx_messages_unread (account_id, is_read),
  CONSTRAINT fk_messages_account FOREIGN KEY (account_id)
    REFERENCES alumni_accounts (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.5 edit_history
-- record_id is NULL for changes to shared personal information.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS edit_history (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id INT UNSIGNED DEFAULT NULL,
  email VARCHAR(150) NOT NULL,
  record_id INT UNSIGNED DEFAULT NULL,
  field_label VARCHAR(100) NOT NULL,
  old_value VARCHAR(255) DEFAULT NULL,
  new_value VARCHAR(255) DEFAULT NULL,
  edited_by VARCHAR(20) NOT NULL,
  admin_id INT UNSIGNED DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_history_email (email),
  KEY idx_history_record (record_id),
  KEY idx_history_account (account_id),
  KEY idx_history_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.6 announcements
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS announcements (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  title VARCHAR(200) NOT NULL,
  body TEXT NOT NULL,
  category VARCHAR(50) NOT NULL DEFAULT 'General',
  image_path VARCHAR(255) DEFAULT NULL,
  is_published TINYINT(1) NOT NULL DEFAULT 1,
  admin_id INT UNSIGNED DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_announcements_published (is_published, created_at),
  CONSTRAINT fk_announcements_admin FOREIGN KEY (admin_id)
    REFERENCES admins (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.7 events
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS events (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  title VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  category VARCHAR(50) NOT NULL DEFAULT 'Alumni Event',
  start_date DATE NOT NULL,
  end_date DATE DEFAULT NULL,
  start_time TIME DEFAULT NULL,
  location VARCHAR(200) DEFAULT NULL,
  image_path VARCHAR(255) DEFAULT NULL,
  is_published TINYINT(1) NOT NULL DEFAULT 1,
  rsvp_enabled TINYINT(1) NOT NULL DEFAULT 1,
  admin_id INT UNSIGNED DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_events_date (start_date),
  KEY idx_events_published (is_published, start_date),
  CONSTRAINT fk_events_admin FOREIGN KEY (admin_id)
    REFERENCES admins (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.8 event_responses
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS event_responses (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  event_id INT UNSIGNED NOT NULL,
  alumni_account_id INT UNSIGNED NOT NULL,
  response VARCHAR(20) NOT NULL,
  responded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_event_response_account (event_id, alumni_account_id),
  KEY idx_event_responses_account (alumni_account_id),
  CONSTRAINT fk_event_responses_event FOREIGN KEY (event_id)
    REFERENCES events (id) ON DELETE CASCADE,
  CONSTRAINT fk_event_responses_account FOREIGN KEY (alumni_account_id)
    REFERENCES alumni_accounts (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.11 feedback
-- Public suggestions, questions and issues reviewed by administrators.
-- status = new | reviewed
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS feedback (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id INT UNSIGNED DEFAULT NULL,
  name VARCHAR(150) NOT NULL,
  email VARCHAR(150) NOT NULL,
  category VARCHAR(40) NOT NULL,
  message TEXT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'new',
  reviewed_by INT UNSIGNED DEFAULT NULL,
  reviewed_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_feedback_status (status, created_at),
  KEY idx_feedback_account (account_id),
  KEY idx_feedback_email (email),
  CONSTRAINT fk_feedback_account FOREIGN KEY (account_id)
    REFERENCES alumni_accounts (id) ON DELETE SET NULL,
  CONSTRAINT fk_feedback_admin FOREIGN KEY (reviewed_by)
    REFERENCES admins (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4.9 activity_logs
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS activity_logs (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  admin_id INT UNSIGNED DEFAULT NULL,
  action VARCHAR(255) NOT NULL,
  alumni_id INT UNSIGNED DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_logs_admin (admin_id),
  KEY idx_logs_created (created_at),
  CONSTRAINT fk_logs_admin FOREIGN KEY (admin_id)
    REFERENCES admins (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- Default administrator
-- username: admin
-- password: Admin@123  (change this after the first login)
-- ----------------------------------------------------------------------------
INSERT INTO admins (username, full_name, email, password_hash, is_active)
SELECT 'admin', 'ACC Alumni Administrator', 'alumniacc6@gmail.com',
       '$2y$10$nZQAN0rC7ZA6eid0GWMMDOTtmmuTDZRpUI9qOdmMyF5MAx.yi9GP6', 1
WHERE NOT EXISTS (SELECT 1 FROM admins WHERE username = 'admin');
