/*
m_vin_noise - Produce different kinds of constant noise artefacts

DESCRIPTION
This opcode produces different types of constant noise artefacts. Depending
on the noise type, there may be changes, but the noise will be continuous.

SYNTAX
aOut m_vin_noise iType, kIntensity, kLowDamp, kHighDamp[, kHfVol, kHfPitch, \
	iSubType]

INITIALIZATION
iType - Basic type of noise:
	0 = fractalnoise: classic white, pink and brown noise, (subtypes 0, 1 and
		2 respectively). Intensity controls the volume
	1 = betarand: betarand, no subtypes. Intensity controls the graininess.
	2 = dust: with less intensity this becomes grainy and then turns into clicks
	3 = randh: digital noise with samplerate reduction
	4 = gendy: unstable analogue/digital noise, quieter and more high pitched
	5 = spline: analogue/digital like noise, can sound like samplerate
		degradation
iSubType (optional) - Subtype of noise. This only has an effect on a few noise
	types:
	fractalnoise: 0=white, 1=pink and 2=brown noise
	Gendy: 0-3 for kAmpDist parameter of gendy from 3-6)
	(default: 0)

PERFORMANCE
aOut - Noise audio otput
kIntensity - Noise intensity, this does not effect every noise type. This
	is in the range of 0 to 1.
	fractalnoise: noise volume, from silence to full
	betarand: graininess, from really crackly to steady noise
	dust: set the dust rate and control the HF samplerate
	randh: samplerate decimation
	gendy: more slow random fluctuations with less intensity
kLowDamp - Low frequency damping, in the range of 0 to 1. This can be done
	by a highpass filter, but may also effect the noise creation itself.
kHighDamp - High frequency damping, in the range of 0 to 1. This can be done
	with a lowpass filter, but may also effect the noise creation itself.
kHfPitch (optional) - Pitch of a high frequency peak, i.e. beeping. This is
	in the range of 0 to 1.
	(default: 0)
kHfVol (optional) - Volume of the high frequency interference, in the range of
	0 to 1
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_vin_noise, a, ikkkOOo
	iType, kIntense, kLowDamp, kHighDamp, kHfPitch, kHfVol, iSubType xin

	; Initialisation and setup
	aOut init 0 ; the audio output
	iType = limit:i(round:i(iType), 0, 5)
	kIntense = limit:k(kIntense, 0, 1)
	kLowDamp = limit:k(kLowDamp, 0, 1)
	kHighDamp = limit:k(kHighDamp, 0,1)
	kHfPitch = limit:k(kHfPitch, 0, 1)
	kHfVol = limit:k(kHfVol, 0, 1)
	; The sub type will be protected locally, depending on the main type)

	; Now generate the noise
	if (iType == 0) then ; fractalnoise
		; Limit the sub type and compensate for volume changes
		iSubType = limit:i(round:i(iSubType), 0, 2)
		iNoiseAmp = bpf:i(iSubType, 0, .6, 1, 2/7, 2, .0543)

		; Set up the filter frequencies
		kHpf = linlin:k(expcurve(kLowDamp, 9), 10, 8000)
		kLpf = linlin:k(logcurve(kHighDamp, 6), (sr / 2.02), (sr / 64))

		; Produce noise source
		aNoise = fractalnoise((iNoiseAmp * kIntense), iSubType)

		; Produce the high frequency peak with a sawtooth wave
		kHfFreq = linlin:k(expcurve(kHfPitch, 3.5), 1000, 12000)
		kHfAmp = linlin:k(kHfVol, 0, .25)
		aHf = vco2(1, kHfFreq, 0)

		; Mix and filter the noise
		aNoiseMix = ntrpol:a(aNoise, aHf, kHfAmp)
		aFiltNoise = butterlp(butterhp(aNoiseMix, kHpf), kLpf)
		aOut = aFiltNoise
	elseif (iType == 1) then ; betarand
		kHpf = linlin:k(expcurve(kLowDamp, 9), 10, 8000)
		kLpf = linlin:k(logcurve(kHighDamp, 6), (sr / 2.02), (sr / 64))

		; Set up the high frequency peak
		kHfFreq = linlin:k(expcurve(kHfPitch, 3.5), 1000, 12000)
		kHfAmp = linlin:k(kHfVol, 0, .45)
		kHf = oscili:k(kHfAmp, kHfFreq, -1) + kHfAmp ; 0-(2 * kHfAmp range)

		; Set up and create the noise
		kAlpha = 1 - kHf
		kBeta = linlin:k(expcurve(kIntense, 8), .001, 1)
		aNoise = betarand:a(1, kAlpha, kBeta)

		; Filter the noise
		aFiltNoise = butterlp(butterhp(aNoise, kHpf), kLpf)
		aOut = aFiltNoise
	elseif (iType == 2) then ; dust
		; Set up the intensity related parameters
		kNoiseVol = bpf:k(kIntense, 0, .3, .25, .75, .5, 1, 1, 1)
		kDensity = linlin:k(expcurve(kIntense, 9), 50, (sr / 2))

		; Filtering
		kHpf = linlin:k(expcurve(kLowDamp, 9), 10, 8000)
		kLpf = linlin:k(logcurve(kHighDamp, 6), (sr / 2.02), (sr / 64))

		; Set up HF related parameters
		kHfFreq = linlin:k(expcurve(kHfPitch, 3.5), 1000, 12000)
		kHfSr = sr / linlin:k(kIntense, 10000, 12000) ; resampling/decimation freq
		kHfAtt = linlin:k(expcurve(kIntense, 9), .01, .0006)
		kHfDec = linlin:k(expcurve(kIntense, 9), .08, .0001)
		kHfMix = linlin:k(kHfVol, 0, .5)

		; Produce noise and HF tone
		aDust = dust2:a(1, kDensity)
		aHfEnv = lagud:a(aDust, kHfAtt, kHfDec)
		aHf = fold(oscil:a(aHfEnv, kHfFreq, -1), kHfSr)
		; Mix and filter the noise and HF content
		aMix = ntrpol:a(aDust, aHf, kHfMix)
		aOut = butterhp(butterlp(aMix, kLpf), kHpf)
	elseif (iType == 3) then ; randh
		; Set noise parameters
		kNoiseFreq = linlin:k(expcurve(kIntense, 5), 400, 12800)
		kHpf = linlin:k(expcurve(kLowDamp, 9), 10, 8000)
		kLpf = linlin:k(logcurve(kHighDamp, 6), (sr / 2.02), (sr / 64))
		kHfFreq = linlin:k(kHfPitch, 1000, 5000)
		kHfDecimate = linlin:k(expcurve(kIntense, 4), 16, 1)
		kHfMix = linlin:k(kHfVol, 0, .05)

		; Create the noise and HF content
		aNoise = randh:a(.55, kNoiseFreq)
		aHf = fold(vco2(1, kHfFreq, 0), kHfDecimate)

		; Mix noise and HF content and filter the output
		aMix = ntrpol:a(aNoise, aHf, kHfMix)
		aOut = butterhp(butterlp(aMix, kLpf), kHpf)
	elseif (iType == 4) then ; gendy
		; First check the subtype
		iSubType = limit:i(round:i(iSubType), 0, 3)
		kMinFreq = linlin:k(kIntense, 1000, 2000)
		iMaxFreq = 6000
		kHpf = linlin:k(expcurve(kLowDamp, 9), 10, 8000)
		kLpf = linlin:k(expcurve(kHighDamp, 5), (sr / 32), (sr / 2.02))
		kAmpComp = bpf:k(kIntense, 0, .22, .1, .206, .2, .175, .3, .208, \
			.4, .136, .5, .139, .6, .126, .7, .104, .8, .087, .9, .054, 1, .0049)
		kHfFreq = linlin:k(kHfPitch, 1000, 4000)
		kHfAmp = linlin:k(kHfVol, 0, .45)
		if (kHfAmp == 0) then
			kHfDc = 0
		else
			kHfDc = .1 + kHfAmp
		endif

		; Symbolically set other fixed gendy parameters
		iAmp = bpf:i(iSubType, 0, .813, 1, .515, 2, .66, 3, 1.582)
		iAmpDist = iSubType + 3
		iDurDist init 0
		iDurPar init 0
		iAmpScale init 1
		iDurScale init 1

		; Create high frequency content
		kAmpPar = oscil:k(kHfAmp, kHfFreq, -1) + kHfDc

		; Now create the noise
		aNoise = gendy:a(iAmp, iAmpDist, iDurDist, kAmpPar, iDurPar, kMinFreq, \
			iMaxFreq, iAmpScale, iDurScale)
		; Volume compensate and lowpass filter
		aOut = butterhp(butterlp((aNoise * kAmpComp), kLpf), kHpf)
	elseif (iType == 5) then ; spline
		JBS
	endif

	; Output the audio
	xout(aOut)
endop
