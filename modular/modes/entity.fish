# entity — a TTS-BOT mode.
#
# This file is ALL a mode is: plain settings. modes.fish discovers
# every .fish file in its modes/ folder (and in ~/.config/tts-bot/modes/)
# automatically — drop a new file in, and it's a new mode. No registry,
# no list to edit. Files starting with _ are ignored (see _template.fish).
#
# Knobs (set only the ones you change — the rest keep engine defaults):
#   voice     espeak -v value, e.g. "en-US" or "en-US+croak"
#   ep        pitch 0-99        es   speed, words per minute
#   eg        word gap          ea   volume 0-200
#   fx        sox effect chain (words, no quotes around the whole thing)
#   hiss      tape-hiss bed level, 0 = none (try 0.03-0.09)
#   backwards 1 = play the finished line in reverse
#   rando     1 = per-word random render (see rando.fish)

    # analog horror entity: a whisper coming through an old radio —
    # slow tape wobble, narrow band, grit, static bed, too much space.
    # It knows it's in your computer. It is patient.
    set voice "en-US+whisper"; set ep 38; set es 72; set eg 30; set ea 165
    set fx gain -4 pitch -180 tremolo 0.8 30 overdrive 18 55 highpass 480 lowpass 2300 echos 0.85 0.88 190 0.22 410 0.10 reverb 45 55 100 100 12 0 gain -n -2 rate 22050
    set hiss 0.07
