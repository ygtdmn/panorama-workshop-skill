# The HTTP API

Everything the Workshop does goes through `https://admin.panorama.garden/api/admin/...`. An agent calls the same routes the pages call.

## Signing in

- **Bearer.** Send `Authorization: Bearer <artist secret>` on every request. The secret is the one the artist types at the login page; it names the artist, and every write is recorded under that artist's name. Keep it in an environment variable (`PANORAMA_ADMIN_SECRET`); never put it in a URL, a file you share, a commit or a chat message. `scripts/pano.sh` sends it without putting it on the command line.
- **Browser.** In a browser the login page posts the secret once and sets a session cookie for a week. `fetch("/api/admin/...")` from an admin page then works with no header.
- `GET /api/admin/me` answers `{ actor: { id, name, ... } }`: who you are signed in as. The two Season 4 artists are `yigit-duman` and `dav`.
- A 401 is a bad or missing secret. A 403 on a write means the signed-in artist is not a Season 4 artist.

## Today

- `GET /api/admin/prereveal` answers `{ dayNumber }`: despite its name, the **token** being made now, such as 241 (Season 4 is tokens 211 to 270, day = token - 210).
- `GET /api/admin/season4/reveal` (optional `?token=`): the latest reveal as it goes, and `held` (a reveal waiting for a ready build, with its mood).
- The reveal runs at 16:00 UTC every day.

## Mood lanes

A mood must be open before it can paint or check.

- `GET /api/admin/prefill/session`: `{ tokenId, lanes: [{ id, mood, actorId, startedAt }], ... }`.
- `POST /api/admin/prefill/start { "mood": "Mild Joy" }`: opens that mood's lane for the token being made (only that token) and writes its brief in the background. A 409 says it is already open, or every mood is.
- `POST /api/admin/prefill/finish { "lane"?: "<lane id>" }` closes one lane, or every lane when `lane` is left out. Ask first; leave lanes open unless the artist asks.

## Mood names

Request bodies, query strings and the desk's lists (`lanes`, `pictures`, `davTakes`, `music`, `builds`, `decisions`) use the **label**. The desk's maps per mood (`briefs`, `pitches`, `pitching`, `pitchFailed`, `storyCards`) are keyed by the **key**. Take ids start with the key.

| Label | Key |
|---|---|
| Extreme Bliss | `extremeBliss` |
| High Bliss | `highBliss` |
| Mild Joy | `mildJoy` |
| Equilibrium | `equilibrium` |
| Mild Suffering | `mildSuffering` |
| Deep Suffering | `deepSuffering` |
| Extreme Anguish | `extremeAnguish` |

## Read routes (GET, under `/api/admin/season4/`)

| Route | Answer |
|---|---|
| `day?token=` | `{ day: { token, day, lead, leadName, accent, beat, scene, writtenMood, crossings, pose, arcDay }, characters: [{ id, name, accent, colour, look, days }], heldMood }`. The cast and their looks come from here. |
| `desk?token=` | `{ desk, presence }`: the whole Workshop desk for the token (below). Poll it while work runs. |
| `framework?token=` | the story framework: arc phases, mood ladder, Arc Kit, Continuity Ledger (canon) of the day's lead. |
| `dav?token=&mood=` | Dav's studio for a lane: his draft controller, the lead, what the mainnet controller will play. |
| `dav-session?token=&take=` | a take's Music Lab session as its maker last kept it. |
| `profiles` | the writers' model and prompt profiles. |
| `dataset` | every Season 4 token's pictures, takes, renders and builds (large). |
| `health` | engine, store, media, Comfy Cloud, runner and music readiness. |
| `edit/help`, `edit/models`, `edit/draft`, `edit/proposal`, `edit/cost`, `things`, `frames?job=` | the scene editor's (see `editor.md`). |
| `media/<key>` | a picture, render or video file; `?w=320` for a thumbnail. URLs in the desk already point here. |
| `build/...` | a build's page files. The desk's build entries carry these URLs; never build one by hand. |

## The desk

`desk` (from `GET desk`) holds, among others:

