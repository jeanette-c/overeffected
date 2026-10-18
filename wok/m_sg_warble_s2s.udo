/*
m_sg_warble_s2s - A vibrato effect (stereo to stereo)

DESCRIPTION
m_sg_warble_s2s is a stereo to stereo vibrato effect. It has a built-in LFO to
modulate the pitch of incoming audio. This can be useful for live processing
of external instruments or to give your lofi beats a bit of vintage vibe.

SYNTAX
aOutL, aOutR m_sg_warble_s2s aInL, aInR, kFreq, kDepth[, kWidth, kRandomise, kMix]

INITIALIZATION

PERFORMANCE
aOutL, aOutR - Audio outputs of the effect
aInL, aInR - Audio inputs to the effect
kFreq - Frequency of the modulation LFO in Hz. This is internally limited to
	the range of .001 to 20
kDepth - Depth of the warble effect, in the range of 0 to 1. This is internally
	limited to that range
kWidth (optional) - Stereo width of the effect, actually a phase difference
	between the left and right vibrato LFOs. This is limited to the range of -1
	to 1
	(default: 1)
kRandomise (optional) - Amount of LFO randomisation, this will randomise the
	LFO frequency and the depth. This is internally limited to the range of 0
	to 1
	(default: 0)
kMix (optional) - The dry/wet mix of the effect, where:
	0 = only unprocessed or dry signal
	1 = only processed or wet signal
	This is internally limited to the range of 0 to 1
	(default: 1)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_warble_s2s, aa, aakkPOP
	aInL, aInR, kFreq, kDepth, kWidth, kRandomise, kMix xin

	; Initialisation and setup
	aFxL init 0 ; the left processed fx signal
	aFxR init 0 ; the right processed fx signal
	aOutL init 0 ; Left audio output
	aOutR init 0 ; Right audio output
	kDistance init 0 ; distance parameter for the doppler opcode
	kFreq = limit:k(kFreq, .001, 20)
	kDepth = limit:k(kDepth, 0, 1)
	kWidth = limit:k(kWidth, -1, 1)
	kRandomise = limit:k(kRandomise, 0, 1)
	kMix = limit:k(kMix, 0, 1)

	; Set up randomness
	kRateDev = kRandomise
	kRateDevMin = 1 - kRateDev
	kRateDevMax = 1 + kRateDev
	kDepthDevMax = 1 + (kRandomise * 2)
	kRateMod = rspline:k(kRateDevMin, kRateDevMax, (kFreq * .5 * kRateDevMin), \
		(kFreq * .5 * kRateDevMax))
	kDepthMod = rspline:k(kRateDevMin, kDepthDevMax, (kFreq * .37 * \
		kRateDevMin), (kFreq * .37 * kRateDevMax))

	; Set up the warble LFO
	kRate = kFreq * kRateMod
	iSine = ftgenonce(0, 0, 4096, 10, 1)
	kPhasor = phasor:k(kRate)
	kLFOL = table:k(kPhasor, iSine, 1, 0, 1)
	kLFOR = table:k((kPhasor + (kWidth * .5)), iSine, 1, 0, 1)
	kLFOL = (kLFOL * .5) + .5
	kLFOR = (kLFOR * .5) + .5

	; Process the audio
	kDistance = kDepth / kRate * 3 * kDepthMod
	aFxL = doppler(aInL, (kLFOL * kDistance), 0)
	aFxR = doppler(aInR, (kLFOR * kDistance), 0)

	; Mix the dry/wet signal
	aOutL = ntrpol:a(aInL, aFxL, kMix)
	aOutR = ntrpol:a(aInR, aFxR, kMix)

	; Output the audio
	xout(aOutL, aOutR)
endop
