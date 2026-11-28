# Activities API (branch: crud-activities)

New CRUD endpoints for Activities, Activity Availabilities, and Activity Instructors. All routes are JSON, under base path (no prefix), session-cookie auth (see Auth section). All require `manager` or `admin` permission (`current_user.management?`) except where noted.

## Auth

Session cookie-based (not JWT). FE must send requests `credentials: 'include'` (cookie `session` set by `POST /auth/login`). On 401, re-auth via login flow. These endpoints have no `allow_unauthorized_access` — unauthenticated request → `401 { "error": "Unauthorized" }`. Non-management user → `403 { "error": "Forbidden" }`.

## Error shapes

- `401` `{ "error": "Unauthorized" }`
- `403` `{ "error": "Forbidden" }`
- `404` `{ "error": "<ActiveRecord message>" }` (e.g. record not found)
- `422` `{ "error": "<message>" }` — validation failure or missing required param
- `429` `{ "error": "Too many attempts" }` (rate-limited routes only, not on activities)

---

## Activities

### `GET /activities`
List all activities.
Response `200`: array of Activity objects.

### `GET /activities/:id`
Response `200`: Activity object. `404` if not found.

### `POST /activities`
Body (all required): `name` (string), `description` (string), `base_cost` (decimal, >= 0), `duration` (decimal, >= 0).
Response `201`... actually `200` (controller does not set `:created` explicitly, uses default render). Response: Activity object.
`422` if missing params or validation fails.

### `PATCH /activities/:id`
Body (all optional): `name`, `description`, `base_cost`, `duration`.
Response `200`: updated Activity object.
`404` not found, `422` validation failure.

### `DELETE /activities/:id`
Response `204` no content.
`404` if not found.

**Activity object shape:**
```json
{
  "id": 1,
  "name": "Surf Lesson",
  "description": "Beginner surf lesson",
  "base_cost": "50.0",
  "duration": "2.0"
}
```

---

## Activity Availabilities

Represents a bookable date range + cost for an activity. One activity can have many non-overlapping availabilities.

### `POST /activities/create_activity_availability`
Body (all required): `activity_id`, `start_date`, `end_date`, `cost` (decimal >= 0).
Validations: `end_date` must be after `start_date`; must not overlap an existing availability for the same activity.
Response `200`: ActivityAvailability object.
`404` if activity not found. `422` missing params / validation (overlap, date order, negative cost).

### `PATCH /activities/update_activity_availability`
Body: `activity_availability_id` (required, used to locate record — note: passed as plain param, not `:id` in path), plus optional `start_date`, `end_date`, `cost`.
Response `200`: updated ActivityAvailability object.
`404` not found, `422` validation failure, `422` if `activity_availability_id` missing.

**ActivityAvailability object shape:**
```json
{
  "id": 1,
  "activity_id": 1,
  "start_date": "2026-12-01",
  "end_date": "2026-12-07",
  "cost": "75.0"
}
```

---

## Activity Instructors

Links users (with an employee-eligible permission: `employee`, `instructor`, `manager`, `admin`) to a specific activity availability.

### `POST /activities/add_instructors`
Body (required): `activity_availability_id`, `instructor_ids` (array of user ids).
Response `200`: array of ActivityInstructor objects (one per added instructor).
`404` if availability/user not found. `422` if a user lacks employee-eligible permission, duplicate instructor on same availability, or missing params.

### `DELETE /activities/remove_instructors`
Body (required): `activity_availability_id`, `instructor_ids` (array of user ids).
Response `200`: array of the availability's *remaining* ActivityInstructor objects (after removal), not the removed ones.
`404`/`422` as above.

**ActivityInstructor object shape:**
```json
{
  "id": 1,
  "activity_availability_id": 1,
  "user_id": 3
}
```

---

## Notes for FE integration

- No pagination on `GET /activities` or `GET /users` — returns full table. Fine for now, flag if activity count grows.
- `base_cost`, `duration`, `cost` are decimals serialized as JSON numbers/strings depending on AR decimal serialization — treat as string-parseable numbers, don't assume float precision.
- All management-only routes require the logged-in user's `permission` to be `manager` or `admin` — `employee`/`instructor`/`guest` get `403`.
- `update_activity_availability` and instructor add/remove take the target id as a body param, not a URL path segment — don't build these as RESTful nested routes on the FE.