- `token`, `day`, `rev`.
- `written`: the day's story as written (`lead`, `beat`, `scene`, `crossings`, ...). `brief`, `briefs` (per mood).
- `lanes`: one per open mood: `{ mood, moodKey, season, prompt, ... }`.
- `pitches[moodKey]`: the story cards on offer (`cards`, each with an `id`). `pitching[moodKey]` is there while a pitch is being written. `storyCards[moodKey]`: the chosen card.
- `pictures`: newest first, each `{ id, n, mood, url, prompt, seed, check, castProblem, joins, parent, repaint, clean, favorite, by, at }`. `n` is the number the UI shows (#12). `check` is missing until the cast check has run; `castProblem` is null when there is nothing open (passed, fixed, or not checked yet), else the first open problem.
- `davTakes`: `{ id, mood, n, name, by, state: none | rendering | ready | changed, music }`.
- `music`: rendered pieces `{ id, mood, bars, bpm, duration, start, end, ... }`.
- `builds`: `{ id, picture, music, mood, chain, state, steps, why, versions, joins, days: [{ n, way, meet, points, scene, ... }], videos }`.
- `decisions`: a list, one per filed mood, `{ mood, build, version, votes, state, why, videos }`.
- `yesterday`: yesterday's published picture.
- `blindReads[picture]`, `diagnoses[picture]`, `traits`, `published` (once revealed).
- Failures sit beside what failed: `briefs[moodKey].failed`, `pitchFailed[moodKey]`, `checkFailed[picture]`, `blindReadFailed[picture]`, `diagnosisFailed[picture]`, `lanes[].musicError`, a build's `state: "failed"` with `why`, a decision's `why`.

Writes take ids: a picture id, a build id (`b003`, which the UI shows too), a take id (`mildJoy-2`), a render id (a take's `music`). The UI's #12 for a picture and Take 2 for a take are labels; map them to ids through the desk.

## Write routes (POST, JSON body, under `/api/admin/season4/`)

Every body names the token. Moods are always the full label: `Extreme Bliss`, `High Bliss`, `Mild Joy`, `Equilibrium`, `Mild Suffering`, `Deep Suffering`, `Extreme Anguish`.

| Route | Body | Does |
|---|---|---|
| `pitch` | `{ token, mood, steer?, async: true }` | writes 3 story cards with critic verdicts for a mood (async: poll `desk.pitches`) |
| `pitch/pick` | `{ token, mood, cardId }` | picks a card (its `id`) as the mood's direction |
| `direction` | `{ token, mood, direction, paintCount? }` | polishes a rough idea against canon, causality and crossings and sets it; `paintCount` 1 to 6 paints right away |
| `direction` | `{ token, mood, direction, beat?, crossings?, manual: true, paintCount? }` | saves the text exactly as given |
| `compile-prompt` | `{ token, mood, direction? }` | the picture prompt the compiler would write (nothing painted) |
| `lint-prompt` | `{ prompt, lead?, crossings? }` | instant prompt check (negations, letter-bearing nouns, torch, length, cast colours) |
| `blind-read` | `{ token, picture, force?, async: true }` | a promptless vision read of a picture (poll `desk.blindReads`) |
| `diagnose` | `{ token, picture, steer?, async: true }` | why a picture missed and a surgical prompt rewrite (poll `desk.diagnoses`) |
| `framework` reads, `canon` writes | `{ token, canon }` | saves the lead's whole Continuity Ledger: read `framework` first, change it, send it all back |
| `arc-kit` | `{ token, kit }` | saves the lead's whole Arc Kit (read first) |
| `arc-direction/draft` | `{ token, steer?, save? }` | drafts the arc's direction (saved unless `save: false`) |
| `canon-sync` | `{ token, day? }` | reads a published day's picture into the ledger by vision |
| `desk` | `{ token, op, ... }` | every other operation (below) |
| `edit/draft`, `edit/proposal`, `edit/cost`, `frames` | | the scene editor's (see `editor.md`) |
| `dav-rpc?token=&mood=&take=` | JSON-RPC | the Music Lab reads Dav's hub through this (browser use) |

## Desk ops (`POST desk`)

| op | Body | Notes |
|---|---|---|
| `brief` | `{ brief | null, mood? }` | sets a mood's own brief (null: back to the token's) |
| `writeBrief` | `{ mood }` | the writer writes that mood's brief again, in the background |
| `paint` | `{ mood, count, direction?, prompt? }` | count 1 to 6. With neither `prompt` nor `direction` the compiler writes the prompt from the mood's brief (the picked card or direction); `direction` is a tweak it folds in; `prompt` is painted exactly. The answer's `desk.painted` lists the ids the new pictures will have |
| `repaint` | `{ picture, selection, yesterday?, prompt, model, strength?, count? }` | inpaints a brushed part of a picture (see `pictures.md`) |
| `clean` | `{ picture }` | removes a watermark (about a minute), adds a cleaned sibling |
| `joinPicture` | `{ picture, width?, note?, count? }` | joins a picture to yesterday before any build |
| `pickPictureJoin` | `{ picture, candidate }` | uses one of its joins |
| `castCheck` | `{ picture }` | checks the build can find the lead and the crossings |
| `check` | `{ mood }` | cast-checks the lane's unchecked pictures |
| `cast` | `{ picture, who, at: [x, y] | null }` | points at a character by hand |
| `castBrush` | `{ picture, who, strokes | null }` | brushes over a pointed character |
| `castFixed` | `{ picture, on? }` | marks the cast check's lines fixed |
| `favorite` | `{ picture, on? }` | shared favourites |
| `discard` | `{ picture }` | ask first |
| `davTake` | `{ mood, from? }` | a new take, or a copy of one |
| `davTakeName` | `{ take, name }` | names a take |
| `davSave` | `{ mood, take, lab?, session? }` | saves a take's Lab work (its maker only) |
| `davMusic` | `{ mood, take?, lab? }` | renders a take (runner action) |
| `davKeep` | `{ mood, take, lab }` | keeps Lab work on the take (its maker only) |
| `davTakeDiscard` | `{ take }` | ask first |
| `build` | `{ picture, music, like?, fresh?, unpick? }` | see `builds.md`. The new build is the newest in `builds` with that picture and music |
| `tool` | `{ build, tool, day?, ... }` | see `builds.md` |
| `discardBuild` | `{ build }` | ask first |
| `file` | `{ build, mood? }` | puts a build into Decisions |
| `unfile` | `{ mood }` | takes it out (ask first) |
| `traits` | `{ traits: [{ name, value }] }` | draft token traits, written at the reveal |

Never send: `vote` (picking is the artists'), `traitsSend` (a mainnet transaction), `postX` (posts on X), `republishVideo` (owner only, rewrites a published video), and `POST reveal` (it runs the reveal).

Most desk ops answer `{ ok: true, desk }`. Some add to it or differ: `paint` adds `painted` inside `desk`, `davTake` adds `take` beside it, `davMusic` with `lab` adds `rendered`, `note` and `music`, `davSave` answers only `{ ok, at }`, `frames` answers `{ job }`, `edit/draft` answers `{ ok, rev, said, problems, notes, scene }`. A failure is `{ error }` with a status: 400 for a bad body, 404 for something not there, 409 for a refusal of state (being revealed, picked, scene moved, already rendering). Read `error` and act on its words. `scripts/pano.sh` prints the status and exits 1 on any 4xx or 5xx.

## Long work

- Paints, joins, cleans, renders, builds, redos and videos run on Comfy Cloud or the runner. The write answers at once; the result lands on the desk later. Poll `GET desk` every 10 to 20 s, and stop when the new picture, render or build state shows, or a failure field (above) names why. Check the one field you wait for: other entries on the desk may already be ready or failed.
- Story pitches, blind reads and diagnoses take `async: true`; their results land in `desk.pitches`, `desk.blindReads`, `desk.diagnoses`.
- Limits: one music render per lane at a time; at most 6 paints and joins on their way at once; one frames run per build and 2 in all. Runner actions chain: start a render, build, join, redo, settings change or video only once nothing of the token is on the runner (no build `making`, no join running, no lane `rendering`). The Workshop's own agent is held to this; over HTTP nothing refuses it, so hold yourself to it. A refusal says what is busy: wait for it, then go on.
- A token being revealed or already published refuses every write to its picked builds.

## Not reachable from outside

The engine's own Studio Agent conversation (`thread`) and `clear-story` are not proxied by the admin. Work through the routes above.
