CREATE TABLE users(
    user_id             UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    role                VARCHAR(10)     NOT NULL DEFAULT 'student'
                        CHECK (role IN ('student', 'admin')),
    email               VARCHAR(255)    NOT NULL UNIQUE,
    email_verified      Boolean         NOT NULL DEFAULT FALSE,
    first_name          VARCHAR(63)     NOT NULL,
    last_name           VARCHAR(63)     NOT NULL,
    student_id          VARCHAR(11)     NOT NULL UNIQUE,
    password_hash       VARCHAR(255)    NOT NULL
);