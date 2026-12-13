# Music

Every day plays a piece of Dav's generative music, made by his contracts on Ethereum (his hub). In the Workshop a piece is a **take**: one version of the token's music in one mood. Each mood plays in its own canonical mood and character on Dav's hub (the character is the day's lead), so the same work sounds different in another mood. Nothing in the studio writes to a contract. The Workshop plays and renders a take by simulating it on his hub. The filed take's data is written on-chain only at the reveal.

## What a take is

- Id `<moodKey>-<n>` (for example `equilibrium-2`), numbered per mood. The UI calls it Take 2, or by its name.
- It holds the token's music data: seeds (three bytes32: composition, rhythm and FX, drums), key, FX settings, the melody (the playable voice's notes), track levels, and the arrangement.
- Only its maker can change it. Anyone can play it, render it, or copy it into a take of their own.
- `state`: `none` (not rendered), `rendering`, `ready` (its render matches the take as kept), `changed` (edited since its render: render again).
- Its newest render is `music` (a render id). A build takes the render id.

## Over HTTP

```json
POST /api/admin/season4/desk
{ "token": 241, "op": "davTake", "mood": "Mild Joy" }                       // a new take: fresh seeds, a new piece
{ "token": 241, "op": "davTake", "mood": "Mild Joy", "from": "mildJoy-1" }  // a copy of a take, its work and session
{ "token": 241, "op": "davTake", "mood": "Deep Suffering", "from": "mildJoy-1" }  // a copy into another mood
{ "token": 241, "op": "davTakeName", "take": "mildJoy-2", "name": "Slow rain" }
{ "token": 241, "op": "davMusic", "mood": "Mild Joy", "take": "mildJoy-2" }  // render the take as kept
```

- The mood's lane must be open (`POST /api/admin/prefill/start`). `davTake` answers `{ desk, take: "<id>" }`.
- Render: one render per lane at a time ("already rendering" is a 409). It runs on the runner; poll `GET desk` until the take's `state` is `ready` and `music` is set (it can take up to 20 minutes). The render lands in `desk.music` as `{ id, mood, bars, bpm, duration, start, end, pieces, score, dav: { take } }`; `start` and `end` are this day inside the render, in seconds.
- `{ op: "davTakeDiscard", take }` removes a take for good (maker only, refused if its music is in a filed build). Ask first.
- `GET season4/dav?token=&mood=` says whether Dav's hub can play takes yet: `canonical` (his mood and character for the lane), `lacks` and `later` (what his side still needs). `GET season4/health` has `music.ok`.

