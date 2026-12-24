# Organiser

Workspaces, projects and tasks for small teams. Built with [Dartvel](https://dartvel.dev).

Live: **https://organiser.sigmadev.digital**

Organiser started in June 2020 as a Flutter app ("A Task Management/Work Space App for all Major
Operating systems") that only got as far as a login screen. In December 2026 it was rebuilt from
scratch as a Dartvel app; the 2020 code is in the git history.

## What it does

- **Accounts.** Sign up, sign in, sign out, forgot/reset password, change email or password, see
  signed-in devices and delete the account: Dartvel's own account pages (`/login`, `/sign-up`,
  `/forgot-password`, `/account/profile`, `/account/security`, `/account/sessions`,
  `/account/delete`). Deleting an account erases the person's memberships with it.
- **Workspaces.** Start a workspace and get an eight-character join code with no look-alike
  letters (no 0/O or 1/I/L). Anyone signed in joins with the code. The owner can rename it.
  Everyone sees the members.
- **Projects** inside a workspace: create, rename, delete (with its tasks).
- **Tasks:** title, notes, due date (YYYY-MM-DD or DD/MM/YYYY, or Today / Tomorrow / In a week),
  priority (low, normal, high, urgent), status (to do, doing, done) and an assignee among the
  workspace's members. Each task has its own page (`/tasks/<id>`).
- **Board view:** one column per status, sorted by priority then due date; move a task with
  Start / Done / Back to To do / Reopen (buttons, so it works by keyboard and screen reader).
- **List view:** one list, filtered by status (all, open, to do, doing, done) and due date (any,
  overdue, today, next 7 days, no date), with a tick box to mark a task done.
- **My tasks** (`/today`): everything assigned to you in every workspace, grouped into overdue,
  today, the next 7 days, later and no date; finished tasks on request.
- A public landing page, `/privacy` and `/terms`.

Every record is read and written through the backend functions in `lib/backend/functions`, which
check workspace membership; the models' data API is closed by the policies in `lib/policies`.

Every screen is written in Dartvel primitives (DVBox, DVText, DVModifier, signals,
`@DVFunctionalWidget`); pages hold only their `@DVPage` function and the screens live in
`lib/components`. The rules that need no server (join codes, names, due dates, sorting, filtering,
grouping) are in `lib/services` with their tests in `test/`.

Light mode is warm paper and black ink; dark mode is graphite. One highlighter yellow marks what
is due today and what is urgent. Type: Space Grotesk and Inter (SIL Open Font License).

## Run, test and build

```sh
dartvel dev                  # http://localhost:8823
flutter test                 # rules, screens, legal pages
dartvel build web-server     # one binary, build/server, with the web app inside
```

## Deploy (organiser.sigmadev.digital)

The server runs the single `build/server` binary as the systemd unit `organiser`
(`/etc/systemd/system/organiser.service`), behind nginx
(`/etc/nginx/sites-enabled/organiser.sigmadev.digital.conf`, proxy to 127.0.0.1:8823) and
Cloudflare (proxied).

- `/srv/organiser.sigmadev.digital/env`: `DARTVEL_PORT`, `DARTVEL_DATA_DIR` and
  `DARTVEL_CACHE_DIR` (outside the releases, so every release keeps the database),
  `DARTVEL_PRIVACY_KEY` (never change it), and `ORGANISER_SMTP_HOST` / `ORGANISER_SMTP_PORT` /
  `ORGANISER_MAIL_FROM` for password-reset mail (read in `lib/backend/boot.dart`).
- Releases: copy the binary to `/srv/organiser.sigmadev.digital/releases/<timestamp>/server`,
  test it on a spare port with the same env, then
  `ln -sfn releases/<timestamp> /srv/organiser.sigmadev.digital/current` and
  `sudo systemctl restart organiser`. Check `curl -sI https://organiser.sigmadev.digital/`.
