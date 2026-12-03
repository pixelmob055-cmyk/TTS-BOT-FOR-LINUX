# gabriel — a TTS-BOT mode.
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

    # Mandela Catalogue false Gabriel: flat, deep, whispery, old TV + hiss
    set voice "en-US+gabriel"; set ep 16; set es 78; set eg 32; set ea 150
    set fx gain -5 pitch -320 tremolo 6 12 overdrive 16 55 highpass 280 lowpass 2400 echos 0.8 0.85 160 0.22 380 0.10 reverb 30 50 100 100 9 0 gain -n -2 rate 22050
    set hiss 0.05
