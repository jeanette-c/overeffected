/*
m_drum_kick - A simple virtual analogue kick drum

DESCRIPTION
This is a simple, yet very flexible, virtual analogue kick drum. To achieve
this the opcode has quite a few parameters. The code example should give you
an idea of good starting points for classic sounds.

SYNTAX
aKick m_drum_kick iAmpDecay, iPitch, iPitchMod, iPitchDecay[, iTone, \
	iTransientType, iTransientColour, iDistortionAmount, iDistortionType]

INITIALIZATION
iAmpDecay - Decay time of the amplitude/volume envelope in seconds
iPitch - Base pitch or frequency of the kick drum in Hz. this is internally
	limited to the range of 20 to 600
iPitchMod - Modulation amount of the pitch envelope, where 0 is no modulation.
	This is internally limited to being greater than 0
iPitchDecay - Decay of the pitch modulation envelope in seconds. This is
	internally limited to not be longer than the amplitude decay
iTone (optional) - Tone of the drum, where 0 is a pure sine and 1 has the
	maximum colour. Internally limited to the range of 0 to 1
	(default: 0)
iTransientType (optional) - Type of the transient, where:
	0 = none
	1 = sine click
	2 = noise click
	(default: 0)
iTransientColour (optional) - Colour of the transient. For sine (type 1) this
	is the pitch of the click and for noise (type 2), this is the centre
	frequency of a bandpass filter. This is internally limited to the range of
	100 to 3000. If this is 0 or less, the default value of 300 will be set
	(default: 0)
iDistortionAmount (optional) - Distortion amount, where 0 is no distortion
	and 1 is the maximum amount. This is internally limited to the range of 0
	to 1
	(default: 0)
iDistortionType (optional) - The type or model of distortion. Internally this
	uses the Csound clip opcode. Types are:
	0 = Bram de Jong (milder)
	1 = Sine clipping (bass heavy)
	2 = Tanh clipping (aggressive)
	(default: 0)

PERFORMANCE
aKick - Audio output of the kick drum

CREDITS
Author: Jeanette C.
*/

opcode m_drum_kick, a, iiiiooooo
	iAmpDec, iPitch, iPitchMod, iPitchDec, iTone, iTransType, iTransColour, \
	iDistortion, iDistType xin

	; Initialisation and setup
	; Limit and restrict the input parameters
	iShortest init 4/kr ; shortest decay time
	iAmpDec = max:i(iAmpDec, iShortest)
	iPitchDec = limit:i(iPitchDec, iShortest, iAmpDec)
	iPitch = limit:i(iPitch, 20, 600)
	iPitchMod = max:i(iPitchMod, 0)
	iTone = limit:i(iTone, 0, 1)
	iTransType = limit:i(round:i(iTransType), 0, 2)
	if (iTransColour <= 0) then
		iTransColour = 300
	else
		iTransColour = limit:i(iTransColour, 100, 3000)
	endif
	iDistortion = limit:i(iDistortion, 0, 1)
	iDistType = limit:i(round:i(iDistType), 0, 2)

	; Set up the internal parameters
	iSine = ftgenonce(0, 0, 32768, 10, 1) ; A sine ftable
	aPhasor init 0 ; for reading the sine table
	aOsc init 0 ; oscillator output
	aDistort init 0 ; Distortion output
	iFmAmount init linlin:i(iTone, 0, .15)
	iPreAmp = linlin:i(iDistortion, .4, 4) ; pre-gain into clipping
	aHi init 0 ; Highpassed signal (distortion output)
	aLo init 0 ; Lowpassed signal (raw output)
	aTrans init 0 ; Transient output
	aOut init 0 ; Output of the kick drum
	iPhaseOffset init 0 ; offset to the oscillator's phasor

	; Extend duration of the current event/note, if it is too short to
	; play the full sound
	if (p3 < iAmpDec) then
		xtratim (iAmpDec - p3)
	endif

	; Create the envelopes
	aPreAmpEnv = linseg:a(iPreAmp, iAmpDec, (iPreAmp / 2), (p3 - iAmpDec), \
		(iPreAmp / 2))
	aPostAmpEnv = linseg:a(.95, iAmpDec, 0, (p3 - iAmpDec), 0)
	kPitchEnv = linlin:k(expcurve(linseg:k(1, iPitchDec, 0, (p3 - iPitchDec), \
		0), ((iPitchMod * 2) + 1)), 0, iPitchMod)
	kFreq = iPitch + (iPitch * kPitchEnv)
	kHpf = max:k((kFreq / 2), 20)

	; Create the transient
	if (iTransType == 1) then ; sine
		iPhaseOffset = .25
		aTransEnv = linseg:a(.1, .001, 0, (p3 - .003), 0)
		aTrans = oscil:a(aTransEnv, iTransColour, iSine, .25)
	elseif (iTransType == 2) then ; noise
		iTransDec = linlin:i(iTransColour, .1, .03, 100, 3000)
		aTransEnv = linseg:a(.01, iTransDec, 0, (p3 - iTransDec), 0)
		aTrans = butterbp(noise(aTransEnv, 0), iTransColour, iTransColour)
	endif

	; Create the oscillator
	aPhasor = phasor:a(kFreq) + iPhaseOffset
	aOsc = table:a((aPhasor + (aOsc * iFmAmount)), iSine, 1, 0, 1)

	; Run the distortion and create a frequency split
	aDistort = clip((aOsc * aPreAmpEnv + aTrans), iDistType, .5, .9)
	aLo = tonex((aOsc + aTrans), (iPitch * 6), 4)
	aHi = atonex(aDistort, (iPitch * 3), 4)

	; Mix all components
	aOut = (aLo + aHi) * aPostAmpEnv + aTrans

	; Output the audio
	xout(aOut)
endop
