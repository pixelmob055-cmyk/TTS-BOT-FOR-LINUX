#!/usr/bin/env fish
# robot.fish - espeak-ng's plain robot voice, spoken into a virtual microphone.
# Other apps (Discord, games) pick "Robot Mic" as their input and hear the robot.
# For Arch Linux (fish shell, PipeWire).
#
# One-time setup per login (two commands, in order):
#   pactl load-module module-null-sink sink_name=robot sink_properties=device.description=Robot_Mic
#   pactl load-module module-remap-source master=robot.monitor source_name=robot_mic source_properties=device.description=Robot_Mic
#
# Usage:
#   ./robot.fish "some text"   # say one line into the mic
#   ./robot.fish               # interactive: type a line, it speaks it, Ctrl+C to quit

function say_robot --argument-names text
    set -l wav (mktemp /tmp/robot.XXXXXX.wav)
    espeak-ng -w $wav "$text"
    # Play into the virtual mic's sink (not your speakers)
    if type -q pw-play
        pw-play --target robot $wav
    else
        paplay --device=robot $wav
    end
    rm -f $wav
end

if test (count $argv) -gt 0
    say_robot (string join " " $argv)
else
    echo "Type what the robot should say into the mic, Enter to speak, Ctrl+C to quit:"
    while read -l -P "robot> " line
        test -z "$line"; and continue
        say_robot $line
    end
end
