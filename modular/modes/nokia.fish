# nokia — a TTS-BOT mode.
#
# The sound of an old Nokia-era phone recording: the AMR speech codec
# at 8 kHz squeezing a voice into a 300-3400 Hz band, played back
# through a tiny honky speaker. Digital and warbly where `oldphone`
# is analog and warm.
#
#   - rate crush to 8000 Hz: the codec's sample rate, aliasing included
#   - 250-3400 Hz band: no bass, no top, just the telephone slice
#   - slow shallow tremolo: the codec's warble on held sounds
#   - a +6 dB bump at 1200 Hz: the little speaker's honk
#   - a whisper of hiss for the digital noise floor

    set voice "en-US"; set ep 50; set es 132; set eg 4; set ea 170
    set fx rate -q 8000 overdrive 16 55 highpass 250 lowpass 3400 tremolo 3.5 22 rate -q 22050 equalizer 1200 0.8q 6 gain -n -2
    set hiss 0.012
