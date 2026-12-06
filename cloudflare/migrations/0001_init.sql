PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS courses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  code TEXT NOT NULL COLLATE NOCASE UNIQUE,
  name TEXT NOT NULL COLLATE NOCASE UNIQUE,
  sort_order INTEGER NOT NULL DEFAULT 0
);

INSERT OR IGNORE INTO courses (code, name, sort_order) VALUES
  ('BSED-ENG', 'Bachelor of Secondary Education - Major in English', 1),
  ('BSED-FIL', 'Bachelor of Secondary Education - Major in Filipino', 2),
  ('BSED-MATH', 'Bachelor of Secondary Education - Major in Mathematics', 3),
  ('BSED-SCI', 'Bachelor of Secondary Education - Major in Science', 4),
  ('BEED', 'Bachelor of Elementary Education', 5),
  ('AB-ENG', 'Bachelor of Arts in English Language', 6),
  ('AB-POLSSCI', 'Bachelor of Arts in Political Science', 7),
  ('BS-CRIM', 'BS Criminology', 8),
  ('BS-NURS', 'BS Nursing', 9),
  ('BSBA-MM', 'BS Business Administration - Major in Marketing Management', 10),
  ('BSBA-HRM', 'BS Business Administration - Major in Human Resource Management', 11),
  ('BSBA-OM', 'BS Business Administration - Major in Operations Management', 12),
  ('BSBA-FM', 'BS Business Administration - Major in Financial Management', 13),
  ('BSHM', 'BS Hospitality Management', 14),
  ('BSHM-CUL', 'BS Hospitality Management (Culinary Arts)', 15),
  ('BSTM', 'BS Tourism Management', 16),
  ('BSA', 'BS Accountancy', 17),
  ('BS-AIS', 'BS Accounting Information System', 18),
  ('BSCS', 'BS Computer Science', 20),
  ('BSIT', 'BS Information Technology', 21),
  ('MAED', 'Master of Arts in Education', 22),
  ('MBA', 'Master in Business Administration', 23),
  ('JD', 'Juris Doctor', 24),
  ('TECP', 'Teacher Education Certificate Program', 25);

CREATE TABLE IF NOT EXISTS countries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  iso2 TEXT NOT NULL COLLATE NOCASE UNIQUE,
  iso3 TEXT,
  name TEXT NOT NULL,
  phone_code TEXT,
  postal_code_format TEXT,
  postal_code_regex TEXT
);
CREATE INDEX IF NOT EXISTS idx_countries_name ON countries (name);

