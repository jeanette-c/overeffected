/*
m_pstn_phone - Get a telephone sound-alike effect

DESCRIPTION
This is a telephone sound-alike effect. Almost no physical modelling is
involved.

SYNTAX
aout m_pstn_phone aInput, kBandwidth, kNoise, iHollow

INITIALIZATION
iHollow - Generate a more hollow sound (bandreject filter), between 0 and 1

PERFORMANCE
aout - The process audio signal
aInput - Audio input to be processed
kBandwidth - Bandwidth of the telephone and line, between 0 and 1
kNoise - Amount and quality of noise, between 0 and 1

CREDITS
Author Jeanette C.
*/

opcode m_pstn_phone, a, akki
	aInput, kBandwidth, kNoise, iHollow xin

	; Setup and initialisation
	; Add minimal noise to the input, so we have a bit of constant noise on
	; the line
	aInput += pinker() * .001

	; Limit input parameters
	kBandwidth = limit:k(kBandwidth, 0, 1)
	kNoise = limit:k(kNoise, 0, 1)
	iHollow = limit:i(iHollow, 0, 1)
	
	; Adjust the output volume - this is an empirical adjustment
	iOutAmp = bpf:i(iHollow, 0, .56, .1, .62272, .2, .702632, .3, .803544, \
		.4, .93825872, .5, 1.1198208, .6, 1.391580904, .7, 1.833240528, \
		.8, 2.6890752, .9, 4.78142056, 1, 10.9375)

	; Calculate low- and highcut
	kLowcut = linlin:k(kBandwidth, 950, 600)
	kHighcut = linlin:k(kBandwidth, 1150, 1000)

	; Distort the input, based on the noise value
	kDistFac = linlin:k(kNoise, 1, 2)
	aDist = clip((aInput * kDistFac), 0, .8, .8)

	; Create noise
	kHissVolume = linlin:k(kNoise, .06, .02)
	kHissCut = 6000 - (kNoise * 5000)
	aNoise = fractalnoise(kHissVolume, 1)
	aHiss = butterhp(aNoise, kHissCut)

	; Now duck the noise by the audio input
	kHissRelease = linlin:k(kNoise, .06, .01)
	kLoknee = linlin:k(kNoise, -24, -30)
	kHiknee = linlin:k(kNoise, -18, -28)
	aDuckedHiss = compress2(aHiss, aDist, -90, kLoknee, kHiknee, 20, .001, \
		kHissRelease, .05)

	; Decimate (S&H) the original sound
	kDecimateRate = linlin:k(kBandwidth, 8000, 16000)
	aHoldGate = mpulse(1, 1/kDecimateRate)
	aDecimate = samphold:a(aDist, aHoldGate)

	; Bit crush the signal by signal quantisation
	kCrush = (16 - (8 - 4 * kBandwidth))
	kquant = 1/(2^(round(kCrush)))
	aCrush = aDecimate + (round(aDecimate/kquant) * kquant - aDecimate)

	; Process the sound through the filtersd
	aLowpass = zdf_2pole((aCrush*.6 + aDuckedHiss), kHighcut, 2, 0)

	; Now apply the EQ to "hollow out" the sound
	iHollowLevel = 1 - iHollow
	aHollow = pareq(aLowpass, 750, iHollowLevel, .1)
	aHighpass = zdf_2pole(aHollow, kLowcut, 2, 1)

	; Output the audio
	aPhone = aHighpass * iOutAmp
	xout(aPhone)
endop
