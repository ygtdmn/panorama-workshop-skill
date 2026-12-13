# The scene editor

A build's day is the picture laid as brushstrokes plus a **scene**: JSON the living page plays along the scroll. The scene holds puppets (moving figures), props, events (a stretch where a puppet's hands play a clip), cast entries, paint changes (ops), places (regions), effects, camera keys, the look and music links. The editor at `/season4/editor` is where both artists shape it. An agent shapes it the same way, either in a browser or over HTTP.

Open it at `/season4/editor?token=<token>&build=<build id>&day=<day number>` (Build studio has an Editor button per day). A build changes only the desk's day and the day before it, so `day` is `desk.day` or `desk.day - 1`.

## Read these first, every session

| Source | What it gives |
|---|---|
| `GET /api/admin/season4/edit/help` | The command language as data: every op the editor runs with its fields and an example, how a target names a place, guards, refusals, and `scene` (limits, clips, recipes, gaits, sockets, puppets, camera settings, music sources and curves, every region, effect, op and look type with its settings, and `scene.help`, a full written description of the scene JSON). About 55 KB. Read it whole once. It is generated from the live code, so it is always current. |
| `GET /api/admin/season4/things?token=&build=&day=` | The day's scene as saved, and the **things** found in the picture: `{ tag, label, kind (person, vehicle, carried thing, ...), box [x0,y0,x1,y1], feet [x,y], depth, who?, lead? }`. Tags 1 to 99 are the finder's, 100 + C is cast member C on the day (`lead: true` for the lead), 200 sky, 201 water, 202 grass and flowers, 203 cloth. Paint ops, cuts and sparkles name things by tag. |
| `GET /api/admin/season4/edit/models` | Characters made in 3D the engine can serve (for a cast entry `from: "model"`). |
| `GET /api/admin/season4/edit/draft?token=&build=&day=` | The unsaved draft, `sceneWas` (the guard a save sends), `fresh`, and the draft replayed: `scene`, `point`, `way`, `meet`, `problems`, `lost`. |

Coordinates: x 0..1920 from the day's left, y 0..1080 from the top, in px of the day's picture. Time is the scroll: a place on the scroll is px into the day (a number or `{ "x": px }`) or a mark (`{ "after": "<event>" | "<event>.end" | "journey.start" | "journey.out" | "journey.end" | "day.start" | "day.end", "dx": px }`). Scrolling back plays everything backwards.

## The lead and the journey

The day's lead walks in from the day before. That walk is the **journey**, laid by the page itself. Its marks are `journey.start` (sets off), `journey.out` (out of the car, on foot), `journey.end` (his walk ends at his final place, where he stands as painted). Rules the page enforces:

- A puppet of the lead takes over where his walk ends: no `from`, no `path`, `spawn: { at: { after: "journey.end" }, style: "paint" }`, and everything he does hangs after `journey.end`. Never anchor his actions on `journey.out`, on a fixed x, or on another day's places.
- Leave out his `despawn`. Keep what he does short: about 500 px from `journey.end` to the last landing, never over 1200 px.
- How the journey travels is the walk step's `way` (`parallax`, `walk`, `orb`) and how he meets his painted figure is `meet` (`in`, `rise`, or null). Where the editor's Walk section reads **Final**, the walk into the day was published and is frozen: any change to it is refused. Set the walk into the next day instead.
- The journey card's By can be Cut (his figure lifts on the day before, is laid here, the camera jumps), Pan (the camera moves from him there to him here) or No journey.

## Over HTTP: draft, check, look, cost, save

Nothing an agent sends to the draft makes a version. A version is made by a save. The safe loop:

