/*
m_drum_mhat - A metallic 909'ish hihat

DESCRIPTION
m_drum_mhat is a metallic hihat, sounding a bit like a 909 hihat, i.e. an
acoustic hihat sampled a lower quality. But this hihat is entirely
synthesized.

SYNTAX
aOut m_drum_mhat iDecayTime, iDensity, iTune, iTone, iRing, \
	iDistortionAmount, iDistortionType

INITIALIZATION
iDecayTime - Decay time of the hihat in seconds. Internally limited to the
	range of 0.02 to 1
iDensity (optional) - Density of the hihat sound, in the range of 0 to 1.
	At the lowest setting the hihat sounds more grainy. If this is below 0,
	this defaults to 1
	(default: -1)
iTune (optional) - tuning of the hihat in the range of 0 to 1, where 0 is
	the lowest and 1 the highest sound. If this is below 0, the value defaults
	to 0.4
	(default: -1)
iTone (optional) - (Tone of the hihat in the range of 0 to 1. At lower
	values the hihat sounds less metallic. If this is below 0, it defaults to
	0.5
	(default: -1)
iRing (optional) - Ringing of the hihat, in the range of 0 to 1. the higher
	this setting, the more the hihat rings. If this is below 0, it defaults
	to 0.5
	(default: -1)
iDistortionAmount (optional) - Distortion amount in the range of 0 to 1
	(default: 0)
iDistortionType (optional) - Distortion type. This drum uses Csound's
	clip opcode for distortion. There are three types:
	0 = Bram de Jong (milder)
	1 = Sine clipping (bass heavy)
	2 = tanh (aggressive)
	(default: 0)

PERFORMANCE
aOut - the audio output of the drum

CREDITS
Author: Jeanette C.
*/

opcode m_drum_mhat, a, ijjjjoo
	iDecayTime, iDensity, iTune, iTone, iRing, iDist, iDistType xin

	; Initialisation and setup
	aOut init 0 ; Audio output
	iDecayTime = limit:i((iDecayTime - .002), .02, .995)
	if iDensity <0 then
		iDensity init 1
	else
		iDensity = limit:i(iDensity, 0, 1)
	endif

	if iTune <0 then
		iTune init .5
	else
		iTune init linlin:i(iTune, 0, 1)
	endif

	if iTone <0 then
		iTone init .5
	else
		iTone init limit:i(iTone, 0, 1)
	endif

	if iRing <0 then
		iRing init .5
	else
		iRing init limit:i(iRing, 0, 1)
	endif

	; Create and shape noise
	iCurve init -2
	aAmpEnv = transeg:a(0, .002, 0, 1, iDecayTime, iCurve, 0)
	iMaxDens = linlin:i(iDensity, 3000, 8000)
	kDensity = linseg:k(iMaxDens, (iDecayTime * .6), (iMaxDens * .8), \
		(iDecayTime * .4), (iMaxDens * .3))
	aNoise = dust:a(.7, kDensity)
	aNoise *= aAmpEnv

	; Resonator by using a phaser (2nd-order allpass filter chain)
	iFreq init linlin:i(iTune, 200, 600)
	iQ init linlin:i(iRing, .2, 1)
	iOrd init 6
	iMode init 1
	iSep init linlin:i(iTone, 1.11, 1.73)
	iFeedback init linlin:i(iRing, .5, .7)
	aPhaser = phaser2(aNoise, iFreq, iQ, iOrd, iMode, iSep, iFeedback)

	; Distortion setup
	iHpf init iFreq * 2
	iTuneComp init linlin:i(iTune, .9, .9)
	iDist init limit:i(iDist, 0, 1)
	iDistType init limit:i(round:i(iDistType), 0, 2)
	iDistComp init bpf:i(iDist, 0, 1.9, .08, .73, .2, .61, .3, .62, .4, .61, \
		.5, .61, .6, .61, .8, .61, .9, .61, 1, .59) * iTuneComp
	iDist = linlin:i(iDist, .8, 30)

	; Distort the signal
	aDist = atonex(clip((aPhaser * iDist), \
		iDistType, .9, .9), iHpf, 2)
	aDist *= iDistComp ; compensate for volume changes

	; Output the audio
	aOut = aDist
	xout(aOut)
endop
