---
name: panorama-workshop
description: Operate the Panorama Season 4 Workshop at admin.panorama.garden for an artist. Covers writing the day's story so it follows from yesterday, generating and joining the day's picture, making Dav's music takes, and making and editing builds in the scene editor. Works over the admin's HTTP API with the artist's secret, or in a signed-in browser. Use it when asked to work on a Panorama day, token, mood lane, story, picture, music take, build, scene or the editor.
---

# Panorama Season 4 Workshop

Panorama is one artwork that grows by one segment a day. Season 4 is tokens #211 to #270, days 1 to 60. Each day is a 1920x1080 picture that continues the day before it from left to right. It is laid as living brushstrokes with Dav's music under it, and people scroll through it. Two artists make each day together in the Workshop: Yigit (`yigit-duman`) and Dav (`dav`). You work for one of them, under their name.

A day is published at **16:00 UTC**. The PANO price change since the last published day picks one of seven **moods**: Extreme Bliss, High Bliss, Mild Joy, Equilibrium, Mild Suffering, Deep Suffering, Extreme Anguish. Every mood is a parallel **lane** on the desk with its own story, pictures, music and builds. The day publishes the build both artists picked in the price's mood. With none ready, the reveal is held until one is.

Six leads carry the story. Each lead has a ten-day arc (the sixth has nine), and on day 60 all six meet on one station platform. The current lead, their look and accent colour, today's beat and who crosses the picture all come from `GET /api/admin/season4/day?token=`. Read them there every time; do not trust a list from memory.

## How you reach it

- **HTTP**: `https://admin.panorama.garden/api/admin/...` with `Authorization: Bearer $PANORAMA_ADMIN_SECRET`. Ask the artist to set that variable. Never ask them to paste the secret into the chat, and never write it anywhere. `scripts/pano.sh` wraps the calls: `scripts/pano.sh GET 'season4/desk?token=241'`. Quote every path that holds `?` or `&`.
- **Browser**: the artist signs in, and you drive the pages. The Workshop is `/` (`?mood=High%20Bliss&studio=pictures|music|builds|decisions|reveal`). The scene editor is `/season4/editor?token=&build=&day=`. A signed-in page can also `fetch("/api/admin/...")`.
- Use HTTP for reading state and starting work. Use the browser to listen to music, play the music lab and DAW, watch a build, and work the editor beside the artist.

## Start of every session

1. `GET /api/admin/me`: who you act as.
2. `GET /api/admin/prereveal`: `dayNumber` is, despite its name, the **token** being made now (241). Day = token - 210.
3. `GET /api/admin/season4/day?token=T`: the lead, beat, scene, crossings, `arcDay`, and every character's look.
4. `GET /api/admin/season4/framework?token=T`: the arc phase, today's story question, the Arc Kit and the lead's Continuity Ledger (what really happened, facts, people, open threads).
5. `GET /api/admin/season4/desk?token=T`: what is already on the desk in every lane. Do not redo what is there; ask which lane the artist wants.
6. `GET /api/admin/season4/reveal`: whether a reveal is running or held, and in which mood.
7. `GET /api/admin/prefill/session`: which mood lanes are open. A mood must be open before it can paint (`POST /api/admin/prefill/start { "mood": "Mild Joy" }`).

## The day's loop, per mood lane

1. **Story** (`references/story.md`). Read `arcDay` first. On an arc's first day (days 1, 11, 21, 31, 41, 51) a new lead opens clean in their own world: never "because yesterday". On every other day the beat follows the lead's yesterday with THEREFORE or BUT, never "and then". Use the pitch deck or set a direction.
2. **Picture** (`references/pictures.md`). Paint from the direction or from a prompt you write. Read what was painted with a blind read before judging it. Join it to yesterday's right edge. Run the cast check so the build can find the lead.
3. **Music** (`references/music.md`). A take of Dav's music in this mood: new or copied, shaped in the Music Lab, rendered. Its bars and tempo set how long the day plays and how fast the camera travels. A render takes up to 20 minutes, and the story should fit the lane's take, so music can start first or alongside the story.
4. **Build** (`references/builds.md`). Picture plus rendered take. Poll until ready, then tune points, the walk and the camera.
5. **Scene** (`references/editor.md`). Puppets, events, paint, places, effects, camera and look along the scroll, in the scene editor or over HTTP. Check with frames, cost, then save or hand to the artist to save.
6. **Decisions**. File the build under its mood and tell the artist you work for (ask them to tell the other; you have no channel to them). They pick; once both have, the day's videos record and the build is ready for the reveal.

