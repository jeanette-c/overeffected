/*
m_ws_fork - A frequency splitter for multiband processing

DESCRIPTION
This opcodes takes an input audio signal and splits it into four customisable
frequency bands. The output of the four bands taken together does not exactly
reproduce the incoming audio, but is quite close. This opcode uses Butterworth
filters (lowpass, bandpass and highpass).

SYNTAX
aBand1, aBand2, aBand3, aBand4 m_wt_fork aInput, kCrossover1, kCrossover2, \
	kCrossover3[, kWidth]

INITIALIZATION

PERFORMANCE
Aband1, aBand2, aBand3, aBand4 - The output frequency bands for separate
	multiband processing. Band 1 holds the lowest frequencies up to the first
	crossover point, band 2 holds the frequencies between the first and second
	crossover point, and so on.
aInput - The audio input signal
kCrossover1 - The frequency, in Hz, of the crossover point between band 1 and
	band 2. Internally limited to the range of 80-200Hz
kCrossover2 - The frequency, in Hz, of the crossover point between band 2 and
	band 3. Internally limited to the range of 400-800Hz
kCrossover3 - The frequency, in Hz, of the crossover point between band 3 and
	band 4. Internally limited to the range of 1200-6000Hz
kWidth (optional) - Bandwidth or separation between the bands. If this is 1
	the signal is as unaffected as possible, at 0.5 there is a marked effect.
	This is internally limited to the range of 0.5 to 1
	(default: 1)

CREDITS
Author: Jeanette C.
*/

opcode m_ws_fork, aaaa, akkkP
	aInput, kCross1, kCross2, kCross3, kWidth xin

	; Initialisation and setup
	; Set up the output audio
	aBand1 init 0
	aBand2 init 0
	aBand3 init 0
	aBand4 init 0

	; Save guard the crossover points and width
	kCross1 = limit:k(kCross1, 80, 200)
	kCross2 = limit:k(kCross2, 400, 800)
	kCross3 = limit:k(kCross3, 1200, 6000)
	kWidth = limit:k(kWidth, 0.5, 1)

	; Calculate the centre frequencies and bandwidths for band 3 and 4
	kCentre2 = (kCross1 + kCross2) / 2
	kCentre3 = (kCross2 + kCross3) / 2
	kWidth2 = (kCross2 - kCross1) * kWidth
	kWidth3 = (kCross3 - kCross2) * kWidth

	; Process the input through the filters
	aBand1 = butterlp(aInput, (kCross1 * kWidth))
	aBand2 = butterbp(aInput, kCentre2, kWidth2)
	aBand3 = butterbp(aInput, kCentre3, kWidth3)
	aBand4 = butterhp(aInput, kCross3 * (2 - kWidth))

	; Output the audio bands
	xout(aBand1, aBand2, aBand3, aBand4)
endop
