CREATE TABLE users(
    user_id             UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    role                VARCHAR(10)     NOT NULL DEFAULT 'student' CHECK (role IN ('student', 'admin')),
    email               VARCHAR(255)    NOT NULL UNIQUE,
    email_verified      Boolean         NOT NULL DEFAULT FALSE,
    first_name          VARCHAR(63)     NOT NULL,
    last_name           VARCHAR(63)     NOT NULL,
    student_id          VARCHAR(11)     NOT NULL UNIQUE,
    password_hash       VARCHAR(255)    NOT NULL
);

CREATE TABLE category(
    category_id         UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    category_name       VARCHAR(63)     NOT NULL UNIQUE
);

CREATE TABLE ticket(
    ticket_id           UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID            REFERENCES users(user_id) ON DELETE SET NULL,
    urgency             INT             NOT NULL CHECK (urgency BETWEEN 1 AND 5),
    ticket_status       VARCHAR(15)     NOT NULL CHECK (ticket_status IN ('open', 'In_progress', 'resolved')),
    ticket_description  VARCHAR(255)    NOT NULL,
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ     NOT NULL DEFAULT now(),
    is_private          Boolean         NOT NULL DEFAULT FALSE
);

CREATE TABLE ticket_category(
    ticket_id           UUID            REFERENCES ticket(ticket_id),
    category_id         UUID            REFERENCES category(category_id)
    PRIMARY KEY (ticket_id, category_id)
);

CREATE TABLE comment(
    comment_id          UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID            REFERENCES users(user_id) ON DELETE SET NULL,
    ticket_id           UUID            REFERENCES ticket(ticket_id),
    comment_text        VARCHAR(255)    NOT NULL,
    created_at          TIMESTAMPTZ     NOT NULL
);

CREATE TABLE status_history(
    history_id          UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    ticket_id           UUID            REFERENCES ticket(ticket_id),
    changed_by          UUID            REFERENCES users(user_id) DEFAULT NULL,
    ticket_status       VARCHAR(15)     NOT NULL CHECK (ticket_status IN ('open', 'In_progress', 'resolved')),
    changed_at          TIMESTAMPTZ     NOT NULL,
);

CREATE TABLE audit_log(
    log_id              UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    changed_at          TIMESTAMPTZ     NOT NULL,
    actor_id            UUID            REFERENCES users(user_id),
    actions             VARCHAR(15)     NOT NULL CHECK (actions in ('create', 'update', 'delete')),
    entity_type         VARCHAR(15)     NOT NULL CHECK (entity_type in ('ticket', 'comment', 'user', 'category'))
    entity_id           UUID            NOT NULL,
    summary             VARCHAR(255)    NOT NULL, --readable sentence 
    details             Json            NOT NULL
);