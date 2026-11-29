#!/usr/bin/env fish
# modes.fish - a rack of voice-changer modes (espeak-ng + sox) for the virtual mic.
# By default every mode speaks into the "robot" sink, so Discord/Sober hear it
# through Robot Mic / All Mic. Add -s to hear it through your speakers instead.
# For Arch Linux (fish shell, PipeWire).
#
# Usage:
#   ./modes.fish --list                      # show all modes
#   ./modes.fish demon "hello, mortal"       # one line into the mic (robot sink)
#   ./modes.fish -s demon "hello, mortal"    # one line through the speakers
#   ./modes.fish -t mixbus demon "hello"     # one line into a specific sink
#   ./modes.fish gabriel                     # interactive: type lines, Ctrl+C quits
#
# Targets (-t takes a sink name, see `pactl list short sinks`):
#   robot   = Robot Mic AND All Mic hear it (the mixbus takes the robot too)
#   mixbus  = ONLY All Mic hears it (Sober), Robot Mic stays silent
#
# Modes: gabriel, robot, demon, ghost, radio, dalek, chipmunk, cave, vhs, possessed,
#        trailer, villain, zombie, glitch, underwater, megaphone, oldphone, storm,
#        angel, narrator, squeak

function speak_mode --argument-names mode text speakers target
    # ---- per-mode settings -------------------------------------------------
    set -l voice "en-US"   # espeak -v value
    set -l ep 50           # espeak pitch   (-p, 0-99)
    set -l es 140          # espeak speed   (-s, words per minute)
    set -l eg 10           # espeak word gap (-g, in 10ms units)
    set -l ea 170          # espeak amplitude (-a)
    set -l fx              # sox effect chain (empty = clean copy)
    set -l hiss 0          # tape-hiss bed level (0 = none)
    set -l backwards 0     # 1 = play the finished line in reverse

    switch $mode
        case gabriel
            # Mandela Catalogue false Gabriel: flat, deep, whispery, old TV + hiss
            set voice "en-US+gabriel"; set ep 16; set es 78; set eg 32; set ea 150
            set fx gain -5 pitch -320 tremolo 6 12 overdrive 16 55 highpass 280 lowpass 2400 echos 0.8 0.85 160 0.22 380 0.10 reverb 30 50 100 100 9 0 gain -n -2 rate 22050
            set hiss 0.05
        case robot
            # plain espeak robot, untouched
            set voice "en-US"; set ep 50; set es 140; set eg 10; set ea 170
        case demon
            # deep monster: croak variant slammed down, distortion, huge room
            set voice "en-US+croak"; set ep 8; set es 82; set eg 14; set ea 170
            set fx pitch -550 overdrive 38 65 lowpass 1800 reverb 55 50 100 100 14 0 gain -n -2 rate 22050
        case ghost
            # breathy whisper that trails off into echoes
            set voice "en-US+whisper"; set ep 60; set es 76; set eg 40; set ea 150
            set fx highpass 400 lowpass 3000 echos 0.85 0.9 220 0.35 460 0.20 reverb 60 60 100 100 16 0 gain -n -6 rate 22050
            set hiss 0.03
        case radio
            # walkie-talkie / dispatch: narrow band, grit, static bed
            set voice "en-US"; set ep 45; set es 150; set eg 6; set ea 180
            set fx overdrive 28 60 highpass 700 lowpass 2600 gain -n -1 rate 22050
            set hiss 0.08
        case dalek
            # harsh metallic monotone (fast tremolo fakes the ring modulator)
            set voice "en-US"; set ep 30; set es 105; set eg 20; set ea 175
            set fx tremolo 28 85 highpass 300 lowpass 2800 overdrive 12 50 gain -n -2 rate 22050
        case chipmunk
            # exactly what it sounds like
            set voice "en-US"; set ep 95; set es 165; set eg 8; set ea 170
            set fx pitch 480 gain -n -2 rate 22050
        case cave
            # PA announcer in a huge empty hall: long slap echoes + reverb
            set voice "en-US"; set ep 38; set es 95; set eg 16; set ea 170
            set fx echos 0.9 0.9 280 0.40 560 0.25 reverb 70 50 100 100 20 0 gain -n -2 rate 22050
        case vhs
            # worn-tape voice: wobble, squeeze, loud hiss
            set voice "en-US"; set ep 40; set es 100; set eg 18; set ea 160
            set fx pitch -120 tremolo 1.2 35 highpass 350 lowpass 2800 overdrive 10 50 gain -n -2 rate 22050
            set hiss 0.09
        case possessed
            # gabriel, then the whole line played backwards
            set voice "en-US+gabriel"; set ep 16; set es 78; set eg 32; set ea 150
            set fx gain -5 pitch -320 overdrive 16 55 highpass 280 lowpass 2400 reverb 30 50 100 100 9 0 gain -n -2 rate 22050
            set backwards 1
        case trailer
            # movie-trailer narrator: "in a world..." — deep, slow, cinematic
            set voice "en-US"; set ep 18; set es 84; set eg 22; set ea 175
            set fx pitch -220 echos 0.85 0.9 180 0.25 420 0.12 reverb 45 50 100 100 12 0 gain -n -2 rate 22050
        case villain
            # smooth evil genius: low and slow, menace instead of distortion
            set voice "en-US"; set ep 22; set es 88; set eg 20; set ea 170
            set fx pitch -350 overdrive 10 45 lowpass 2200 echos 0.85 0.9 200 0.20 450 0.10 reverb 40 50 100 100 11 0 gain -n -2 rate 22050
        case zombie
            # shambling groan: croak at rock bottom, barely words
            set voice "en-US+croak"; set ep 4; set es 58; set eg 26; set ea 175
            set fx pitch -680 overdrive 30 60 lowpass 1100 reverb 35 50 100 100 10 0 gain -n -2 rate 22050
        case glitch
            # corrupted robot: choppy modulation, grit, short slap echo
            set voice "en-US"; set ep 55; set es 130; set eg 4; set ea 175
            set fx tremolo 11 60 overdrive 20 55 highpass 500 lowpass 3200 echo 0.8 0.8 60 0.30 gain -n -2 rate 22050
        case underwater
            # muffled and wobbling, like shouting through water
            set voice "en-US"; set ep 35; set es 95; set eg 14; set ea 170
            set fx pitch -120 tremolo 2 40 lowpass 750 reverb 50 50 100 100 14 0 gain -n -2 rate 22050
        case megaphone
            # bullhorn / protest chant: harsh narrow band, loud
            set voice "en-US"; set ep 55; set es 125; set eg 8; set ea 185
            set fx highpass 900 lowpass 2100 overdrive 45 70 echo 0.85 0.85 90 0.18 gain -n -1 rate 22050
        case oldphone
            # 1930s telephone: thin, crackly, far away
            set voice "en-US"; set ep 48; set es 120; set eg 10; set ea 165
            set fx highpass 450 lowpass 2900 overdrive 14 50 tremolo 5 8 gain -n -2 rate 22050
            set hiss 0.04
        case storm
            # weather-radio drone: flat, fast, all business, static bed
            set voice "en-US"; set ep 50; set es 148; set eg 8; set ea 175
            set fx highpass 500 lowpass 3000 overdrive 10 45 gain -n -2 rate 22050
            set hiss 0.06
        case angel
            # heavenly choir-adjacent: high, soft, endless shimmering space
            set voice "en-US"; set ep 72; set es 92; set eg 24; set ea 160
            set fx pitch 380 echos 0.9 0.92 240 0.30 520 0.18 reverb 80 60 100 100 18 0 gain -n -3 rate 22050
        case narrator
            # audiobook calm: warm, clean, easy to listen to for hours
            set voice "en-US"; set ep 40; set es 102; set eg 12; set ea 170
            set fx contrast 25 reverb 12 50 100 100 4 0 gain -n -2 rate 22050
        case squeak
            # chipmunk's little sibling: extreme pitch, extreme speed
            set voice "en-US"; set ep 99; set es 175; set eg 6; set ea 170
            set fx pitch 780 gain -n -2 rate 22050
        case '*'
            echo "Unknown mode: $mode  (try: ./modes.fish --list)"
            return 1
    end

    # ---- render ------------------------------------------------------------
    set -l raw (mktemp /tmp/mode-raw.XXXXXX.wav)
    set -l cooked (mktemp /tmp/mode-cooked.XXXXXX.wav)
    set -l final $cooked
    set -l tmpfiles $raw $cooked

    espeak-ng -v $voice -p $ep -s $es -g $eg -a $ea -w $raw "$text"
    sox $raw $cooked $fx

    if test $backwards -eq 1
        set -l rev (mktemp /tmp/mode-rev.XXXXXX.wav)
        sox $cooked $rev reverse
        set final $rev
        set -a tmpfiles $rev
    end

    if test $hiss != 0
        set -l dur (soxi -D $final)
        set -l hissfile (mktemp /tmp/mode-hiss.XXXXXX.wav)
        set -l mixed (mktemp /tmp/mode-mixed.XXXXXX.wav)
        sox -n -r 22050 -c 1 $hissfile synth pinknoise trim 0 $dur
        sox -m -v 1.0 $final -v $hiss $hissfile $mixed gain -n -1
        set final $mixed
        set -a tmpfiles $hissfile $mixed
    end

    # ---- play --------------------------------------------------------------
    if test $speakers -eq 1
        if type -q pw-play
            pw-play $final
        else
            paplay $final
        end
    else
        if type -q pw-play
            pw-play --target $target $final
        else
            paplay --device=$target $final
        end
    end
    rm -f $tmpfiles
end

# ---- arguments -------------------------------------------------------------
set -l speakers 0
set -l target robot
set -l args $argv
if test (count $args) -ge 1; and test "$args[1]" = "-s"
    set speakers 1
    set args $args[2..-1]
end
if test (count $args) -ge 2; and test "$args[1]" = "-t"
    set target $args[2]
    set args $args[3..-1]
end

if test (count $args) -lt 1; or test "$args[1]" = "--list"
    echo "Modes: gabriel robot demon ghost radio dalek chipmunk cave vhs possessed"
    echo "       trailer villain zombie glitch underwater megaphone oldphone storm"
    echo "       angel narrator squeak"
    echo "Use:   ./modes.fish [-s] [-t sink] <mode> [\"text\"]"
    echo "       -s = speakers instead of a mic;  -t = which sink (default: robot)"
    exit 0
end

set -l mode $args[1]

if test (count $args) -ge 2
    speak_mode $mode (string join " " $args[2..-1]) $speakers $target
else
    echo "Mode '$mode' — type a line, Enter to speak it, Ctrl+C to quit:"
    while read -l -P "> " line
        test -z "$line"; and continue
        speak_mode $mode $line $speakers $target
    end
end
