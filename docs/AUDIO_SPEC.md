# Sound: narration, timing, captions, effects

Episodes are **voice first**: the narration is spoken before anything is rendered,
and its real length sets the shot lengths. Every time in the episode can point at a word of the
narration, so re-recording a line re-times the whole edit by itself.

```bash
python pipeline/tf.py voice <id>             # speak + time every line, print the timing table (no render)
python pipeline/tf.py storyboard <id>        # resolves the voice first, then stills
python pipeline/tf.py render <id>            # picture + soundtrack + captions -> renders/<id>.mp4
python pipeline/tf.py render <id> --remix    # sound and captions only, over the rendered picture
```

Gemini uses `GEMINI_API_KEY` in `.env` at the repo root (git-ignored). Both models cache each
take in `output/tts_cache/` by model, voice, style and text.

## Narration and lines

```json
"narration": { "voice": "Charon", "style": "low, tense, intimate horror narration, slightly slow", "speed": 1.22 },
"lines": [
  { "id": "toy1", "text": "Let's play!", "voice": "Leda", "style": "cheerful, bright, sing-song toy voice",
    "fx": "toy", "shot": "toy_wakes", "at": 0.35, "speed": 1.0 },
  { "id": "n1", "text": "Three A.M. Aisle six. And a toy just said: let's play.", "shot": "horde_turns", "at": 0.2 }
]
```

| Field | Meaning |
|---|---|
| `voice` | A speaker for the selected model, such as Gemini `Charon` or Qwen `Ryan`. Defaults to `narration.voice`. |
| `style` | Short delivery direction. Gemini receives a bracket tag (with `narration.single_take`, an inline tag before the line inside the one request, so the take changes mood line by line; captions and alignment use the plain text). Qwen receives a separate instruction. |
| `speed` | Time-stretch with pitch kept (ffmpeg `atempo`); word times are rescaled. |
| `shot`, `at` | The line starts `at` seconds into that shot (it may run past the cut). |
| `fx` | `toy` (pitched up, band-limited, bit-crushed) or `toy_chorus` (many toys, out of sync). |
| `gain` | dB. `caption: false` hides it from the captions. |

`narration.model` picks the TTS model (default `gemini-3.8-flash-tts`). For drafts,
`TOWNFORGE_TTS_MODEL=gemini-3.8-flash-lite-tts` overrides it without editing the episode.

**Quota and reliability.** On the free tier each TTS model allows 10 requests a day. Lines with
the same voice and style are spoken in batches of up to 30 words per request, then cut apart at the
quietest point between lines (an episode is about 4–5 requests). TTS sometimes stops before the last
word; the pipeline detects this (from the word timings) and retakes once with a throwaway word
after the last line.

### Local narration on Windows

Qwen3-TTS 1.7B CustomVoice runs in an optional CUDA environment and uses the same word alignment,
shot timing and captions as Gemini. Install from the repo root in PowerShell with Python 3.10 or later.

```powershell
python -m venv .venv/qwen-tts
.venv/qwen-tts/Scripts/python.exe -m pip install torch==2.8.0 torchaudio==2.8.0 --index-url https://download.pytorch.org/whl/cu128
.venv/qwen-tts/Scripts/python.exe -m pip install qwen-tts==0.1.1
.venv/qwen-tts/Scripts/hf.exe download Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice --local-dir models/qwen3-tts/1.7b-customvoice
```

Select it in `episode.json` and run `python pipeline/tf.py voice <id>`.

```json
"narration": {
  "model": "qwen3-tts-1.7b-customvoice",
  "voice": "Ryan",
  "style": "Conversational, with dry comic timing."
}
```

Qwen speaks English here and supports per-line `style` overrides. Keep each `text` short enough
to retake as a unit. Changing a line's text, voice or direction regenerates that line and reuses
the other takes. `single_take` applies to Gemini. Both the weights and the Python environment live
in git-ignored folders. Generation reads the weights from disk and works offline.

