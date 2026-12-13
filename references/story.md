# The story

Every day is one wordless picture. Viewers never read a prompt or a caption. The story has to read from silhouettes, places and light alone, and it has to follow from the day before.

## The season's shape

- Six leads, in order, each with an arc: the Newcomer (days 1 to 10), the Night Worker (11 to 20), the Caretaker (21 to 30), the Performer (31 to 40), the Runaway (41 to 50), the Young One (51 to 59, who meets each of the other five). On day 60 all six wait together on the Gare Saint-Lazare platform.
- Each lead has a look and one accent colour that belongs to them alone, mostly a bright garment (the Night Worker's is his black taxi's amber roof light). Everyone else wears plain black and grey. People are faceless dark silhouettes. Read the looks from `GET season4/day?token=` (`characters`): they are the source, and older notes elsewhere may be out of date.
- Every day has a written plan (`day`: `beat`, `scene`, `crossings`, `pose`, `writtenMood`). The artists and the writers may change it per mood.
- No day removes a lead permanently. Published pictures are ground truth: later days inherit everything published before them.

## The rules a day's beat must pass

These are the framework's gates. `GET season4/framework?token=` serves all of them live, with today's question, phase and Story Circle step filled in. Read it before writing.

1. **Causality.** On arc days 2 to 10, today follows this lead's yesterday with THEREFORE (a direct consequence of how yesterday ended) or BUT (an obstacle or reversal against what the lead just tried). Never "and then". Test: if yesterday's picture were deleted, would today change? If not, the beat is weak.
2. **Arc day 1 opens clean.** Days 1, 11, 21, 31, 41, 51: a new stranger in their own world. Never open with "Because yesterday" or take over the previous lead's home, partner or plot.
3. **The lead acts.** A beat has five parts: the character as yesterday left them, a desire that survives every mood, an obstacle, an action the lead takes, and a consequence that sets up tomorrow. The lead is never a passive bystander.
4. **Mood is the outcome, not the event.** The lead tries something; the market mood decides how it goes. Bliss: the attempt opens wide. Equilibrium: it holds. Mild Suffering: nobody answers, the seat is taken. Deep Suffering: a hard, lasting refusal or loss. Neighbouring moods differ in consequence and staging scale, never only in weather. Rain or darkness dresses an outcome, it never replaces one. Weight comes from real change and stillness, never panic or melodrama. The story matches or deepens Dav's music for that lane; never a lighter outcome over heavy sound.
5. **Life-chapter scale.** A day is a chapter of a life (moving in, a first contact, a loss), never micro-blocking (moving a chair, taking a step).
6. **Elastic time.** One reveal a day is real time, not story time. Allow hours, a next morning, or weeks between days so heavy turns feel earned. Never print dates or clocks. Catch whiplash (grief one night, breezy cheer the next morning with no bridge).
7. **Move.** Today is somewhere other than yesterday. An earlier place may come back two or more days later.
8. **Reads blind.** Would someone who never saw the prompt name the event from silhouettes and space alone?
9. **Cast earns its place.** Use an ordinary local before pulling in another lead. A **crossing** (another lead in the picture) needs a reason only that lead can give, in their own look and manner. A lead crosses an arc at most once (`canon.crossed` lists who already has). A crossing never resolves the visitor's own arc.
10. **No banned tropes.** No notes, letters, mailboxes, phone booths, readable signs, menus, clocks or tickets. No crying, weeping or kneeling figures, no waiting, no empty room that stays empty, no floating symbols: emotion is in staging and light. The story critic rejects these as clichés, so they hold for the whole day: the beat, the picture prompt and the scene. The editor's paper props, tear and write clips and kneel pose are there for the artists; never reach for them on your own.
11. **Toward the end.** Today pulls the arc toward its day 10 change and toward day 60. `framework.horizon` names the days left and the next lead.

The arc's compass is the Story Circle, mapped onto the arc's ten days: You (1), Need (2), Go (3), Search (4 and 5), Find (6), Take (7 and 8), Return (9), Change (10). The phases are Establish (1 to 2), Entangle (3 to 5), Escalate (6 to 8, anchored in existing places and threads), Turn (9 to 10).

## What to read before writing

