# Design Document

By Mohsen Bagheri

Video overview: https://youtu.be/frDcTVaHvo0

## Scope

The purpose of this database is to support the daily operations of a
multi-gym fitness management platform. It models the interactions between
gym owners, coaches, and athletes across one or more gyms, including
membership sign-ups, payment tracking, attendance logging, and gym
reviews. The database is designed to power a system where a single
platform hosts many independent gyms, each with its own owner, coaches,
and members.

Included in the database's scope:

* Users of the platform, including athletes, coaches, and gym owners,
  along with their authentication and profile information.
* Coaches' areas of specialty (e.g., CrossFit, Weightlifting).
* Gyms, including their location and contact information.
* Memberships that connect users to the gyms they've joined.
* Payments made toward memberships.
* Attendance records, tracking when a user checks in and out of a gym.
* Comments (reviews) that users leave on gyms.
* Notifications sent to users.
* Per-gym dashboard statistics, such as number of active athletes.

Out of scope are features such as workout plans, class scheduling,
equipment inventory, and staff payroll, which, while plausible additions
to a full gym management system, are not necessary to demonstrate the
core relational structure of users, gyms, memberships, and payments.

## Functional Requirements

This database supports:

* Registering new users (athletes, coaches, or gym owners) and, for
  coaches, recording their areas of specialty.
* Creating and managing gyms, each owned by a single user.
* Allowing users to join gyms by creating memberships, and to renew or
  end those memberships over time.
* Recording one or more payments against a membership, since a
  membership is often paid for in installments (e.g., monthly).
* Logging attendance, including check-in and check-out times, for
  auditing and reporting purposes.
* Letting users leave comments/reviews on gyms, subject to moderation
  (a comment can be marked valid or invalid).
* Sending notifications to users.
* Reporting on gym performance, including daily income (computed from
  payments) and the number of active athletes.

This database does not support real-time chat between users, nor does
it support scheduling of individual training sessions with a coach;
these are reasonable extensions but outside this project's scope.

## Representation

### Entities

The database includes the following entities, represented as tables:

#### users

The `users` table stores every person who interacts with the platform,
regardless of role (athlete, coach, or owner). This table includes:

* `id`, an integer, which specifies the unique ID for the user as
  `PRIMARY KEY`.
* `first_name` and `last_name`, `TEXT`, required.
* `phone_number`, `email`, and `national_id`, each `TEXT`, required and
  `UNIQUE`, since no two users should share these identifying values.
* `password`, `TEXT`, storing the user's hashed password.
* `role`, `TEXT`, constrained via `CHECK` to one of `'athlete'`,
  `'coach'`, or `'owner'`.
* `average_rate`, `work_experience`, and `description`, which are
  relevant only to coaches and are therefore nullable for other roles.

A single `users` table (rather than three separate tables for athletes,
coaches, and owners) was chosen to avoid unnecessary duplication of
shared attributes like name and contact information, at the cost of a
few nullable columns that apply only to coaches.

#### coach_specialties

Since a coach can have multiple specialties (a classic multivalued
attribute), this table stores one row per coach-specialty pair:

* `user_id`, a `FOREIGN KEY` referencing `users.id`.
* `specialty`, `TEXT`.
* Together, `(user_id, specialty)` forms the `PRIMARY KEY`, preventing
  duplicate specialties for the same coach.

#### gyms

The `gyms` table represents individual gym locations:

* `id`, `INTEGER PRIMARY KEY`.
* `name`, `phone_number`, `province`, `city`, `street`, and
  `postal_code`, all required `TEXT`.
* `owner_id`, a `FOREIGN KEY` referencing `users.id`, identifying the
  gym's owner.
* `average_rate` and `description`, both optional.

#### memberships

The `memberships` table represents the many-to-many relationship
between users and gyms (a user may belong to multiple gyms over time,
and a gym has many members):

* `id`, `INTEGER PRIMARY KEY`.
* `user_id` and `gym_id`, both `FOREIGN KEY`s.
* `begin_date`, required.
* `end_date`, nullable, since an active membership has no end date yet.

#### payments

The `payments` table records individual payments made toward a
membership:

