# Map data

## india.json

India's outline as the Government of India draws it (all of Jammu & Kashmir and Ladakh including Gilgit-Baltistan,
Aksai Chin and Shaksgam, all of Arunachal Pradesh, the Andaman & Nicobar islands), mainland first, rings of
`[lon, lat]`.

- Source: DataMeet `maps/Country/india-composite.geojson`
  (https://github.com/datameet/maps/tree/master/Country), downloaded 2026-11-26 with the user's approval
  (10,761,294 bytes). Its README: made "in accorance with the Official boundary of India as per the Survey of India".
- Licence: CC0.
- Changes: exterior rings only, simplified to about 4 km, sandbanks and tiny self-crossing loops dropped, rounded
  to 0.001 degrees (`make_india.py` here; run it with `python -I`).

**Use this for every map of India.** The earlier hand-typed outline cut off most of Gilgit-Baltistan and had no
islands; viewers complained. Never draw India's border by hand.
