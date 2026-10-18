/*
m_sg_phasey_s - A stereo input stereo output phaser

DESCRIPTION
This is a stereo phasor with a stereo input. You can set the number of stages
and movement in the stereo panorama.

SYNTAX
aOutL, aOutR m_sg_phasey_s aInL, aInR, kCentreFreq, kRate, kDepth, \
	kFeedback[, iStages, kMix, iMode, kStereoSpread]

INITIALIZATION
iStages (optional) - Stages of the phaser, between 4 and 8. The default
	value of 0, sets 6 stages. This is internally limited
	(default: 0)
iMode (optional) - Mode of the phaser, either 1 or 2. This is internally
	limited
	(default: 1)

PERFORMANCE
aOutL, aOutR - The stereo output of the phaser
aInL, aInR - The audio inputs to the phaser
kCentreFreq - The centre frequency in Hz of the phaser. This is internally
	limited to the range of 500 to 1000
kRate - The modulation rate of the phaser in Hz. This is internally limited to
	the range of 0 to 5
kDepth - The depth of the phaser, between 0 and 1. This is internally limited
kFeedback - The feedback of the phaser between 0 and 1. This is internally
	limited
kMix (optional) - Dry/wet mix of the phaser, between 0 and 1, where:
	0 = dry signal only
	1 = wet signal only
	This is internally limited
	(default: 1)
kStereoSpread (optional) - The stereo spread of the phaser, between 0 and 1.
	This is internally limited
	(default: 1)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_phasey_s, aa, aakkkkoPpP
	aInL, aInR, kCentre, kRate, kDepth, kFeedback, iStages, kMix, iMode, \
	kStereoSpread xin

	; Initialisation and setup
	aOutL init 0 ; Left audio output
	aOutR init 0 ; Right audio output
	iQ init 6 ; Q of the phaser
	
	; Limit the input parameters
	kCentre = limit:k(kCentre, 500, 1000)
	kRate = limit:k(kRate, 0, 5)
	kDepth = limit:k(kDepth, 0, 1)
	kMix = limit:k(kMix, 0, 1)
	iMode = round:i(limit:i(iMode, 1, 2.4))
	kPhaseOffset = limit:k(kStereoSpread, 0, 1) * .5
	kFeedback = limit:k(kFeedback, 0, .95)
	
	; Create internal triangular wave for the LFO
	iTriangle = ftgenonce(0, 0, 4096, -7, -1, 2048, 1, 2048, -1)

	; Set up the volume compensation
	kVolX = kDepth
	kVolY = bpf:k(kFeedback, 0, 0, 1/6, .1, 2/6, .5, 3/6, .7, 4/6, .9, 5/6, .95, 1, 1)
	iNumParams init 1 ; Only a volume factor
	iNumPointsX init 11 ; 11 degrees of depth
	iNumPointsY init 6 ; 6 different feedback values
	; The output volume factor
	iVolTab = ftgentmp(0, 0, -1, -2, 0)
	iPosTab = ftgenonce(0, 0, -66, -2, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, \
		12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, \
		30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, \
		48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65)
	iSnapTab = ftgenonce(0, 0, -66, -2, .62759, .62671, .58750, .59666, \
		.59675, .60861, .60546, .59730, .59713, .59859, .63154, \
		.77099, .78268, .78401, .76247, .75987, .75567, .75248, .74694, \
		.75535, .79481, .81539, \
		.96767, .97066, .97634, .97897, .98401, .98317, .98104, .97484, \
		.96144, .97444, .97969, \
		1.31203, 1.31988, 1.30618, 1.28266, 1.27542, 1.29303, 1.26902, \
		1.22387, 1.21331, 1.22326, 1.22720, \
		2.43875, 2.30300, 2.18203, 2.10019, 2.01759, 2.00282, 2.26430, \
		2.22551, 2.06080, 2.47498, 2.39490, \
		4.76791, 3.77898, 3.77411, 3.73739, 3.66915, 3.48651, 3.56254, \
		3.71643, 3.43933, 3.51899, 3.47993)
	hvs2(kVolX, kVolY, iNumParams, iNumPointsX, iNumPointsY, iVolTab, iPosTab, \
		iSnapTab)
	kVolFac = tab:k(0, iVolTab, 0)

	; Check the stages
	if (iStages <= 0) then
		iOrd init 6
	else
		iOrd = round:i(limit:i(iStages, 4, 8))
	endif

	; Set separation modulation depth
	if (iMode == 1) then
		kSepDepth = kDepth
	else
		kSepDepth = kDepth * .4
	endif

	; Set LFO frequency depth
	kFreqDepth = linlin:k(kDepth, (kCentre * 1/8), (kCentre * 3/4))

	; Set up the LFOs
	kLFOPhasor = phasor:k(kRate)
	kLFO1 = table:k(kLFOPhasor, iTriangle, 1, 0, 1)
	kLFO2 = table:k((kLFOPhasor + kPhaseOffset), iTriangle, 1, 0, 1)

	; Set the frequencies for the phasers
	kFreq1 = kCentre + (kLFO1 * kFreqDepth)
	kFreq2 = kCentre + (kLFO2 * kFreqDepth)

	; Set the separation for both phasers
	kSep1 = 1.35 + (kLFO1 * kSepDepth)
	kSep2 = 1.35 + (kLFO2 * kSepDepth)

	; Process the input audio
	aPhaserL = phaser2(aInL, kFreq1, iQ, iOrd, iMode, kSep1, kFeedback)
	aPhaserR = phaser2(aInR, kFreq2, iQ, iOrd, iMode, kSep2, kFeedback)

	; Scale the phaser outputs
	aPhaserL /= kVolFac
	aPhaserR /= kVolFac

	; Mix the dry and wet signals
	aOutL = ntrpol:a(aInL, aPhaserL, kMix)
	aOutR = ntrpol:a(aInR, aPhaserR, kMix)

	; Output the audio
	xout(aOutL, aOutR)
endop
