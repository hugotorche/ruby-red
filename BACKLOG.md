# ruby-red — backlog

Dated 2027-01-01. The app is a city book: `/@handle` and `/@handle/city`. A host can also keep a lodging guest guide. The link includes an unguessable token.

Each item still needs Hugo’s go-ahead before any build.

## Next

1. **Words.** The screens are simple English. Switch them if Hugo wants French.
2. **Mail.** Password reset stays on the form until Hugo provides an SMTP server. Then set the Fly secret `SMTP_ADDRESS` and send the reset email. Do not invent a provider.

## Not now

- **Monetization.** Hugo wants the app to earn money later. First the town page has to be the thing people send. A later path is a booklet for hosts and small hotels, or a town page someone pays to keep current. No prices, no checkout, no Polar.
- **A world map.** Log Pose keeps the journey. This app stays on one city.
- **The CI Ruby setup.** It fails on push and does not block the Fly deploy. Leave it until Hugo asks.

## Shipped

- 2026-12-20: city books on the existing Rails stack. See `FEATURES.md`.
- 2026-12-20: the product name is Locale. The repo and the Fly address stay `rails-veast`.
- 2026-12-20: Hugo picked Ruby Red. The repo and the Fly address stay `rails-veast`.
- 2026-12-20: the repo is `ruby-red`, the Fly app is `ruby-red`, and the yellow accent is ruby `#c8102e`. The old Fly app `rails-veast` is not deleted.
- 2026-12-20: Add a place opens. The city-state country files are readable in the image.
- 2026-12-20: Hugo set the intention. Small towns first. The town page replaces a Google Maps list. Money waits until the page is worth sending.
- 2026-12-20: adding a place from a town no longer lists every city in the country. From the book, the town is one text field.
- 2026-12-21: a town page leads with the town. Still there and Gone keep a town current. An empty book is one Add a place button.
- 2026-12-28: a visitor can save a place from a shared town into their own book. See PR #21.
- 2026-12-29: the owner can reorder places in a town. See PR #22.
- 2026-12-29: a host can share a lodging guest guide. See PR #23.
- 2026-12-31: the owner can add one photo to a place. See PR #24.
- 2027-01-01: a host can copy places from their town book into a lodging guide. See FEATURES.md.
