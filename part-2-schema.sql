-- part-2-schema.sql
-- Practice: Schema Design
--
-- Scenario: A community events platform.
--   - The platform has organizers. Each organizer has a name, a city, and an email.
--   - Each organizer can host many events. Each event belongs to exactly one organizer
--     and has a title, a description, an event date, and a max capacity.
--   - Events have attendees. An attendee has a name and an email.
--     An attendee can RSVP to many events, and a single event can have many attendees.
--     The link between an event and an attendee also stores an RSVP status
--     (e.g. 'confirmed', 'waitlisted').
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f part-2-schema.sql
--   Windows: sudo -u postgres psql -f part-2-schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS events_db;
CREATE DATABASE events_db;
\c events_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================
 
DROP TABLE IF EXISTS rsvps;
DROP TABLE IF EXISTS attendees;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS organizers;


-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
--
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. organizer_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================
CREATE TABLE organizers (
  organizer_id SERIAL      PRIMARY KEY,
  name         TEXT        NOT NULL,
  city         TEXT        NOT NULL,
  email        TEXT        NOT NULL UNIQUE,
  created_at   TIMESTAMPTZ DEFAULT NOW()
);
 
CREATE TABLE events (
  event_id     SERIAL      PRIMARY KEY,
  title        TEXT        NOT NULL,
  description  TEXT,
  event_date   DATE        NOT NULL,
  max_capacity INTEGER     NOT NULL,
  organizer_id INTEGER     REFERENCES organizers(organizer_id) ON DELETE CASCADE,
  created_at   TIMESTAMPTZ DEFAULT NOW()
);
 
CREATE TABLE attendees (
  attendee_id SERIAL PRIMARY KEY,
  name        TEXT   NOT NULL,
  email       TEXT   NOT NULL UNIQUE,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);
 
CREATE TABLE rsvps (
  rsvp_id     SERIAL  PRIMARY KEY,
  event_id    INTEGER REFERENCES events(event_id)    ON DELETE CASCADE,
  attendee_id INTEGER REFERENCES attendees(attendee_id) ON DELETE CASCADE,
  status      TEXT    NOT NULL DEFAULT 'confirmed',
  UNIQUE (event_id, attendee_id)
);


-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================
INSERT INTO organizers (name, city, email) VALUES
  ('Sofia Rivera',  'New York',    'sofia@events.com'),
  ('James Okafor',  'Chicago',     'james@events.com'),
  ('Priya Sharma',  'San Francisco','priya@events.com');
 
INSERT INTO events (title, description, event_date, max_capacity, organizer_id) VALUES
  ('React Workshop',        'Hands-on intro to React hooks',         '2025-03-10', 30, 1),
  ('Jazz in the Park',      'Live jazz with local musicians',         '2025-04-05', 100, 1),
  ('SQL Bootcamp',          'Deep dive into relational databases',    '2025-03-22', 20, 2),
  ('Design Thinking Talk',  'UX principles and prototyping',         '2025-05-01', 50, 2),
  ('Node.js Crash Course',  'Build REST APIs from scratch',          '2025-04-18', 25, 3),
  ('Startup Networking',    'Meet founders and investors',            '2025-06-10', 200, 3);
 
INSERT INTO attendees (name, email) VALUES
  ('Alice Chen',    'alice@mail.com'),
  ('Brian Torres',  'brian@mail.com'),
  ('Carmen Lopez',  'carmen@mail.com'),
  ('David Kim',     'david@mail.com'),
  ('Elena Vasquez', 'elena@mail.com');
 
INSERT INTO rsvps (event_id, attendee_id, status) VALUES
  (1, 1, 'confirmed'),    -- Alice  → React Workshop
  (1, 2, 'confirmed'),    -- Brian  → React Workshop
  (1, 3, 'waitlisted'),   -- Carmen → React Workshop
  (2, 1, 'confirmed'),    -- Alice  → Jazz in the Park
  (2, 4, 'confirmed'),    -- David  → Jazz in the Park
  (3, 2, 'confirmed'),    -- Brian  → SQL Bootcamp
  (3, 3, 'confirmed'),    -- Carmen → SQL Bootcamp
  (3, 5, 'waitlisted'),   -- Elena  → SQL Bootcamp
  (4, 1, 'confirmed'),    -- Alice  → Design Thinking Talk
  (4, 5, 'confirmed'),    -- Elena  → Design Thinking Talk
  (5, 2, 'confirmed'),    -- Brian  → Node.js Crash Course
  (5, 4, 'confirmed'),    -- David  → Node.js Crash Course
  (6, 3, 'confirmed'),    -- Carmen → Startup Networking
  (6, 5, 'confirmed');    -- Elena  → Startup Networking


-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What events has the organizer named 'Sofia Rivera' hosted?
-- Show the event title and event date.
SELECT e.title, e.event_date
FROM events e
INNER JOIN organizers o ON e.organizer_id = o.organizer_id
WHERE o.name = 'Sofia Rivera';

-- Question 2:
-- Who has RSVP'd to the event titled 'React Workshop'?
-- Show the attendee's name and their RSVP status.
SELECT a.name, r.status
FROM attendees a
INNER JOIN rsvps r ON a.attendee_id = r.attendee_id
INNER JOIN events e ON r.event_id = e.event_id
WHERE e.title = 'React Workshop';

-- Question 3:
-- How many events has each organizer hosted?
-- Show the organizer's name and their event count.
-- Order by event count from highest to lowest.
SELECT o.name, COUNT(e.event_id) AS event_count
FROM organizers o
LEFT JOIN events e ON o.organizer_id = e.organizer_id
GROUP BY o.name
ORDER BY event_count DESC;

-- Question 4:
-- Which attendees have RSVP'd to more than 2 events?
-- Show the attendee's name and the number of events they've RSVP'd to.
SELECT a.name, COUNT(r.event_id) AS event_count
FROM attendees a
INNER JOIN rsvps r ON a.attendee_id = r.attendee_id
GROUP BY a.name
HAVING COUNT(r.event_id) > 2;

-- Question 5:
-- List every organizer alongside the total number of distinct attendees
-- across all of their events.
-- Show the organizer's name and the attendee count.
SELECT o.name, COUNT(DISTINCT r.attendee_id) AS attendee_count
FROM organizers o
LEFT JOIN events e ON o.organizer_id = e.organizer_id
LEFT JOIN rsvps r ON e.event_id = r.event_id
GROUP BY o.name;