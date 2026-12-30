# Credits and licences

Every third-party asset shipped in the game is listed here (docs/01-wizja.md).

## Fonts

| Asset | Author | Licence | Source |
|---|---|---|---|
| Paytone One | Vernon Adams | SIL Open Font License 1.1 (`app/assets/fonts/OFL-PaytoneOne.txt`) | [Google Fonts](https://fonts.google.com/specimen/Paytone+One) |
| Nunito | Vernon Adams, Cyreal, Jacques Le Bailly | SIL Open Font License 1.1 (`app/assets/fonts/OFL-Nunito.txt`) | [Google Fonts](https://fonts.google.com/specimen/Nunito) |

Both are subset to Latin and Latin Extended (Polish included) with
`pyftsubset`; the OFL allows this.

## Art

| Asset | Author | Licence | Source |
|---|---|---|---|
| All icons (clocks, skills, perks, achievements, seasons, UI), `app/assets/art/` | generated for this project with Qwen-Image (Alibaba Qwen team) via RunPod Public Endpoints; background removed with BiRefNet | Qwen-Image: Apache 2.0; BiRefNet: MIT | prompts and seeds in `tools/art/prompts.json`, picks in `tools/art/picks.json` |
| Dial skins, painted icons and story portraits, `app/assets/skins/`, `app/assets/icons/`, `app/assets/portraits/` | generated for this project with Nano Banana 2.1 (Google) via OpenRouter; cut out with our own scripts | output owned by the project under the provider's terms | jobs and cutting in `tools/art/partia*_jobs.py`, `partia*_cut.py`, export `tools/art/eksport_gra.py`; decisions in docs/19 |
| Story scenes, `app/assets/story/*.jpg` | generated for this project with Flux 3 (Black Forest Labs) via OpenRouter, palette and grain by `tools/art/post_grain.py` | full commercial rights to API outputs (BFL terms) | `tools/art/partia7_jobs.py`, `partia7_final.py` |

## Native audio libraries

Bundled by the `flutter_soloud` plugin; their texts are in
`app/assets/licenses/` and on the in-game licence page.

| Library | Licence | Source |
|---|---|---|
| SoLoud | zlib/libpng | plugin sources |
| FLAC, Ogg, Opus, Vorbis | BSD 3-clause (Xiph.Org) | [github.com/xiph](https://github.com/xiph) |
| Signalsmith Stretch, Signalsmith Linear | MIT | plugin sources |

## Sounds and music

All sound effects and the three music loops in `app/assets/audio/` are
synthesised for this project by `tools/sfx/generate.py` and
`tools/sfx/music.py`; no third-party audio is used.