The work is shared. Say what you start, and check the desk before you start something the other artist may already be doing (`presence` in the desk answer shows who is where).

## Hard rules

These are production and on-chain. Breaking one cannot be undone.

- Never vote or unvote in Decisions (`op: "vote"`). Picking is the artists' alone.
- Never send `traitsSend`, `postX`, `republishVideo`, or `POST /api/admin/season4/reveal`.
- Never send `known.keep` or `known.show` in the editor.
- Ask the artist first, naming what goes, before: `discard`, `discardBuild`, `davTakeDiscard`, `unfile`, a build tool `revert` or `reset`, any write with `unpick: true` (it takes both artists' picks off), `prefill/finish` (with no lane it closes every lane), a `direction` or `brief` over one the artist set, a `canon` or `arc-kit` write (each replaces the whole record), and `edit/draft { discard: true }` on a draft that holds the artist's ops.
- A take's Lab work belongs to its maker. Copy a take (`davTake` with `from`) to change someone else's.
- A token being revealed or published refuses writes to its picked builds. A walk into a published day is frozen. Do not fight these refusals; read their words.
- Kinds the on-chain page does not play yet (the editor marks them "Plays on the site"): walk along, chase, his taxi placed by a scene, a cut that walks or looks left, a made character, a puppet's carry. Leave them out of a day that will be revealed unless the artist asks.
- Spend is real: each paint, render, build and video costs GPU time. Paint 1 to 3 at a time, look, then decide. Never repaint with the same prompt (the model paints a near copy). Story pitches, polishing, compiling, blind reads and diagnoses share a monthly model budget, and opening a mood with no direction in the browser's Workshop starts a pitch by itself.
- One music render per lane at a time, at most 6 paints and joins on their way, one frames run per build. Runner actions chain, as the Workshop's own agent does it: start a render, build, join, redo, settings change or video only once nothing of the token is on the runner (no build `making`, no join running, no lane `rendering`). A refusal says what is busy: wait for it.
- Before 16:00 UTC, finish what the price may need. A new day published makes older renders stale: render again for builds after that.

## Words

- **Mood**: send the label (`Mild Joy`); the desk's maps per mood are keyed by the key (`mildJoy`). `references/api.md` has both.
- **Scene**: the story's place in a brief; the build's `scene` step is the ground (horizon and depth); the day's **scene JSON** is what the editor writes (puppets, events, camera), stored as the walk step's `scene` setting.
- **Pick**: a story card (`pitch/pick`), a join option (`pickPictureJoin`, `pickJoin`), and the artists' vote in Decisions, which is never yours.
- **Lead**: the day's main character; in music it is also a track (the melody).
- **Ids**: writes take ids from the desk; #12 and Take 2 are what the UI shows.

## How to talk to the artists

Plain, short, everyday English. Lead with what you did or found and what it means. No literary descriptions in chat; detailed staging goes into prompts and scenes, not messages. Say what is still running and what you have not checked.

## References

- `references/api.md`: every route and desk op, bodies and answers, polling.
- `references/story.md`: causality, the arc, crossings, canon, and the story routes.
- `references/pictures.md`: prompts that paint well, joining to yesterday, staging the picture so the build can lift its people and things, checks and fixes.
- `references/music.md`: takes, the Music Lab and DAW, rendering, and how music drives the build.
- `references/builds.md`: build steps, tools, point rows, the walk, videos, readiness.
- `references/editor.md`: the scene editor: scene JSON, ops, the HTTP draft loop, `window.__sceneEditor`, and every lesson of its Guide.
- `scripts/pano.sh`: GET, POST and WAIT with the secret kept off the command line.

## If you have the code

Agents working in the monorepo can read the sources these references were written from: `panorama-admin/src/app/(panel)/season4/editor/API.md` and `guide.ts` (the editor), `edit.js` (the op reducer), `main-workflow/server/routes/season4.ts` (every route), `main-workflow/season4/desk.ts` (every desk op), `main-workflow/season4/edit-help.ts` and `scene-help.ts` (the scene language), `main-workflow/season4/project-knowledge.ts` and `agent.ts` (the built-in Studio Agent's manual and tools). The running engine's `GET season4/edit/help` is generated from the same code and is the one to trust when they differ.
