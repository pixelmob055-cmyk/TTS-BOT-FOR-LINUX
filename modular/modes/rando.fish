# rando — a TTS-BOT mode.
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

    # robot as the base, gone feral: word 1 at normal speed, every
    # later word at a random speed, and every word gets a random
    # voice, random pitch and random volume. Per-word render below;
    # the settings here are the robot base.
    set voice "en-US"; set ep 50; set es 140; set eg 10; set ea 170
    set rando 1
