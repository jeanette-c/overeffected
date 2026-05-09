/*
Demo foor m_chorus - A Csound chorus User Defined Opcode inspired by the
the Roland Dimension C chorus.
To find points of interest, search for the word LOOK, all upper case.
*/
<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
</CsOptions>
; ==============================================
<CsInstruments>

; LOOK set your samplerate in the line below
sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; LOOK here we include the UDO
#include "m_chorus.udo"

; Produce a tonal input signal
; p4 = iPch pitch class
instr Sound
	iFreq init cpspch(p4)

	; A simple envelope
	kEnv = linsegr(0, .2, .3, (p3 - .2), .3, .2, 0)
	aVco = vco2(kEnv, iFreq, 0)

	; Lowpass filter the oscillator for less harsh tones
	aLp = mvclpf3(aVco, iFreq*15, .05)
	
	; Send the audio to the chorus input channel
	chnmix(aLp, "Chorus.In")
endin

; Add the chorus to the global sound
instr Chorus
	; Read the input audio
	aIn = chnget:a("Chorus.In")
	chnclear("Chorus.In")
	
	; LOOK Here we set up the chorus
	; Vary the chorus amount over time
	kAmount = linseg(0, 4, 0, 2, .2, 4, .2, 2, .4, 4, .4, 2, .6, 4, .6, 2, .8, 4, .8, 2, 1, 8.5, 1)
	kDryWet init .5 ; Static dry/wet mix of 50%

	; Pass the sound through the chorus and output the result
	aLeft, aRight m_chorus aIn, kAmount, kDryWet
	outs(aLeft, aRight)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Chorus" 0 38.5
; Create a few chords
i"Sound" 0 2 6.04
i. 0 2 7.11
i. 0 2 8.07
i. 2 2 6.02
i. . . 7.11
i. . . 8.06
i. 4 . 6.00
i. . . 7.11
i. . . 8.04
i. 6 . 5.11
i. . . 7.09
i. . 1 8.04
i. 7 . 8.03
i. 8 2 5.09
i. . . 8.00
i. . . 8.04
i. 10 . 5.07
i. . . 7.11
i. . . 8.04
i. 12 . 5.06
i. . . 7.09
i. . . 8.04
i. 14 . 5.06
i. . . 8.04
i. . 1 7.11
i. 15 . 7.10
i. 16 2 5.11
i. . . 7.06
i. . . 8.02
i. 18 . 5.09
i. . . 7.06
i. . . 8.01
i. 20 . 5.07
i. . . 7.11
i. . 1 7.06
i. 21 . 7.04
i. 22 2 5.06
i. . . 7.02
i. . . 7.09
i. 24 . 5.04
i. . . 7.00
i. . . 7.07
i. 26 . 5.02
i. . . 7.00
i. . . 7.06
i. 28 . 5.02
i. . . 6.11
i. . . 7.06
i. 30 . 5.00
i. . . 6.11
i. . . 7.04
i. 32 4 4.11
i. . . 6.11
i. . . 7.06
e
</CsScore>
</CsoundSynthesizer>
