/*
m_sg_bussy_q - A quad-channel bus compressor inspired by classic hardware

DESCRIPTION
This is a 4-channel bus compressor, inspired by classic hardware compressors.
It has few controls. Most of them give you access to symbolic values. The
values have been inspired by SSL bus compressors.
This compressor introduces 0.05 seconds latency, i.e. it delays the output
by that time.

SYNTAX
aOut1, aOut2, aOut3, aOut4 m_sg_bussy_q aIn1, aIn2, aIn3, aIn4, kThreshold \
	[, kStrength, iAttack, iRelease]

INITIALIZATION
iAttack (optional) - Symbolic attack time of the compressor, in the range of
	-1 to 5, where:
	0 = 0.1ms
	1 = 0.4ms
	2 = 1ms
	3 = 3ms
	4 = 10ms
	5 = 30ms
	-1 = default of 10ms
	(default: -1)
iRelease (optional) - Symbolic release time of the compressor, in the range of
	-1 to 3, where:
	0 = 100ms
	1 = 300ms
	2 = 600ms
	3 = 1200ms
	-1 = default of 300ms
	(default: -1)

PERFORMANCE
aOut1, aOut2, aOut3, aOut4 - Compressed audio output signals
aIn1, aIn2, aIn3, aIn4 - Audio input signals
kThreshold - Compression threshold in dB. This is internally limited to a
	range of -15 to 0
kStrength (optional) - Strength of the compressor, both threshold and knee.
	This is in the range of 0 to 2, where:
	0 = 2:1 soft compression
	1 = 4:1 medium compression
	2 = 10:1 hard compression
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_bussy_q, aaaa, aaaaKOjj
	aIn1, aIn2, aIn3, aIn4, kThreshold, kStrength, iAttack, iRelease xin

	; Initialisation and setup
	; Initialise the four output channels
	aOut1 init 0
	aOut2 init 0
	aOut3 init 0
	aOut4 init 0
	kThreshold = limit:k(kThreshold, -15, 0)
	kStrength = limit:k(round:k(kStrength), 0, 2)
	iAttack = limit:i(round:i(iAttack), -1, 5)
	iRelease = limit:i(round:i(iRelease), -1, 3)

	; Calculate the compressor parameters
	iLookAhead init .05

	; Set the attack and release times
	iRealAttack = bpf:i(iAttack, -1, .01, 0, .0001, 1, .0004, 2, .001, \
		3, .003, 4, .01, 5, .03)
	iRealRelease = bpf:i(iRelease, -1, .3, 0, .1, 1, .3, 2, .6, 3, 1.2)

	; Calculate compression ratio and knee
	kRatio = bpf:k(kStrength, 0, 2, 1, 4, 2, 10)
	kKneeRadius = bpf:k(kStrength, 0, 7, 1, 4, 2, 1)
	kLoKnee = kThreshold - kKneeRadius
	kHiKnee = kThreshold + kKneeRadius

	aSidechain = (aIn1 + aIn2 + aIn3 + aIn4) * .75

	; Now compress the audio
	aOut1 = compress2(aIn1, aSidechain, -90, kLoKnee, kHiKnee, kRatio, \
		iRealAttack, iRealRelease, iLookAhead)
	aOut2 = compress2(aIn2, aSidechain, -90, kLoKnee, kHiKnee, kRatio, \
		iRealAttack, iRealRelease, iLookAhead)
	aOut3 = compress2(aIn3, aSidechain, -90, kLoKnee, kHiKnee, kRatio, \
		iRealAttack, iRealRelease, iLookAhead)
	aOut4 = compress2(aIn4, aSidechain, -90, kLoKnee, kHiKnee, kRatio, \
		iRealAttack, iRealRelease, iLookAhead)

	; Output the audio
	xout(aOut1, aOut2, aOut3, aOut4)
endop
