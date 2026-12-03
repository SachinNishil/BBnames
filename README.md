# Name Swipe

A small progressive web app for picking a name together. Two profiles, one deck,
swipe right on what you like, and the app shows you where you agree.

## Running it

Service workers and installation need a real origin, so open it over http, not
as a `file://` path.

```bash
cd Core
python3 -m http.server 8080
```

Then open `http://localhost:8080` on the laptop, or
`http://<laptop-ip>:8080` on a phone on the same wifi.

For a shared, installable version, push the contents of `Core/` to a GitHub
repo and turn on GitHub Pages. Once it is on https, Chrome offers "Install app"
and iOS Safari offers "Add to Home Screen".

## What is in here

| File | What it does |
| --- | --- |
| `index.html` | Markup for all four views |
| `styles.css` | Everything visual, including the blue and pink themes |
| `app.js` | State, swipe gestures, matching, CSV export |
| `data/names.js` | The name list, generated from the source sheet |
| `data/changelog.js` | Version history, newest first; the app reads the current version from it |
| `sync.js` | Supabase sync: queue, push, pull, live updates |

v1.4 through v1.9.1 need no migration. v1.11 does: `supabase/migrate-v1.11.sql`.

## Shipping a version

Three things move together:

1. Add an entry at the top of `data/changelog.js`, newest first.
2. Bump `CACHE` in `sw.js` to the same number.
3. Push.

The footer line in Settings and the Version history screen both read
`CHANGELOG[0]`, so the version never has to be typed into the markup.

## The supabase folder

Anything that gets pasted into Supabase lives in `Core/supabase/` and nowhere
else, so there is never a question about which files are code and which are
database work.

- `schema.sql` is the whole schema as it currently stands. It is for building a
  fresh project in one go. Never run it against the live database.
- `migrate-*.sql` are the individual changes, in order. Each one is run once.
- `fix-permissions.sql` is a one off grant fix from early on.
- `APPLIED.md` records which of them have actually been run.

`sync-updates.py` reads `APPLIED.md`. Anything ticked there is listed in the
upload batch as "commit only". Anything not ticked is listed under a heading
that says to push it to Supabase. So the batch always tells you which of the
two things a SQL file needs.
| `config.js` | Your Supabase URL and anon key |
| `supabase/` | Everything that touches the database, see below |
| `SETUP-SYNC.md` | Step by step guide to turning sync on |
| `vendor/supabase.js` | The Supabase client, kept local so the app works offline |
| `manifest.webmanifest` | PWA metadata |
| `sw.js` | Service worker, offline cache |
| `icons/` | App icons, including a maskable one |
| `Chosen list 1.xlsx` | The original sheet the list was built from |

## How the data is organised

Every name carries a `tag`:

- `shortlist` — came off your sheet, shown with a gold "Already on our list" badge
- `new` — added in this build
- `blend` — made from Sachin, Nishil, Menaka, Sukumar, Thulasi, Ranjit and Amudha
- `world` — rooted outside India but easy on an Indian tongue, terracotta badge
- `kerala` — Malayalam rooted, including Mappila and Christian Kerala names, green badge
- `middle` — interfaith middle ground, Asian roots with Indian elements, sand badge
- `sinhala` — Sinhala, the everyday Sri Lankan register, lilac badge
- `modern` — short contemporary Indian names, pale green badge
- `drav-trad` — traditional Dravidian, the classical and temple register
- `drav-modern` — modern contemporary Dravidian
- `drav-intl` — Dravidian names that travel internationally
- `custom` — added from inside the app

Boys render blue, girls render pink, everywhere in the app.

As of v1.11 the deck holds 1405 names: 951 boys and 454 girls.

The three Dravidian categories are 100 each, all Sanskrit or Indian rooted, and
every one of the 300 begins with D, K, H, N, S, T, R or V. Beyond Sanskrit and
Tamil it draws on Malayalam, Kannada, Telugu, Bengali, Odia, Marathi, Gujarati,
Punjabi, Kashmiri, Assamese, Naga, Ladakhi and Himachali, plus Persian and
Arabic as they are used in India. 55 of them are place names, rivers, valleys,
hill towns and forts, and 15 come from ragas.

