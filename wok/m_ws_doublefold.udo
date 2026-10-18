/*
m_ws_doublefold - A double wavefolder

DESCRIPTION
This opcode implements two wavefolders in a row. These can lead to interesting
sonic adventures.

SYNTAX
aOut m_ws_doublefold aIn, kFold1, kFold2[, kInGain]

INITIALIZATION

PERFORMANCE
aOut - Audio output of the wavefolder
aIn - Audio input of the wavefolder
kFold1 - First folding, limited to a range of 0-1, 0 means no folding
kFold2 - Second folding, limited to a range of 0-1, 0 means no folding
kInGain (optional) - Input gain, if you set this to follow the amp of your
	oscillator, the wavefolding timbre will be the same, independent of the
	oscillator's amp. Further, if this is not set the output volume of this
	opcode will always be 1, i.e. full volume.
	(default 1)

CREDITS
Author: Jeanette C.
*/

opcode m_ws_doublefold, a, akkP
	aIn, kFold1, kFold2, kInGain xin

	; Initialisation and setup
	aOut init 0
	aFirst init 0 ; Audio signal after first folding
	aSecond init 0 ; Audio signal after second folding
	kRealFold1 = (1 - limit:k(kFold1, .0001, 1)) * kInGain
	kRealFold2 = (1 - limit:k(kFold2, .0001, 1))

	; Fold
	aFirst = mirror:a(aIn, (-kRealFold1), kRealFold1) / kRealFold1
	aSecond = mirror:a(aFirst, (-kRealFold2), kRealFold2) / kRealFold2

	; Output the audio
	aOut = aSecond * kInGain
	xout(aOut)
endop
