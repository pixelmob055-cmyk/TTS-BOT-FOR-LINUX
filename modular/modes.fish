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
# Voice overrides (win over the mode's defaults, set fresh every run):
#   -v <voice>   espeak voice/variant, e.g. -v "en-US+f3" or -v "en-US+croak"
#   -p <0-99>    pitch        -w <wpm>  speed (words per minute)
#   -g <n>       word gap     -a <n>    volume/amplitude (0-200)
#   e.g. ./modes.fish -p 20 -w 90 demon "hello, mortal"
#
# Targets (-t takes a sink name, see `pactl list short sinks`):
#   robot   = Robot Mic AND All Mic hear it (the mixbus takes the robot too)
#   mixbus  = ONLY All Mic hears it (Sober), Robot Mic stays silent
#
# MODULAR: a mode is just a settings file. modes.fish discovers every
# *.fish file in the modes/ folder next to this script, plus any in
# ~/.config/tts-bot/modes/ (yours win over built-ins with the same name).
# Add a mode by copying modes/_template.fish — no list to edit, ever.
# Run ./modes.fish --list to see the modes you actually have.

# ---- mode discovery ---------------------------------------------------------
set -l _script_dir (dirname (status --current-filename))
if not string match -q '/*' -- "$_script_dir"
    set _script_dir "$PWD/$_script_dir"
end
set -g TTS_MODE_DIRS "$HOME/.config/tts-bot/modes" "$_script_dir/modes"

function mode_file_for --argument-names name
    # echo the path of a mode's settings file (user modes win); nothing if none
    for dir in $TTS_MODE_DIRS
        if test -f "$dir/$name.fish"
            echo "$dir/$name.fish"
            return 0
        end
    end
    return 1
end

function all_mode_names
    # every discovered mode name, user versions shadowing built-ins
    set -l names
    for dir in $TTS_MODE_DIRS
        for f in $dir/*.fish
            set -l n (basename $f .fish)
            string match -q '_*' -- $n; and continue
            contains -- $n $names; or set -a names $n
        end
    end
    for n in $names
        echo $n
    end | sort
end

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
    set -l rando 0         # 1 = per-word render: odd words normal, even words random speed

    # ---- load the mode's settings file (this is the modular part) ------
    set -l mode_file (mode_file_for $mode)
    if test -z "$mode_file"
        echo "Unknown mode: $mode  (try: ./modes.fish --list)"
        return 1
    end
    source $mode_file

    # ---- command-line overrides (win over the mode's defaults) -------------
    if set -q OV_VOICE; set voice $OV_VOICE; end
    if set -q OV_PITCH; set ep $OV_PITCH; end
    if set -q OV_SPEED; set es $OV_SPEED; end
    if set -q OV_GAP; set eg $OV_GAP; end
    if set -q OV_AMP; set ea $OV_AMP; end

    # ---- render ------------------------------------------------------------
    set -l raw (mktemp /tmp/mode-raw.XXXXXX.wav)
    set -l cooked (mktemp /tmp/mode-cooked.XXXXXX.wav)
    set -l final $cooked
    set -l tmpfiles $raw $cooked

    if test $rando -eq 1
        # per-word render: odd words at the base (robot) speed, even words
        # at a fresh random speed each (60-320 wpm), then stitch in order
        set -l words
        for w in (string split " " -- $text)
            test -z "$w"; and continue
            set -a words $w
        end
        set -l wavs
        set -l i 1
        # voice pool for rando: plain robot, male/female variants, croak,
        # whisper, and your gabriel variant — one is picked per word
        set -l voices "en-US" "en-US+m1" "en-US+m3" "en-US+m6" "en-US+f2" "en-US+f4" "en-US+croak" "en-US+whisper" "en-US+gabriel"
        if set -q OV_VOICE
            # a -v override pins rando to that one voice
            set voices $OV_VOICE
        end
        for w in $words
            set -l wf (mktemp /tmp/mode-word.XXXXXX.wav)
            # every word: random voice, random pitch (10-95), random volume —
            # unless a -p / -a override pins that knob instead
            set -l rv $voices[(random 1 (count $voices))]
            set -l rp (random 10 95)
            if set -q OV_PITCH; set rp $OV_PITCH; end
            set -l ra (random 130 200)
            if set -q OV_AMP; set ra $OV_AMP; end
            if test $i -eq 1
                # first word at the normal robot speed, as the anchor
                espeak-ng -v $rv -p $rp -s $es -g $eg -a $ra -w $wf "$w"
            else if set -q OV_SPEED
                # a -w override pins every word to that speed
                espeak-ng -v $rv -p $rp -s $es -g $eg -a $ra -w $wf "$w"
            else
                # every later word: fully random speed (50-400 wpm)
                set -l rs (random 50 400)
                espeak-ng -v $rv -p $rp -s $rs -g $eg -a $ra -w $wf "$w"
            end
            set -a wavs $wf
            set i (math $i + 1)
        end
        sox $wavs $cooked
        set -a tmpfiles $wavs
    else
        espeak-ng -v $voice -p $ep -s $es -g $eg -a $ea -w $raw "$text"
        sox $raw $cooked $fx
    end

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
# flags can come in any order, before the mode name:
#   -s speakers   -t <sink>   -v <voice>   -p <pitch>   -w <speed wpm>
#   -g <word gap>   -a <volume>
while test (count $args) -ge 1; and contains -- "$args[1]" -s -t -v -p -w -g -a
    set -l flag $args[1]
    if test "$flag" != "-s"; and test (count $args) -lt 2
        echo "Flag $flag needs a value, e.g. $flag 50"
        exit 1
    end
    switch $flag
        case -s
            set speakers 1
            set args $args[2..-1]
        case -t
            set target $args[2]
            set args $args[3..-1]
        case -v
            set -g OV_VOICE $args[2]
            set args $args[3..-1]
        case -p
            set -g OV_PITCH $args[2]
            set args $args[3..-1]
        case -w
            set -g OV_SPEED $args[2]
            set args $args[3..-1]
        case -g
            set -g OV_GAP $args[2]
            set args $args[3..-1]
        case -a
            set -g OV_AMP $args[2]
            set args $args[3..-1]
    end
end

if test (count $args) -lt 1; or test "$args[1]" = "--list"
    echo "Modes: "(string join " " (all_mode_names))
    echo "Add your own: copy modes/_template.fish, or drop a .fish file"
    echo "       into ~/.config/tts-bot/modes/ — it just shows up."
    echo "Use:   ./modes.fish [flags] <mode> [\"text\"]"
    echo "       -s = speakers instead of a mic;  -t = which sink (default: robot)"
    echo "       Voice overrides: -v voice  -p pitch(0-99)  -w speed(wpm)"
    echo "                        -g word-gap  -a volume(0-200)"
    echo "       e.g. ./modes.fish -p 20 -w 90 demon \"hello, mortal\""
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
