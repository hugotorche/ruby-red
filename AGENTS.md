# ruby-red — agent guide

Loggi works on this repo and on `~/VSCode/log-pose`. Read this file, `BACKLOG.md`, and the latest `FEATURES.md` entry before a change. Nothing ships without Hugo’s agreement.

## What it is

Ruby Red is a shareable city book. A person keeps the few places they would send a friend, one small town at a time. The public pages are `/@handle` and `/@handle/city`, for example `/@hugo/morges`. Keep that example. Zurich is only the photo on the vitrine. Small towns come before capitals. Switzerland is the case Hugo named: people turn over, and in some areas a good place is hard to find. The town page is what you send instead of a Google Maps list. A host can also keep a guest guide for one lodging, at `/@handle/stay/lodging/token`. The token is unguessable. Those pages stay out of search engines. Existing town links stay as they are. This is not a world travel journal, and it is not Log Pose. The product name is Ruby Red. The git repo is `hugotorche/ruby-red`. The Fly app is `ruby-red` at https://ruby-red.fly.dev. The old app `rails-veast` is still on Fly and is no longer deployed.

The aim is to earn money later. Do not add a price, a checkout, or Polar until Hugo asks. The page has to be worth sending before it can be sold.

Adding a place from a town page asks for the name, Eat / Sleep / See, and a short note. The town is already known. Do not render the full city list of a country. From the book, with no town yet, the country is a select and the town is one text field. Adding a place from a lodging asks for the name, Eat / Groceries / Transport / Sights / Emergencies, and a short note. The lodging town is already known.

A town page leads with the town. The visitor's button is Copy link. A visitor can Save a place into their own book for the same town. The copy credits the original author, with a link back to that town page. A signed-out visitor signs in or creates an account, then the save finishes. Saving the same place twice does not add a second copy. Only the owner may edit or remove their own places. The owner can reorder the places in a town. That order is stored in `position` and is what visitors see. Visitors cannot change it. A new place, including a saved copy, goes to the end of that town. The owner can mark a place Still there, which stores `confirmed_at`. After 90 days the owner sees "Worth a check." Visitors still see a stale place. Gone removes it. An empty book for the owner shows Add a place and Add a lodging. A city URL with no places still 404s. A lodging URL with no places still opens.

A lodging guide leads with the lodging name and a short welcome. Optional practical info is arrival, wifi, parking, and house rules, shown as one compact section. Empty fields stay hidden from guests. The host is told that anyone with the link can see what they write. On a lodging guide, Maps is the guest's main action on each place, and Save stays discreet. The owner sees Maps as a compact link. The host can print a QR code for the guide. The QR page is public to whoever has the link. Printing hides the site header and the buttons. The owner sees a guest visit count. The owner's own visits are not counted. The count stores no IP address. Town places keep Eat / Sleep / See. From the owner's lodging guide, the host can copy one or several places from their own town book for that town. The guide gets its own copy of the note, the pin, and the photo. Eat stays Eat. See becomes Sights. Sleep becomes Sights, because a lodging guide has no Sleep; the host can change the category afterwards. A place already copied into that guide is not added again. New copies go to the end of the guide. Only the owner can do this, and only with their own places. A saved copy of a lodging place goes into the visitor's town book and keeps its category. A visitor book does not list lodgings.

The owner can add one photo to a place, change it, or remove it. Guests and visitors see a compact photo on the place card. Only the owner may change a photo, checked on the server. A lodging photo is served only with the guide token, or to the signed-in owner. Saving a place copies the photo into the visitor's book, so the saved card stays the one they saw.

The stack stays: Rails 8, Ruby 3.2.2, Hotwire (Turbo and Stimulus), Devise, the `city-state` gem, Geocoder, Leaflet, ruby-vips, SQLite in development, Neon Postgres in production through the Fly secret `DATABASE_URL`. That URL uses Neon's pooler, so production keeps `prepared_statements: false` in `config/database.yml`. Turning it back on aborts the boot migration. The models are `users`, `map_points`, `guides`, and `place_photos`. A user has a public `handle`. A map point is one place: `name`, `kind`, `country`, `city`, a short note in `short_description`, `position`, and coordinates filled by Geocoder on save. The owner may add one optional photo. The photo is resized, compressed, stripped of location data, and stored in `place_photos` in the same database, so it survives a Fly deploy. Town kinds stay `eat`, `sleep`, and `see`. Lodging kinds are `eat`, `groceries`, `transport`, `sights`, and `emergencies`. A lodging place stores `guide_id`. A copy from the town book also stores `imported_from_id`. A saved copy also stores `source_place_id` and `source_user_id`, and it keeps a copy of the photo. A guide is one lodging: `name`, `slug`, `share_token`, `welcome_note`, `country`, `city`, the practical fields, and `visit_count`. Dates and `long_description` remain in the table and stay off the screens.

The front door is the explanation, then the signed-in person’s cities. The old terminal page is still at `/home/log` and is not linked. `/map` and `/map/demo` redirect.

## Look

Big type, one column, thick borders, ruby (`#c8102e`) and navy, large buttons. The header dot and the map pins use the same ruby. A child should see the next action. Do not bring back a world map, a route line, or a dashboard.

## Deploy

The Fly app is `ruby-red`, region `fra`, one shared CPU, 1 GB. The machine sleeps when idle (`min_machines_running = 0`). The address is https://ruby-red.fly.dev. Do not add a second machine to this app. The old Fly app `rails-veast` still exists and is not deleted. Heroku is the old host. The README is the short public description. Do not treat it as the deploy guide.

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
- Do not add payments or a creator plan until Hugo asks. The idea is noted in `BACKLOG.md`.
- Do not change Log Pose from this repo.
- Do not print `DATABASE_URL`, `RAILS_MASTER_KEY`, or `FLY_API_TOKEN`.
