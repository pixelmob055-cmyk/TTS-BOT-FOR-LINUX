# _template.fish — copy me to make a new mode!
#
#   cp modes/_template.fish modes/mymode.fish
#   ...edit the numbers below...
#   ./modes.fish mymode "it lives"
#
# Files starting with _ are never listed as modes, which is why this
# template can live in the modes/ folder without becoming a mode itself.
# You can also drop finished modes into ~/.config/tts-bot/modes/ —
# modes.fish looks there first, so your modes work even in a fresh
# clone, and a file there with a built-in's name replaces the built-in.
#
# Every knob is optional: delete the lines you don't change and the
# engine defaults apply (voice en-US, pitch 50, speed 140, gap 10,
# volume 170, no effects, no hiss).

set voice "en-US"    # espeak voice: try en-US+m3, en-US+f2, en-US+croak,
                     # en-US+whisper — or one of your own variants
set ep 50            # pitch, 0-99: low = deep, high = squeaky
set es 140           # speed in words per minute: 60 = dread, 180 = panic
set eg 10            # word gap (10ms units): bigger = more ... dramatic
set ea 170           # volume 0-200

# The sox effect chain — the real personality. Steal from the built-in
# modes and remix. Common ingredients:
#   pitch -300          drop the pitch (in cents; -100 = one semitone)
#   overdrive 20 55     grit and crunch
#   highpass 500 lowpass 2600   radio/telephone band
#   echos 0.8 0.85 200 0.2      echo (delay ms, strength)
#   reverb 40           room size-ish; big = cathedral
#   tremolo 2 30        wobble (speed, depth)
set fx gain -n -2 rate 22050

set hiss 0           # tape hiss bed: 0.03 = a little dusty, 0.09 = worn VHS
set backwards 0      # 1 = play the whole line backwards (demon summoning)
set rando 0          # 1 = per-word random voice/pitch/speed render
