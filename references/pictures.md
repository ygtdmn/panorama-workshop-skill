# Pictures

A day's picture is 1920x1080, painted by **Krea 2 Turbo** (8 steps, CFG 1, no LoRA, no negative prompt) on Comfy Cloud. It is then joined to yesterday's right edge and read by the build: the build lays it as brushstrokes, finds every person and thing in it, and lifts the lead out to walk. A picture works when it tells the day's beat to a stranger, continues yesterday, and gives the build clean figures to lift.

## How a picture gets made

`brief or story card` then (optional paint-time tweak) then **the prompt compiler** (a vision model that sees yesterday's right edge, the arc's medium for the mood, canon and the world) then **paint** then **automatic join** to yesterday at 640 px then **automatic cast check**.

```json
POST /api/admin/season4/desk
{ "token": 241, "op": "paint", "mood": "Mild Joy", "count": 2 }
{ "token": 241, "op": "paint", "mood": "Mild Joy", "count": 2, "direction": "at dusk, rain starting" }
{ "token": 241, "op": "paint", "mood": "Mild Joy", "count": 1, "prompt": "<a whole prompt, painted exactly as written>" }
```

- `count` 1 to 6; at most 6 paints or joins on their way at once. The mood's lane must be open (`POST /api/admin/prefill/start`).
- With neither `direction` nor `prompt` the compiler writes a prompt from the mood's brief. A `direction` (600 characters at most) is a tweak the compiler folds in. A `prompt` (4000 at most) is painted as is.
- The answer returns at once; its `desk.painted` lists the ids the new pictures will have. They land in `desk.pictures` later (newest first, with `id`, `n`, `url`, `prompt`, `seed`, `joins`, `check`, `castProblem`). Poll `GET desk` until each id is there with a join and a `check`.
- `POST season4/compile-prompt { token, mood, direction? }` shows the prompt the compiler would write, without painting. Read it, edit it, lint it, paint it as `prompt`.
- `POST season4/lint-prompt { prompt, lead?, crossings? }` is instant and free. Run it on every prompt you write. It scores 100 less 22 an error and 8 a warning.

## Writing a prompt that paints well

At CFG 1 with no negative prompt, every word steers. A negated noun paints that noun: "no cars" puts cars in, "windows unlit" lights windows. One paragraph of plain prose, 150 to 250 words, each fact once, in this order:

1. **Opening sentence: the medium, a painter and work, and the event.** "A lean matte oil painting in the manner of Edward Hopper's Early Sunday Morning, of a newcomer opening the front door of his first home on a quiet street." The opening wins: the event goes here, not the street.
2. **The lead, one sentence:** the accent garment named, the action and props, where in the place, whole from head to shoes, feet on the ground, small within the place. Size comes from the distance named in the opening ("seen from across the wide square"), never from a fraction.
3. **Each other person, one sentence each:** position and action, a dark faceless silhouette in plain black or grey.
4. **The setting from the bottom up:** a straight band of pavement or road with a kerb along the bottom, running on past both ends; facades; roofline; sky.
5. **Light as painted things, with counts:** "one bare bulb in one first-floor window; every other window a flat black pane".
6. **Camera:** eye level, straight across the street, horizon low, fronts side by side like a stage set.
7. **Texture:** the medium again and its marks ("visible separate brushstrokes, dry paint, canvas showing through").

End with the one negative the engine always keeps: "There is no text, lettering, signage, logos or watermarks anywhere in the image."

| You want | Never write | Write |
|---|---|---|
| Faces hidden | "no faces" | "each head a featureless solid dark shape, as dark as the coat, seen from behind or in profile" |
| Only the lead in colour | "nobody else wears colour" | "everyone else in plain black and grey coats; the yellow raincoat is the one bright colour in the picture" |
| A dark window | "no light in the window" | "each window a flat black pane" |
| Exactly one light | "only one light" | "one bare bulb in one first-floor window" |
| No stars | "no stars" | "a flat starless sky of one even colour" |
| A hand light | "torch" (paints fire) | "a small battery lantern held low at the hip" |
| A painting, not a photo | "not photorealistic" | a painter, a work, then the material |
| A prop that stays put | "a cake" | tie it to a place: "on the sill of the second-floor window" |
| No text | "sign", "poster", "menu", "clock", "book", "ticket", "screen", "banner", "label", "chalkboard", "newspaper" | "a plain unlettered fascia painted as one flat band of green" |

Never talk about the picture itself: "frame", "third", "edge", "panel", "panorama", "yesterday", "the attached image", "the picture's height". The model paints what words name, and layout words have painted borders and split panels. Say where things are in the place, never in the frame. Never name another lead's garment colour unless that lead crosses the day.

Mood lives in the light and the medium, not in panic. The compiler picks the arc's medium per mood (for the Newcomer: Hockney impasto for the bliss moods, fresh Hockney oil for Mild Joy, Hopper for Equilibrium, overcast Hopper for Mild Suffering, tenebrist oil for Deep Suffering, black oil over a red ground for Extreme Anguish). Read the prompts already on the desk for this lead to see the arc's own medium before writing one from scratch.

## Staging it for the build

The build lifts figures out of the paint, so stage the picture for that:

