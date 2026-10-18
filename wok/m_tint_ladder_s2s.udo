/*
m_tint_ladder_s2s - A ladder filter with different emulations (stereo to stereo)

DESCRIPTION
m_tint_ladder_s2s is a ladder (Moog) lowpass filter with different emulation
types. They all sound slightly different and bring their own character.
Basically type 0 is the fastest and type 6 the slowest model.
NOTE: to use this opcode you must also include m_tint_ladder_m2m.udo

SYNTAX
aOutL, aOutR m_tint_ladder_s2s aInL, aInR, kCutoff, kQ[, kCutoffOffsetLeft, \
	kCutoffOffsetRight, kSaturation, iModel]

INITIALIZATION
iModel (optional) - Model to be used, 0-6, where:
	0 = moogvcf2
	1 = moogvcf (slightly more accurate)
	2 = moogladder2
	3 = diode_ladder
	4 = mvclpf3
	5 = moogladder
	6 = bob
	(default: 0 - moogvcf2)

PERFORMANCE
aOutL, aOutR - Audio outputs of the filter
aInL, aInR - Stereo audio inputs
kCutoff - Cutoff frequency (internally limited to the range of 20Hz to sample
	/ 2)
kQ - Q or resonance of the filter, in the range of 0 to 1
kCutoffOffsetLeft (optional) - Frequency offset for the left filter output
	(positive or negative)
	(default: 0)
kCutoffOffsetRight (optional) - Frequency offset for the right filter output
	(positive or negative)
	(default: 0)
kSaturation (optional) Saturation, between 0 and 1, where 0 is no saturation
	and 1 is the highest amount of saturation
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_tint_ladder_s2s, aa, aakkOOOo
	aInL, aInR, kFreq, kQ, kFreqL, kFreqR, kSaturation, iModel xin

	; Initialisation and setup
	aOutL init 0
	aOutR init 0

	; Produce the audio
	aOutL = m_tint_ladder_m2m(aInL, (kFreq + kFreqL), kQ, kSaturation, iModel)
	aOutR = m_tint_ladder_m2m(aInR, (kFreq + kFreqR), kQ, kSaturation, iModel)

	; Output the audio
	xout(aOutL, aOutR)
endop
