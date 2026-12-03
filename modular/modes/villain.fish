# villain — a TTS-BOT mode.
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

    # smooth evil genius: low and slow, menace instead of distortion
    set voice "en-US"; set ep 22; set es 88; set eg 20; set ea 170
    set fx pitch -350 overdrive 10 45 lowpass 2200 echos 0.85 0.9 200 0.20 450 0.10 reverb 40 50 100 100 11 0 gain -n -2 rate 22050
