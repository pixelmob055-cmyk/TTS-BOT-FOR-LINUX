#!/usr/bin/env fish
# rasp.fish - analog-horror "Alternate" voice (Mandela Catalogue style) using espeak-ng + sox
# Tuned after the false Gabriel in "Overthrone" ("Wake up, Joseph"): flat robotic TTS,
# deep and narrow pitch, whispery breath, old-TV band limiting, tape hiss, long pauses.
# For Arch Linux (fish shell, PipeWire).
#
# Install first:
#   sudo pacman -S espeak-ng sox
#
# Install the custom "gabriel" voice variant with:
#   sudo cp gabriel /usr/share/espeak-ng-data/voices/\!v/gabriel
# If you skip that, this script automatically falls back to the built-in +croak variant.
#
# Usage:
#   ./rasp.fish "wake up, joseph"           # speak it out loud
#   ./rasp.fish -f out.wav "wake up, joseph"  # save to a file instead
#   ./rasp.fish                             # interactive: type a line, hear it, Ctrl+C to quit

set -l outfile ""
set -l text ""

if test (count $argv) -ge 2; and test "$argv[1]" = "-f"
    set outfile $argv[2]
    set text $argv[3..-1]
else
    set text $argv
end

# Pick the voice: custom gabriel variant if installed, otherwise croak.
# Detected by the variant file itself: the --voices=variant listing does
# not always show freshly installed variants, even when they load fine.
set -l voice "en-US+gabriel"
test -f /usr/share/espeak-ng-data/voices/!v/gabriel; or set voice "en-US+croak"

function speak_raspy --argument-names voice text outfile
    set -l raw (mktemp /tmp/rasp-raw.XXXXXX.wav)
    set -l cooked (mktemp /tmp/rasp-cooked.XXXXXX.wav)
    set -l hiss (mktemp /tmp/rasp-hiss.XXXXXX.wav)
    set -l final (mktemp /tmp/rasp-final.XXXXXX.wav)

    # 1) The raw voice: deep, slow, flat, with long unnatural pauses between words.
    #    The wrongness comes from how emotionless it is, not from growling.
    espeak-ng -v $voice -p 16 -s 78 -g 32 -a 150 -w $raw "$text"

    # 2) The creature: pitch it down further, add a faint tape warble (nothing alive
    #    holds a level that steady), a touch of distortion, and squeeze it through an
    #    old television's frequency range. A short echo and a big empty room behind it.
    sox $raw $cooked \
        gain -5 \
        pitch -320 \
        tremolo 6 12 \
        overdrive 16 55 \
        highpass 280 lowpass 2400 \
        echos 0.8 0.85 160 0.22 380 0.10 \
        reverb 30 50 100 100 9 0 \
        gain -n -2 \
        rate 22050

    # 3) The tape: lay a bed of faint hiss under the voice, like a VHS recording
    set -l dur (soxi -D $cooked)
    sox -n -r 22050 -c 1 $hiss synth pinknoise trim 0 $dur
    sox -m -v 1.0 $cooked -v 0.05 $hiss $final gain -n -1

    if test -n "$outfile"
        cp $final $outfile
        echo "Saved: $outfile"
    else
        # Play through PipeWire (falls back to PulseAudio player, then ALSA)
        if type -q pw-play
            pw-play $final
        else if type -q paplay
            paplay $final
        else
            aplay $final
        end
    end
    rm -f $raw $cooked $hiss $final
end

if test -n "$text"
    speak_raspy $voice (string join " " $text) $outfile
else
    echo "Type what the voice should say, Enter to hear it, Ctrl+C to quit:"
    while read -l -P "> " line
        test -z "$line"; and continue
        speak_raspy $voice $line ""
    end
end
