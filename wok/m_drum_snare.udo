/*
m_drum_snare - A simple virtual analogue snare drum

DESCRIPTION
This is a simple, yet very flexible, virtual analogue snare drum. To achieve
this the opcode has quite a few parameters. The code example should give you
an idea of good starting points for classic sounds.

SYNTAX
aSnare m_drum_snare iToneDec, iTonePitch1, iTonePitchFac, iToneColour, \
	iToneMix, iTonePitchDec, iTonePitchMod, iNoiseDec, iNoiseFreq, \
	iNoiseWidth, iSrcMix[, iDistortionAmount, iDistortionType]

INITIALIZATION
iToneDec - Envelope decay of the tonal part of the snare in seconds. This might
	be called the "hit" of "transient" of the drum. This is internally
	limited to a minimum of 1 / the control rate
iTonePitch1 - The pitch or frequency in Hz of the first oscillator. This is
	internally limited to the range of 60 to 800Hz. If it is below 60, this
	will default to 200Hz
iTonePitchFac - The factor - or interval - of the second oscillator. The first
	oscillators frequency gets multiplied by that. You can use the semitone
	opcode to find chromatic intervals. This is internally limited to the range
	of 1 to 4 (the same pitch to two octaves up)
iToneColour - Timbral colour of the oscillator tones. At 0 the oscillators
	are sine waves, at about .5 they sound like Roland TR-909 tones and at 1
	they sound almost like sawtooth shapes
iToneMix - Balance between the first and second tone. At 0 only the first
	oscillator will play, at .5 both will be mixed at equal volume and at 1
	only the second oscillator can be heard
iTonePitchDec - Envelope decay of the pitch modulation of the oscillators in
	seconds. For a TR-808 type of sound, no pitch modulation is necessary. For
	a TR-909 type of sound pitch modulation is required for the "zap". This is
	internally limited to be longer than 1 / by the control rate
iTonePitchMod - Pitch modulation amount. At 0 there is no pitch modulation.
	This is internally limited to be greater than 0
iNoiseDec - Envelope decay of the noise part in seconds. This is the "rattle"
	of the snare drum. This is internally limited to be greater than 1 / the
	control rate
iNoiseFreq - The centre frequency of the noise component in Hz. The noise is
	filtered by a bandpass filter
iNoiseWidth - Width factor of the noise component. This is a factor. The actual
	bandwidth of the filter is this factor multiplied by the centre frequency.
	This is internally limited to the range fo 0.1 to 2
iSrcMix - Mix control of the noise and tonal parts. At 0 only the tonal part
	can be heard, at 1 only the noise can be heard. This is internally limited
	to the range of 0 to 1
iDistortionAmount (optional) - Amount of distortion. This is internally
	limited to the range of 0 to 1
	(default: 0)
iDistortionType (optional) - Distortion type. This drum sound uses Csound's
	clip opcode for distortion. There are three types:
	0 = Bram de Jong (milder)
	1 = Sine clipping (bass heavy)
	2 = tanh (aggressive)
	(default: 0)

PERFORMANCE
aSnare - Audio output of the drum

CREDITS
Author: Jeanette C.
*/

opcode m_drum_snare, a, iiiiiiiiiiioo
	iToneAmpDec, iTonePitch1, iTonePitchFac, iToneColour, iToneMix, \
	iTonePitchDec, iTonePitchMod, iNoiseDec, iNoiseFreq, iNoiseWidth, \
	iSrcMix, iDist, iDistType xin

	; Initialisation and setup
	; Set up required audio signals
	aOut init 0 ; Overall audio output
	aTone init 0 ; Tonal component
	atonePhs1 init 0 ; First tone phasor
	aTonePhs2 init 0 ; Second tone phasor
	aTone1 init 0 ; First tone output
	aTone2 init 0 ; Second tone output
	aNoise init 0 ; Noise component
	aDist init 0 ; Distortion output
	iSine = ftgenonce(0, 0, 32768, 10, 1) ; internal sine shape

	; Limit input parameters
	if (iToneAmpDec < (1 / kr)) then
		iToneAmpDec = 1 / kr
	endif
	if (iTonePitch1 <= 60) then
		iTonePitch1 = 200
	endif
	iTonePitch1 = limit:i(iTonePitch1, 60, 800)
	if (iTonePitchFac < 1) then
		iTonePitchFac = 1.5
	else
		iTonePitchFac = limit:i(iTonePitchFac, 1, 4) ; max 2 octaves up
	endif
	iTonePitch2 = iTonePitch1 * iTonePitchFac
	iToneColour = linlin:i(limit:i(iToneColour, 0, 1), 0, .15)
	iToneMix = limit:i(iToneMix, 0, 1)
	if (iTonePitchDec < (1 / kr)) then
		iTonePitchDec = 1 / kr
	endif
	if (iTonePitchMod <0) then
		iTonePitchMod = 0
	endif
	if (iNoiseDec < (1 / kr)) then
		iNoiseDec = 1 / kr
	endif
	if (iNoiseFreq <= 80) then
		iNoiseFreq = 3000
	else
		iNoiseFreq = limit:i(iNoiseFreq, 80, 6000)
	endif
	iNoiseWidth = limit:i(iNoiseWidth, .1, 2)
	iSrcMix = limit:i(iSrcMix, 0, 1)
	iDistType = limit:i(round:i(iDistType), 0, 2)
	iDistComp = bpf:i(iDist, 0, 1.2, .08, .75, .2, .69, .3, .69, .4, .67, \
		.5, .67, .6, .66, .8, .66, .9, .65, 1, .66)
	iPhsShift = linlin:i(iDist, .02, .25)
	iDist = linlin:i(limit:i(iDist, 0, 1), .8, 30)

	; Set up envelopes
	aToneEnv = transeg:a(1, iToneAmpDec, -4, 0)
	kPitchEnv = linlin:k(expcurve(linseg:k(1, iTonePitchDec, 0, \
		(p3 - iTonePitchDec), 0), ((iTonePitchMod * 2) + 1)), 0, iTonePitchMod)
	kFreq1 = iTonePitch1 + iTonePitch1 * kPitchEnv
	kFreq2 = iTonePitch2 + iTonePitch2 * kPitchEnv
	aNoiseEnv = transeg:a(1, iNoiseDec, 0, 0)

	; Produce tonal component
	aTonePhs1 = phasor:a(kFreq1) + (aTone1 * iToneColour) + iPhsShift
	aTonePhs2 = phasor:a(kFreq2) + (aTone2 * iToneColour) + iPhsShift
	aTone1 = table:a(aTonePhs1, iSine, 1, 0, 1)
	aTone2 = table:a(aTonePhs2, iSine, 1, 0, 1)
	aTone = ntrpol:a(aTone1, aTone2, iToneMix)
	aTone *= aToneEnv

	; Produce the noise
	aNoise = butterbp(noise(aNoiseEnv, 0), iNoiseFreq, \
		(iNoiseFreq * iNoiseWidth))
	
	; Distort the signal
	aDist = atonex(clip((ntrpol:a(aTone, aNoise, iSrcMix) * iDist), \
		iDistType, .9, .9), (iTonePitch1 / 2), 2)
	aDist *= iDistComp ; compensate for volume changes

	; Output the audio
	aOut = aDist
	xout(aOut)
endop
