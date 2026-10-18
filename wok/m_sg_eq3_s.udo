/*
m_sg_eq3_s - A simple 3-band EQ (stereo), the k-rate version

DESCRIPTION
This EQ has a low shelf, high shelf, one peak filter and optional low and
high cut filters.

SYNTAX
aOutL, aOutR m_sg_eq3_s aInL, aInR, kFreq1, kBW1, kLevel1, kFreq2, kBW2, \
	kLevel2, kFreq3, kBW3, kLevel3[, kLowCut, kHighCut]

INITIALIZATION
iFreq1 - Frequency of the low shelf filter
iBW1 - Slope of the low shelf filter, treated like bandwidth. lInternally
	limited to the range of 0.125 to 8, where 0.125 is very shallow and 8 is
	very steep (resonant)
iLevel1 - Boost or cut of the low shelf in dB, where 0 means no change. This
	is internally limited to -70 to 20
iFreq2 - Frequency of the peak filter band
iBW2 - Bandwidth of the peak filter. This is internally limited from 0.125 to
	8, where 0.125 is narrow and resonant
iLevel2 - Boost or cut of the peak filter in dB, where 0 means no change. This
	is internally limited to the range of -70 to 20
iFreq3 - Frequency of the high shelf filter
iBW3 - Slope of the high shelf filter, treated like a bandwidth. This is
	internally limited to the range of 0.125 to 8, where 0.125 is very shallow
	and 8 very steep (resonant)
iLevel3 - Boost or cut of the high shelf filter in dB, where 0 means no change.
	This is internally limited to -70 to 20
iLowCut (optional) - Frequency of the lowcut, i.e. a highpass filter. It
	defaults to -1, which means a cutoff frequency of 20Hz
	(Default: -1)
iHighCut (optional) - Frequency of the high cut filter, i.e. a lowpass filter.
	This defaults to -1, which means sr/2
	(Default: -1)

PERFORMANCE
aOutL, aOutR - The EQ'ed audio output signals
aInL, aInR - The audio input signals
kFreq1 - Frequency of the low shelf filter
kBW1 - Slope of the low shelf filter, treated like bandwidth. lInternally
	limited to the range of 0.5 to 8, where 0.125 is very shallow and 8 is
	very steep (resonant)
kLevel1 - Boost or cut of the low shelf in dB, where 0 means no change. This
	is internally limited to -70 to 20
kFreq2 - Frequency of the peak filter band
kBW2 - Bandwidth of the peak filter. This is internally limited from 0.125 to
	8, where 0.125 is narrow and resonant
kLevel2 - Boost or cut of the peak filter in dB, where 0 means no change. This
	is internally limited to the range of -70 to 20
kFreq3 - Frequency of the high shelf filter
kBW3 - Slope of the high shelf filter, treated like a bandwidth. This is
	internally limited to the range of 0.5 to 8, where 0.125 is very shallow
	and 8 very steep (resonant)
kLevel3 - Boost or cut of the high shelf filter in dB, where 0 means no change.
	This is internally limited to -70 to 20
kLowCut (optional) - Frequency of the lowcut, i.e. a highpass filter. It
	defaults to -1, which means a cutoff frequency of 20Hz
	(Default: -1)
kHighCut (optional) - Frequency of the high cut filter, i.e. a lowpass filter.
	This defaults to -1, which means sr/2
	(Default: -1)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_eq3_s, aa, aakkkkkkkkkJJ
	aInL, aInR, kFreq1, kBW1, kLvl1, kFreq2, kBW2, kLvl2, kFreq3, kBW3, kLvl3, \
	kHpf, kLpf xin

	; Setup and initialisation
	kFreq1 = limit:k(kFreq1, 20, sr/2)
	kFreq2 = limit:k(kFreq2, 20, sr/2)
	kFreq3 = limit:k(kFreq3, 20, sr/2)
	kLvl1 = limit:k(kLvl1, -70, 20)
	kLvl2 = limit:k(kLvl2, -70, 20)
	kLvl3 = limit:k(kLvl3, -70, 20)
	kBW1 = limit:k(kBW1, .5, 8)
	kBW2 = limit:k(kBW2, .125, 8)
	kBW3 = limit:k(kBW3, .5, 8)

	if (kLpf <0) then
		kHighCut = sr / 2
	else
		kHighCut = limit:k(kLpf, 20, sr/2)
	endif

	if (kHpf <0) then
		kLowCut = 20
	else
		kLowCut = limit:k(kHpf, 20, sr/2)
	endif

	; Calculate parameters as required by rbjeq
	kSlope1 = 1 / kBW1
	kQ2 = 1 / kBW2
	kSlope3 = 1 / kBW3
	kLevel1 = 10^(kLvl1 / 20)
	kLevel2 = 10^(kLvl2 / 20)
	kLevel3 = 10^(kLvl3 / 20)

	; Denormalise the input and initialise the output
	denorm(aInL, aInR)
	aOutL init 0
	aOutR init 0

	; Process the input
	aLowShelfL = rbjeq(aInL, kFreq1, kLevel1, 1, kSlope1, 10)
	aLowShelfR = rbjeq(aInR, kFreq1, kLevel1, 1, kSlope1, 10)
	aPeakL = rbjeq(aLowShelfL, kFreq2, kLevel2, kQ2, 1, 8)
	aPeakR = rbjeq(aLowShelfR, kFreq2, kLevel2, kQ2, 1, 8)
	aHighShelfL = rbjeq(aPeakL, kFreq3, kLevel3, 1, kSlope3, 12)
	aHighShelfR = rbjeq(aPeakR, kFreq3, kLevel3, 1, kSlope3, 12)
	aOutL = butterhp(butterlp(aHighShelfL, kHighCut), kLowCut)
	aOutR = butterhp(butterlp(aHighShelfR, kHighCut), kLowCut)
	
	; Output the audio
	xout(aOutL, aOutR)
endop
