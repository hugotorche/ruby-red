# ruby-red — backlog

Dated 2026-12-20. The app is a city book: `/@handle` and `/@handle/city`.

Each item still needs Hugo’s go-ahead before any build.

## Next

1. **Words.** The screens are simple English. Switch them if Hugo wants French.
2. **Mail.** Password reset stays on the form until Hugo provides an SMTP server. Then set the Fly secret `SMTP_ADDRESS` and send the reset email. Do not invent a provider.

## Not now

- **Monetization.** A later path is a booklet for Airbnb hosts and small hotels, or a page for travel and food creators. No prices, no checkout, no Polar.
- **A world map.** Log Pose keeps the journey. This app stays on one city.
- **The CI Ruby setup.** It fails on push and does not block the Fly deploy. Leave it until Hugo asks.

## Shipped

- 2026-12-20: city books on the existing Rails stack. See `FEATURES.md`.
- 2026-12-20: the product name is Locale. The repo and the Fly address stay `rails-veast`.
- 2026-12-20: Hugo picked Ruby Red. The repo and the Fly address stay `rails-veast`.
- 2026-12-20: the repo is `ruby-red`, the Fly app is `ruby-red`, and the yellow accent is ruby `#c8102e`. The old Fly app `rails-veast` is not deleted.
- 2026-12-20: Add a place opens. The city-state country files are readable in the image.
