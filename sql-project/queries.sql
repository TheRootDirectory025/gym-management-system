-- Register a new athlete
INSERT INTO "users" ("first_name", "last_name", "phone_number", "email", "national_id", "password", "role")
VALUES ('Ali', 'Ahmadi', '09121234567', 'ali@example.com', '0012345678', 'hashed_password', 'athlete');

-- Register a new coach with specialties
INSERT INTO "users" ("first_name", "last_name", "phone_number", "email", "national_id", "password", "role", "work_experience")
VALUES ('Sara', 'Karimi', '09129876543', 'sara@example.com', '0087654321', 'hashed_password', 'coach', 5);

INSERT INTO "coach_specialties" ("user_id", "specialty")
VALUES (2, 'CrossFit'), (2, 'Weightlifting');

-- Add a new gym
INSERT INTO "gyms" ("name", "owner_id", "phone_number", "province", "city", "street", "postal_code")
VALUES ('Iron Fitness', 3, '02112345678', 'Tehran', 'Tehran', 'Valiasr St', '1234567890');

-- Sign a user up for a gym (create a membership)
INSERT INTO "memberships" ("user_id", "gym_id", "begin_date")
VALUES (1, 1, DATE('now'));

-- Record a payment for a membership
INSERT INTO "payments" ("membership_id", "amount", "payment_status", "payment_method", "payment_date")
VALUES (1, 500000, 'completed', 'card', DATE('now'));

-- Log a check-in/check-out for attendance
INSERT INTO "attendances" ("user_id", "gym_id", "date", "enter_time", "leave_time", "confirmation_type")
VALUES (1, 1, DATE('now'), '08:00', '09:30', 'QR code');

-- Leave a comment on a gym
INSERT INTO "comments" ("gym_id", "user_id", "content", "created_at")
VALUES (1, 1, 'Great equipment and friendly staff!', DATETIME('now'));


-- Find all active memberships (no end date yet) for a given user
SELECT "gyms"."name", "memberships"."begin_date"
FROM "memberships"
         JOIN "gyms" ON "memberships"."gym_id" = "gyms"."id"
WHERE "memberships"."user_id" = 1 AND "memberships"."end_date" IS NULL;

-- Find all coaches and their specialties at a given gym
SELECT "users"."first_name", "users"."last_name", "coach_specialties"."specialty"
FROM "users"
         JOIN "coach_specialties" ON "users"."id" = "coach_specialties"."user_id"
WHERE "users"."role" = 'coach';

-- Get total payments made for a specific membership
SELECT SUM("amount") AS "total_paid"
FROM "payments"
WHERE "membership_id" = 1 AND "payment_status" = 'completed';

-- Get a gym's daily income for a given day (using the view)
SELECT * FROM "daily_income"
WHERE "gym_id" = 1 AND "day" = DATE('now');

-- List valid comments for a gym, most recent first
SELECT "users"."first_name", "comments"."content", "comments"."created_at"
FROM "comments"
         JOIN "users" ON "comments"."user_id" = "users"."id"
WHERE "comments"."gym_id" = 1 AND "comments"."is_valid" = 1
ORDER BY "comments"."created_at" DESC;

-- Count how many athletes attended a gym on a given day
SELECT COUNT(*) AS "attendance_count"
FROM "attendances"
WHERE "gym_id" = 1 AND "date" = DATE('now');

-- Find unread/recent notifications for a user
SELECT "title", "text", "send_date"
FROM "notifications"
WHERE "user_id" = 1
ORDER BY "send_date" DESC
    LIMIT 10;


-- Renew a membership by extending its end date
UPDATE "memberships"
SET "end_date" = DATE('now', '+30 days')
WHERE "id" = 1;

-- Mark a comment as valid after moderation
UPDATE "comments"
SET "is_valid" = 1
WHERE "id" = 1;

-- Update a payment's status once it clears
UPDATE "payments"
SET "payment_status" = 'completed'
WHERE "id" = 1;

-- Update a gym's average rating
UPDATE "gyms"
SET "average_rate" = 4.7
WHERE "id" = 1;


-- Remove an expired or cancelled membership
DELETE FROM "memberships"
WHERE "id" = 1;

-- Remove an invalid comment
DELETE FROM "comments"
WHERE "id" = 1 AND "is_valid" = 0;

-- Remove old notifications for a user
DELETE FROM "notifications"
WHERE "user_id" = 1 AND "send_date" < DATE('now', '-90 days');