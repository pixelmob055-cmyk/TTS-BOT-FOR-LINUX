# datamosh — TTS-BOT-FOR-LINUX mode
#
# Install:
#   cp datamosh.fish /path/to/TTS-BOT-FOR-LINUX/modular/modes/datamosh.fish
#
# Run:
#   ./modes.fish -s datamosh "the signal is breaking"
#   ./modes.fish datamosh "the signal is breaking"
#
# This follows the repository's existing mode-file format. The modes.fish
# engine discovers it automatically; no edits to modes.fish are required.
#
# Audio datamosh-inspired character:
#   - gentle, slow amplitude modulation — smear, not chop
#   - downsample / upsample for rough digital aliasing
#   - overdrive for crunchy edges
#   - long multi-tap echoes so fragments repeat and melt forward
#   - a treble lift for the harsh digital top end
#
# v2 retune by Wren (2026-12-02), measured against pixel mob's
# reference clip ("I HATE THIS PHONE [Datamosh]"): slower gate,
# brighter top, longer smear. ChatGPT's original chain is in git
# history.
#
# Note: this is an audio interpretation of datamoshing, not literal video
# codec motion-vector corruption.

set voice "en-US"
set ep 53
set es 126
set eg 3
set ea 168

# SoX effects run left to right. The two rate stages intentionally reduce
# fidelity before restoring the output rate. gain -n -2 helps avoid clipping.
set fx tremolo 6 45 rate -q 11025 overdrive 22 55 highpass 170 lowpass 5000 echo 0.8 0.75 120 0.45 260 0.28 tremolo 5 25 rate -q 22050 treble 5 5500 gain -n -2