CREATE TABLE IF NOT EXISTS states (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  country_id INTEGER NOT NULL,
  code TEXT NOT NULL COLLATE NOCASE UNIQUE,
  name TEXT NOT NULL COLLATE NOCASE,
  UNIQUE (country_id, name COLLATE NOCASE),
  FOREIGN KEY (country_id) REFERENCES countries (id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_states_country ON states (country_id, name);

CREATE TABLE IF NOT EXISTS cities (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  state_id INTEGER NOT NULL,
  name TEXT NOT NULL COLLATE NOCASE,
  UNIQUE (state_id, name COLLATE NOCASE),
  FOREIGN KEY (state_id) REFERENCES states (id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_cities_state ON cities (state_id, name);
CREATE INDEX IF NOT EXISTS idx_cities_name ON cities (name);

CREATE TABLE IF NOT EXISTS alumni (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  reference_no TEXT NOT NULL UNIQUE,
  last_name TEXT NOT NULL,
  first_name TEXT NOT NULL,
  middle_name TEXT,
  suffix TEXT,
  gender TEXT NOT NULL,
  civil_status TEXT,
  date_of_birth TEXT NOT NULL,
  street_address TEXT,
  city_name TEXT,
  state_name TEXT,
  zip_code TEXT,
  country_code TEXT,
  country_name TEXT,
  contact_number TEXT,
  email TEXT COLLATE NOCASE,
  school_id TEXT COLLATE NOCASE,
  education_level TEXT NOT NULL COLLATE NOCASE,
  grade_level TEXT,
  strand TEXT,
  course TEXT,
  year_graduated TEXT NOT NULL,
  graduation_period TEXT,
  profile_picture TEXT,
  employment_status TEXT,
  job_title TEXT,
  employer_name TEXT,
  employment_updated_at TEXT,
  added_by TEXT NOT NULL DEFAULT 'Alumni',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (email COLLATE NOCASE, education_level COLLATE NOCASE),
  UNIQUE (school_id COLLATE NOCASE, education_level COLLATE NOCASE)
);
CREATE INDEX IF NOT EXISTS idx_alumni_email ON alumni (email);
CREATE INDEX IF NOT EXISTS idx_alumni_name ON alumni (last_name, first_name);
CREATE INDEX IF NOT EXISTS idx_alumni_school_id ON alumni (school_id);
CREATE INDEX IF NOT EXISTS idx_alumni_level ON alumni (education_level);
CREATE INDEX IF NOT EXISTS idx_alumni_year ON alumni (year_graduated);
CREATE INDEX IF NOT EXISTS idx_alumni_employment ON alumni (employment_status);
CREATE INDEX IF NOT EXISTS idx_alumni_country ON alumni (country_name);
CREATE INDEX IF NOT EXISTS idx_alumni_city ON alumni (city_name);
CREATE INDEX IF NOT EXISTS idx_alumni_zip ON alumni (zip_code);

CREATE TABLE IF NOT EXISTS alumni_accounts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  email TEXT NOT NULL COLLATE NOCASE UNIQUE,
  password_hash TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS email_verifications (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  email TEXT NOT NULL COLLATE NOCASE,
  code_hash TEXT NOT NULL,
  form_data TEXT NOT NULL,
  picture_path TEXT,
  purpose TEXT NOT NULL DEFAULT 'registration',
  expires_at TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_verifications_email ON email_verifications (email, purpose);

CREATE TABLE IF NOT EXISTS admins (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT NOT NULL COLLATE NOCASE UNIQUE,
  full_name TEXT NOT NULL,
  email TEXT COLLATE NOCASE,
  avatar_path TEXT,
  password_hash TEXT NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS profile_claims (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  matched_alumni_id INTEGER,
  first_name TEXT NOT NULL,
  middle_name TEXT,
  last_name TEXT NOT NULL,
  suffix TEXT,
  date_of_birth TEXT NOT NULL,
  education_level TEXT COLLATE NOCASE,
  course TEXT,
  strand TEXT,
  year_graduated TEXT NOT NULL,
  student_id_hint TEXT,
  email TEXT NOT NULL COLLATE NOCASE,
  contact_number TEXT,
  notes TEXT,
  document_path TEXT,
  document_name TEXT,
  status TEXT NOT NULL DEFAULT 'pending',
  review_notes TEXT,
  token_hash TEXT,
  token_expires_at TEXT,
  reviewed_by INTEGER,
  reviewed_at TEXT,
  used_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (matched_alumni_id) REFERENCES alumni (id) ON DELETE SET NULL,
  FOREIGN KEY (reviewed_by) REFERENCES admins (id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_claims_status ON profile_claims (status, created_at);
CREATE INDEX IF NOT EXISTS idx_claims_email ON profile_claims (email);
CREATE INDEX IF NOT EXISTS idx_claims_token ON profile_claims (token_hash);

CREATE TABLE IF NOT EXISTS messages (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL,
  sender TEXT NOT NULL,
  body TEXT NOT NULL,
  attachment_path TEXT,
  is_read INTEGER NOT NULL DEFAULT 0,
  edited_at TEXT,
  deleted_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (account_id) REFERENCES alumni_accounts (id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_messages_account ON messages (account_id, created_at);
CREATE INDEX IF NOT EXISTS idx_messages_unread ON messages (account_id, is_read);

CREATE TABLE IF NOT EXISTS edit_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER,
  email TEXT NOT NULL COLLATE NOCASE,
  record_id INTEGER,
  field_label TEXT NOT NULL,
  old_value TEXT,
  new_value TEXT,
  edited_by TEXT NOT NULL,
  admin_id INTEGER,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (account_id) REFERENCES alumni_accounts (id) ON DELETE SET NULL,
  FOREIGN KEY (admin_id) REFERENCES admins (id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_history_email ON edit_history (email);
CREATE INDEX IF NOT EXISTS idx_history_record ON edit_history (record_id);
CREATE INDEX IF NOT EXISTS idx_history_account ON edit_history (account_id);
CREATE INDEX IF NOT EXISTS idx_history_created ON edit_history (created_at);

CREATE TABLE IF NOT EXISTS announcements (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'General',
  image_path TEXT,
  is_published INTEGER NOT NULL DEFAULT 1,
  admin_id INTEGER,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (admin_id) REFERENCES admins (id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_announcements_published ON announcements (is_published, created_at);

CREATE TABLE IF NOT EXISTS events (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'Alumni Event',
  start_date TEXT NOT NULL,
  end_date TEXT,
  start_time TEXT,
  location TEXT,
  image_path TEXT,
  is_published INTEGER NOT NULL DEFAULT 1,
  rsvp_enabled INTEGER NOT NULL DEFAULT 1,
  admin_id INTEGER,
  FOREIGN KEY (admin_id) REFERENCES admins (id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_events_date ON events (start_date);
CREATE INDEX IF NOT EXISTS idx_events_published ON events (is_published, start_date);

CREATE TABLE IF NOT EXISTS event_responses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  event_id INTEGER NOT NULL,
  alumni_account_id INTEGER NOT NULL,
  response TEXT NOT NULL,
  responded_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (event_id, alumni_account_id),
  FOREIGN KEY (event_id) REFERENCES events (id) ON DELETE CASCADE,
  FOREIGN KEY (alumni_account_id) REFERENCES alumni_accounts (id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_event_responses_account ON event_responses (alumni_account_id);

CREATE TABLE IF NOT EXISTS feedback (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER,
  name TEXT NOT NULL,
  email TEXT NOT NULL COLLATE NOCASE,
  category TEXT NOT NULL,
  message TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'new',
  reviewed_by INTEGER,
  reviewed_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (account_id) REFERENCES alumni_accounts (id) ON DELETE SET NULL,
  FOREIGN KEY (reviewed_by) REFERENCES admins (id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_feedback_status ON feedback (status, created_at);
CREATE INDEX IF NOT EXISTS idx_feedback_account ON feedback (account_id);
CREATE INDEX IF NOT EXISTS idx_feedback_email ON feedback (email);

CREATE TABLE IF NOT EXISTS activity_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  admin_id INTEGER,
  action TEXT NOT NULL,
  alumni_id INTEGER,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (admin_id) REFERENCES admins (id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_logs_admin ON activity_logs (admin_id);
CREATE INDEX IF NOT EXISTS idx_logs_created ON activity_logs (created_at);

CREATE TABLE IF NOT EXISTS web_sessions (
  session_hash TEXT PRIMARY KEY,
  session_data TEXT NOT NULL,
  expires_at TEXT NOT NULL,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_web_sessions_expiry ON web_sessions (expires_at);
