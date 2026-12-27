#!/bin/sh
set -eu
cd "$(dirname "$0")/../data"
rm -f courses.db
sqlite3 -bail courses.db <<'SQL'
CREATE TABLE courses (
    department TEXT NOT NULL,
    code TEXT NOT NULL,
    name TEXT NOT NULL,
    faculty TEXT NOT NULL,
    description TEXT,
    prerequisites TEXT,
    PRIMARY KEY (department, code)
);
INSERT INTO courses
SELECT department.key, course.key, course.value ->> 'name', course.value ->> 'faculty', course.value ->> 'desc', course.value ->> 'raw'
FROM json_each(readfile('ualberta.ca.json'), '$.courses') AS department, json_each(department.value) AS course;
VACUUM;
SQL
