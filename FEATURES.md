# rails-veast — feature log

The journal starts with the city book. Older travel-log screens are not reconstructed here.

## Shipped

### City book

- **Date:** 2026-12-20
- **Status:** shipped
- **Commit:** `6a63a46`
- **Shipped:** a public page per person (`/@handle`) and per city (`/@handle/city`). The owner adds a place with a name, Eat / Sleep / See, a country, a city, and a short note. Geocoder drops the pin. The city page is a map of that city plus big place cards. The old world map and the terminal are no longer the front door.
- **Limits:** the app name is still Veast. Notes are English. There is no payment. A place is found from its name and city, not from a street address. Production keeps `prepared_statements: false` because Neon is reached through its pooler.