**Word timings are measured, not guessed: CTC forced alignment** (`pipeline/ctc_align.py`, ported
from Auto-Slop-Generator; cached as `<take>.ctc.json`). An acoustic model (wav2vec2-base-960h, ONNX,
Apache-2.0, in `models/alignment/`, git-ignored) scores every 20 ms of the take against 32 tokens
(A-Z, ', word gap, blank); Viterbi finds the most likely path that spells the **known script** in
order through those frames. Words can't be invented, dropped, reordered or timed past the end, and
the same take always gives the same times. Numbers get every likely spoken form ("2015" = "twenty
fifteen" or "two thousand fifteen", "170" = "a hundred and seventy", "5.7" = "five point seven") and
the form the audio supports best wins (`spoken` in the cache). Words scoring under 0.3 are printed as
low-confidence. ~20 s for a 2-minute take on CPU. Needs `onnxruntime`. (Gemini used to be asked for
the times; it drifted by up to 2.3 s and smeared words over the pauses.)

## Timing

Shot `duration` can be seconds, `"fit"` (its lines plus a 0.25 s tail), or
`{"fit": true, "min": 1.8, "tail": 0.6}`. `"skip": 6.0` on a shot jumps story time forward
at that cut (actors are further along; the edit is shorter).

An opening sample can film the first entries of a full `narration.script`. When that take uses
`inline_tags`, set `narration.script_styles` to the original style strings for the entire script,
including empty strings for untagged lines. This lets the sample reuse the full performance.

**Time references** work anywhere a time is expected (actor cues, route `start`/`arrive`,
`events`, `sfx.at`, `ambience` curves):

| Form | Means |
|---|---|
| `12.5` | Scene seconds. |
| `{"shot": "reach", "at": 0.4}` | 0.4 s into a shot. |
| `{"line": "n8"}` / `{"line": "n8", "edge": "end"}` | When a line starts / ends. |
| `{"line": "n6", "word": "batteries", "edge": "end", "offset": 0.1}` | When a word starts (or ends). `"word": 3` = the 4th word. |

The resolver writes `episodes/<id>/build/episode.resolved.json` (numbers only) for Godot.

## Effects and beds

```json
"sfx": [ { "sound": "glass_bang", "at": {"line": "toy3", "offset": 0.5}, "repeat": 8, "every": 0.22, "gain": -5 } ],
"ambience": [
  { "sound": "zombies", "gain": -15, "duck": 0.5,
    "curve": [[0, 0.25], [{"line": "n7", "offset": -0.35}, 0.7], [{"line": "n7", "offset": -0.25}, 0.0]] }
],
"end_black": 1.5
```

- One-shots: `glass_bang`, `creak`, `sting` (1.4 s swell into a boom: place it 1.4 s early), `thud`, `click`.
- Beds (cover the whole episode): `room_tone`, `drone`, `zombies` (a groaning crowd), `heartbeat`.
  `curve` = [[time, level 0..1], …], linear. `duck` = how far the bed dips under narration.
- To use a recorded effect, set `file` in place of `sound` on a one-shot. Use a mono 16-bit PCM WAV
  relative to the episode directory, for example `"file": "audio/tiffin_click.wav"`.
  Trim the recording at the intended sync point and keep its source and license with the episode.
- **Music cues** (recorded tracks): `"music": [{"file": "audio/lib/music/x.wav", "at": <time ref>, "until": <time ref>,
  "offset": 20.0, "gain": -15, "fade_in": 1.0, "fade_out": 1.5, "duck": 0.55}]`. 16-bit WAV (mono or stereo) inside the
  episode; placed at `at` starting `offset` seconds into the track, cut at `until` (default: the end) with fades, ducked
  under the narration. Keep licensed source audio out of git (`episodes/*/audio/lib/` is ignored; rebuild it with the
  episode's `make_audio.py`) and its licence and credit line with the episode.
- **Automatic whooshes:** every `whip_out` gets one centred on the swing; a `whip_in` whose previous shot has no
  `whip_out` gets one at the cut. Aim for 1.5-2 sound events a second overall (the reference channel's rate).
- **Real clips:** `tf clip` writes the clip's sound to `audio/clip_<name>.wav` (mono 16-bit, 48 kHz); place it with
  `{"file": "audio/clip_<name>.wav", "at": <the clip_screen's start>}` and duck nothing else under it (the clip's own
  speech is the line). Git-ignored like the frames: rebuild with the same `tf clip` command.
- The mix is limited and normalised to **−14 LUFS**, −1.5 dBTP (YouTube).

## Captions

Word-by-word, burned in (ASS via libass): chunks of up to 3 words, the spoken word in yellow,
toy lines in cyan italics. `"captions": {"position": 0.66, "max_words": 3, "enabled": true}`;
`position` is the fraction of the frame height (Shorts UI covers the bottom ~20%).
