# Backend API contract (as inspected)

Source of truth: `joyfulpath/apps/api/src` in the web repo. Nothing here is
invented; each section is verified against the controllers when its phase is
implemented. Base URL: `<host>:3001/api` (global prefix `api`).

## Transport
- Auth: `Authorization: Bearer <access_token>`. The JWT strategy accepts the
  bearer header as well as the web's HttpOnly cookie.
- Errors: `{statusCode, timestamp, path, message}`; `message` is a string or a
  list of validation strings. Messages are English: the app maps by status.
- Null results are converted to `[]` or `{}` by a global interceptor.
- Lists: `{data: [...]}` (some endpoints may return a bare array); the client
  accepts both (`unwrapList`).
- Rate limits: 120 req/min global; login 10/min, forgot/reset password 5/min.
- Swagger (dev only): `/api/docs`.

## Authentication (verified, Phase 1)
| Call | Notes |
| --- | --- |
| `POST /auth/login` `{username, password, role?}` | `username` matches username **or email**, case-insensitive. Students may also log in with a PIN. Returns `{access_token, user:{id, username, role, displayName, forcePasswordChange, isProfileComplete}}`. Any failure is a generic 401 "Invalid credentials". `role` is only checked for a match. |
| `POST /auth/logout` | Clears the cookie only; the server keeps no token list. |
| `POST /auth/change-password` `{currentPassword, newPassword}` | Authenticated. |
| `POST /auth/forgot-password` `{identifier}` / `POST /auth/reset-password` `{token, password}` | Reset link is built for the **web** app (`WEB_APP_URL`). |
| `GET /users/me`, `PATCH /users/me`, `PATCH /users/complete-profile` | Profile. |

**No refresh token.** JWT lifetime is `JWT_EXPIRES_IN` (default 2h). On a 401
the app signs the user out and asks them to log in again.

## Route / role map (from `@Roles` guards)
Routes with no `@Roles` are open to any authenticated user, with scoping done in
the service. Roles: `admin`, `priest`, `instructor`, `parent`, `student`.

| Area | Routes (roles) |
| --- | --- |
| Users | `POST/GET /users`, `PATCH/DELETE /users/:id`, `reset-password`, `toggle-status` (admin, priest); `/users/me`, `/users/:id/siblings` (any) |
| Students | `GET/POST/PATCH/DELETE /students`, `import/template|preview|execute` (admin, priest, instructor); `GET /students/:id` (any, scoped) |
| Classes | `GET/POST/PATCH /classes`, add/remove student (admin, priest, instructor); `DELETE /classes/:id`, add/remove instructor (admin, priest) |
| Instructors / parents / priests | `GET /instructors/dashboard` (admin, priest, instructor); `GET /parents/children` (parent); `GET /priests/families` (admin, priest) |
| Attendance | `qr/generate`, `manual`, `class/:classId` (admin, priest, instructor); `qr/scan` (student); `GET /attendance/me`, `percentage/:classId/:studentId` (any) |
| Lessons | CRUD + attachments (admin, priest, instructor); `GET`, `:id/start`, `:id/complete` (any) |
| Tasks | CRUD, `submissions`, `submissions/:id/review` (admin, priest, instructor); `:id/submit` (student) |
| Quizzes | create, add questions (admin, priest, instructor); list/get (any); `:id/start`, `attempts/:attemptId/submit` (student, admin, instructor, priest) |
| Reading plans | `active`, `:id/progress` GET/POST (any) |
| Events | create/update/delete (admin, priest); list, `:id/rsvp` POST/DELETE (any) |
| Announcements | create (admin, instructor, priest); list (any) |
| Prayer requests | all roles |
| Gamification | `me`, `leaderboard/mine`, `leaderboard/global/:type`, `leaderboard/class/:classId` (any) |
| Games | `start`, `:sessionId/progress`, `:sessionId/end` (any) |
| Store | `GET rewards` (any); `POST redeem/:id` (student); `redemptions/mine`; `redemptions/pending|export`, `fulfill`, `reject`, create/update/deactivate rewards (admin, priest, instructor) |
| Notifications | `GET`, `PATCH :id/read`, `PATCH mark-all-read`, `DELETE :id` (any) |
| Analytics | `class/:classId/overview` (admin, priest, instructor); `dashboard`, `supervision` (admin, priest); `student/:studentId` (any, scoped) |
| Files | `POST upload` (admin, instructor, priest, student); `GET :name` |

## Differences from the product brief (backend wins)
1. **Blessing Store:** the monthly limit is decided by the backend.
2. **Priest permissions** are broader than the brief's "view only" in places
   (creates events, manages users, rewards, lessons). The app follows the guards.
3. **Instructors** can create/edit rewards and approve/reject redemptions.
4. **Notifications are DB-only**: no FCM or websocket, so the app can fetch
   and poll but cannot receive push notifications until the backend adds it.
5. **Files** are stored on the server's local disk (`POST /files/upload`).
6. **Password reset** emails link to the web app, not a mobile deep link.
7. The Expo app at `joyfulpath/apps/mobile` already exists in the web repo and
   is untouched; this Flutter app is a separate repository.

