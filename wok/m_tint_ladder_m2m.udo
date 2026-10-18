/*
m_tint_ladder_m2m - A ladder filter with different emulations (mono to mono)

DESCRIPTION
m_tint_ladder_m2m is a ladder (Moog) lowpass filter with different emulation
types. They all sound slightly different and bring their own character.
Basically type 0 is the fastest and type 6 the slowest model.

SYNTAX
aOut m_tint_ladder_m2m aIn, kCutoff, kQ[, kSaturation, iModel]

INITIALIZATION
iModel (optional) - Model to be used, 0-6, where:
	0 = moogvcf2
	1 = moogvcf (slightly more accurate)
	2 = moogladder2
	3 = diode_ladder
	4 = mvclpf3
	5 = moogladder
	6 = bob
	(default: 0 - moogvcf2)

PERFORMANCE
aOut - Audio output of the filter
aIn - Audio input signal
kCutoff - Cutoff frequency (internally limited to the range of 20Hz to sample
	/ 2)
kQ - Q or resonance of the filter, in the range of 0 to 1
kSaturation (optional) Saturation, between 0 and 1, where 0 is no saturation
	and 1 is the highest amount of saturation
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_tint_ladder_m2m, a, akkOo
	aIn, kFreq, kQ, kSaturation, iModel xin

	; Initialisation and setup
	aOut init 0  ; audio output

	; Limit input parameters
	kFreq = limit:k(kFreq, 20, (sr / 2.01))
	kQ = limit:k(kQ, 0, 1)
	kSaturation = limit:k(kSaturation, 0, 1)
	iModel = limit:i(round:i(iModel), 0, 6)

	; Produce the filter outputs
	if (iModel == 0) then ; moogvcf2
		kRealSat = linlin:k(kSaturation, 1, 2) + logcurve(kQ, 128)
		kQComp = linlin:k(logcurve(kQ, 8), .98, .62)
		kHiSat = linlin:k(kQ, .63, 1)
		kSatComp = linlin:k(logcurve(kSaturation, 32), 1, kHiSat)
		aOut = moogvcf2((aIn * kRealSat), kFreq, kQ)
		aOut *= kSatComp * kQComp
	elseif (iModel == 1) then ; moogvcf
		kRealSat = linlin:k(kSaturation, 1, 2) + logcurve(kQ, 128)
		kQComp = linlin:k(logcurve(kQ, 8), .98, .62)
		kHiSat = linlin:k(kQ, .63, 1)
		kSatComp = linlin:k(logcurve(kSaturation, 32), 1, kHiSat)
		aOut = moogvcf((aIn * kRealSat), kFreq, kQ)
		aOut *= kSatComp * kQComp
	elseif (iModel == 2) then ; moogladder2
		kRealSat = linlin:k(kSaturation, 1, 8)
		kQComp = linlin:k(logcurve(kQ, 16384), 1.09, 1.8)
		kHiSat = linlin:k(expcurve(kQ, 2048), .183, .317)
		kSatComp = linlin:k(expcurve(kSaturation^(1/80), 32678), 1, kHiSat)
		aOut = moogladder2((aIn * kRealSat), kFreq, kQ)
		aOut *= kQComp * kSatComp
	elseif (iModel == 3) then ; diode_ladder
		kRealSat = linlin:k(kSaturation, 1, 4)
		kRealQ = linlin:k(kQ, 0, 16)
		kQComp = linlin:k(logcurve(kQ, 8), 1.035, 7.25)
		kHiSat = linlin:k(kQ, .456, .399)
		kSatComp = linlin:k(logcurve(kSaturation, 144), 1, kHiSat)
		aOut = diode_ladder((aIn * kRealSat), kFreq, kRealQ, 2)
		aOut *= kQComp * kSatComp
	elseif (iModel == 4) then ; mvclpf3
		kRealSat = linlin:k(kSaturation, 1, 16)
		kQComp = linlin:k(logcurve(kQ, 8), 1.277, 2.101)
		kHiSat = linlin:k(logcurve(kQ, 128), .456, .285)
		kSatComp = linlin:k(logcurve(sqrt(kSaturation), 32768), 1, kHiSat)
		aOut = mvclpf3((aIn * kRealSat), kFreq, kQ)
		aOut *= kQComp * kSatComp
	elseif (iModel == 5) then ; moogladder
		kRealSat = linlin:k(kSaturation, 1, 8)
		kQComp = linlin:k(logcurve(kQ, 16384), 1.09, 1.8)
		kHiSat = linlin:k(expcurve(kQ, 2048), .183, .317)
		kSatComp = linlin:k(expcurve(kSaturation^(1/80), 32678), 1, kHiSat)
		aOut = moogladder2((aIn * kRealSat), kFreq, kQ)
		aOut *= kQComp * kSatComp
	else ; bob
		kRealQ = linlin:k(kQ, 0, 4)
		kRealSat = linlin:k(kSaturation, 1.5, .05)
		kQComp = linlin:k(expcurve(kQ, 4), 1, .37)
		kHiSat = linlin:k(expcurve(kQ, 64), 2.944, 12.34)
		kSatComp  = linlin:k(expcurve(kSaturation, 8192), 1, kHiSat)
		aOut = bob(aIn, kFreq, kRealQ, kRealSat, 3)
		aOut *= kQComp * kSatComp
	endif

	; Output the audio
	xout(aOut)
endop
