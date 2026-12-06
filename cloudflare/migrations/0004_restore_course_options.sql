INSERT INTO courses (code, name, sort_order) VALUES
  ('MAED', 'Master of Arts in Education', 22),
  ('MBA', 'Master in Business Administration', 23),
  ('JD', 'Juris Doctor', 24),
  ('TECP', 'Teacher Education Certificate Program', 25)
ON CONFLICT(code) DO UPDATE SET
  name = excluded.name,
  sort_order = excluded.sort_order;
