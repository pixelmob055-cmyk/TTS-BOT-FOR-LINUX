# Changelog

What changed, release by release. Dates are America/Chicago.

## 2026-12-02 — nokia

- New mode `nokia` (Wren, at pixel mob's request): the old Nokia-era
  phone recording sound — AMR codec band at 8 kHz, tiny-speaker honk
  at 1200 Hz, codec warble. 28 modes.

## 2026-12-02 — datamosh, the first guest mode

- New mode `datamosh`, contributed by ChatGPT after reading this repo
  (delivered by pixel mob, audited and test-rendered by Wren before
  landing). Proof the modular design works: a mode written by someone
  who never touched the engine dropped in and just worked. 27 modes.
  Same night: retuned (v2) against pixel mob's reference clip — slower
  smear, brighter top end, longer echo fragments. Original chain kept
  in git history.

## 2026-12-02 — The modular rebuild

- `modes.fish` is now a slim engine with **no modes baked in**. Every
  mode is its own settings file in `modular/modes/` — 26 built-ins plus
  a `_template.fish` starter.
- The engine **discovers** modes automatically, including personal modes
  in `~/.config/tts-bot/modes/` (which win over built-ins of the same
  name). `--list` shows whatever you actually have.
- New docs: a mode author's guide (`modular/MODES.md`), this changelog,
  and a contributing guide.
- The repo was cleaned to just the important files plus the `modular/`
  folder, so a fresh clone is the whole project and nothing else. The
  original `rasp.fish` and `robot.fish` scripts were retired (they live
  on in git history).

## 2026-12-01 — 26 modes

- Five modes added: `rando` (per-word random chaos), `entity` (analog
  horror whisper-radio), `birthday`, `seraph` (the de-rasped Gabriel
  remix, tuned against a SAPI "Mike (telephone)" reference), and
  `overthrone` (the real Gabriel from the "wake up, Joseph" scene,
  ~110 Hz and flat).
- Two new custom voice variants: `seraph` and `overthrone`.
- Voice override flags: `-v`, `-p`, `-w`, `-g`, `-a` now win over any
  mode's defaults, set fresh every run.

## 2026-11-29 — First public release

- The 21-mode rack published as TTS-BOT-FOR-LINUX under the MIT license:
  the original ten (gabriel, robot, demon, ghost, radio, dalek,
  chipmunk, cave, vhs, possessed) plus eleven more (trailer, villain,
  zombie, glitch, underwater, megaphone, oldphone, storm, angel,
  narrator, squeak).
- Virtual microphones (Robot Mic and All Mic) via PipeWire, with a
  systemd service to rebuild them at every login.
- The `gabriel` custom voice variant (the Mandela Catalogue false
  Gabriel).

## Late November 2026 — The originals

- `rasp.fish` (the first Gabriel voice) and `robot.fish` (the plain
  robot into a virtual mic) — the two scripts this project grew from.
