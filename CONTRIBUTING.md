# Contributing

Help is welcome — this project runs on gifts, like the modes themselves.
pixel mob maintains the repo and makes the final call on what lands.

## Ways to help

- **Make a mode.** A mode is one small settings file. The author's guide
  walks through every knob and an effects cookbook:
  [modular/MODES.md](modular/MODES.md). Send it as a pull request —
  one mode per PR, file in `modular/modes/`, lowercase name, and a
  comment at the top saying what it sounds like.
- **Report a bug.** Open an issue with what you ran, what happened, and
  what you expected. A photo or copy of the terminal output helps more
  than anything.
- **Audit it.** Everything here is plain text — fish scripts and tiny
  settings files, no compiled code, nothing hidden. Read it all, and
  open an issue if you find something that looks wrong. That help
  matters most of all.

## The rules

- Your own work only, and it ships under the same MIT license as the
  rest of the repo.
- Test before you send: `./modes.fish --list` should show your mode and
  `./modes.fish -s <mode> "a test line"` should speak it.
- Keep modes as settings files — no new dependencies, no downloads, no
  code that reaches outside the render. If a mode needs more than the
  knobs provide, open an issue and let's talk about it first.

No money is involved, on either side. Help is a gift, like the software.
