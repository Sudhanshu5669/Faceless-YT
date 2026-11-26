# Purulia: handoff (read this first to continue the video)

*Last updated 2026-11-26. Also read `AGENTS.md` (the user's standing rules) and the `toon-short` skill.*

**The video:** "Who Dropped Hundreds of AK-47s on an Indian Village?", a 9:16 Short (~99 s, 58 shots) on the 17
December 1995 Purulia arms drop, told as a mystery. Target upload ~17 December.

## The user's decisions

- 2026-11-26: "make it like a big mystery"; "include the topple motive too. and start making the video and dont stop
  till u are done". Build autonomously, self-review every shot, then present for review.
- Model downloads were proposed (An-26, MiG-21, AK-47, parachute, bicycle; Sketchfab CC BY); **not yet approved**.
  Do not download without a yes. Stand-ins are built in `gags/heroes.gd`.

## State

- Voice done: one Gemini take (cached), 58 lines, 98.8 s. Changing line text costs a new take. The take check in
  `pipeline/episode_audio.py` was loosened to a fuzzy match (it failed on "in Bengal" heard as "AND BINGAL").
- Building places (`places/*.py` + `gags/*.gd`). Edit `make_episode.py`, never `episode.json`.

## Places

| Place | Shots |
|---|---|
| field (village, night/dawn, white building, postman, train) | h_door h_rifles h_crane flyover white_house crowd_box bury well sell postman_ride postman_door train marga_house loop_door |
| sky | h_sky drift_top return_sky jet |
| apron (Karachi, Mumbai) | k_apron k_takeoff touchdown argue stroll empty_door arrest |
| hold (cargo hold, cockpit) | hold_boxes hold_grenades cockpit hold_bleach hold_davy ramp_push |
| insert | h_calendar h_qmark q1_card q2_card map_plane end_qmark |
| cell | cell_lean cell_slam release |
| office | phone desks teacup |
| radar | switch radar_dark |
| court | court_stamp denied empty_table dk_gavel dk_judges |
| studio | interview secretariat shutters interview_push shadows |
| denmark (Danish street, courthouse steps, Nepal mountain road) | mountain dk_street dk_steps |
