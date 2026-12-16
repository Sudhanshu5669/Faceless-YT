# adtalisvan (Adtaaleesvaan / The 48th) - handoff

**What:** a horror story in an Indian village, with dialogue (user, 2026-12-16). After a Kosi flood the survivors
count themselves every evening (47); the count keeps coming to 48. The drowned brother Mohan answers the roll call,
the mother starts talking to an empty courtyard, and by the third count Mohan has taken her place: the whole village
remembers her as drowned, only Raghu remembers. Ending: five heads rise from the river; "kal... adtaalees honge."

**User's verdicts so far**
- Asked for a village horror story; rejected the first pitch (Nale Ba) as not creepy enough. Approved direction: this one.
- Dialogue is fine.
- **Script in Hinglish (Roman), TTS in Devanagari.** `script.md` is the Hinglish script; `tts_lines.md` holds the
  Devanagari text per line id. When episode.json is written, each line's `text` is the Devanagari.

**Open questions (not decided yet):** Short vs long-form, which channel, caption script (Hinglish or Devanagari).

**Pipeline gap to solve before `tf voice`:** the word aligner (`pipeline/ctc_align.py`, wav2vec2-base-960h) is an
English character model and cannot read Devanagari. Plan: give each line an optional Hinglish alignment/caption text
(from script.md) beside the Devanagari `text`, align the Hindi audio against the romanised words, and caption in
Hinglish. Not built yet.

**Next steps:** decide format; build the village set (Kosi bank after a flood, mud, temple on high steps, lanterns);
cast Raghu, Amma, Sarpanch, Pujari Baba, Sukhiya, Mohan (wet look); write episode.json.
