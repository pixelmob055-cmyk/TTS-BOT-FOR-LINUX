# Writing modes — the author's guide

A **mode** is one small file of plain settings. The `modes.fish` engine
discovers every `.fish` file in its `modes/` folder (and in
`~/.config/tts-bot/modes/`), so a new file is a new mode — no registry,
no list to edit, nothing to recompile.

## A mode in 30 seconds

```
cp modes/_template.fish modes/mymode.fish
$EDITOR modes/mymode.fish      # change the numbers, save
./modes.fish mymode "it lives"
```

That's the whole workflow. The template explains itself; this guide is
the deep end.

## The knobs

Every knob is optional — leave one out and the engine default applies.

| Knob | Default | What it does |
|---|---|---|
| `voice` | `en-US` | espeak voice: a language, a variant (`en-US+m3`, `en-US+f2`, `en-US+croak`, `en-US+whisper`), or your own installed variant (`en-US+gabriel`) |
| `ep` | 50 | Pitch, 0–99. Low = deep and heavy, high = squeaky |
| `es` | 140 | Speed in words per minute. 60 = dread, 180 = panic |
| `eg` | 10 | Word gap (10 ms units). Bigger = more … dramatic … pauses |
| `ea` | 170 | Volume, 0–200 |
| `fx` | *(none)* | A sox effect chain — where the personality really lives |
| `hiss` | 0 | Tape-hiss bed mixed under the voice. 0.03 = dusty, 0.09 = worn VHS |
| `backwards` | 0 | `1` = play the finished line in reverse |
| `rando` | 0 | `1` = special render: every word gets a random voice, pitch, speed and volume |

## The effects cookbook

The `fx` chain is a list of sox effects, applied **left to right** —
order matters. Steal from the built-in modes and remix; that's how most
of them were born.

**Radio / telephone band** — keep only the middle frequencies, add grit:

```
set fx overdrive 28 60 highpass 700 lowpass 2600 gain -n -1 rate 22050
```

**Deep monster** — slam the pitch down, distort, add a huge room:

```
set fx pitch -550 overdrive 38 65 lowpass 1800 reverb 55 50 100 100 14 0 gain -n -2 rate 22050
```

**Cathedral echo** — long slap echoes into a big reverb:

```
set fx echos 0.9 0.9 280 0.40 560 0.25 reverb 70 50 100 100 20 0 gain -n -2 rate 22050
```

**Underwater** — muffle everything and wobble it slowly:

```
set fx pitch -120 tremolo 2 40 lowpass 750 reverb 50 50 100 100 14 0 gain -n -2 rate 22050
```

**Chipmunk** — the opposite of the monster:

```
set fx pitch 480 gain -n -2 rate 22050
```

Handy ingredients:

- `pitch <cents>` — shift pitch without changing speed (−100 = one semitone down)
- `overdrive <gain> <colour>` — crunch and grit
- `highpass` / `lowpass <Hz>` — cut lows / highs (the radio sound is mostly these two)
- `echos` / `echo` — repeating echoes; `reverb` — room space
- `tremolo <Hz> <depth%>` — wobble (slow = tape, fast = robot ring-mod flavour)
- `contrast` — warmth and loudness shaping
- `gain -n -2` — normalize so the chain doesn't clip; end most chains with it
- `rate 22050` — resample; most built-ins end here

⚠️ Some sox builds ship without the `vibrato` effect — use `tremolo`
instead. If an effect errors, sox says so by name.

## Voices and variants

espeak's built-in variants are free personalities: `+m1`…`+m6` (male),
`+f1`…`+f5` (female), plus `+croak` and `+whisper`. This repo also ships
three custom variant files (`gabriel`, `seraph`, `overthrone` at the repo
root) — a variant is a tiny text file of voice settings, installed into
espeak's `voices/!v/` folder (see the README's Install). A mode that uses
a custom variant only works where that variant is installed; the mode
file itself is still just settings.

## Testing your mode

1. `./modes.fish --list` — your mode should appear.
2. `./modes.fish -s mymode "a line with some feeling in it"` — hear it
   through the speakers.
3. Try the override flags to explore: `./modes.fish -p 20 -w 90 -s mymode "lower and slower"`.
4. Watch for sox `clipped` warnings — if your chain clips, end it with
   `gain -n -2` or turn `ea` down.
5. Long echoes and reverbs stretch the line's tail — that's normal.

## Sharing a mode

A mode is one file, so sharing is easy:

- **Pull request:** add your file to `modular/modes/`, named in lowercase
  (`my-mode.fish` is fine too), with a comment at the top saying what it
  sounds like. One mode per pull request keeps review simple.
- **Anywhere else:** just post the file. Anyone can drop it into their
  `modes/` folder or `~/.config/tts-bot/modes/` and use it immediately.

Keep it your own work, keep it MIT like the rest of the repo, and test it
before you send it.

## Honest limits

espeak-ng **speaks text** — it cannot change a live voice or process
microphone input in real time. Modes are recipes for the typed-text
voice, and everything here is built inside that truth.
