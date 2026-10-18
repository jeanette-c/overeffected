/*
m_aid_d2f - Convert note/clock division to a frequency in Hz

DESCRIPTION
This opcode converts a duration given as a note length or clock division at a
given tempo in BPM to a frequency in Hz. A good use case for this is to sync
LFOs to the tempo of your performance and thus create rhythmic effects.

SYNTAX
kFreq m_aid_d2f kNumerator, kDenominator, kTempoInBPM

INITIALIZATION

PERFORMANCE
kFreq - The frequency of kNumerator / kDenominator at the given tempo. Example:
	to get the frequency of three 1/8th notes, you'd give 3 as the numerator and
	8 as the denominator.
kNumerator - Numerator of the note length. This is internally rounded to
	integer numbers and limited to be greater than one
kDenominator - the denominator of the note length. This is internally rounded
	to integer numbers and limited to be greater than one
kTempoInBPM - The tempo in Beat Per Minute. This is internally limited to be
	greater than 1

CREDITS
Author: Jeanette C.
*/

opcode m_aid_d2f, k, kkk
	kNumerator, kDenominator, kBPM xin

	; Initialisation and setup
	if (kNumerator <= 1) then
		kNumerator = 1
	else
		kNumerator = round:k(kNumerator)
	endif

	if (kDenominator <= 1) then
		kDenominator = 1
	else
		kDenominator = round:k(kDenominator)
	endif

	if (kBPM <= 1) then
		kBPM = 1
	endif

	; Calculate the frequency in Hz, tempo / 60 = freq of 1/4 note. Thus
	; tempo / (4 * 60) = 1 whole note, divided by kNumerator / kDenominator
	kFreq = (kBPM * kDenominator) / (240 * kNumerator)

	; Output the frequency
	xout(kFreq)
endop
