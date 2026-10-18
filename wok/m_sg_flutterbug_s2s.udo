/*
m_sg_flutterbug_s2s - A chorus or univibe like effect (stereo input)

DESCRIPTION
m_sg_flutterbug_s2s is a chorus or univibe like effect. It has a more panning
like tendency than a real chorus.

SYNTAX
aLeft, aRight m_sg_flutterbug_s2s aInL, aInR, kFreq, kFeedback, iDepth[, kMix]

INITIALIZATION
iDepth - Depth of the effect, should be in the range of 0 to 1

PERFORMANCE
aLeft, aRight - Stereo audio outputs
aInL, aInR - Audio input signals
kFreq - Modulation frequency of the effect, should be in the range of
	0.1 to 5
kFeedback - Feedback, which turns it more into a flanger like effect, should
	be in the range of 0 to 1
kMix (optional) - Dry/wet mix parameter, should be between 0 and 1
	(default: 1)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_flutterbug_s2s, aa, aakkiP
	aInL, aInR, kFreq, kFeedback, iDepth, kMix xin
	
	; Initialisation and setup
	kFreq = limit(kFreq, .1, 5)
	kFeedback = limit:k(kFeedback, 0, 1)
	kRealFeedback = linlin:k(kFeedback, .01, .08)
	iRealDepth = linlin:i(limit:i(iDepth, 0, 1), .4, 1)
	kRealMix = limit:k(kMix, 0, 1)

	; Phase shift the mono signal and scale the outputs
	aH1, aDummy1 hilbert aInL
	aDummy2, aH2 hilbert aInR
	aH1 *= .8
	aH2 *= .93

	; Set up LFOs
	iWave = ftgenonce(0, 0, 4096, 20, 6, 1, 1.8) ; Gauss window for xfade

	; Fade LFOs
	kFade1 = oscil(.85, (kFreq *.47), iWave, 0)
	kFade2 = oscil(.85, (kFreq * .47), iWave, 1/3)
	kFade3 = oscil(.85, (kFreq * .47), iWave, 2/3)
	kFade4 = oscil(.85, (kFreq *.31), iWave, 1/6)
	kFade5 = oscil(.85, (kFreq *.31), iWave, 3/6)
	kFade6 = oscil(.85, (kFreq *.31), iWave, 5/6)

	; Modulation LFOs
	kLFO1 = oscil(.5, (kFreq * 1.1), -1, 0) + .5
	kLFO2 = oscil(.5, (kFreq * 1.3), -1, 1/6) + .5
	kLFO3 = oscil(.5, (kFreq * 1.7), -1, 2/6) + .5
	kLFO4 = oscil(.5, (kFreq * 1.9), -1, 3/6) + .5
	kLFO5 = oscil(.5, (kFreq * 2.3), -1, 4/6), + .5
	kLFO6 = oscil(.5, (kFreq * 2.9), -1, 5/6), + .5

	; Modulate the signals
	aMod1 = vcomb(aH1, kRealFeedback, (.001 + kLFO1 * .0019 * iRealDepth), (.004 * iRealDepth))
	aMod2 = valpass(aH2, kRealFeedback, (.001 + kLFO6 * .0013 * iRealDepth), (.004 * iRealDepth))
	aMod3 = valpass(aH2, kRealFeedback, (.001 + kLFO2 * .0011 * iRealDepth), (.004 * iRealDepth))
	aMod4 = vcomb(aH1, kRealFeedback, (.001 + kLFO5 * .0011 * iRealDepth), (.004 * iRealDepth))
	aMod5 = valpass(aInL*.8, kRealFeedback, (.001 + kLFO4 * .0013 * iRealDepth), (.004 * iRealDepth))
	aMod6 = vcomb(aInR*.8, kRealFeedback, (.001 + kLFO3 * .0017 * iRealDepth), (.004 * iRealDepth))

	; Mix the outputs
	aMix1 = aMod1 * kFade1 + aMod5 * kFade2 + aMod2 * kFade3
	aMix2 = aMod6 * kFade4 + aMod3 * kFade5 + aMod4 * kFade6

	; Mix and output the audio
	aOutL = ntrpol(aInL, aMix1, kRealMix)
	aOutR = ntrpol(aInR, aMix2*1.15, kRealMix)
	xout(aOutL, aOutR)
endop
