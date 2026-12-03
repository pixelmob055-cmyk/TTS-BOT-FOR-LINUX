# Voice Changer Rack

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A typed-text voice changer for Linux. Type a line, pick a voice, and it speaks
into a **virtual microphone** that Discord, Roblox (Sober), and other apps can
select as their input — or through your speakers, if you prefer.

Built with `espeak-ng` (the voice), `sox` (the effects), and PipeWire (the
virtual microphones). Everything is plain fish shell scripts — no compiled
code, nothing hidden.

**Contents:** [Quick start](#quick-start) · [The pieces](#the-pieces) ·
[How it works](#how-it-works) · [Install](#install) · [Usage](#usage) ·
[Make your own mode](#make-your-own-mode) · [Troubleshooting](#troubleshooting) ·
[Contributing](#contributing) · [License](#license)

## Quick start

```
git clone https://github.com/pixelmob055-cmyk/TTS-BOT-FOR-LINUX.git
cd TTS-BOT-FOR-LINUX/modular
chmod +x modes.fish
./modes.fish --list                  # see the modes you have
./modes.fish -s demon "hello, mortal"   # hear one through your speakers
```

For the voices to reach Discord or a game you also need the virtual
microphones and the custom voice variants — that's the full
[Install](#install) below. The speaker test above works without them
(except the horror modes, which want their variants).

## The pieces

| File | What it is |
|---|---|
| `modes.fish` | The engine: a slim core that discovers modes, renders them, and aims them at any mic/sink |
| `modes/` | The modes themselves — one small settings file per voice (26 built in, plus a `_template.fish` for making your own) |
| `gabriel` | A custom espeak-ng voice variant used by the horror modes |
| `seraph` | The de-rasped Gabriel variant used by the `seraph` mode |
| `overthrone` | The Overthrone Gabriel variant used by the `overthrone` mode |
| `robot-mic.service` | A systemd user service that rebuilds the virtual mics at every login |

## How it works

```
text ──> espeak-ng ──> .wav ──> sox effects ──> pw-play ──> a sink ──> a "microphone"
```

A microphone in PipeWire/PulseAudio is a *source*, and you can't play audio
into a source directly. So the trick is:

1. Create an empty sink (a bucket) with `module-null-sink`.
2. Play the processed voice **into the bucket** (`pw-play --target <sink>`).
3. Expose the bucket as a microphone with `module-remap-source`, using the
   bucket's monitor as the master. Apps then see a normal mic.

Two setups are included:

- **Robot Mic** — one bucket named `robot`. Anything played into it is heard
  by the "Robot Mic" input device.
- **All Mic** — a mixing bus named `mixbus`. The `robot` bucket *and* your
  real microphone are looped into it with `module-loopback`, and the bus is
  remapped to a source named `all_mic`. One mic that carries your real voice
  and the robot voices mixed together (this is the one to pick in Sober).

## Prerequisites

A Linux system with:

- PipeWire with the PulseAudio layer (`pipewire-pulse`) and WirePlumber
- `fish` shell
- `espeak-ng`
- `sox`
- `pactl` (from `pipewire-pulse` / `libpulse`)

On Arch Linux:

```
sudo pacman -S fish espeak-ng sox pipewire pipewire-pulse wireplumber
```

## Install

1. Clone this repo, step into the `modular/` folder, and make the engine
   executable:

   ```
   cd modular
   chmod +x modes.fish
   ```

2. Install the custom voice variants (needed by the horror modes — the
   `gabriel` mode really wants its variant):

   ```
   sudo cp ../gabriel /usr/share/espeak-ng-data/voices/!v/gabriel
   sudo cp ../seraph /usr/share/espeak-ng-data/voices/!v/seraph
   sudo cp ../overthrone /usr/share/espeak-ng-data/voices/!v/overthrone
   ```

   (The `../` is because the variant files live at the repo root, one
   folder up from `modular/`. `seraph` is the de-rasped Gabriel variant
   used by the `seraph` mode — same voice with the roughness taken out.)

3. Create the virtual microphones — either by hand (below) or automatically
   at every login with the systemd service (recommended).

### Example: create the sinks and mics by hand

Run these in order, in a terminal. Every command prints a number (a module
id) when it works — that's how you know it loaded.

**Step 1 — the robot sink and Robot Mic:**

```
# an empty sink (think: a bucket) called "robot" — the voices play into this
pactl load-module module-null-sink sink_name=robot sink_properties=device.description=Robot_Mic

# turn the bucket into a microphone that other apps can select
pactl load-module module-remap-source master=robot.monitor source_name=robot_mic source_properties=device.description=Robot_Mic
```

**Step 2 — find your real microphone's name** (needed for the mixer in
step 3):

```
pactl list short sources
```

Look for the line starting with `alsa_input` — that's your mic. On the
author's laptop it is `alsa_input.pci-0000_00_1b.0.analog-stereo`; yours may
be different. Use **your** name in step 3.

**Step 3 — the mixing bus and All Mic** (your real voice + the robot in one
single mic):

```
# the mixing bus: another empty sink
pactl load-module module-null-sink sink_name=mixbus sink_properties=device.description=Mix_Bus

# pour your real mic into the bus (use YOUR alsa_input name from step 2)
pactl load-module module-loopback source=alsa_input.pci-0000_00_1b.0.analog-stereo sink=mixbus

# pour the robot into the bus too
pactl load-module module-loopback source=robot.monitor sink=mixbus

# cap the bus off as one single microphone
pactl load-module module-remap-source master=mixbus.monitor source_name=all_mic source_properties=device.description=All_Mic
```

**Step 4 — check it worked:**

```
pactl list short sources
```

You should now see `robot_mic` and `all_mic` in the list. In Discord or your
game, pick **All Mic** (both voices) or **Robot Mic** (robot only) as the
input device.

Modules loaded this way vanish at logout — the systemd service below makes
them permanent.

### The microphones automatically (systemd)

```
mkdir -p ~/.config/systemd/user
cp ../robot-mic.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable robot-mic.service
```

Note: use `enable` **without** `--now` if you already loaded the modules by
hand in the current session — starting the service immediately would try to
create duplicates. It takes effect from the next login.

## Usage

### modes.fish — the rack

Run these from the `modular/` folder (that's where the engine and its
`modes/` folder live):

```
./modes.fish --list                       # show all modes
./modes.fish demon "hello, mortal"        # one line into Robot Mic + All Mic
./modes.fish -s demon "hello, mortal"     # one line through the speakers
./modes.fish -t mixbus demon "hello"      # one line into All Mic ONLY
./modes.fish gabriel                      # interactive: type lines, Ctrl+C quits
```

Routing flags:

- *(default)* target sink `robot` → **both** Robot Mic and All Mic hear it
- `-t mixbus` → **only** All Mic hears it (the mixbus doesn't feed Robot Mic)
- `-t <any sink>` → aim at any sink; list them with `pactl list short sinks`
- `-s` → speakers instead of a microphone (for auditioning modes)

Voice overrides — set fresh every run, win over the mode's defaults:

```
./modes.fish -p 20 -w 90 demon "hello, mortal"   # lower, slower demon
./modes.fish -v "en-US+whisper" narrator "a secret"  # narrator as a whisper
```

- `-v <voice>` — espeak voice/variant, e.g. `en-US+f3`, `en-US+croak`
- `-p <0-99>` — pitch · `-w <wpm>` — speed (use `-w`, `-s` means speakers)
- `-g <n>` — word gap · `-a <0-200>` — volume
- In `rando`, an override pins that knob instead of randomizing it (e.g. `-v` pins rando to one voice).

The 28 modes (each one is a file in `modes/`):

| Mode | Character |
|---|---|
| `gabriel` | Mandela Catalogue analog horror: flat, deep, whispery, old TV + tape hiss |
| `robot` | Plain espeak robot, untouched |
| `demon` | Deep monster: croak variant slammed down, distortion, huge room |
| `ghost` | Breathy whisper with long trailing echoes |
| `radio` | Walkie-talkie: narrow band, grit, static bed |
| `dalek` | Harsh metallic monotone |
| `chipmunk` | High and fast |
| `cave` | PA announcer in a huge empty hall |
| `vhs` | Worn tape: wobble, squeezed band, loud hiss |
| `possessed` | Gabriel, with the whole line played backwards |
| `trailer` | Movie-trailer narrator: "in a world..." |
| `villain` | Smooth evil genius — menace without distortion |
| `zombie` | Croak at rock bottom, barely holding words together |
| `glitch` | Corrupted robot: choppy modulation and grit |
| `datamosh` | Guest mode by ChatGPT: crushed sample rate, double chop, repeating fragments — a transmission falling apart |
| `underwater` | Muffled wobble, like shouting through water |
| `megaphone` | Bullhorn: harsh, narrow, loud |
| `oldphone` | 1930s telephone: thin and crackly |
| `nokia` | Old Nokia recording: 8 kHz AMR codec crush, honky little speaker, digital warble |
| `storm` | Weather-radio drone with a static bed |
| `angel` | High, soft, endless shimmering reverb |
| `narrator` | Calm audiobook voice |
| `squeak` | Chipmunk's even more extreme sibling |
| `rando` | Robot gone feral: word 1 normal, then random speed, pitch, voice and volume every word |
| `entity` | Analog horror entity: a self-aware whisper coming through an old radio |
| `birthday` | Bright, bouncy party voice — high and fast with a little wobble, like singing through balloons |
| `seraph` | The Gabriel remix: same false angel, softer — own de-rasped variant (no smoker sound), tuned to the SAPI "Mike" reference, then re-banded to an audible radio sound |
| `overthrone` | The real Gabriel from the "wake up, Joseph" scene: own variant, ~110 Hz and flat, strong clear core, a breath of grit, slow and heavy, old-TV band and tape hiss |

#### Make your own mode

The rack is **modular**: a mode is nothing but a small settings file, and
`modes.fish` discovers them on its own. There is no list to edit — `--list`
shows whatever files exist.

```
cp modes/_template.fish modes/mymode.fish   # the template explains every knob
$EDITOR modes/mymode.fish                    # set a voice, pitch, speed, effects
./modes.fish mymode "it lives"               # it just works
```

A mode file sets any of: `voice`, `ep` (pitch), `es` (speed), `eg` (word
gap), `ea` (volume), `fx` (a sox effect chain), `hiss` (tape-hiss bed),
`backwards` and `rando`. Leave a knob out and the engine default applies.
The built-in modes in `modes/` are the best examples — steal their effect
chains and remix them.

Your own modes can also live in `~/.config/tts-bot/modes/`: they're found
first, they survive a fresh clone, and one with a built-in's name replaces
the built-in. Made a mode you like? Send it as a pull request — a mode is
one small file, so sharing one is easy.

**Writing a mode of your own?** The full author's guide — every knob, an
effects cookbook, and how to test — lives in [modular/MODES.md](modular/MODES.md).

## Troubleshooting

- **`sox FAIL ... 'vibrato' is not a number`** — some SoX builds ship without
  the `vibrato` effect. These scripts use `tremolo` instead; if you add your
  own effects, avoid `vibrato`.
- **A mode errors about the voice** — the `gabriel` variant isn't installed
  (see Install, step 2). Note that `espeak-ng --voices=variant` may not list
  it even when it works; check for the file itself:
  `/usr/share/espeak-ng-data/voices/!v/gabriel`.
- **The mics are gone after a reboot** — modules loaded by hand don't
  survive logout. Install the systemd service.
- **`pw-play` not found** — the scripts fall back to `paplay` automatically.
- **Echo in games** — your real mic is looped into All Mic, so it can hear
  your speakers. Headphones fix it.

## Thanks

Trying this project out? There's a note for you: [THANKS.md](THANKS.md).

## Contributing

Modes, bug reports, and audits are all welcome — see
[CONTRIBUTING.md](CONTRIBUTING.md). What changed, release by release:
[CHANGELOG.md](CHANGELOG.md).

## License

MIT — see `LICENSE`. Do whatever you want with it; just keep the copyright
notice.