- `framework.canon`: the lead's Continuity Ledger. `days` (what really happened each published day, the artists' words win), `facts`, `people`, `threads` (open), `ledgerThreads` (with status and a visual anchor), `placeStates`, `dayVisuals` (what each published picture shows and what its right edge holds), `crossed`.
- `framework.staleThreads`: open threads untouched for two days or more. Pick one up or close it.
- `framework.arcKit.direction.destination`: where the arc heads, as an inner change.
- `framework.question`, `phase`, `storyCircle`, `timeScale`, `ladder` (each mood's rung and staging scale).
- `desk.yesterday.picture` (as joined) and the canon's `dayVisuals[yesterday].rightEdge`: what today's left edge continues from.
- The mood's music if a take exists (`references/music.md`): the beat should fit it.

## Writing it through the Workshop

Lanes first: a mood must be open before it can paint. `GET /api/admin/prefill/session` lists the open lanes; `POST /api/admin/prefill/start { "mood": "Mild Joy" }` opens one for the token being made (and writes that mood's brief in the background). Opening a lane in the browser's Workshop also starts a pitch for a mood with no direction, which costs model time.

Three ways to set a mood's direction, from most help to least:

1. **Pitch deck.** `POST season4/pitch { token, mood, steer?, async: true }` writes three cards (a thread, a human beat, a bold swing), each checked by a strict critic and repaired if it fails. Poll until `desk.pitching[moodKey]` is gone (a failure lands in `desk.pitchFailed[moodKey]`), then read `desk.pitches[moodKey].cards`. Each card has `id`, `beat`, `idea`, `causalLink`, `goal`, `outcome`, `impliedTime`, `place`, `whatHappens`, `crossings`, `tomorrowTest`, `musicFit` and more. Pick with `POST season4/pitch/pick { token, mood, cardId }`, `cardId` the card's `id`. Use `steer` to pass what the artist liked or disliked ("warmer", "keep the harbour, lose the neighbour").
2. **Polish an idea.** `POST season4/direction { token, mood, direction: "<the artist's rough idea>" }`. It keeps the artist's core idea and fits it to canon, causality, crossings and staging, then sets it. Add `paintCount` (1 to 6) to paint right away.
3. **Exactly as written.** `POST season4/direction { token, mood, direction, beat?, crossings?, manual: true }` saves the words as they are, with no rewrite. The `crossings` sent here are not checked against `canon.crossed`: check them yourself.

`POST season4/desk { token, op: "brief", mood, brief }` sets a mood's whole brief (`{ lead, beat, scene, crossings: [{ who, role: foreground | mid | background, how }], pose?, suitcase? }`, pose one of `seated`, `lying`, `in car`, `high`). The lead is always the day's lead. Use it to change who crosses or the pose. `op: "writeBrief"` asks the writer for that mood's brief again.

What the desk holds afterwards: `desk.briefs[moodKey].brief` (the mood's own brief), `desk.storyCards[moodKey]` (the active card), `desk.pitches[moodKey]`. These maps are keyed by the mood's key (`mildJoy`), while bodies send the label (`Mild Joy`); `api.md` lists both.

A direction or brief the artist set is theirs: ask before writing over it.

Once a token is published, every story write is refused.

## Story memory

Correct what really happened, or close a thread the artists are done with, in the Continuity Ledger. `POST season4/canon { token, canon }` replaces the lead's whole ledger, so: read `framework.canon`, change only what you mean to, send it all back. Lines are 400 characters at most. A day line the artists wrote is never overwritten by vision.

- `POST season4/canon-sync { token, day? }` reads a published picture into `dayVisuals` by vision.
- `POST season4/arc-kit { token, kit }` saves the Arc Kit whole (read it first).
- `POST season4/arc-direction/draft { token, steer?, save? }` drafts where the arc heads (saved unless `save: false`). Change it only when the artist asks.

## Writing a good beat yourself

Before sending a direction, write it out for yourself in this shape and check each line:

- Yesterday ended with: ...
- THEREFORE / BUT today the lead: (an action, in a new place)
- In this mood it goes: (the outcome, how the mood changes it)
- What a stranger sees: (silhouettes, space, light; nothing lettered)
- Who else is there: (locals in black and grey; a crossing only if earned and not in `canon.crossed`)
- Tomorrow starts from: ...

Then send one or two plain sentences as the `direction`. The writers handle staging and the prompt.
