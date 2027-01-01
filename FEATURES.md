# ruby-red — feature log

The journal starts with the city book. Older travel-log screens are not reconstructed here.

## From the town book

- **Date:** 2027-01-01
- **Change:** from a lodging guide, the host can copy one or several places already noted in their town book for the same town. Each place is copied, with its note, pin, and photo. Eat stays Eat. See becomes Sights. Sleep also becomes Sights, because a lodging guide has no Sleep category; a stay the host noted is a place in town worth knowing, and the host can change the category afterwards. Editing or removing the copy does not change the town book, and the other way round. A place already copied into that guide is not added again. New copies go to the end of the guide. Only the owner can do this, and only with their own town places.
- **Limits:** words stay English. Mail still waits. The town book is not rewritten when the guide copy changes.

## Place photos

- **Date:** 2026-12-31
- **Change:** the owner can add one optional photo to a place, change it, or remove it. Guests and visitors see a compact photo on the place card, on town pages and lodging guides. The photo is resized, compressed, and stored as JPEG. Location data is removed. Only the owner can add or remove a photo. A lodging photo is shown only with the guide link. Saving a place copies the photo into the visitor's book, so the saved card stays the one they saw. If the original photo later changes or goes, the copy keeps what was saved. Photos live in the same Neon database as the rest of the book, so they survive a Fly deploy and a restart. The machine disk is not used. See PR #24.
- **Limits:** one photo per place. Words stay English. Mail still waits. No new storage account is required.

## Lodging guest guide

- **Date:** 2026-12-29
- **Change:** a host can keep a guest guide for one lodging. The public link looks like `/@hugo/stay/lake-house/` plus an unguessable token. Those pages stay out of search engines. The page shows the lodging name, a short welcome, and any practical info the host filled in: arrival, wifi, parking, house rules, in one compact section. Empty fields stay hidden. The host is told that anyone with the link can see what they write. Places use Eat, Groceries, Transport, Sights, and Emergencies. For a guest, Maps is the main action on each place and Save stays discreet. The host can print a QR code for the guide. Guest visits are counted for the owner only. The owner's own visits are not counted, and the app does not store IP addresses. Town pages and their links, such as `/@hugo/morges`, stay as they were. Existing places keep Eat / Sleep / See.
- **Limits:** words stay English. Mail still waits. A saved copy of a lodging place goes into the visitor's town book.

## Shipped

### Reorder a town

- **Date:** 2026-12-29
- **Status:** shipped
- **Commit:** `29f9ba4`
- **Shipped:** the owner can change the order of places in one of their towns. A small handle beside the title drags a place on a phone or a desktop. Small up and down arrows do the same move, including with a keyboard. The order is stored in `position`. Visitors see that same order and cannot change it. Existing places keep the order they already had: Eat, then Sleep, then See, then the name. A new place, including a place saved from a friend's town, goes to the end.
- **Limits:** words stay English. Mail still waits. The town page is one list, so a move can put a See above an Eat.

### Save a shared place

- **Date:** 2026-12-27
- **Status:** shipped
- **Commit:** `35efb64`
- **Shipped:** a visitor on a shared town page can Save a place into their own book for the same town. The copy keeps the name, Eat / Sleep / See, the note, and the pin. It credits the original author with a link back to that town page. A signed-out visitor signs in or creates an account, then the save finishes. A second Save does not add another copy. Only the owner can edit or remove their places.
- **Limits:** words stay English. Mail still waits. The original place can later be marked Gone; the saved copy stays.

### City book

- **Date:** 2026-12-20
- **Status:** shipped
- **Commit:** `6a63a46`
- **Shipped:** a public page per person (`/@handle`) and per city (`/@handle/city`). The owner adds a place with a name, Eat / Sleep / See, a country, a city, and a short note. Geocoder drops the pin. The city page is a map of that city plus big place cards. The old world map and the terminal are no longer the front door.
- **Limits:** notes are English. There is no payment. A place is found from its name and city, not from a street address. Production keeps `prepared_statements: false` because Neon is reached through its pooler.

### Locale

- **Date:** 2026-12-20
- **Status:** shipped
- **Commit:** `688e1dd`
- **Shipped:** the product name is Locale. It shows in the header, the page titles, and the vitrine card. The repo, the Fly app, and https://rails-veast.fly.dev stay `rails-veast`.
- **Limits:** the address does not say Locale.

### Ruby Red

- **Date:** 2026-12-20
- **Status:** shipped
- **Commit:** `d91aa4b`
- **Shipped:** the product name is Ruby Red. It shows in the header, the page titles, and the vitrine card. The repo, the Fly app, and https://rails-veast.fly.dev stay `rails-veast`.
- **Limits:** the address does not say Ruby Red.

### Ruby address

- **Date:** 2026-12-20
- **Status:** shipped
- **Commit:** `8cf891e`
- **Shipped:** the Fly app and the public address are `ruby-red`. The GitHub repo is `ruby-red`. Buttons, the header dot, map pins, and the vitrine emblem use ruby `#c8102e`. Reset links use `ruby-red.fly.dev`.
- **Limits:** the old Fly app `rails-veast` is not deleted. Mail still waits on `SMTP_ADDRESS`.

### A town that stays current

- **Date:** 2026-12-21
- **Status:** shipped
- **Commit:** `ab5efd2`
- **Shipped:** the town page leads with the town and the country. A visitor's button is Copy link. The owner marks a place Still there, or Gone. After 90 days the owner sees "Worth a check." An empty book is one Add a place button.
- **Limits:** a place is not hidden from visitors when it is stale. Words stay English. Mail still waits.

### Simple add

- **Date:** 2026-12-20
- **Status:** shipped
- **Commit:** `2505bde`
- **Shipped:** from a town, Add a place asks for the name, Eat / Sleep / See, and a note. The town stays put. From the book, the town is one text field. The home example is `/@hugo/morges`.
- **Limits:** an existing place does not yet have a separate way to move to another town. Words stay English. Mail still waits.

### Add a place

- **Date:** 2026-12-20
- **Status:** shipped
- **Commit:** `66ca9da`
- **Shipped:** the add form opens. Country files for city-state are built into the image, and the runtime user can read them.
- **Limits:** the city list is still the full list for the chosen country.

### Password form

- **Date:** 2026-12-20
- **Status:** shipped
- **Commit:** `9858a72`
- **Shipped:** the reset form no longer crashes when mail is missing. It says mail is not connected. The link host for a future email is `ruby-red.fly.dev`.
- **Limits:** no email is sent until `SMTP_ADDRESS` is set.
