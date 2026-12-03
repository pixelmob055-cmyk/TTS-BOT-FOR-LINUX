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
#   - aggressive amplitude modulation for choppy, gated speech
#   - downsample / upsample for rough digital aliasing
#   - overdrive for crunchy edges
#   - short multi-tap echoes for repeated fragments
#   - band limiting to keep the voice intelligible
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
set fx tremolo 13 78 rate -q 8000 overdrive 24 60 highpass 170 lowpass 3900 echo 0.8 0.72 38 0.42 92 0.25 tremolo 7 38 rate -q 22050 gain -n -2
