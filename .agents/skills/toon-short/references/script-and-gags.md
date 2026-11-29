# Script and gags

The style was reverse-engineered frame by frame from @afterhourtheories ("How Facebook will win the
AI race?": 155 s, 86 shots, mean shot 1.8 s), then pushed toward realism on true stories
(silkyara_rescue, mumbai_lunch).

## Script formula

Two shapes work. Pick one with the user at the pitch.

**Hypothetical ("Imagine you're…")**
```
HOOK (0–5 s)      "Imagine you're <famous role>, but <you're losing / something is wrong>."
STAKES (5–15 s)   The rivals / the problem in 2 short sentences. Then the hidden advantage:
                  "But they don't know your <secret>."  + one hard number.
ESCALATION        "So you <action>." "Then you <bigger action>." "Now you need <X>, so you <Y>."
(15–120 s)        6–12 steps, each a picture, each with a real fact/number. 2–3 acts.
                  Mid-way, a "the insane part?" turn that raises the stakes.
COMPARISON        "<Rival A> knows <x>. <Rival B> knows <y>. But <you> know <z>."
PUNCHLINE         A pun or twist on the title.
BOOKEND (last 3 s) Back to the opening set, transformed. No outro, so the Short loops.
```

**True story (news, rescue, how-it-works)**
```
HOOK (0–5 s)      The moment of crisis, in the place it happened ("At 5:30 a.m., the tunnel caves in.")
STAKES            Who is trapped / what is at stake, with the real number.
ATTEMPTS          What was tried, each a physical action in its real place; each failure escalates.
TURN              The unexpected people or method that worked.
PAYOFF            The result, counted (41 men out), then the human beat.
CODA              What happened after (the twist of fate), stated plainly with dates.
```

Voice: short declaratives, present tense, rhetorical questions, light irreverence for the
hypotheticals, restraint for real tragedies. 130–170 s for a Short at ~150 words a minute. No
intro, no "in this video", no outro. Read it aloud: every sentence must suggest a picture. Check
every fact and number; credibility comes from real figures.

## The first line decides the views (our own analytics, 2026-11-25)

| Short | Opening line | Stayed to watch | Views |
|---|---|---|---|
| mangalyaan | "A one-kilometre auto ride in Ahmedabad costs about ten rupees. India went to Mars for seven." | 81.4% | 365k |
| pokhran | "India blew up the White House." | 77.1% | 6.1k in day 1 |
| silkyara_rescue | "Before dawn in Uttarakhand." | 71.4% | 11.5k, then the feed stopped (day 2) |
| jio_story | "Imagine you're Mukesh Ambani..." (a long sentence) | 67.8% | 77k (rescued by 79% still watching at 0:30) |

Once people stayed, every Short held about the same (63-69% viewed). The difference was the swipe in second one.
- **Line one is a paradox, a shock or a number that sounds wrong**, said in under 2 s. Never scene-setting
  ("Before dawn in…"), never a date, never the news summary people already know.
- For a known story, open on the part nobody knows (Silkyara's thumbnail had it, "helped save 41, then lost
  his home"; the narration didn't).
- Titles: no spoiler-only titles and no typos ("it's bitter outcome").

## What viral story Shorts do (2026-11-29, `docs/research/viral_scripts_2026-11-29.md`)

From 16 narrated Shorts with 2M+ views (median 57 s, ~197 words a minute). A small sample: patterns, not proof.
Being tested from `reg_spiers` on (82 s, 190 wpm).
- Line one is the whole paradox, with the reason, in about 5 s; names and years wait.
- Then why the odd act is the only way; then a chain of "but" and "so", each fix causing the next problem.
- One picture per sentence. The worst complication lands mid-way or later.
- The last line is a new fact that snaps back to line one; stop there. No summary or "follow for more".
- Pick stories most people have not heard.

## Second afterhour pass (2026-11-29, `docs/research/afterhour_casino_breakdown_2026-11-29.md`)

Five more of the channel's Shorts (656k-3.8M views; casino hacker viewed at 10 fps throughout) confirmed the rules below and added these:
- **"You are <person>, and you…"** in every title and first line; the protagonist is in nearly every scene and the
  story is his plan. ~170-180 wpm, 2-3 min.
- **The hook is a 6 s sequence:** push through a window into the place → identity reveal on the name (chair spin,
  throne) → the claim acted out on its last word (coins spray on "phone") → a reaction close-up.
- **One sustained metaphor** carries the video and turns over in the last line ("selling shovels" → he digs his own
  grave under an NVIDIA tombstone; "the house always wins" → the marquee re-lights as Σ π = %).
- **Recurring devices:** pick 3-4 objects that return every time their kind of information returns: a wall
  calendar for every date, a globe or wall map for every journey (planes out, the video flies back, pins = "still
  out there"), the protagonist's lair as the hub, the metaphor object. Plan them in the beat sheet.
- **Every number lives on a real display that fits the place:** LED money board in a casino, the phone screen for a
  spin count, a stopwatch for 0.25 s, a TV chart for profit, a hanging scale for 75 kg, a chalkboard sign for 160
  donkeys, the wall calendar for years. Never a floating number.
- **Every action gets a reaction:** after almost every payoff, 0.5-1 s on a face (grin, laugh, wink, shock), with
  manga emotion symbols by the head ("?", sweat drop, music notes, shake lines).
- **Roles are costumes:** one readable item per role (FBI cap, hard hat + hi-vis, a company logo on a hard hat or
  kart, matching sunglasses and colour-coded shirts for a crew). The antagonist (the casino manager) gets his own
  set and recurs.
- **Places are named by landmark + flag + a sign in the local script** (Gateway Arch + WELCOME TO MISSOURI,
  Marina Bay Sands + flag, Cyrillic КАЗИНО), and adjectives by detail inserts (a MADE IN AUSTRALIA plate).
- **Real clips are part of the vocabulary:** Jensen's real "I've cleaned more toilets" clip plays on a tablet
  prop with his real voice. Ask the user before using any third-party footage.

## The ten style rules

1. **Show every noun on its word.** A list becomes items arriving one per word (reveals with
   `t: {"line", "word"}`), each *delivered* by someone.
2. **Numbers are counters** that run up and **land exactly on the spoken number**, then flash
   and `ding`.
3. **Make every metaphor literal.** "Losing the race" = rowing a cardboard box past speedboats.
4. **Faces do the acting.** Swap expressions every 0.4–1.5 s (smug → star_eyes → shocked).
5. **Cut on a change in the action, information or point of view.** A single setup can run
   through multiple lines as the joke develops. Use a reframe, a cutaway or a foreground wipe
   when it reveals something the audience could not see before.
6. **The camera always moves** (references/cinematics.md).
7. **Reuse sets only for callbacks**; each beat gets its own place.
8. **Escalate.** Each beat is bigger than the last; end lists on the biggest.
9. **Pun or twist at the end, then the bookend.**
10. **Captions** 1–2 words at a time (`"captions": {"max_words": 2, "style": "toon"}`). A bed under
    everything plus about one effect per second.

## Ideation: the gag for each line (before any JSON)

For every sequence, write 3–5 candidate sight gags, then pick the funniest one with a clear action and
payoff. A good gag is:
- **Literal and physical:** the metaphor happens to objects ("needs energy" → he hauls a nuclear
  plant on a rope; "buys the company" → a cash cannon buries the founder).
- **Caused by someone:** a character acts, the object reacts, the camera lands on the result.
- **Specific:** the real company (logo, office sign, colours), the real person (caricature), the
  real artifact (tweet, headline, receipt), a recognisable Indian place.
- **Escalating** across the episode, with callbacks (the snail returns as a rocket).
- **Readable in 9:16:** cause at the bottom, result on top, or a follow from one to the other.
- **Real objects, never labelled cubes:** "video" is a film reel, "mobile data" is a recharge
  scratch card, a company is its real sign. Text only where text exists in reality.
- **In its own place:** the company's lobby, a post office, a recharge stall, built and dressed.

Then check `tf library`, `tf props <words>` and `library/gags/`. If the vocabulary can't express it,
write a gag script (`episodes/<id>/gags/*.gd`, docs/GAGS_SPEC.md: `build()` + `pose(t)`, pure in
time) and move generic ones to `library/gags/`.

## Beat sheet

Write it in `episodes/<id>/beats.md` before any JSON. Start with a header that plans the whole video
(afterhour pass 2, 2026-11-29):

```
Protagonist: <who "you" are>, the lair/hub set: <place>
Running metaphor: <"selling shovels in a gold rush">, and how it turns in the last line: <"digging his own grave">
Recurring devices (3-4): dates → <wall calendar>; journeys → <globe / wall map>; hub → <the lair>; <metaphor object>
Antagonist / opponent and his set: <the casino manager, his office with the PROFIT chart>
Light curve: bright (toon_bright) until <the turn line>, then <single pool / sunset / night>
```

Then one row per beat:

| # | Line (exact words) | Place (landmark/sign) | Gag / action | On screen, on which word | Number on what display | Reaction (face + emote) | Camera | Transition in | Sound |
|---|---|---|---|---|---|---|---|---|---|
| 1 | "You are a Russian hacker," | snowy St Petersburg house → his lab | chair spins round to reveal him holding a phone | spin lands on "hacker" | — | smug grin | push through the lit window | `whip_in: "in"` | whoosh |
| 2 | "…and it starts in 2009." | Russian office (wall calendar, flag) | calendar pages flip | 2009 lands on "2009" | `display` calendar | — | pull back from the calendar | `dissolve_in: 0.35` | flip ×3, ding |
| 3 | "…holding his iPhone weirdly close to the screen." | casino floor, security-camera corner | player holds the phone to his face | phone on "iPhone" | — | side-eye + `emote` sweat | high corner, slow push | cut (`hud: cctv`) | CCTV hum |

Every row needs at least one word-anchored action or a face swap. If a row has neither, rewrite it. Nearly every
payoff row is followed by a reaction (a face swap, an emote) before the next idea.

## Cast

Use the `toon_*` characters (`tf library`) or add one in `library/characters/` (`toon` block,
docs/TOON_SPEC.md). For real stories, caricature the real people consistently (hair, glasses,
outfit) and use the real companies' logos; recreate real tweets and headlines faithfully.
