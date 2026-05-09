/*
Dmoe for the m_risset_filter - a barberpole kind of phaser
To find points of interest search for the word LOOK, all upper case.
*/
<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
</CsOptions>
; ==============================================
<CsInstruments>

; LOOK set your samplerate on the line below
sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; LOOK Here we include the two opcodes for the risset filter
#include "m_risset_int.udo"
#include "m_risset_filter.udo"

; In this instrument we play white noise through the filter
instr Play
	; LOOK Set parameters for the risset filter
	klevel init 8 ; output volume of the filter
	krate init .075 ; rate/tempo of the Risset glissando
	ioctave init 10 ; Number of octaves to use
	kcentre init 660 ; Centre frequency of the glissando
	kq init 12 ; Q-value or bandwidt of the filters
	kdirection init 1 ; Rising up, -1: going down
	iwindow = ftgenonce(0, 0, 16384, 20, 6, 1, 1) ; Gaussian window
	irise = ftgenonce(0, 0, 16384, -5, 1, 16384, 1024) ; exponential shape
	

	; Generate noise as an audio input
	anoise = rand(1)
	
	; LOOK Now process the audio input through the risset filter
	afilt = m_risset_filter(anoise, klevel, krate, ioctave, kcentre, kq, \
		kdirection, iwindow, irise)
	
	; Mix and output the audio
	aout = afilt + anoise*.1 ; Mix filter output and original input
	outs(aout, aout)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Play" 0 120
e
</CsScore>
</CsoundSynthesizer>
