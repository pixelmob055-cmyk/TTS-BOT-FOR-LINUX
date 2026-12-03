# seraph — a TTS-BOT mode.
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

    # the gabriel remix, tuned against pixel mob's reference clip
    # (the SAPI "Mike (telephone)" analog-horror voice): measured
    # pitch ~102 Hz and dead flat, brisk pace — then re-banded at
    # his ear to a radio sound so it stays audible: narrow dispatch
    # band, a whisper of grit, static bed. Uses its own "seraph"
    # espeak variant — gabriel with the roughness taken out, so
    # no smoker rasp.
    set voice "en-US+seraph"; set ep 58; set es 210; set eg 10; set ea 150
    set fx gain -5 highpass 600 lowpass 2600 overdrive 12 50 gain -n -2 rate 22050
    set hiss 0.04
