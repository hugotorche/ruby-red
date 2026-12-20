# ruby-red — agent guide

Loggi works on this repo and on `~/VSCode/log-pose`. Read this file, `BACKLOG.md`, and the latest `FEATURES.md` entry before a change. Nothing ships without Hugo’s agreement.

## What it is

Ruby Red is a shareable city book. A person keeps the places they would send a friend, one city at a time. The public pages are `/@handle` and `/@handle/city`, for example `/@hugo/tokyo`. This is not a world travel journal, and it is not Log Pose. The product name is Ruby Red. The git repo is `hugotorche/ruby-red`. The Fly app is `ruby-red` at https://ruby-red.fly.dev. The old app `rails-veast` is still on Fly and is no longer deployed.

The stack stays: Rails 8, Ruby 3.2.2, Hotwire (Turbo and Stimulus), Devise, the `city-state` gem, Geocoder, Leaflet, SQLite in development, Neon Postgres in production through the Fly secret `DATABASE_URL`. That URL uses Neon's pooler, so production keeps `prepared_statements: false` in `config/database.yml`. Turning it back on aborts the boot migration. The models stay `users` and `map_points`. A user has a public `handle`. A map point is one place: `name`, `kind` (`eat`, `sleep`, or `see`), `country`, `city`, a short note in `short_description`, and coordinates filled by Geocoder on save. Dates and `long_description` remain in the table and stay off the screens.

The front door is the explanation, then the signed-in person’s cities. The old terminal page is still at `/home/log` and is not linked. `/map` and `/map/demo` redirect.

## Look

Big type, one column, thick borders, ruby (`#c8102e`) and navy, large buttons. The header dot and the map pins use the same ruby. A child should see the next action. Do not bring back a world map, a route line, or a dashboard.

## Deploy

The Fly app is `ruby-red`, region `fra`, one shared CPU, 1 GB. The machine sleeps when idle (`min_machines_running = 0`). The address is https://ruby-red.fly.dev. Do not add a second machine to this app. The old Fly app `rails-veast` still exists and is not deleted. Heroku is the old host. The README still mentions Heroku. Do not treat the README as the deploy guide.

A push to `main` deploys. `.github/workflows/fly.yml` runs `flyctl deploy --remote-only --ha=false --yes`. flyctl is pinned to 0.4.118. The GitHub secret `FLY_API_TOKEN` is a Fly deploy token for this app only. It is not the log-pose token and not the Radikan token.

The container runs `bin/rails db:prepare` before the server, so a migration ships with the boot. `DATABASE_URL` and `RAILS_MASTER_KEY` are Fly secrets. Do not commit them. `config/master.key` stays out of git. Do not print secret values.

Password reset does not send mail in production until the Fly secret `SMTP_ADDRESS` exists. Without it, the form stays up and says mail is not connected. Do not pretend an email was sent.

`.github/workflows/ci.yml` still runs on a push to `main`. The deploy workflow does not wait for it. The Ruby setup in that CI workflow fails. Do not fix it unless Hugo asks.

From `~/VSCode/ruby-red`, once `flyctl` is authenticated:

```bash
bin/rails test
bin/rails db:prepare
flyctl deploy --remote-only --ha=false --yes
```

After a deploy, open https://ruby-red.fly.dev and https://ruby-red.fly.dev/up.

## Leave alone

- Do not commit the untracked `myapp/` directory.
- Do not add payments, host booklets, or a creator plan until Hugo asks. The idea is noted in `BACKLOG.md`.
- Do not change Log Pose from this repo.
- Do not print `DATABASE_URL`, `RAILS_MASTER_KEY`, or `FLY_API_TOKEN`.
