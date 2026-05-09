/*
Demo for the m_freqinverter - frequency inverter UDO
To fiind points of interest, search for the word LOOK, all upper case.
*/
<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
;-o freq_invert.wav -W
</CsOptions>
; ==============================================
<CsInstruments>

; LOOK Set your samplerate on the line below
sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; LOOK Here we include the m_freqinverter opcode
#include "m_freqinverter.udo"

instr Player
	; Read the audio
	ain soundin p4

	; LOOK Set up the freq inverter
	kmin init 50
	kmax init 5000
	kcentre init p5
	kcut init p6
	kbypass init 0
	ifftsize init 1024

	; Now process the audio
	aout = m_freqinverter(ain, kmin, kmax, kcentre, kcut, kbypass, ifftsize)
	
	; Output the audio
	aout = aout *.3
	outs(aout, aout)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Player" 0 2.757 "../samples/fox.wav" 500 0
i. + . "../samples/fox.wav" 500 1
i. . . "../samples/fox.wav" 1000 0
i. . . "../samples/fox.wav" 1000 1
i. . . "../samples/fox.wav" 200 0
i. . . "../samples/fox.wav" 200 1
i. . 2 "../samples/beats.wav" 500 0
i. + . "../samples/beats.wav" 200 0
i. . . "../samples/beats.wav" 100 1
e
</CsScore>
</CsoundSynthesizer>
