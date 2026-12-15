-- Учебный проект PostgreSQL. Время сеанса для отображения - UTC.
-- Межтабличные временные проверки и права выполняются сервисом в транзакции.
CREATE TABLE student (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY CHECK (id > 0),
  full_name text NOT NULL CHECK (length(trim(full_name)) > 0),
  email text NOT NULL CHECK (length(trim(email)) > 0)
);
CREATE TABLE consultant (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY CHECK (id > 0),
  full_name text NOT NULL CHECK (length(trim(full_name)) > 0),
  department text
);
CREATE TABLE slot (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY CHECK (id > 0),
  consultant_id bigint NOT NULL REFERENCES consultant(id) ON DELETE RESTRICT,
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL,
  CONSTRAINT slot_time_order CHECK (starts_at < ends_at)
);
CREATE TABLE booking (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY CHECK (id > 0),
  student_id bigint NOT NULL REFERENCES student(id) ON DELETE RESTRICT,
  slot_id bigint NOT NULL REFERENCES slot(id) ON DELETE RESTRICT,
  status text NOT NULL DEFAULT 'confirmed'
    CHECK (status IN ('confirmed','cancelled','completed','no_show')),
  created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
  cancelled_at timestamptz,
  closed_at timestamptz,
  CONSTRAINT booking_status_dates CHECK (
    (status = 'confirmed' AND cancelled_at IS NULL AND closed_at IS NULL)
    OR (status = 'cancelled' AND cancelled_at IS NOT NULL
        AND cancelled_at >= created_at AND closed_at IS NULL)
    OR (status IN ('completed','no_show') AND closed_at IS NOT NULL
        AND closed_at >= created_at AND cancelled_at IS NULL)
  )
);
CREATE UNIQUE INDEX one_confirmed_booking_per_slot
  ON booking(slot_id) WHERE status = 'confirmed';
CREATE INDEX booking_student_history ON booking(student_id, created_at);
