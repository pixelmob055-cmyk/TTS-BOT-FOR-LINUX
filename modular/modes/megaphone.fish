# megaphone — a TTS-BOT mode.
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

    # bullhorn / protest chant: harsh narrow band, loud
    set voice "en-US"; set ep 55; set es 125; set eg 8; set ea 185
    set fx highpass 900 lowpass 2100 overdrive 45 70 echo 0.85 0.85 90 0.18 gain -n -1 rate 22050
