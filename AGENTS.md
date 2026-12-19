# rails-veast — agent guide

Loggi works on this repo and on `~/VSCode/log-pose`. Read this file before a change. Nothing ships without Hugo’s agreement.

## What it is

rails-veast is Hugo’s Rails map (Ruby 3.2.2). Leaflet, map points, Devise. SQLite in development. Production uses Neon Postgres through the Fly secret `DATABASE_URL`. The Fly app is `rails-veast`, region `fra`, one shared CPU, 1 GB. The machine sleeps when idle (`min_machines_running = 0`). The address is https://rails-veast.fly.dev. Heroku is the older host. Do not add a second Fly machine.

`DATABASE_URL` and `RAILS_MASTER_KEY` are Fly secrets. Do not commit them. `config/master.key` stays out of git.

## Deploy

A push to `main` deploys. `.github/workflows/fly.yml` runs `flyctl deploy --remote-only --ha=false --yes`. flyctl is pinned to 0.4.118. The GitHub secret `FLY_API_TOKEN` is a Fly deploy token for the `rails-veast` app only. It is not the log-pose token and not the Radikan token.

`.github/workflows/ci.yml` still runs on a push to `main`. The deploy workflow does not wait for it.

From `~/VSCode/rails-veast`, once `flyctl` is authenticated:

```bash
flyctl deploy --remote-only --ha=false --yes
```
