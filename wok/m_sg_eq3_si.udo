/*
m_sg_eq3_si - A simple 3-band EQ (mono) - the i-rate version

DESCRIPTION
This EQ has a low shelf, high shelf, one peak filter and optional low and
high cut filters.

SYNTAX
aOut m_sg_eq3_si aIn, iFreq1, iBW1, iLevel1, iFreq2, iBW2, iLevel2, iFreq3, \
	iBW3, iLevel3[, iLowCut, iHighCut]

INITIALIZATION
iFreq1 - Frequency of the low shelf filter
iBW1 - Slope of the low shelf filter, treated like bandwidth. lInternally
	limited to the range of 0.5 to 8, where 0.125 is very shallow and 8 is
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
	internally limited to the range of 0.5 to 8, where 0.125 is very shallow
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
aOut - The EQ'ed audio output signal
aIn - The audio input signal

CREDITS
Author: Jeanette C.
*/

opcode m_sg_eq3_si, aa, aaiiiiiiiiijj
	aInL, aInR, iFreq1, iBW1, iLvl1, iFreq2, iBW2, iLvl2, iFreq3, iBW3, iLvl3, \
	iHpf, iLpf xin

	; Setup and initialisation
	iFreq1 = limit:i(iFreq1, 20, sr/2)
	iFreq2 = limit:i(iFreq2, 20, sr/2)
	iFreq3 = limit:i(iFreq3, 20, sr/2)
	iLvl1 = limit:i(iLvl1, -70, 20)
	iLvl2 = limit:i(iLvl2, -70, 20)
	iLvl3 = limit:i(iLvl3, -70, 20)
	iBW1 = limit:i(iBW1, .125, 8)
	iBW2 = limit:i(iBW2, .125, 8)
	iBW3 = limit:i(iBW3, .125, 8)

	if (iLpf <0) then
		iHighCut init sr / 2
	else
		iHighCut = limit:i(iLpf, 20, sr/2)
	endif

	if (iHpf <0) then
		iLowCut init 20
	else
		iLowCut = limit:i(iHpf, 20, sr/2)
	endif

	; Calculate parameters as required by rbjeq
	iSlope1 init 1 / iBW1
	iQ2 init 1 / iBW2
	iSlope3 init 1 / iBW3
	iLevel1 init 10^(iLvl1 / 20)
	iLevel2 init 10^(iLvl2 / 20)
	iLevel3 init 10^(iLvl3 / 20)

	; Denormalise the input and initialise the output
	denorm(aInL, aInR)
	aOutL init 0
	aOutR init 0

	; Process the input
	aLowShelfL = rbjeq(aInL, iFreq1, iLevel1, 1, iSlope1, 10)
	aLowShelfR = rbjeq(aInR, iFreq1, iLevel1, 1, iSlope1, 10)
	aPeakL = rbjeq(aLowShelfL, iFreq2, iLevel2, iQ2, 1, 8)
	aPeakR = rbjeq(aLowShelfR, iFreq2, iLevel2, iQ2, 1, 8)
	aHighShelfL = rbjeq(aPeakL, iFreq3, iLevel3, 1, iSlope3, 12)
	aHighShelfR = rbjeq(aPeakR, iFreq3, iLevel3, 1, iSlope3, 12)
	aOutL = butterhp(butterlp(aHighShelfL, iHighCut), iLowCut)
	aOutR = butterhp(butterlp(aHighShelfR, iHighCut), iLowCut)
	
	; Output the audio
	xout(aOutL, aOutR)
endop
