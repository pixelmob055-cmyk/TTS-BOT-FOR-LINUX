# overthrone — a TTS-BOT mode.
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

    # the real Gabriel, from the Overthrone "wake up, Joseph" scene:
    # its own "overthrone" variant — ~110 Hz (where his SAPI
    # references sit) and flat, a breath of grit, slow heavy
    # delivery, old-TV band, tape hiss, and a lot of empty room
    set voice "en-US+overthrone"; set ep 78; set es 95; set eg 12; set ea 150
    set fx gain -5 overdrive 10 50 highpass 250 lowpass 2600 echos 0.8 0.85 200 0.10 450 0.04 reverb 32 50 100 100 10 0 gain -n -2 rate 22050
    set hiss 0.05
