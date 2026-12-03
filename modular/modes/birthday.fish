# birthday — a TTS-BOT mode.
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

    # happy birthday, pixel mob: bright, bouncy, party-room voice —
    # high and fast with a little wobble, like singing through balloons
    set voice "en-US+f4"; set ep 82; set es 168; set eg 8; set ea 175
    set fx pitch 300 tremolo 4 25 echo 0.8 0.8 70 0.18 reverb 18 50 100 100 6 0 gain -n -2 rate 22050