* `id`, `INTEGER PRIMARY KEY`.
* `membership_id`, a `FOREIGN KEY` referencing `memberships.id`.
* `amount`, `payment_method`, and `payment_date`, all required.
* `payment_status`, constrained via `CHECK` to `'pending'`,
  `'completed'`, or `'failed'`.
* `description`, optional.

A membership can have many payments (e.g., monthly installments),
rather than a single payment tied one-to-one with a membership.

#### attendances

The `attendances` table logs each time a user checks into and out of a
gym:

* `id`, `INTEGER PRIMARY KEY`.
* `user_id` and `gym_id`, both `FOREIGN KEY`s, since a user could belong
  to multiple gyms and attendance must be scoped to a specific one.
* `date`, `enter_time`, `leave_time`, and `confirmation_type` (e.g.,
  "QR code"), describing the visit.

#### comments

The `comments` table stores gym reviews left by users:

* `id`, `INTEGER PRIMARY KEY`.
* `gym_id` and `user_id`, both `FOREIGN KEY`s.
* `content`, `TEXT`, required.
* `is_valid`, an integer flag (0 or 1) defaulting to 0, used for
  moderating comments before they're publicly visible.
* `created_at`, a timestamp.

#### notifications

The `notifications` table stores messages sent to individual users,
with `user_id` as a `FOREIGN KEY`, along with `title`, `text`,
`send_date`, and an optional `type`.

#### dashboards

The `dashboards` table stores summary statistics for each gym,
including `num_athletes` and a freeform `activity_report`. Note that
`gym_id` is `UNIQUE`, enforcing a one-to-one relationship between a
gym and its dashboard.

### Relationships

The entity relationship diagram below describes the relationships among
the entities in the database.

```mermaid
erDiagram
    users ||--o{ coach_specialties : has
    users ||--o{ gyms : owns
    users ||--o{ memberships : holds
    gyms ||--o{ memberships : offers
    memberships ||--o{ payments : receives
    users ||--o{ attendances : logs
    gyms ||--o{ attendances : records
    users ||--o{ comments : writes
    gyms ||--o{ comments : receives
    users ||--o{ notifications : receives
    gyms ||--|| dashboards : has
```

As detailed by the diagram:

* A user can own zero or many gyms (only users with role `'owner'` do
  so in practice, though this isn't enforced at the schema level).
* A user can have zero or many coach specialties (only relevant for
  users with role `'coach'`).
* A user can hold zero or many memberships, and a gym can offer zero or
  many memberships: this many-to-many relationship is implemented via
  the `memberships` table.
* A membership can receive zero or many payments.
* A user can log zero or many attendance records at a given gym, and a
  gym can have zero or many attendance records.
* A user can write zero or many comments about a gym, and a gym can
  receive zero or many comments.
* A user can receive zero or many notifications.
* A gym has exactly one dashboard.

## Optimizations

Per the typical queries the platform is expected to run, several
indexes were added:

* `idx_memberships_user_id` and `idx_memberships_gym_id` speed up
  looking up a user's memberships and a gym's members, respectively —
  both very common operations (e.g., checking a user's active
  membership before allowing gym entry).
* `idx_payments_membership_id` speeds up retrieving all payments for a
  given membership, useful for billing history and calculating amounts
  owed.
* `idx_attendances_user_gym` speeds up querying a specific user's
  attendance at a specific gym, which is the primary access pattern for
  attendance history.

Additionally, a `daily_income` view was created rather than storing
daily income directly in the `dashboards` table. Since income is
derived entirely from the `payments` table, storing it separately would
risk it becoming stale or inconsistent with the underlying payment
records; the view instead computes it on demand from `payments` joined
through `memberships` to `gyms`.

## Limitations

The current design assumes each membership belongs to exactly one gym
and one user, so it cannot represent family or group memberships shared
across multiple people. It also does not enforce, at the database
level, that only users with role `'coach'` populate
`coach_specialties` or that only users with role `'owner'` appear as a
gym's `owner_id`; such constraints would need to be enforced at the
application level or via triggers. Finally, the schema does not track
historical changes to a user's role or a gym's ownership over time,
so, for instance, if a gym changes owners, the history of the previous
owner is lost.