v1.6 added 200 more under the `world` tag, 100 per gender, with roots outside
India: Italian, Greek, Latin, Persian, Turkish, Armenian, Slavic, Nordic,
Finnish, Irish, Welsh, Hebrew, Arabic, Swahili, Yoruba, Japanese, Vietnamese
and others, plus clipped place names in the same vein. They are chosen to sit
naturally in an Indian mouth rather than to sound foreign.

v1.7 added 100 Malayalam rooted names, 50 per gender, covering the everyday
Kerala register, Mappila names and Christian Kerala names.

v1.9 added 100 under the `middle` tag, 50 per gender: contemporary and
international with Indian roots, drawing on Buddhist virtues (metta, karuna,
mudita, upeksha), the Sanskrit derived names of Indonesia, Thailand, Cambodia,
Burma and Sri Lanka, and Tibetan. Chosen to sit on neither side of a faith.

## Storage and sync

Local storage is the source of truth for the screen, so the app never waits on
the network. Everything sits under the key `nameswipe.v1`: profile names, the
active profile, both sets of swipes, deck options and any names added.

With `config.js` filled in, every change is also queued and pushed to Supabase,
and the app subscribes to live updates from the other phone. If a push fails it
stays in the queue under `nameswipe.queue.v1` and retries when the connection
returns. Pulls are skipped while the queue is non-empty, so a local change is
never overwritten before it has been sent.

Leave `config.js` blank and the app runs exactly as before, on one device only.

See `SETUP-SYNC.md` to turn sync on.

## Keyboard

Right arrow likes, left arrow passes, up arrow super likes, down arrow undoes.

## One filter for everything

The Boys / Girls / Both control in the top bar is global. It drives the deck,
the matches list, the finalists and the full name list. Nothing has its own
gender filter any more; the list used to, and that was the inconsistency.

## Finalists

Three tabs: Swipe, Matches, Finalists. Ten slots for boys and ten for girls,
keyed in the database by `(gender, slot)`. With Both selected all twenty show,
grouped by gender.

Adding one asks whether the name is the first name or the last name, and fills
that side of the slot. The slot keeps that choice in `role` and shows it as a
small badge, so you can tell at a glance which half was the pick. Both fields
stay editable, and the full name is read back underneath as you type.

Slots are shared, so one of you filling a slot fills it on the other phone, and
they are in the CSV export in their own section.

One trap worth recording: the empty slot card originally used the class `empty`,
which already belonged to the swipe deck's end-of-deck panel and carries
`position: absolute`. Every slot stacked on top of the others. The slot class is
now `slot-empty`, and the deck's rules are scoped under `.deck-wrap`.

## Navigation

Two tabs, Swipe and Matches. The avatar in the top left opens Settings and
tapping it again comes back. The gender filter hides while Settings is open.

Every view change and overlay pushes a history entry, so the phone's back
gesture steps back through what you did rather than closing the app. At the
root it re-anchors instead of exiting.

## Theme

Auto, Light or Dark, set in Settings. Auto follows the phone. Dark is the same
warm palette at low light, not a cold grey. The colours all come from CSS
variables on `:root` and `html[data-theme="dark"]`.

## The swipe screen shows nothing about the other person

By design. The card carries the name, origin and meaning and that is all. You
find out where you agree in Matches, not while you are deciding. The old
"hide names the other one passed" option was removed for the same reason.

## Filtering matches

Matches has its own search box. It filters both the matches list and the
"only one of you" list, across name, origin and meaning, and it works inside
whichever chip is active.

Gender comes from the Boys / Girls / Both control in the top bar, which now
filters the deck and the matches list. The chips under the Matches heading are
about the choices instead. There are thirteen, covering every combination the
two sets of votes can produce.

