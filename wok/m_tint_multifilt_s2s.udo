/*
m_tint_multifilt_s2s - A multi model  state variable filter (stereo to stereo)

DESCRIPTION
m_tint_multifilt_s2s is a stereo input, stereo output multi model state variable
filter. This means, it can be  morphed from lowpass, to bandpass, to highpass
to notch filter.
NOTE: to use this opcode you must also include m_tint_multifilt_m2m.udo

SYNTAX
aOutL, aOutR m_tint_multifilt_s2s aInL, aInR, kCutoff, kQ, kType[, iModel, \
	kCutoffOffsetLeft, kCutoffOffsetRight, kTypeOffsetLeft, kTypeOffsetRight, \
	kSmoothness]

INITIALIZATION
iModel (optional) - Filter model to be used, one of:
	0 = ZDF 2 pole (12dB/oct) filter
	1 = svfilter a resonant second order filter
	2 = Steiner-Parker filter
	3 = Non-linear state variable filter
	4 = Analogue state variable filter emulation
	5 = Sallen-Key filter
	6 = Korg K35 filter
	(default: 0 ZDF 2 pole)

PERFORMANCE
aOutL, aOutR - The left and right filtered audio outputs
aInL, aInR - The left and right audio inputs
kCutoff - The filter's common cutoff frequency in Hertz (internally limited 
	to the range of 20Hz to sr/2, the Nyquist frequency)
kQ - Q or resonance value of the filter, in the range of 0 to 1 (for both
	outputs)
kType - Common type of the filter. this will determine which output you get.
	This can be morphed seamlessly and will be wrapped around internally
	0 = Lowpass filter
	1 = Bandpass filter
	2 = Highpass filter
	3 = Notch or bandreject filter
kCutoffOffsetLeft (optional) - Frequency offset for the left filter output
	(positive or negative)
	(default: 0)
kCutoffOffsetRight (optional) - Frequency offset for the right filter output
	(positive or negative)
	(default: 0)
kTypeOffsetLeft (optional) - Filter type offset for the left filter output
	(positive or negative)
	(default: 0)
kTypeOffsetRight (optional) - Filter type offset for the right filter output
	(positive or negative)
	(default: 0)
kSmoothness (optional) - Smoothness, 0 completely smooth, 1 will step from
	type to type without intermediate blending
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_tint_multifilt_s2s, aa, aakkkoOOOOO
	aInL, aInR, kFreq, kQ, kType, iModel, kFreqOffsetL, kFreqOffsetR, \
	kTypeOffsetL, kTypeOffsetR, kSmoothness xin

	; Initialisation and setup
	aOutL init 0
	aOutR init 0

	; Call the filters
	aOutL = m_tint_multifilt_m2m(aInL, (kFreq + kFreqOffsetL), kQ, \
		(kType + kTypeOffsetL), iModel, kSmoothness)
	aOutR = m_tint_multifilt_m2m(aInR, (kFreq + kFreqOffsetR), kQ, \
		(kType + kTypeOffsetR), iModel, kSmoothness)

	; Output the audio
	xout(aOutL, aOutR)
endop
