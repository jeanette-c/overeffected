/*
m_vin_hum - A sound-alike emulation of low frequency humming

DESCRIPTION
m_vin_hum just gives you low 50-60Hz humming. Useful to create the sound of
old analogue gear.

SYNTAX
aOut m_vin_hum iPitch, iLowDamp, iHighDamp, iType, iAge

INITIALIZATION
iPitch - Pitch of the hum, between 50 and 60Hz
iLowDamp - Low frequency damping - i.e. a highpass filter - in the range of
	0 to 1
iHighDamp - High frequency damping of the hum, in the range of 0 to 1
iType - The type of humming, this will give you slightly different sounds.
	0 = buzz based
	1 = sawtooth based
	2 = mpulse based
	3 = sine based
iAge - Age related degradation, in the range of 0 to 1

PERFORMANCE

CREDITS
Author: Jeanette C.
*/

opcode m_vin_hum, a, iiiii
	iHumPitch, iHumLow, iHumHigh, iHumType, iAge xin

	; Initialisation and setup
	iAge = limit:i(iAge, 0, 1)
	iRandHigh = linlin:i(iAge, 1, 1.01)
	iRand = random:i(1, iRandHigh)
	iHumPitch = limit:i(iHumPitch, 50, 60) * iRand
	iHumLow = limit:i(iHumLow, 0, 1)
	iHumHigh = limit:i(iHumHigh, 0, 1)
	iHumType = limit:i(round:i(iHumType), 0, 3)

	; Create some drift
	iLowDrift = linlin:i(iAge, 1, .99)
	iHighDrift = linlin:i(iAge, 1, 1.01)
	iLowRate = linlin:i(iAge, .005, .02)
	iHighRate = linlin:i(iAge, .03, 1)
	kDrifter = rspline:k(iLowDrift, iHighDrift, iLowRate, iHighRate)

	; Apply drift to pitch
	kPitch = iHumPitch * kDrifter

	; Create the humming
	iHumHpf = linlin:i(iHumLow, 50, 800)
	iHumLpf = linlin:i(iHumHigh, 70, 300)
	aHum init 0

	if (iHumType == 0) then
		; Create a sine wave for the buzz opcode
		iSine = ftgenonce(0, 0, 32768, 10, 1)
		iNumPartials = linlin:i(iHumHigh, 64, 128)
		aBuzz = buzz(1, kPitch, iNumPartials, iSine)
		aHum = butterlp(butterhp((aBuzz * 23), iHumHpf), iHumLpf)
	elseif (iHumType == 1) then ; sawtooth based
		aSaw = vco2(1, kPitch, 0)
		aHum = butterlp(butterhp(aSaw, iHumHpf), iHumLpf)
	elseif (iHumType == 2) then ; mpulse
		iHumHpf = linlin:i(iHumLow, 50, 2000)
		aPulse = mpulse(87, (1 / kPitch))
		aHum = butterlp(butterhp(aPulse, iHumHpf), iHumLpf)
	elseif (iHumType == 3) then ; sine
		aSine = oscil:a(1, kPitch, -1)
		iClipVol = linlin:i(iHumHigh, .9, .3)
		iHighLow = linlin:i(iHumHigh, 400, 1000)
		iSineLow = linlin:i(iHumLow, 45, iHighLow)
		aClip = clip(aSine, 0, iClipVol, iClipVol) / iClipVol
		aHum = butterhp(aClip, iSineLow) * 1.15
	endif

	; Output the audio
	xout(aHum)
endop
