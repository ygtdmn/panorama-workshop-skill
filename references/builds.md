# Builds

A **build** joins one picture and one rendered music take into the living brushstrokes page for the token's day and the day before it. The runner (a GPU machine) makes it in steps, in order:

`join` (today's left edge into yesterday's right edge) then `strokes` (the picture as brushstrokes, cast silhouettes) then `ground` (the horizon and depth plane, step key `scene`) then `walk` (the lead's journey in from yesterday and the camera) then `polish` (things found, clean plates) then `music` then `video`.

## Make one

```json
POST /api/admin/season4/desk
{ "token": 241, "op": "build", "picture": "<picture id>", "music": "<music id>" }
```

- `picture`: a picture id from `desk.pictures`. Its picked join (if any) is used. A picture with an open cast problem (`castProblem`) is refused until it is fixed (see `pictures.md`).
- `music`: a rendered music id from `desk.music` (a take whose `state` is `ready` has its `music` id).
- `like`: optional, another build id whose points and voices it takes, or `"season"` for the season's defaults.
- `fresh: true`: makes this picture's build in this mood again from scratch: the runner makes yesterday's and today's steps again, the settings stay. `unpick: true`: needed when the chain is picked in Decisions (takes the picks off; ask first).

The answer is the desk, with no build id: the new build is the newest entry in `desk.builds` with your picture and music. A build plays in its music's mood.

Then poll `GET /api/admin/season4/desk?token=` every 10 to 20 s. The build appears in `desk.builds` with `state` (`making`, `ready`, `failed`, `waiting`), `steps` (each `{ key, label, state, why? }`), `why` when it failed, `versions`, `joins`, `days`, `videos`. A step that waits names why (for example the music step waits for Dav's piece).

## Change one: the `tool` op

Send a tool only to a build whose `state` is `ready` or `failed`. Every change makes a new immutable version (`v1`, `v2`, ...); older versions stay. A change to a build whose chain is picked in Decisions is refused unless it sends `unpick: true`, which clears both artists' picks so they confirm the new version. Ask the artist before sending `unpick`.

```json
{ "token": 241, "op": "tool", "build": "b003", "tool": "<tool>", "day": 31, ... }
```

`day` defaults to the desk's day; only the desk's day and the day before can change.

| tool | fields | does |
|---|---|---|
| `join` | `width` (640, 1024 or 1280; day 1: 640 or 960), `note`, `count` 1 to 3 | asks the seam join again |
| `pickJoin` | `candidate` (a join option id from the build's `joins`) | uses another join option |
| `retouch` | `selection`, `prompt`, `model`, `strength?`, `count?` | inpaints the picked join over a brushed selection (strokes as `repaint` takes them, `{ shape, radius, softness, points: [{ x, y }] }` in shares); adds join options, never picks |
| `redo` | `step`: `strokes`, `scene` (the ground), `walk` or `polish`; `day` | makes a step again |
| `settings` | `step` + `patch`, or `steps` + `pointMerge` (+ `sceneWas`, `also`) | changes how the day is drawn (below) |
| `plate` | `off: true` for none | a clean plate of the place behind the day's things |
| `masks` | `things`: a list of brushed things, each a list of strokes `{ on, r, pts }` | things the finder missed, cut by the polish |
| `convert` | | the day's old feature rows into scene data |
| `revert` | `version`, `partial?` | the build back to one of its versions (ask first) |
| `reset` | | today and yesterday back to how a first build starts (ask first) |
| `video` | `again?: true` | records yesterday's and today's videos |
| `videoStop` | | cancels recording |

Also on builds: `{ op: "discardBuild", build }` (ask first), `{ op: "file", build, mood? }` puts a build into Decisions under a mood (default the mood it plays in).

## Settings: point rows and the walk

```json
{ "token": 241, "op": "tool", "build": "b003", "tool": "settings", "step": "strokes", "patch": { "point": { "rain": 0, "cview": 0.78 } } }
{ "token": 241, "op": "tool", "build": "b003", "tool": "settings", "step": "walk", "patch": { "way": "walk", "meet": "rise" } }
{ "token": 241, "op": "tool", "build": "b003", "tool": "settings", "steps": { "strokes": { "point": { "rain": 0 } } }, "pointMerge": true }
```

Prefer the `steps` form with `pointMerge: true` for point rows: it changes only the rows named and keeps the rest. A row set to `null` goes back to the season's default. A `patch` sets each setting it names on that step and keeps the others (null removes one): so `{ point: {...} }` on `strokes` replaces the whole point object, and `{ scene }` on `walk` keeps `way` and `meet`.

Common point rows (the full list, with ranges and defaults, is in the editor's Day tabs and in `edit/help`; refusals name the row):

| Row | What it does |
|---|---|
| `rain` | weather, 1 on, 0 off (off for indoor scenes) |
| `passers` | random passers-by, 1 on, 0 off |
| `cview` | camera distance 0.50 to 1.00, default 0.62; larger shows more height |
| `cx` | where the camera rests, -960 to 960 px from the lead, + right |
| `bwarm`, `btint`, `bhue` | colour balance: cool to warm, green to magenta, hue degrees |
| `breds`, `bred`, `bgreen`, `bblue` | channel gains 0 to 2, default 1 |
| `bbright` | Frame brightness 0.3 to 2 |
| `mlight`, `mfade`, `mbloom` | how the paint's light answers the music |
| `hlight`, `hfade` | how it answers the scroll |
| `vtrail`, `vwidth`, `vlight`, `vbright`, `vcol`, `vscol`, `vlcol` | the music's voice trails (colours as six hex digits or `"off"`) |
| `deep`, `deepcol`, `deeplit` | Deep Suffering sgraffito: what the cuts show (`Grey`, `Own`, `Ink`, `Red`), colour kept, lights kept |

Walk settings: `way` is `parallax` (default glide), `walk` (the lead walks across the depth plane) or `orb`; `meet` is `in`, `rise` or null. From day 22 on, the walk into a published day is frozen and any change to its way, meet or hand-drawn way is refused.

The ground (horizon and depth plane) is the `scene` step: if the lead floats or sinks, `redo` the step `scene`, or ask the artist to drag the ground line in the Build studio's Ground panel. A person with feet at y is drawn a × (y - horizon) px tall.

The day's scene is the walk step's `scene` setting. Write it through the editor or the editor's HTTP loop (`editor.md`), never by hand-building a whole scene without reading the current one.

## Look at a build

- `GET /api/admin/season4/build/<season>/<build>/<path>` streams a build's files (read only). The Build studio and the editor play the page itself.
- `POST /api/admin/season4/frames` photographs the day as the page plays it at scroll places you name (see `editor.md`; leave `scene` out to photograph the saved scene). Use it to check the camera, the lead's walk and every event before calling a build done.
- `GET /api/admin/season4/edit/cost?token=&build=&day=` gives what the saved day puts on-chain; `POST` it with a `scene` and `point` for a draft.

## Ready for the reveal

A day can be revealed only when a build for the price's mood is filed in Decisions, picked by both artists (their own votes), and its videos for yesterday and today are recorded. Check:

1. Build `state` is `ready`, nothing in Problems, the frames look right.
2. `{ op: "file", build, mood }`. It replaces a build filed there with no pick on it. Filing is refused when another build already holds a pick in that mood, and when the mood is not the music's.
3. Tell the artist you work for that it is filed, and ask them to tell the other. Voting is theirs alone. Once both have picked, the videos of yesterday and today are recorded by themselves; `tool: "video"` records them ahead of the picks.
4. Watch the mood's entry in `desk.decisions` (a list; find it by `mood`), its `state`: `voting`, `recording`, `ready`, `failed` (with `why`), or `changed` (the build moved on since it was filed: file it again).

The reveal publishes only a build both artists picked, with Dav's music, both videos recorded and current, and the filed version still the chain's newest.

Mood lanes are parallel: the price at 16:00 UTC chooses which mood publishes. A good day has a filed, picked build in each mood the price may land in; when the price sits near a boundary, cover both sides. If the price's mood has no ready build, the reveal is held until it has one.