- **The lead whole, on the ground, a third of the height.** Head to feet between a quarter and half the picture's height, feet visible, nothing in front of the legs, standing on the pavement band. The cast check fails a lead that is cut by the frame, has hidden feet, is under 0.15 or over 0.6 of the height, stands on a ledge or in the upper half, or sits, lies, kneels or rides a car without the day's pose saying so.
- **The middle third holds the story.** About 320 px at each side belongs to the seam and is repainted by the join. The lead and every story-critical object or light go in the middle.
- **One lead colour, once.** A reflection or a second person in the garment counts as a double. Locals in black and grey.
- **Separate figures.** People apart from each other and from the lead, each whole, read as separate things by the finder (a person, a vehicle, a carried thing). Overlapping crowds merge into one thing.
- **Ground the build can walk on.** A straight pavement or road band along the bottom across the full width. The walk into the day needs it.
- **Indoors, from outside.** The join cannot go from a street into a room. Keep the camera outside, close, the facade filling the view, a large window (about half the height) with the lead just behind the glass and what the story needs on the sill facing out.
- **Cars for the Night Worker.** A painted car or taxi at least 150 px long, on the road, is something a scene can use (a taxi can stand in for it, a chase needs one).
- **Things a scene can play with.** A prop the lead holds, a lit window, a doorway, water: what the scene can light, lift, move or throw later. Each found thing gets a tag the scene names (`GET season4/things`).

## Continuing yesterday

- Continuity comes from content: name yesterday's place in words ("beside the old hotel", "the same terrace") and let the join paint the edge. Do not try to paint yesterday's right edge into the prompt; the compiler already sees it and decides only the ground and horizon from it.
- Every new picture is joined to yesterday automatically at 640 px and the first option is picked. Ask for more: `{ op: "joinPicture", picture, width: 640 | 1024 | 1280, note?, count: 1..3 }` (day 1: 640 or 960). A wider band blends skylines and horizons that do not meet. `note` (300 characters at most) says what continues across the seam ("the pavement and the low wall run on").
- Pick another: `{ op: "pickPictureJoin", picture, candidate }`. Every build of the picture uses its picked join.
- A join repaints yesterday's right half and today's left half, never yesterday's left half. Joining again always starts from the two pictures' own facing halves.
- Look at the joined result before going on (the join option's `url` in `pictures[].joins`).

## Reading what was painted

Never judge a picture from its prompt.

- `POST season4/blind-read { token, picture, async: true }`: a vision read that sees only the pixels, yesterday's still and the cast legend. Poll `desk.blindReads[picture]`: `happening`, `readsAsMood`, `castSeen`, `faults`, `leftEdgeMatch`, `clarity` (clear, muddled, broken).
- `POST season4/diagnose { token, picture, steer?, async: true }`: the prompt doctor compares the blind read with the card and the prompt and proposes a minimal rewrite. Poll `desk.diagnoses[picture]`: `gap`, `causes`, `proposedPrompt` with its lint. It does not paint; paint the proposal with `op: "paint", prompt`.
- If you can see images, open the picture `url` yourself (add `?w=960` for a lighter copy).

When a picture misses: rewrite the sentence that missed and keep what worked (the same prompt paints a near copy). Move the missed thing earlier. Remove the noun that summoned the wrong thing before adding words.

## Fixing a picture

- **Cast check.** It runs by itself after a paint. `check` is missing until it has run; `castProblem` is null when nothing is open. They say what failed ("missing", "double", "extra", or the lead too small, too large, cut, high, hidden feet, posed). A picture with an open cast problem cannot be built. Fix it by:
  - pointing at the right figure: `{ op: "cast", picture, who: "<lead id>", at: [x, y] }` in 1920x1080 px (the nearest person outline within 25 px is taken; the check runs again). Only the day's lead and its crossings can be pointed.
  - brushing over a pointed figure: `{ op: "castBrush", picture, who, strokes: [{ on: "paint" | "rub", r: 2..300, pts: [[x, y], ...]] }`, in px of the 1920x1080 picture. (Repaint below uses another stroke format, in shares.)
  - marking it fixed when the artist agrees it is fine: `{ op: "castFixed", picture }`.
  - repainting the region, or a new picture.
  - `{ op: "castCheck", picture }` checks one picture again; `{ op: "check", mood }` checks the lane's unchecked pictures.
- **Repaint a region.** `{ op: "repaint", picture, selection: [strokes], yesterday?: [strokes], prompt, model: "klein" | "sdxl", strength?, count: 1..4 }`. A stroke is `{ shape: "round" | "square", radius (a share of the height, default 0.045), softness, points: [{ x, y }] }` with x and y as shares of the picture (0 to 1). Klein for a local object fix (strength 1), SDXL for texture and seams (strength 0.3 to 1, default 0.7). Prompt 400 characters at most, describing what should be there. It takes about a minute. On a joined picture the variants become new join options and the first is picked.
- **Watermark.** `{ op: "clean", picture }` removes a stray signature (about a minute). Refused when it would change more than 1 % of the picture.
- **Keep track.** `{ op: "favorite", picture, on }` for the shared favourites. `{ op: "discard", picture }` only after the artist says so.

## Bringing a picture to another mood

To carry a picture into another lane, read its prompt, rewrite the light, weather and medium for the other mood, keep the place, the cast and the composition, and paint it with `prompt` and that `mood`. Send it as `prompt`: a `direction` would only tweak that mood's own brief, a different picture.
