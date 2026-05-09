/*
Demo of the m_kquantise.udo control signal quantiser
To find points of interest, search for the word LOOK, all upper case.
*/
<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
;-o quantise.wav -W
</CsOptions>
; ==============================================
<CsInstruments>

; LOOK Set your samplerate on the line below
sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1
; LOOK Here we include the opcode
#include "m_kquantise.udo"

instr Play
	; Create a rising exponential curve
	kifm expon 1, p3, 4
	kifm = kifm * 110 ; Multiply by base frequency

	; Set up two scale functions, i.e. holding musical note scales
	; NOTE: There are better ways to do this in current Csound
	iScale1 = ftgenonce(0, 0, -12, -2, 1, 1.1225, 1.1225, 1.2599, 1.3348, 1.3348, 1.4983, 1.4983, 1.6818, 1.6818, 1.8877, 2)
	iScale2 = ftgenonce(0, 0, -12, -2, 1, 1.1225, 1.1892, 1.1892, 1.3348, 1.3348, 1.4983, 1.5874, 1.5874, 1.7818, 1.7818, 2)

	; LOOK Set m_kquantise parameters
	kmode init p4
	kstep init p5
	kquality init p6
	kparam init p7
	iScales = ftgenonce(0, 0, 2, -2, iScale1, iScale2)
	; Quantise the control signal
	kfm, ktrig m_kquantise kifm, kmode, kstep, kquality, kparam, iScales
	
	; Play an oscillator using kfm as frequency and output the audio
	aOut = oscil:a(1, kfm, -1)
	outs(aOut, aOut)
endin

</CsInstruments>
; ==============================================
<CsScore>
; p4 = Quantisation mode, p5 = Quantisation step, p6 = Quality, p7 = extra
; parameter
i"Play" 0 10 1 20 1 1
i. + .  1 20 .5 1
i. . .  2 2 1 13.75
i. . .  2 4 1 13.75
i. . .  3 0 1 27.5
i. . .  3 1 1 27.5
e
</CsScore>
</CsoundSynthesizer>
