These Csound User Defined Opcodes are meant for voice processing, but may be
applicable to other types of audio signals. They were tested in realtime on a
3gHz CPU running a Linux commandline. With JACK a hardware buffer (-B option)
of ifftsize appears to work. The opcodes were tested in Csound version 6.05.

## Included opcodes
- m_miditune.udo - Take a vocal signal at any pitch and adjust its pitch to received MIDI notes
- m_pitchcorrect.udo - A pitch correction opcode, like the infamous autotune
- m_vocoder - A channel vocoder opcode, using an FFT-based technique

## Usage
All opcodes are documented in the manner of the Csound UDO repository. See
inside the .udo files for help.
