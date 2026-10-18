/*
m_drum_hihat - A simple virtual analogue hihat

DESCRIPTION
This is a simple, yet very flexible, virtual analogue hihat. To achieve this
the opcode has quite a few parameters. The code example should give you an
idea of good starting points for classic sounds.

SYNTAX
aHihat m_drum_hihat iAmpDecay[, iTone, iPitch, iHeft, iBright, \
	iDistortionAmount]

INITIALIZATION
iAmpDecay - Amplitude decay of the hihat in seconds. This is internally limited
	to the range of 0.01 to 1 second
iTone (optional) - timbre control of the hihat, where:
	0 = TR-808 (reliable)
	1 = TR-808 (doubtful)
	2 = TR-606
	(default: 0 i.e. good 808)
iPitch (optional) - Pitch of the hihat, between 0 and 1, where 0.5 is the
	default pitch or tone of the hihat. If this is less than zero, the default
	pitch will be chosen
	(default: -1)
iHeft (optional) - Heft or bottom end of the sound, this influences one
	internal highpass filter. This is between 0 and 1, the default value is at
	0.5. If this value is less than zero, it will be set to 0.5
	(default: -1)
iBright (optional) - Extra brightness, between 0 and 1. The default value
	 is at 0.5. If this value is less than zero, the default value will be set
	 (default: -1)
iDistortionAmount (optional) - distortion or brightness of the hihat, between
	0 and 1, where 1 is the brightest or most distorted
	(default: 1)

PERFORMANCE
aHihat - Audio output of the hihat

CREDITS
Author: Jeanette C.
*/

opcode m_drum_hihat, a, iojjjp
	iAmpDec, iTimbre, iTone, iHeft, iBright, iDistortion xin

	; Initialisation and setup
	iAmpDec = limit:i(iAmpDec, .01, 1)
	iTimbre = limit:i(iTimbre, 0, 2)

	; Set the tone/pitch factor
	if (iTone <0) then
		iTone = 1
	else
		iTone = bpf:i(limit:i(iTone, 0, 1), 0, .5, .5, 1, 1, 2)
	endif

	if (iBright <0) then
		iBright = 1
	else
		iBright = bpf:i(limit:i(iBright, 0, 1), 0, .5, .5, 1, 1, 2)
	endif

	; Set up the frequencies and amplitude for the oscillators
	iFreq1 = bpf:i(iTimbre, 0, 204, 1, 205, 2, 245) * iTone
	iFreq2 = bpf:i(iTimbre, 0, 298, 1, 254, 2, 306) * iTone
	iFreq3 = bpf:i(iTimbre, 0, 366, 1, 269, 2, 365) * iTone
	iFreq4 = bpf:i(iTimbre, 0, 514, 1, 304, 2, 415) * iTone
	iFreq5 = bpf:i(iTimbre, 0, 540, 1, 359, 2, 437) * iTone
	iFreq6 = bpf:i(iTimbre, 0, 800, 1, 422, 2, 619) * iTone
	iOscAmp = bpf:i(limit:i(iDistortion, 0, 1), 0, .3, .5, 1, 1, 10)
	
	; Filter frequenciies
	iBpFreq1 init 2100 * iBright
	iBpFreq2 init 3440 * iBright
	if (iHeft <0) then
		iHpFreq = 5000
	else
		iHpFreq = bpf:i(limit:i(iHeft, 0, 1), 0, 1000, .5, 5000, 1, 9000)
	endif

	; Create the envelopes
	aAmpEnv = transeg(1, iAmpDec, 0, 0)

	; Create the oscillators
	aOsc = vco2(iOscAmp, iFreq1, 10) + vco2(iOscAmp, iFreq2, 10) \
		+ vco2(iOscAmp, iFreq3, 10) + vco2(iOscAmp, iFreq4, 10) \
		+ vco2(iOscAmp, iFreq5, 10)  + vco2(iOscAmp, iFreq6, 10)

	; Apply the bandpass and highpass filters
	aBandpass = zdf_2pole(aOsc, iBpFreq1, 3, 2) \
		+ zdf_2pole(aOsc, iBpFreq2, 3, 2)
	aHipass = zdf_2pole(aBandpass, iHpFreq, 4, 1)

	; Clip the signal
	aDist = atonex(clip(aHipass, 2, .85, .85), 4000, 3)
	
	; Output the audio
	aOut = aDist * aAmpEnv
	xout(aOut)
endop
