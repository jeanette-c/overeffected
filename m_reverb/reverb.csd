/*
Demo fot eh m_reverb Csound reverb
To find points of interest, search for the word LOOK, all upper case.
*/
<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
;-o m_reverb.wav -W
</CsOptions>
; ==============================================
<CsInstruments>

; LOOK Set your samplerate on the line below
sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; LOOK Here we include the two opcodes for the reverb
#include "PitchShifter.udo"
#include "m_reverb.udo"

; Play a sound and pass it through the reverb
instr Play
	; Create the sound to be reverberated
	klvl init .3
	kenv = expseg:k(.00001, .0001, 1, .75, .00001)
	aIn = oscil:a(kenv, 330, -1)

	; LOOK Set up the reverb
	iWindowFn = ftgenonce(0, 0, 16384, 20, 2, 1)
	kFreezeTrigger = linseg:k(0, .01, 1, .6, 1, .01, 0, p3-.62, 0)
	kFreezeOff = linseg:k(0, p3-.7, 0, .1, 1, .1, 0, .1, 0)
	klevel = linseg:k(1, .1, 1, .001, 0, .1, 0, .001, 1, p3-.202, 1)
	iLowDamp init 200
	aol, aor m_reverb aIn, aIn, klevel, .9, 12000, .9, \
		(p4 * kFreezeTrigger), kFreezeOff, iWindowFn, iLowDamp

	; Output the audio
	outs((aIn + (aol * klvl)), (aIn + (aor * klvl)))
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Play" 0 5 0
i"Play" 5 15 1
e
</CsScore>
</CsoundSynthesizer>
