/*
m_drum_tom - A simple virtual analogue tom

DESCRIPTION
This UDO provides a virtual analogue tom or conga. It offers many parameters,
but with these you can go from disco tom to 606, 808 or 909 flavour, as well
as other typical sounds. The example shows good basic settings for these
classics.

SYNTAX
aTom m_drum_tom iToneDecay, iToneDamp, iPitch1, iPitchFactor, iToneColour, \
	iToneMix, iPitchMod, iPitchModDecay, iCrossMod

INITIALIZATION
iToneDecay - Decay of the amplitude envelope of the tonal part in seconds.
	This is internally limited to 0.05 to 1 second
iToneDamp - Damping factor of the tom, this will change the decay behaviour.
	In the range of 0 to 1
iPitch1 - Pitch of the lower tone, in the range of 60 to 330Hz
iPitchFactor - The pitch factor for the second tone, this gives the ratio
	between the two tones. This is in the range of 1 to 2, i.e. same frequency
	to 1 octave above the lower tone
iToneColour - The colour of the tones, from pure sine to something like a saw
	or square, actually achieved by FM. This is in the range of 0 to 1
iToneMix - The mix between the lower and higher tone, between 0 and 1, where:
	0 = only tone 1
	1 = only tone 2
	0.5 = both tones at the same level
iPitchMod - Amount of pitch modulation, this is a ratio and is in the range of
	1 to 3, i.e. no modulation to 1 and 1/2 octave modulation range
iPitchModDecay - The decay of the pitch modulation envelope. This is in the
	range of 0.01 to the length of the amplitude decay
iCrossMod - FM strength from tone 2 to tone 1, between 0 and 1

PERFORMANCE

CREDITS
Author: Jeanette C.
*/

opcode m_drum_tom, a, iiiiiiiiii
	iToneDec, iToneDamp, iPitch1, iPitchFac, iToneColour, iToneMix, iPitchMod, \
	iPitchDec, iCrossMod, iNoiseMix xin

	; Setup and initialisation
	iToneDec = limit:i(iToneDec, .05, 1)
	iToneDamp = limit:i(iToneDamp, 0, 1)
	iToneDecType = linlin:i(iToneDamp, -1, -12)
	iPitch1 = limit:i(iPitch1, 60, 330)
	iPitchFac = limit:i(iPitchFac, 1, 2)
	iToneColour = limit:i(iToneColour, 0, 1)
	iToneMix = limit:i(iToneMix, 0, 1)
	iToneFM = linlin:i(iToneColour, 0, .2)
	iPitchMod = limit:i(iPitchMod, 1, 3)
	iPitchDec = limit:i(iPitchDec, .01, iToneDec)
	iPitchDecType = linlin:i(iPitchMod, -1, -2, 1, 3)
	iCrossMod = limit:i(iCrossMod, 0, 1)
	iNoiseMix = limit:i(iNoiseMix, 0, 1)
	iRealNoiseMix = linlin:i(iNoiseMix, 0, .1)

	; Check that the instrument duration is long enough to play the sound
	if (p3 < iToneDec) then
		xtratim(iToneDec - p3)
	endif

	; Initialise the internal audio signals
	aOut init 0 ; Overall audio output
	aTone1 init 0 ; Lower tone
	aTone2 init 0 ; Higher tone
	aTone init 0 ; Mix of both tones
	aPhasor1 init 0 ; Phasor to read lower tone table
	aPhasor2 init 0 ; Phasor to read higher tone table
	aNoise init 0 ; noise component

	; Create the envelopes
	aToneAmpEnv = transeg:a(1, iToneDec, iToneDecType, 0)
	aPitchEnv1 = transeg:a((iPitch1 * iPitchMod), iPitchDec, iPitchDecType, \
		iPitch1)
	aPitchEnv2 = aPitchEnv1 * iPitchFac

	; Create the phasors with tone colour modulation, use 1/4 PI offset
	; for strong transient
	aPhasor1 = phasor:a(aPitchEnv1) + (aTone1 * iToneFM) \
		+ (aTone2 * iCrossMod) + .25
	aPhasor2 = phasor:a(aPitchEnv2) + (aTone2 * iToneFM) + .25

	; Create and mix the tones, use the lowpass filter to tame the transient
	aTone1 = butterlp(table:a(aPhasor1, -1, 1, 0, 1), iPitch1 * 18)
	aTone2 = butterlp(table:a(aPhasor2, -1, 1, 0, 1), \
		(iPitch1 * iPitchFac * 18))
	aTone = ntrpol:a(aTone1, aTone2, iToneMix) * aToneAmpEnv

	; Create the noise
	aNoiseEnv = transeg:a(0, .01, -8, 1, (iToneDec - .01), 0, 0)
	aNoise = butterhp(butterlp(noise(aNoiseEnv, 0), iPitch1*.75), iPitch1*3)
	aNoise *= 100 ; because it's very quiet
	aOut = ntrpol:a(aTone, aNoise, iRealNoiseMix) * .5

	; Output the audio
	xout(aOut)
endop
