# vc110 - Two 11-band vocoders (UDO)
The VC-110 is an 11-band vocoder based on a classic analogue hardware
implementation with 11 bandpass filters. It has variable Q or bandwidth and
a formant shift, which works by shifting selected bands of the modulator,
usually a voice, but can be anything.
The highest band in vocoding mode is usually taken from the original modulator
input, but can be switched to use an internal white noise source.
Through the mode switch the VC-110 can also be used as a fixed filterbank
(in carrier mode) or a filterbank with linear frequency shift (in modulator
mode).

there are two opcodes:
- m_vc110 uses Butterworth bandpass filters and gives you that really classic vocoder sound
- m_vcz11 uses zdf 2 pole bandpass filters and is less intelligible, but still quite usable.