1. **Read.** `GET edit/help` (once), `GET things`, `GET edit/draft`. Keep `sceneWas` and the draft's `rev`.
2. **Try.** `POST /api/admin/season4/edit/draft` with `{ token, build, day, ops: [...], dry: true }`. The answer is `{ ok, rev, said, problems, notes, scene }` or `{ error, refused: { code, text }, index }`. A list of ops lands whole or not at all. Fix what was refused and try again. `ok: true` can still carry `problems` and `notes` (what the page will not play as written, such as a puppet whose cast is not in the scene): treat every problem as a failure and fix it before going on.
3. **Look.** `POST /api/admin/season4/frames` with `{ token, build, day, at: [places], scene: <the scene from step 2>, width: 1280 }`. Places: px into the day, a mark, or an event as `"take"` (its middle), `"take@0.2"` (0 its start, 1 its end), `"take.end"`. It answers `{ job }` (202) at once; poll `GET /api/admin/season4/frames?job=<id>` until `state` is `done` (a minute or two) for base64 JPEG frames, `problems`, `issues`, `errors` and `times` (where each event, key and the journey fall on the scroll). One run per build at a time; 2 in all; a 409 names the running job. Look before, during and after each event: a hand clip or a throw cannot be judged blind.
4. **Cost.** `POST /api/admin/season4/edit/cost` with `{ token, build, day, scene, point }`: the pack's bytes, fragments and gas against the cap, heaviest first. Nothing is written. Keep cuts small: a day's cuts share about 40000 bytes on-chain, about 7 a stroke.
5. **Hand over or save.**
   - Collaborative (preferred): send the ops without `dry`. They join the draft under the artist's name and an open editor on that day plays them within seconds. Tell the artist to review and press Save.
   - Headless save: `POST /api/admin/season4/desk` with `{ token, op: "tool", build, day, tool: "settings", step: "walk", patch: { scene }, sceneWas, via: "editor" }`. With point rows, way or meet too, use the steps form: `{ token, op: "tool", build, day, tool: "settings", steps: { strokes: { point: { <row>: value | null } }, walk: { scene?, way?, meet? } }, pointMerge: true, sceneWas, via: "editor" }` (`sceneWas` goes only with the walk's scene, `pointMerge` only with point rows). A 409 with "The day's scene changed since it was read" means someone saved between: read again and redo. After a headless save, `GET edit/draft` again: if the draft holds only ops you sent, `POST edit/draft { token, build, day, discard: true }` so the stale draft is not offered back. If it holds the artist's ops (`by` is not you), leave it and tell the artist: a discard drops their unsaved work too.
   - A save on a build that is picked in Decisions is refused unless it sends `unpick: true`, which takes both artists' picks off. Ask the artist first.

Op addressing in short (the full rules are in `edit/help`): a target is a path such as `scene/actors/worker/path/2/p`. Lists with ids take the id (actors, events, ops, regions, effects, cast); other lists take an index from 0. An op that names something by index must carry `was` (the value it expects) or the request's `rev`. Ops that hang a time on a mark (`event.add` or `record` with `hang`, `anchor.set`) need `marks` in the request, or the editor's last ones. With no editor open, either write the time into the item itself as `{ "after": "<mark>", "dx": px }` through a core `add` (the example below needs no marks), or run `frames` once and send `marks`: each mark is the page's strip px in `times` less `times.x0` (`journey.end` is `times.journey.end - times.x0`, an event is its `x0 - times.x0`, its end `x1 - times.x0`).

## A worked example: the lead leaves a cup for a passer-by

Dry-run on the editor's own checker: it lands with no problems and no notes. The lead's puppet is the page puppet by number: 0 newcomer, 1 nightworker, 2 caretaker, 3 performer, 4 runaway, 5 youngone; 6 to 9 are passers-by (coat, long coat, jacket) and a nurse. Use the day's lead from `GET day`, and take the places from `GET things` (the lead's feet, the pavement's y).

```json
{ "token": 241, "build": "b007", "day": 31, "dry": true, "ops": [ { "op": "batch", "ops": [
  { "op": "add", "target": "scene/actors", "value": { "id": "lead", "kind": "puppet", "cast": 3,
      "spawn": { "at": { "after": "journey.end" }, "style": "paint" } } },
  { "op": "add", "target": "scene/actors", "value": { "id": "cup", "kind": "prop", "recipe": "cup", "size": 0.06, "attach": "lead.hand.n" } },
  { "op": "add", "target": "scene/events", "value": { "id": "setdown", "on": "lead", "clip": "putdown",
      "at": { "after": "journey.end", "dx": 60 }, "len": 220,
      "do": [ { "detach": "cup", "at": 0.55, "len": 40, "to": { "p": [1180, 965], "spread": 0 }, "then": [ { "kind": "rest", "len": 2000 } ] } ] } },
  { "op": "add", "target": "scene/actors", "value": { "id": "passer", "kind": "puppet", "cast": 6,
      "spawn": { "at": { "after": "setdown.end" }, "style": "fade" },
      "path": [ { "at": { "after": "setdown.end" }, "p": [1560, 965], "h": 190, "d": 0.4, "face": -1 },
                { "at": { "after": "setdown.end", "dx": 260 }, "p": [1215, 965], "h": 190, "d": 0.4, "face": -1, "gait": "stand" } ] } },
  { "op": "add", "target": "scene/events", "value": { "id": "take", "on": "passer", "clip": "pickup",
      "at": { "after": "setdown.end", "dx": 280 }, "len": 220,
      "do": [ { "attach": "cup", "to": "passer.hand.n", "at": 0.5 } ] } }
] } ] }
```

- The lead's puppet takes over from his walk: no `from`, no `path`, no despawn; he stands where his walk ends, with his own size and colours, and goes back into his paint when all he does is done.
- Everything he does hangs on `journey.end` or on his own events, never on a fixed x. The passer-by hangs on the lead's event, so moving it moves them too.
- `detach` lets go of a prop: `to.p` is where it lands, in px of the day, on the pavement just ahead of him; `then` is what it does after (`fall`, `float`, `sink`, `rest`, `blow`). `attach` puts it in a hand. A thrown prop is a `detach` with a longer `len` and some `spread`; a torn one is a `split` (`{ "split": "<prop>", "into": 2..24, "at": 0..1 }`, its pieces `"<prop>*"`).
- A path key with `p`, `h` (px tall) and `d` (depth) places a puppet; two keys walk it between them. Match `h` to a person standing at that y (`things` gives painted people's boxes).
- Then frames at `["journey.end", "setdown@0.6", "take@0.5", "take.end"]` with the answer's `scene`, look at each, and send the same body without `dry`.

The scene ops: `batch`, `set`, `add`, `remove`, `path.move`, `record`, `path.shift`, `path.remove`, `key.pin`, `item.set`, `prop.add`, `act.add`, `event.retime`, `anchor.set`, `event.add`, `item.dup`, `rename`, `camera.key`, `look.set`, `look.span`, `music.add`, `music.set`, `music.remove`, `keys.shift`, `key.remove`, `way.set`, `meet.set`, `hand.set`, `point.set`. Never send `known.keep` or `known.show`: keeping a problem "as is" is the artist's call.

## In a browser: `window.__sceneEditor`

An agent driving a browser (Claude in Chrome or similar) on the editor page can call the editor's own API from the page's JavaScript. Each command runs the same function as its button, so the stage, the Ops list and the undo history match what a person would see. Open the editor, wait for `window.__sceneEditor.state().landed === true`, then:

```js
const ed = window.__sceneEditor;
ed.help();                       // every method in short
ed.ids();                        // every item: { id, list, kind, keys }
ed.scene();                      // the draft scene JSON
await ed.seek(1200);             // px into the day
ed.select("worker");
await ed.keyHere();              // K: key him where he stands
ed.apply([{ op: "event.retime", id: "rip", by: 20 }]);  // ops, one change, by "agent"
ed.setPoints({ rain: 0 });       // day point rows
ed.plainProblems();              // { open: [{ key, line, fix }], kept }
await ed.save();                 // Save: one new version (refuses on problems or a picked build)
```

Queries answer at once: `day`, `scene()`, `log()`, `changes()`, `at()`, `state()`, `ids()`, `times()`, `marks()`, `problems()`, `plainProblems()`, `boxes()`, `keyPoints()`, `points()`, `walk()`, `chip()`, `help()`. Commands answer `{ ok, why?, sel, at }`: `select`, `toggle`, `seek`, `step`, `stop`, `nudge`, `copy`, `paste`, `frame`, `play`, `tool` (`scroll`, `move`, `camera`, `box`, `path`), `record`, `speed`, `phone`, `keyHere`, `chipDo`, `undo`, `redo`, `remove`, `duplicate`, `turn`, `add(what, who?, o?)`, `hide`, `lock`, `fix(key)`, `keep` (do not use), `relay`, `save`. Ops: `apply(ops, by?)`, `setPoints(rows)`, `replace(seq, op)`.

Ids: `"worker"` (any item), `"worker/key/2"` (his key 2, counted from 1), `"journey"`, `"camera"` or `"camera/2"`, `"cast/worker"`, `"painted/3"` (painted thing 3), `"old/spots"` and the other old features, `null` for the day. Another day opened in place makes a new `window.__sceneEditor`: read it again and wait for `landed`.

## The editor, as its Guide teaches it

The editor has a Guide (the Guide button): 15 lessons done on the open day. Nothing is saved until Save, and a lesson's changes can be taken back at its end. Summarised here so an agent can follow an artist or work the UI.

**The screen.** The stage is the day as the page plays it with the draft on top. The Hierarchy lists everything in the scene (journey, puppets, props, his taxi, events, cast, paint, places, effects, camera); a double click takes the stage to it. The Inspector shows every row of the selection; Reset takes a setting out and the row says what the page plays instead. With nothing selected (Esc) the Inspector is the day with six tabs: Look, Points and voices, Camera, Music, Day, Scene JSON. Help writes each row's help under it. The Timeline lays rows along the day in px: bars are stretches, diamonds are keys, the vertical line is the playhead. The status row under the stage always says what a drag, click, wheel and Alt+wheel do now. `?` opens the Shortcuts sheet. A line "Plays on the site. The on-chain page plays it after the next page upload." marks a kind the on-chain page does not play yet.

**Time.** Scrolling is time. Wheel over the picture steps time in every tool. Q is the Scroll tool (drag moves time); a middle drag or Space with a drag moves time in any tool. Space plays and pauses (0.25x to 3x; Dav's music is clean at 1x). Left and Right step 10 px (Shift 100). Home and End go to the day's edges. Alt+comma and Alt+period jump stop to stop. Click the readout to type a px. Sound on plays the day's music with the stage. The season row over the lanes shows every day in its mood colour; a click opens another day in place. Over the Timeline: Ctrl+wheel zooms, Shift+wheel pans, A fits the day.

**Select and move.** W is Move. A click selects the top thing; again on the same spot selects the next one down. Right click lists everything under the pointer and offers what can be added there. Drag a puppet: with no path he moves where he stands, with a path the whole path moves. Ctrl+arrows nudge 1 px (Shift 10). Alt+wheel sizes (height), Alt+Shift+wheel is depth; Z switches sizing about Feet or Middle. Ctrl+click adds to the selection, Shift+click takes a range, a drag on empty paint boxes a selection. F shows the selection. G toggles handles. The eye and lock in the Hierarchy hide or lock for working only. Ctrl+D duplicates, Ctrl+C and Ctrl+V copy and paste (also across days), F2 renames everywhere, Delete removes, Ctrl+Z and Ctrl+Shift+Z undo and redo.

**Add a character.** Puppets row, Add: one of the season's ten puppets (Newcomer, Night worker, Caretaker, Performer, Runaway, Young one, three passers, the Nurse) or a cast entry of the scene. A new thing is alone on the stage: drag it into place, Enter when done. Set height (Alt+wheel) and depth (Alt+Shift+wheel) so he is a person's size where he stands. Inspector: Plays (who), Faces (Left, Right, As he walks), Layer (Back under every figure, Front over every figure, Own in between). Comes in and Goes: Painted (out of his own painted figure stroke by stroke), Fades, or At once, over how many px and when. Stands at: Place, Height, Depth, or Thing (stands him at a painted thing). Cast, Add: a season character gathered from the build's days, a new puppet, a character made in 3D, or a made character. Right click a painted person, Cut it into the cast: the cut becomes a cast entry made of that paint; Walks on gives it a puppet's legs. The Library tab holds every addable thing as cards (Cast, Puppets, Clips, Props, Paint, Places, Effects, Camera, Music sources): click a card then the stage, or drag it there. Carries lets a puppet carry a painted person (Carried 0 to 1 on each key, Lift her paint out removes her painted figure while he carries her).

**Make him walk.** P is the Path tool: with a puppet selected, each click is where his walk goes next. Play it back. K keys him where he stands at the playhead. Shift+R is Record: a drag keys the selected puppet at the playhead, and holding him while the wheel or Play moves time records a run as one change. While Record is on, Box, Path, Brush and every Add are off. Each key has Moves (Walk, Run, Backwards, Stand), Faces, Speed, Height, Depth, Pose (Sit, Kneel, Crouch), Lying, Layer from here. A key's anchor is Fixed place or Follows (moves with its mark). Several selected and K keys all; Shift+K keys every puppet changed since the last key. Shift+F loops the selection's span.

**Hands, props and events.** Events row, Add: Hold, Tear, Throw, Pick up, Put down, Write, Wave, Point, Look down, Nod, Smoke, starting at the playhead, 300 px long. Inspector: Who, Does, Starts, Lasts, Loop every. Drag its bar on the Timeline to move it, its end to size it (Alt pins it to a fixed place, otherwise it hangs after the mark before it). Props row, Add: Paper, Card, Flower, Cup, Bag, Bottle, Cigarette, in the near hand of the selected puppet. Drag a prop's Hierarchy row onto a puppet's row to put it in his hands. On the event, What happens lists actions: take it, tear it, throw it or its pieces, each with its share of the event and, for a throw, where it lands (drag the cross on the stage) and what it does after. Pose hands and head by dragging their handles inside an event (a built-in clip is copied first). The Animation panel's Clip shows a clip from 0 to 1 with Near hand, Far hand, Lean, Head and Events.

**The walk into the day.** Select Journey: By is Cut, Pan or No journey, with Sets off and Cuts at. Day tab, Walk: Parallax, Walks or Orb; Meets the lead: As the ground allows, Walks into them, Rises as paint. Day tab, Video: where the day's video starts and ends. Way by hand: Draw on the map. Lay the walk again re-lays it after changes. His taxi (Add on His taxi): Stands in for a painted car, Driver, keys for its drive; Wreck his taxi under Paint. From the day before: Walks along (a painted person of yesterday walks in with the lead) and Chase (yesterday's lead follows someone in his taxi), one of each a day, none on day 1. Hides the walker on a puppet of the lead hides his walker from a place.

**The camera.** E is the Camera tool. Each day has its own camera; a camera key changes it at one place, reached over Ease, and given back before the day ends. Drag on the picture to move the frame across (writes a key at the playhead); Alt+wheel nearer or farther. Alt+Shift+wheel turns what the chooser names: Eye (opens and shuts the picture), White, Lids, Exposure, Frame brightness. Ctrl+Shift+F keys the frame as it is. A key's rows: When, Ease, Distance, Across, Up, Roll, Eye, White, Lids, From and At; Own eases a setting back to the day's own, Reset takes it out of the key. Day tab Camera holds the day's own camera (Camera distance `cview`, Where the camera rests `cx`). Video frame and Phone draw what the recorder films and an upright phone's shape.

**Light and look.** The look belongs to the day (select nothing, Look tab). Medium of paints the day in another mood's medium; the day keeps its own mood. Exposure (can change along the day) and Frame brightness (whole day). The medium mixes Wash, Sgraffito, Burn, Gloss and Sway: Mild Suffering is all Wash, Deep Suffering all Sgraffito, Extreme Anguish all Burn, the bliss moods Gloss and Sway. Ground is the colour between strokes. Add a span: a part of the day with its own look, eased in and out. T is the Box tool: drag a box and choose what it becomes (glass, a cut, a lamp, a spot, or the paint in it lifted, painted over or lit). Right click a painted thing for its light (Own light: lit windows, signs). Glow is an effect that lights the paint around someone. A colour row has From the picture. Points and voices: Dots, Colour, Shape and direction, Density, Voices.

**Effects.** Aura, Sparkles, Glow, Trail, Splash, Ripples, Smoke, Wind (one a day). An effect that goes with someone is made on the selection or asks Click who it is on. Amount is Same all day or keyed Over the day. Each kind has its own rows. One Sparkles on a painted thing a day.

**Paint and places.** The picture is painted strokes; a painted thing is a piece that can be picked alone. Paint row, Add: Lift out (torn, cut or faded), Lay in (arrives), Paint over (another colour), Move (along its keys), Own light. Picks says which paint: a thing, a person, a box, an oval, or all paint left or right of a line. Key its Amount to make the paint lift or arrive at a moment. Places row, Add: Spot (fine dots, clear of the dark medium), Glass (grey and dark paint not drawn, what is behind shows), Light (a ring of lit paint), Repeat (a stretch played again, a longer street), Cut (paint past a line is gone). B is the Brush: brush over a thing the finder missed and Save things; it becomes a painted thing a scene can pick (its own version, never part of the draft). Old features (Spots, Glass, Sparkles, Walks along, Chase) on days made before the scene: Convert writes them into the scene.

**Keys and the Timeline.** A key is what something is at one place on the scroll. X chooses whether a new key hangs On events (moves with the nearest mark) or On the scroll (fixed px). Drag a key along its lane. The magnet snaps to the playhead, keys, event edges, marks and day edges (Ctrl lets go). `[` and `]` nudge in time (Shift 10). Double click a lane to key there. Ripple moves what hangs on a dragged event with it; Alone keeps it in place. Bars draws Dav's music bars and lets keys snap to them. The Animation panel: Keys (dopesheet), Curves (how the page eases), Clip. The page plays only so many keys; the status row warns from three quarters.

**Music.** Sound on and Play at 1x. Music tab: music links (Listens to Kick, Chord, Hat, Bass, Melody, Loudness, Each bar or A motif; Moves a number of an op, place or effect), with Gain, Attack, Release, Curve (linear, ease, pulse, step), Range, Only near someone, Only between two places. The Library's Music sources shelf makes a link to the selection.

**Save, undo and versions.** Nothing is saved until Save (Ctrl+S). The draft is kept on the engine and offered back with Bring back. Ops lists every change with who sent it; Undo to here; Replay shows the draft after any op. Top bar chips: Making (a version is being made), Build stopped, Changed on the server, who else is here. Save makes a new version of the build (with the day before too when changed); the checker runs first; a picked build asks first. Versions: Go back to one, or Reset everything (today and yesterday back to a first build; asks first). On-chain tab: bytes, fragments and gas against the cap, amber from three quarters. Problems: the checker's list with fixes. Scene JSON tab: the whole scene as text; every card has Copy JSON.

**Try before it lands.** Ops tab, Send ops as JSON: checks typed ops on a copy of the draft. Apply makes them one change. Try shows them on the stage as a proposal with Before, After, Keep, Keep up to, Drop.

**Layouts.** Default, Animate (big Timeline with Animation beside it), Stage (stage only, Shift+Space). Panels move with Move to. The Inspector's search finds rows by name; Changed only shows rows that differ. Open the page shows the saved version as it plays outside the editor.

## What to stay away from unless asked

- Kinds and fields the on-chain page does not play yet (the editor marks them "Plays on the site"): a walk along, a chase, his taxi placed by a scene, a cut that walks or looks left, a made character, a puppet's carry. A published day must play the same on-chain, so do not add these to a day that will be revealed unless the artist asks.
- `known.keep` and `known.show` (Keep it like this): the artist's.
- Versions Go back and Reset everything: ask first.
- A cast entry's colours: the artist's; leave them as they are.
