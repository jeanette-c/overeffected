/*
m_sg_flighty_s2s - A stereo to stereo chorus inspired by the Dimension C Chorus

DESCRIPTION
This is a simple chorus inspired by the Dimension C chorus, which is known for
its lack of abrasive pitch alteration. This is the stereo input version.

SYNTAX
aLeft, aRight m_sg_flighty_s2s aInL, aInR, kAmount[, kMix]

INITIALIZATION

PERFORMANCE
aLeft, aRight - The stereo audio outputs
aInL, aInR - The audio inputs
kAmount - The intensity of the effect, both rate and depth, between 0 and 1
kMix (optional) - The dry wet control, between 0 and 1, where 0 is dry and 1
	maximum wet, which still retains some of the original input
	(default: 1)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_flighty_s2s, aa, aakP
	aInL, aInR, kAmount, kFx xin

	; Initialisation and setup
	kMix = limit:k(kFx, 0, .75)
	kDepth = linlin:k(kAmount, .0005, .01)
	kRate = linlin:k(kAmount, 2.1, .3)

	; The triangular table for the LFO shape
	iTri = ftgenonce(0, 0, 4096, 7, 0, 2048, 1, 2048, 0)

	; Create the LFOs (at a-rate, because flanger varies delay at a-rate)
	aLFO1 = oscil(kDepth, kRate, iTri)
	aLFO2 = kDepth - aLFO1
	aLFO3 = oscil(kDepth, kRate, iTri, .25)
	aLFO4 = kDepth - aLFO3

	; Create the two chorused versions
	aChorus1 = flanger(aInL, aLFO1+.01, 0, .6)
	aChorus2 = flanger(aInL, aLFO2+.01, 0, .6)
	aChorus3 = flanger(aInR, aLFO3+.01, 0, .6)
	aChorus4 = flanger(aInR, aLFO4+.01, 0, .6)

	; Create the left and right outputs and output them
	aLeft = ntrpol(aInL, butterhp((aChorus1 - aChorus2), 300), kMix)
	aRight = ntrpol(aInR, butterhp((aChorus4 - aChorus3), 300), kMix)
	xout(aLeft, aRight)
endop
