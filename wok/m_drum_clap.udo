/*
m_drum_clap - A simple virtual analogue clap

DESCRIPTION
This is a simple, yet very flexible, virtual analogue clap. To achieve this
the opcode has quite a few parameters. The code example should give you an
idea of good starting points for classic sounds.

SYNTAX
aClap m_drum_clap iFrequency[, iWidth, iClaps, iClapTime, iReleaseTime, \
	iReleaseFreq, iCurveType, iDistortionAmount, iDistortionType]

INITIALIZATION
iFrequency - Centre frequency of the bandpass filter that creates the clap
	timbre. If this is 0, the default of 500 Hz will be set. This is internally
	limited to the range of 400 to 4000
iWidth (optional) - The width of the bandpass filter. At 0 this is a quarter
	of the centre frequency, at 1 it is the width of the centre frequency. If
	this is -1, it will be set to the default of 0.5, between half and a third
	of the frequency. The narrower the width, the stronger the effect
	(default: -1)
iClaps (optional) - Number of claps between 0 and 4, any value less than 0
	goes to the default of 4 claps. This is internally rounded and limited to
	a maximum of 4
	(default -1)
iClapTime (optional) - The time for one clap - or noise pulse) to decay. This
	is internally limited to the range of 0.01 to 0.04 seconds
	(default: 0, i.e. 0.01)
iReleaseTime (optional) - Release time of the clap. This is internally limited
	to the range of 0.01 to 1 seconds
	(default: 0, i.e. 0.01)
iReleaseFreq (optional) - Centre frequency of the bandpass  filter to go down
	to in the release phase. If this is 0, the frequency won't change. This is
	internally limited to the range of 400 to 4000Hz
	(default: 0)
iCurveType (optional) - Type of the envelope curve, between 0 and 1. The
	underlying curve type for the Csound transeg envelope will be between -8
	and 1. This is internally limited to the range of 0 to 1
	(default: 0)
iDistortionAmount (optional) - Amount of distortion. This is internally
	limited to the range of 0 to 1
	(default: 0)
iDistortionType (optional) - Distortion type. This opcode uses Csound's clip
	opcode for distortion. There are three types:
	0 = Bram de Jong (milder)
	1 = Sine clipping (bass heavy)
	2 = tanh (aggressive)
	(default: 0)

PERFORMANCE
aClap - Audio output of the clap

CREDITS
Author: Jeanette C.
*/

opcode m_drum_clap, a, ijjoooooo
	iFreq, iWidth, iClaps, iClapTime, iClapRelease, iReleaseFreq, iCurve, \
	iDistAmount, iDistType xin

	; Initialisation and setup
	aOut init 0 ; the audio output
	aNoise init 0 ; Raw noise output
	aBandpass init 0 ; Output of the bandpass filter
	aDistortion init 0 ; Output of the distortion
	
	; Set the filter frequency and bandwidth
	if (iFreq == 0) then
		iFreq = 500
	else
		iFreq = limit:i(iFreq, 400, 4000)
	endif

	; Set the bandwidth of the bandpass filter
	if (iWidth <0) then
		iWidth = 2
	else
		iWidth = linlin:i(limit:i(iWidth, 0, 1), 4, 1)
	endif

	; Set the number of claps, a negative value defaults to 4 claps
	if (iClaps <0) then
		iClaps = 4
	else
		iClaps = limit:i(round:i(iClaps), 0, 4)
	endif

	; Set the clap time
	iClapTime = limit:i(iClapTime, .01, .04)
	iClapRelease = limit:i(iClapRelease, .01, 1)

	if (iReleaseFreq == 0) then
		iReleaseFreq = iFreq
	else
		iReleaseFreq = limit:i(iReleaseFreq, 400, 4000)
	endif

	iCurve = linlin:i(limit:i(iCurve, 0, 1), -8, 1)
	iDistType = limit:i(round:i(iDistType), 0, 2)
	iDistComp = bpf:i(limit:i(iDistAmount, 0, 1), 0, .73, .5, .52, 1, .52)
	iDistAmount = linlin:i(limit:i(iDistAmount, 0, 1), .8, 15)
	iWidthComp = linlin:i(iWidth, 1, 2.2, 4, 1)
	iFreqComp = bpf:i(iFreq, 400, 20, 1000, 8.6, 2000, 4.7, 4000, 3.6) / iWidthComp
	iRelCurve init -7 ; Curve type of the release
	iClapLength init (iClaps + (1 / kr)) * iClapTime ; length of the claps

	; Set up the envelopes
	if (iClaps == 0) then
		aAmpEnv = transeg(1, iClapRelease, iRelCurve, 0)
	elseif (iClaps == 1) then
		aAmpEnv = transeg:a(1, iClapTime, iCurve, 0, (1 / kr), -iCurve, .1, \
			iClapRelease, iRelCurve, 0)
	elseif (iClaps == 2) then
		aAmpEnv = transeg:a(1, iClapTime, iCurve, 0, (1 / kr), -iCurve, 1, \
			iClapTime, iCurve, 0, (1 / kr), -iCurve, .1, iClapRelease, iRelCurve, \
			0)
	elseif (iClaps == 3) then
		aAmpEnv = transeg:a(1, iClapTime, iCurve, 0, (1 / kr), -iCurve, 1, \
			iClapTime, iCurve, 0, (1 / kr), -iCurve, 1, iClapTime, iCurve, 0, \
			(1 / kr), -iCurve, .1, iClapRelease, iRelCurve, 0)
	elseif (iClaps == 4) then
		aAmpEnv = transeg:a(1, iClapTime, iCurve, 0, (1 / kr), -iCurve, 1, \
			iClapTime, iCurve, 0, (1 / kr), -iCurve, 1, iClapTime, iCurve, 0, \
			(1 / kr), -iCurve, 1, iClapTime, iCurve, 0, (1 / kr), -iCurve, .1, \
			iClapRelease, iRelCurve, 0)
	endif

	; Set up the filter envelope
	kFilterEnv = linlin:k(transeg(1, iClapLength, 0, 1, (1 / kr), -8, 0, \
		iClapRelease, 0, 0), iReleaseFreq, iFreq)

	; Produce the noise
	aNoise = noise(aAmpEnv, 0)

	; Filter the noise
	aBandpass = butterbp(aNoise, kFilterEnv, (iFreq / iWidth))
	aBandpass *= iFreqComp

	; Distortion
	aDistortion = atonex(clip((aBandpass * iDistAmount), iDistType, .9, .9), \
		200, 4)

	; Output the audio
	aOut = aDistortion * iDistComp
	xout(aOut)
endop
