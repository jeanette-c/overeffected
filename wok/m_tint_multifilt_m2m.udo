/*
m_tint_multifilt_m2m - A multi model  state variable filter (mono to mono)

DESCRIPTION
m_tint_multifilt_m2m is a mono input, mono output multi model state variable
filter. This means, it can be  morphed from lowpass, to bandpass, to highpass
to notch filter.

SYNTAX
aOut m_tint_multifilt_m2m aIn, kCutoff, kQ, kType[, iModel, kSmoothness]

INITIALIZATION
iModel (optional) - Filter model to be used, one of:
	0 = ZDF 2 pole (12dB/oct) filter
	1 = svfilter a resonant second order filter
	2 = Steiner-Parker filter
	3 = Non-linear state variable filter
	4 = Analogue state variable filter emulation
	5 = Sallen-Key filter
	6 = Korg K35 filter
	(default: 0 - ZDF 2 pole)

PERFORMANCE
aOut - The filtered audio output
aIn - The audio input
kCutoff - The filter's cutoff frequency in Hertz (internally limited to the
	range of 20Hz to sr/2, the Nyquist frequency)
kQ - Q or resonance value of the filter, in the range of 0 to 1
kType - Type of the filter. this will determine which output you get. This
	can be morphed seamlessly and will be wrapped around internally
	0 = Lowpass filter
	1 = Bandpass filter
	2 = Highpass filter
	3 = Notch or bandreject filter
kSmoothness (optional) - Smoothness, 0 completely smooth, 1 will step from
	type to type without intermediate blending
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_tint_multifilt_m2m, a, akkkoO
	aIn, kFreq, kQ, kType, iModel, kSmoothness xin

	; Initialisation and setup
	aOut init 0
	aLp init 0 ; lowpass signal
	aHp init 0 ; highpass signal
	aBp init 0 ; bandpass signal
	aBr init 0 ; bandreject signal

	; Limit parameters
	kFreq = limit:k(kFreq, 20, (sr / 2.02))
	kQ = limit:k(kQ, 0, 1)
	iModel = limit:i(round:i(iModel), 0, 6)
	kSmoothness = limit:k(kSmoothness, 0, 1)

	; Prepare the morph function with vectors, successin is: lp, bp, hp, br
	iMorphFn = ftgenonce(0, 0, -20, 2, \
		1, 0, 0, 0, \
		0, 1, 0, 0, \
		0, 0, 1, 0, \
		0, 0, 0, 1, \
		1, 0, 0, 0)
	
	; Prepare the type morphing with smoothness
	if (kSmoothness == 0) then ; no smoothing
		kSmoothIndex = kType
	else ; apply stepping/smoothing
		kSmoothIndex = kType + (round:k(kType/kSmoothness) * kSmoothness - kType)
	endif
	kRealIndex = limit:k(wrap:k(kSmoothIndex, 0, 4), 0, 3.999)

	; Get the filter mix amps
	kLp init 0
	kBp init 0
	kHp init 0
	kBr init 0
	vtablek(kRealIndex, iMorphFn, 1, 0, kLp, kBp, kHp, kBr)

	; do the filtering, switch the model
	if (iModel == 0) then ; zdf_2pole
		kRealQ = linlin:k(kQ, .5, 22)
		kScale = linlin:k(logcurve(sqrt:k(kQ), 512), 1.2, 0.15)
		kHScale = linlin:k(logcurve(kQ, 48), .46, 1.05)
		kRScale = linlin:k(logcurve(kQ, 5), .9, 5.1)
		aLp, aBp, aHp zdf_2pole_mode (aIn * kScale), kFreq, kRealQ
		aBp *= 1.3
		aHp *= kHScale
		aBr = (aLp + aHp) * kRScale
		aOut = aLp * kLp + aBp * kBp + aHp * kHp + aBr * kBr
	elseif (iModel == 1) then ; svfilter
		kRealQ = linlin:k(kQ, 1, 20)
		kScale = linlin:k(logcurve(kQ, 3), 0.95, 3.1)
		kHScale = linlin:k(logcurve(kQ, 16), .54, 1)
		kRScale = linlin:k(kQ, 1.1, 5.2)
		aLp, aHp, aBp svfilter (aIn * kScale), kFreq, kRealQ, 1
		aHp *= kHScale
		aBr = (aLp + aHp) * kRScale
		aOut = aLp * kLp + aBp * kBp + aHp * kHp + aBr * kBr
	elseif (iModel == 2) then ; spf - Steiner-Parker
		; This filter needs its own morph function
		iSpfMorph = ftgenonce(0, 0, -15, 2, \
			1, 0, 0, \
			0, 1, 0, \
			0, 0, 1, \
			.9, 0, .9, \
			1, 0, 0)
		vtablek(kRealIndex, iSpfMorph, 1, 0, kLp, kBp, kHp)
		kRealQ = linlin:k(kQ, 2, .01)
		kLScale = linlin:k(expcurve(kQ, 8), 1.2, .105)
		kBScale = linlin:k(expcurve(kQ, 32768), .81, 11.1)
		kHScale = linlin:k(expcurve(kQ, 64), .56, .11)
		aOut spf (aIn * kLp * kLScale), (aIn * kHp * kHScale), (aIn * kBp * kBScale), kFreq, kRealQ
	elseif (iModel == 3) then ; svn
		kRealQ = linlin:k(kQ, .5, 40)
		kLScale = linlin:k(logcurve(sqrt(kQ), 262000), 1.2, .123)
		kBScale = linlin:k(logcurve(sqrt(kQ), 132000), 1.5, .123)
		kHScale = linlin:k(logcurve(kQ, 8192), .56, .127)
		kRScale = linlin:k(kQ, .64, .86)
		aHp, aLp, aBp, aBr svn aIn, kFreq, kRealQ, 0
		aOut = (aLp * kLp * kLScale) + (aBp * kBp * kBScale) + \
			(aHp * kHp * kHScale) + (aBr * kBr * kRScale)
	elseif (iModel == 4) then ; statevar
		kRealQ = linlin:k(kQ, .5, 2)
		kLScale = linlin:k(logcurve(kQ, 64), 1.14, .43)
		kBScale = linlin:k(logcurve(kQ, 2048), 1.34, .63)
		kHScale = linlin:k(logcurve(kQ, 32), .57, .525)
		kRScale = linlin:k(logcurve(kQ, 8), .75, .9)
		aHp, aLp, aBp, aBr statevar aIn, kFreq, kRealQ
		aOut = (aLp * kLp * kLScale) + (aBp * kBp * kBScale) \
			+ (aHp * kHp * kHScale) + (aBr * kBr * kRScale)
	elseif (iModel == 5) then ; skf - Sallen-Key filter
		kRealQ = linlin:k(kQ, 1, 2.98)
		kScale = linlin:k(expcurve(kQ, 10), 1.2, .097)
		kHScale = linlin:k(expcurve(kQ, 64), .55, .1)
		kBScale = linlin:k(logcurve(sqrt(kQ), 1), 8.1, .029)
		kRScale = linlin:k(expcurve(kQ, 65536), .95, 8)
		aLp = skf((aIn * kScale), kFreq, kRealQ, 0)
		aHp = skf((aIn * kHScale), kFreq, kRealQ, 1)
		aBr = (aLp + aHp) * kRScale
		aBp = skf((aHp * kBScale), kFreq, kRealQ)
		aOut = aLp * kLp + aBp * kBp + aHp * kHp + aBr * kBr
	else ; Korg K35 filters
		kRealQ = linlin:k(kQ, 1, 10)
		kLScale = linlin:k(expcurve(kQ, 4), 1.2, .0265)
		kHScale = linlin:k(expcurve(kQ, 64), .59, .019)
		kBScale = linlin:k(logcurve(kQ, 2), 3.2, .00024)
		aLp = K35_lpf((aIn * kLScale), kFreq, kRealQ)
		aHp = K35_hpf((aIn * kHScale), kFreq, kRealQ)
		aBr = (aLp + aHp)
		aBp = K35_lpf((aHp * kBScale), kFreq, kRealQ)
		aOut = aLp * kLp + aBp * kBp + aHp * kHp + aBr * kBr
	endif

	; Output the filtered audio
	xout(dcblock(aOut))
endop
