-- Users of the gym platform (athlete, coach, or owner)
CREATE TABLE "users" (
                         "id" INTEGER,
                         "first_name" TEXT NOT NULL,
                         "last_name" TEXT NOT NULL,
                         "phone_number" TEXT NOT NULL UNIQUE,
                         "email" TEXT NOT NULL UNIQUE,
                         "national_id" TEXT NOT NULL UNIQUE,
                         "password" TEXT NOT NULL,
                         "role" TEXT NOT NULL CHECK("role" IN ('athlete', 'coach', 'owner')),
                         "average_rate" NUMERIC,
                         "work_experience" INTEGER,
                         "description" TEXT,
                         PRIMARY KEY("id")
);

-- Coach specialties (a coach can have multiple)
CREATE TABLE "coach_specialties" (
                                     "user_id" INTEGER,
                                     "specialty" TEXT NOT NULL,
                                     PRIMARY KEY("user_id", "specialty"),
                                     FOREIGN KEY("user_id") REFERENCES "users"("id")
);

-- Gyms, each owned by one user
CREATE TABLE "gyms" (
                        "id" INTEGER,
                        "name" TEXT NOT NULL,
                        "owner_id" INTEGER NOT NULL,
                        "phone_number" TEXT NOT NULL,
                        "province" TEXT NOT NULL,
                        "city" TEXT NOT NULL,
                        "street" TEXT NOT NULL,
                        "postal_code" TEXT NOT NULL,
                        "average_rate" NUMERIC,
                        "description" TEXT,
                        PRIMARY KEY("id"),
                        FOREIGN KEY("owner_id") REFERENCES "users"("id")
);

-- Memberships linking users to gyms
CREATE TABLE "memberships" (
                               "id" INTEGER,
                               "user_id" INTEGER NOT NULL,
                               "gym_id" INTEGER NOT NULL,
                               "begin_date" NUMERIC NOT NULL,
                               "end_date" NUMERIC,
                               PRIMARY KEY("id"),
                               FOREIGN KEY("user_id") REFERENCES "users"("id"),
                               FOREIGN KEY("gym_id") REFERENCES "gyms"("id")
);

-- Payments made for a membership (one membership can have many payments)
CREATE TABLE "payments" (
                            "id" INTEGER,
                            "membership_id" INTEGER NOT NULL,
                            "amount" NUMERIC NOT NULL,
                            "payment_status" TEXT NOT NULL CHECK("payment_status" IN ('pending', 'completed', 'failed')),
                            "payment_method" TEXT NOT NULL,
                            "payment_date" NUMERIC NOT NULL,
                            "description" TEXT,
                            PRIMARY KEY("id"),
                            FOREIGN KEY("membership_id") REFERENCES "memberships"("id")
);

-- Attendance records per user per gym
CREATE TABLE "attendances" (
                               "id" INTEGER,
                               "user_id" INTEGER NOT NULL,
                               "gym_id" INTEGER NOT NULL,
                               "date" NUMERIC NOT NULL,
                               "enter_time" NUMERIC,
                               "leave_time" NUMERIC,
                               "confirmation_type" TEXT,
                               PRIMARY KEY("id"),
                               FOREIGN KEY("user_id") REFERENCES "users"("id"),
                               FOREIGN KEY("gym_id") REFERENCES "gyms"("id")
);

-- User comments/reviews on gyms
CREATE TABLE "comments" (
                            "id" INTEGER,
                            "gym_id" INTEGER NOT NULL,
                            "user_id" INTEGER NOT NULL,
                            "content" TEXT NOT NULL,
                            "is_valid" INTEGER NOT NULL DEFAULT 0,
                            "created_at" NUMERIC NOT NULL,
                            PRIMARY KEY("id"),
                            FOREIGN KEY("gym_id") REFERENCES "gyms"("id"),
                            FOREIGN KEY("user_id") REFERENCES "users"("id")
);

-- Notifications sent to users
CREATE TABLE "notifications" (
                                 "id" INTEGER,
                                 "user_id" INTEGER NOT NULL,
                                 "title" TEXT NOT NULL,
                                 "text" TEXT NOT NULL,
                                 "send_date" NUMERIC NOT NULL,
                                 "type" TEXT,
                                 PRIMARY KEY("id"),
                                 FOREIGN KEY("user_id") REFERENCES "users"("id")
);

-- Per-gym dashboard stats (daily_income is derived, see view below)
CREATE TABLE "dashboards" (
                              "id" INTEGER,
                              "gym_id" INTEGER NOT NULL UNIQUE,
                              "activity_report" TEXT,
                              "num_athletes" INTEGER,
                              PRIMARY KEY("id"),
                              FOREIGN KEY("gym_id") REFERENCES "gyms"("id")
);

-- Derived daily income per gym, computed from completed payments
CREATE VIEW "daily_income" AS
SELECT
    "gyms"."id" AS "gym_id",
        DATE("payments"."payment_date") AS "day",
        SUM("payments"."amount") AS "income"
        FROM "payments"
        JOIN "memberships" ON "payments"."membership_id" = "memberships"."id"
        JOIN "gyms" ON "memberships"."gym_id" = "gyms"."id"
        WHERE "payments"."payment_status" = 'completed'
        GROUP BY "gyms"."id", DATE("payments"."payment_date");

-- Speed up lookups by user and gym
CREATE INDEX "idx_memberships_user_id" ON "memberships" ("user_id");
CREATE INDEX "idx_memberships_gym_id" ON "memberships" ("gym_id");
CREATE INDEX "idx_payments_membership_id" ON "payments" ("membership_id");
CREATE INDEX "idx_attendances_user_gym" ON "attendances" ("user_id", "gym_id");