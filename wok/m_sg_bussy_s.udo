/*
m_sg_bussy_s - A stereo bus compressor inspired by classic hardware

DESCRIPTION
This is a stereo bus compressor, inspired by classic hardware compressors. It
has few controls. Most of them give you access to symbolic values. The values
have been inspired by SSL bus compressors.
This compressor introduces 0.05 seconds latency, i.e. it delays the output
by that time.

SYNTAX
aOutL, aOutR m_sg_bussy_s aInL, aInR, iThreshold[, iStrength, iAttack, \
	iRelease]

INITIALIZATION
iThreshold - Compression threshold in dB. This is internally limited to a
	range of -15 to 0
iStrength (optional) - Strength of the compressor, both threshold and knee.
	This is in the range of 0 to 2, where:
	0 = 2:1 soft compression
	1 = 4:1 medium compression
	2 = 10:1 hard compression
	(default: 0)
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
aOutL, aOutR - Compressed audio output signals
aInL, aInR - Audio input signals

CREDITS
Author: Jeanette C.
*/

opcode m_sg_bussy_s, aa, aaiojj
	aInL, aInR, iThreshold, iStrength, iAttack, iRelease xin

	; Initialisation and setup
	aOutL init 0 ; Left audio output signal
	aOutR init 0 ; Right audio output signal
	iThreshold = limit:i(iThreshold, -15, 0)
	iStrength = limit:i(round:i(iStrength), 0, 2)
	iAttack = limit:i(round:i(iAttack), -1, 5)
	iRelease = limit:i(round:i(iRelease), -1, 3)

	; Calculate the compressor parameters
	iLookAhead init .05

	; Set the attack and release times
	iRealAttack = bpf:i(iAttack, -1, .01, 0, .0001, 1, .0004, 2, .001, \
		3, .003, 4, .01, 5, .03)
	iRealRelease = bpf:i(iRelease, -1, .3, 0, .1, 1, .3, 2, .6, 3, 1.2)

	; Calculate compression ratio and knee
	iRatio = bpf:i(iStrength, 0, 2, 1, 4, 2, 10)
	iKneeRadius = bpf:i(iStrength, 0, 7, 1, 4, 2, 1)
	iLoKnee = iThreshold - iKneeRadius
	iHiKnee = iThreshold + iKneeRadius

	aSidechain = (aInL + aInR) * .5

	; Now compress the audio
	aOutL = compress2(aInL, aSidechain, -90, iLoKnee, iHiKnee, iRatio, iRealAttack, \
		iRealRelease, iLookAhead)
	aOutR = compress2(aInR, aSidechain, -90, iLoKnee, iHiKnee, iRatio, iRealAttack, \
		iRealRelease, iLookAhead)

	; Output the audio
	xout(aOutL, aOutR)
endop