A fresh take is a new piece from new seeds. The quickest way to offer the artists choices headlessly is two or three new takes in a mood, rendered, then listened to (the render's `pieces` are audio files under `/api/admin/season4/media/`). Shaping a take (melody, mix, FX, arrangement) is done in the Music Lab in a browser.

## Rules a render obeys

- A take must be in its lane's canonical mood and character. New take and Copy to another mood handle that.
- A render is tied to the days published when it was made. When a new day is published, a build refuses an older render ("rendered for other days before this one"): render again.
- **A build plays in its music's mood.** A Mild Joy picture with a Deep Suffering render makes a Deep Suffering build.
- The music decides the day's length: each day is as long as its piece, laid across the same width of the strip, so more bars or a slower tempo make the camera travel slower through that day. A build with no fresh music is silent and each day lasts 40 s.
- The music drives the build: kick, snare, hats, chords, bass and the lead line fire the paint's light and the voices' trails, and loudness lifts the light. Point rows `mlight`, `mfade`, `mbloom` set how much (see `builds.md`). Scrolling plays the music as grains at the playhead, forwards or backwards.
- The story should match or deepen the music in that lane (the story writers are told each lane's take name, tempo and bars). Never a light outcome over heavy sound.

## In a browser: Dav's studio

Open `/?mood=<mood label>&studio=music&id=<take id>`. The bar switches between **Lab** and **DAW**.

**The take's rail.** Save state ("Saves as you work", "Saved HH:MM"); rename (40 characters); the state; a player (Play today, Play from yesterday, click the timeline to jump); New take; Copy this take; Copy to another mood ("its melody, FX, levels, seeds and arrangement; it plays in that mood's character, so it sounds different"); Save to file and Load from file (a `panorama-s4-dav-take` JSON); Discard. "Builds with this take" lists builds and builds it with a marked picture. "The token" shows what the hub plays it as, and what the hub still lacks.

**Use this music** renders the take as the Lab plays it for the build. If its seeds, mood or key changed since the Lab loaded, the Lab reloads first so it is heard before it is rendered: listen, then press Use this music again.

**The Music Lab** (one take at a time):

- Transport: Play (Restart while playing), Stop, a summary (BPM, key, chord count), bar and second position, master volume. Space plays and stops.
- The piece: chord cards, a timeline of every track, bars and length.
- Arrange: Arrangement on or off (off loops the original phrase), Loop song, sections 1 to 24, bars per section 1, 2, 4, 8 or 16, Double, Fill, Clear, Copy, Paste. A grid of 8 tracks by sections: click or drag to toggle, Shift-click for a rectangle. Per track, phrase bars 0 to 128 (0 the generated length, fewer crops, more adds silence).
- Generation seeds: Composition, Rhythm and audio FX, Drums, each with Randomize; Generate all three; load, save or copy seeds. New seeds apply by themselves once the panel holds still for under a second: the take keeps them and the Lab reloads.
- Mix, 8 channels (Chords A, Chords B, Polysynth, Bass, Kick, Snare, Hi-hat, Playable voice): volume, mute, solo, and live FX per channel (distortion drive and mix, delay mix, timing and feedback, reverb mix and decay, low-pass, pan). Solo is not saved; a muted track is saved at 0.
- Playable voice (the melody): Record from bar 1 for 1 to 128 bars, Loop record to overdub, Quantize, octave, velocity, computer keys (A W S E D F T G Y H U J K is C to C), MIDI input, an on-screen piano, Undo take, Clear notes. It is monophonic: a later note replaces an overlapping one. On-chain it always plays in the mood's own melody sound, whatever synth the Lab uses while recording.
- Export WAV downloads a pass for listening only.
- Classic and Redesign looks; Full page.

**The Open Music DAW** (the DAW tab): Dav's ten-channel BITS sample editor with a piano roll, MIDI import and recording, per-channel arrangement and FX, tempo 20 to 400. Nothing in it is saved on the engine; save with its own Save or lose it. **Use as this take's melody** takes the open DAW channel into the take's playable voice: note times become beats over the channel's phrase bars, played at the mood's tempo and melody sound, mono (overlaps cut, the higher of two notes wins). Then listen and Use this music.

**Agents in a browser:** the studio saves the maker's work about every 2 s once it holds still. Clicks sent from page JavaScript on the Lab's own reload buttons are not kept; the seed watcher and the autosave are. Work by real clicks and typing, or by the keys listed above.

## Lab work over HTTP (advanced)

`davSave { mood, take, lab?, session? }` (maker only, answers `{ at }`) and `davKeep { mood, take, lab }` keep Lab work on a take; `davMusic { mood, take, lab }` keeps it and renders. `lab` is what the Lab reports: `{ controller: <hub>, token, seeds: [3 x bytes32] | null, seedsLoaded, loaded: { format: "panorama-s4-lab", version: 1, provenance: { chainId, blockNumber, tokenId, contracts: { audioControls: <hub> } }, onchain: { character, mood, key, genFX, melodyLoopMs, fxSettings }, lead: { pack7 } | null, recordedSection: { hex, lengthMs } | null, fxHex: { current, legacy, edited } | null, arrangementHex, mix: { chordA: { level, mute, solo }, ... } } }`. It must name the hub and the token, and match the hub's chain. Byte formats, for an agent that writes them:

- Melody and recording: 7-byte notes, note (1), start ms (3, big-endian), duration ms (2), velocity (1, 1 to 127); at most 2048 notes.
- Levels: 8 bytes, 0 to 100, in the order chordA, chordB, poly, lead, kick, snare, hat, bass.
- Arrangement (A1): byte 0 `0b101[bars code 3 bits][loop][enabled]` (bars code 0 to 4 is 1, 2, 4, 8, 16), byte 1 the section count 1 to 24, 8 bytes of phrase bars (lanes chordA, chordB, poly, bass, kick, snare, hat, lead), then one MSB-first bit stream per lane of ceil((count + 1) / 8) bytes with a 1 bit after the last section.
- FX (P4F1): "P4F1", a count (at most 160), then per entry [track 3 bits | param 5 bits][int16 big-endian].

Shaping by hand-built bytes is fragile. Prefer new seeds, copies and the Lab.
