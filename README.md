# Overeffected - a library of Csound opcodes and instruments
This library contains useful bits and pieces for Csound. Most are just single
User Defined Opcodes (UDO) that you can include in your code and use like
every other Csound opcode. They have all been tested with Csound 6.16-6.18.

Some of the subdirectories include collections of UDOs like the bell_telephone_sound or the scene_creator. These are
made to work with each other, but can still be used by themselves.

Very few of these projects are built around instruments, like the handpan or
autosampler.

Still, everything is well documented and most of these come with example files.

As a rule of thumb: every directory beginning with m_ contains a single opcode.

## Table of contents
* autosampler - An autosampler with several modes or purposes. This needs
    the whole .csd files and their instruments
* aves - A collection of UDOs that emulates a number of birds. In the
    documentation, you get short info on the birds and links to the relevant
    Wikipedia articles
* bell_telephone_sound - Sounds from the old U.S. telephone network of the 50s
    up to the 70s. This is based on research and the wonderful recordings by
    Evan Doorbell to check that it sounds good.
* handpan - A handpan instrument. This requires the whole .csd file. It
    comes with multiple scales and easily allows you to write your own.
* ir_creator - A collection of UDOs to create a real world impulse response
    of a room. You will need to actually play a generated sound in a room
    and record it with a microphone. This is not part of this tool set.
* looper - A collection of looper opcodes. These opcodes must partially
    work together.
* m_aerosound - An Aeolian harp, wind blowing across obstacles, based on the
    work by Rod Selfridge.
* m_chorus - A simple chorus effect, loosely inspired by the Roland Dimension C.
* m_cubicon - A 3d wavetable oscillator, loosely inspired by the 4ms SWN. This
    can work with just the supplied UDOs and utility, but the .csd file is a
    really good starting point.
* m_eurosignal - A UDO emulating the old EuroSignal paging system, that was
    broadcast on ultra shortwave terrestrial radio until 1997.
* m_formant_filter - A formant filter UDO
* m_freqinverter - The frequency inverter, inspired by a member of the Linux
    Audio community. It's an FFT-based effect.
* m_kquantiise - A control signal quantiser with several modes. Useful to get
    musical scales or other types of quantisation/stepping in control signals.
* m_reverb - A shimmer-enabled reverb based on reverbsc.
* m_Risset_filter - A barber pole phaser
* m_spectrip - A spectral/additive oscillator, loosely inspired by the XAOC
    Devices Odessa Eurorack module.
* pstn_phone_sound - Sound emulations of more modern telephones, still
    landline, a.k.a. pretty stupid telephone network.
* samplebank - UDOs to create and use a bank of samples. This was inspired by
    Korg's old Wavestate synthesizer.
* samples - This directory contains a few basic samples that are used in demos.
    Mainly Csound's own fox.wav and beats.wav
* scene_creator - UDOs for creating realistic scenes. Reverb, reflections,
    movement etc. This is quite simple. See the docs and the template.csd to
    get the most out of it.
* vc110 - An 11-band channel vocoder. There are two vocoder UDOs giving you
    slightly different flavours. Basically, it's the classic vocoder sound.
* vectribution - A collection of UDOs to work with multiple signals, mixing
    them, moving through them, adding them...
* vintage - A work in progress: a few UDOs to introduce artefacts of old
    electronics, humming, noise, crackling, etc.
* voice_processing - A few UDOs for FFT-based voice processing. Autotune, with
    and without MIDI pitch control and an FFT-based vocoder.

## Where does the name come from?
A lot of the opcodes are about effects. Besides, there is a Britney Spears song
"Overprotected" from her third album "Britney".

## Contact
If you have feedback or questions, please e-mail me:
jeanette@juliencoder.de
Don't worry, if I will reply from a different address, because that mail only
forwards e-mails. It's still the best way to reach out.

Share and enjoy!