Four of them are lenses on one person: that person's stars, and that person's
yes. Those show everything that person marked, not only the names that became
matches, grouped by what the other person said: starred, then liked, then
passed, then not seen yet.

The remaining chips are flat filters: all matches, both starred, liked by both
without stars, one yes and one no, passed by both, waiting on each of you,
neither has seen, and names carrying comments. Chip labels pick up the live
profile names.

## Why a swipe never comes back

Three layers, because this went wrong twice.

The first and most important is pagination. Supabase returns at most 1000 rows
for a plain `select`, with no error and no indication that anything is missing.
Once the two sets of votes together passed a thousand, every pull handed the app
a truncated list, so votes past the cap looked unmade and their names went back
into the deck. `selectAll()` in `sync.js` reads in pages of 1000 until a short
page comes back. Votes, names and comments all go through it. This is the kind
of bug that cannot appear until the data is large enough, so test with volume,
not with a handful of rows.

In `sync.js`, a flush removes only the entries that actually uploaded, and it
removes them from the queue as it stands when the flush finishes. The earlier
version replaced the whole queue, so anything added mid-flight was discarded.
The next pull then found no record of those swipes and put the names back in
the deck, which is why a handful of names cycled round forever.

In `app.js`, every vote is held in `unconfirmed` until it comes back from the
database. If a pull arrives without it, the app keeps its own answer, pushes it
again, and gives up only after three tries. So even a write that fails silently
cannot revert the deck.

Both are covered by the harness in the notes below: a control build cycles
names, the current build does not, including when one write in three is thrown
away.

## Why swiping is fast

Three things, all local first.

A leaving card is reparented into `#deckFx` and animates there, and the deck
redraws in the same frame. The next card is interactive immediately, so a run
of quick swipes never queues behind an animation.

`saveSoon()` keeps state in memory and writes to `localStorage` 400ms later, so
a burst of swipes serialises once rather than once per card. A forced `save()`
runs on `pagehide` and when the tab is hidden.

Matches redraw only when you are looking at them. Every vote updates the cheap
badge count and sets a dirty flag; the full list is built when you open the tab.
The ordered name list is cached and rebuilt only when the seed, the shuffle
setting or the custom names change.

On the network side, `sync.js` queues each change and pushes on a 500ms debounce,
so twenty fast swipes go up as one batch.

## Verdict slots

Every row in Matches and in the list shows two slots, the first for profile 1
and the second for profile 2, each captioned with that person's initial. The
icon is a tick on sage for a like, a cross on terracotta for a pass, a star on
gold for a super like, and a dashed outline when they have not seen it. All
four are the same size.

## Comments and changing your vote

Tapping any row opens the name. From there you can change your own vote between
Pass, Like and Star, or tap the current one again to clear it, and you can leave
comments. Comments are shared through the `comments` table and show who wrote
them. A row with comments carries a small count.

## Super likes

A vote is `like`, `pass` or `super`. A super counts as a like for matching, and
marks the name as starred. Either person starring is enough. Starred names sort
to the top of Matches and have their own filter. Tapping the star in Matches
flips your own vote between `like` and `super`.

## Shared shuffle

Shuffle is not a local setting. The order comes from a seed held in the
`settings` table, so both phones deal the same deck and you meet the same names
at roughly the same time. "Shuffle into a new order" picks a new seed and pushes
it to both. Names are ordered by a hash of their id and the seed, so adding a
name slots it in without disturbing the rest of the order.

## Update banner

`sw.js` deliberately does not call `skipWaiting()` on install. A new version
installs and waits. The app notices, drops a bar down from the top, and the tap
is what promotes it. So shipping a change is: edit the files, bump `CACHE` in
`sw.js` and the version in `index.html`, push. Both phones see the bar on their
next open.

## Bumping a version

Change `CACHE` in `sw.js` and the version string at the bottom of `index.html`
whenever you ship. Skipping this means browsers keep serving the cached build
and the update bar never appears.
