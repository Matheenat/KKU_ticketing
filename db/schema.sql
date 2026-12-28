CREATE TABLE users(
    user_id             UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    role                VARCHAR(10)     NOT NULL DEFAULT 'student' CHECK (role IN ('student', 'admin')),
    email               VARCHAR(255)    NOT NULL UNIQUE,
    email_verified      Boolean         NOT NULL DEFAULT FALSE,
    first_name          VARCHAR(63)     NOT NULL,
    last_name           VARCHAR(63)     NOT NULL,
    student_id          VARCHAR(11)     UNIQUE,
    password_hash       VARCHAR(255)    NOT NULL,
    CHECK (role <> 'student' OR student_id IS NOT NULL)
);

CREATE TABLE category(
    category_id         UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    category_name       VARCHAR(63)     NOT NULL UNIQUE
);

CREATE TABLE ticket(
    title               TEXT            NOT NULL,
    ticket_id           UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID            REFERENCES users(user_id) ON DELETE SET NULL,
    urgency             INT             NOT NULL CHECK (urgency BETWEEN 1 AND 5),
    ticket_status       VARCHAR(15)     NOT NULL DEFAULT 'open' CHECK (ticket_status IN ('open', 'in_progress', 'resolved')),
    ticket_description  TEXT            NOT NULL,
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ     NOT NULL DEFAULT now(),
    is_private          Boolean         NOT NULL DEFAULT FALSE
);

CREATE TABLE ticket_category(
    ticket_id           UUID            NOT NULL REFERENCES ticket(ticket_id) ON DELETE CASCADE,
    category_id         UUID            REFERENCES category(category_id),
    PRIMARY KEY (ticket_id, category_id)
);

CREATE TABLE comment(
    comment_id          UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID            REFERENCES users(user_id) ON DELETE SET NULL,
    ticket_id           UUID            NOT NULL REFERENCES ticket(ticket_id) ON DELETE CASCADE,
    comment_text        TEXT            NOT NULL,
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT now()
);

CREATE TABLE status_history(
    history_id          UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    ticket_id           UUID            NOT NULL REFERENCES ticket(ticket_id) ON DELETE CASCADE,
    changed_by          UUID            REFERENCES users(user_id) ON DELETE SET NULL,
    ticket_status       VARCHAR(15)     NOT NULL CHECK (ticket_status IN ('open', 'in_progress', 'resolved')),
    changed_at          TIMESTAMPTZ     NOT NULL DEFAULT now()
);

CREATE TABLE audit_log(
    log_id              UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    changed_at          TIMESTAMPTZ     NOT NULL DEFAULT now(),
    actor_id            UUID            REFERENCES users(user_id) ON DELETE SET NULL,
    actor_name          VARCHAR(127)    NOT NULL,
    actions             VARCHAR(15)     NOT NULL CHECK (actions in ('create', 'update', 'delete')),
    entity_type         VARCHAR(15)     NOT NULL CHECK (entity_type in ('ticket', 'comment', 'user', 'category')),
    entity_id           UUID            NOT NULL,
    summary             VARCHAR(255)    NOT NULL, --readable sentence 
    details             Json            NOT NULL
);

CREATE TABLE user_token(
    token_hash  VARCHAR(64)  PRIMARY KEY,
    user_id     UUID         NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    purpose     VARCHAR(15)  NOT NULL CHECK (purpose IN ('verify_email', 'reset_password')),
    expires_at  TIMESTAMPTZ  NOT NULL
);

CREATE TABLE session(
    token_hash  VARCHAR(64)  PRIMARY KEY,
    user_id     UUID         NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    expires_at  TIMESTAMPTZ  NOT NULL
);