/*
Demo of the m_formant formant filter UDO
To find points of interest, search for the word LOOK, all upper case
*/
<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
;-o formant_filter.wav -W
</CsOptions>
; ==============================================
<CsInstruments>

; LOOK Set your samplerate on the line below
sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; LOOK Here we include the m_formant UDO
#include "m_formant.udo"

; This instrument plays a single note with formant filtering
instr Player
	; Read the instrument parameters
	kpitch = cpsmidinn(p4) ; pitch of this note (m_formant works with MIDI notes)

	; Create the basic oscillator
	imode init 0 ; Mode of VCO2 (sawtooth)
	avco vco2 1, kpitch, imode, 0.5

	; LOOK Set up parameters for the formant filter
	kkeytrack init 1 ; 100% keytracking of formants
	kresonance init 1 ; Resonance/mix of the filter at full
	kregister init p5
	kvowel = linseg:k(2, .1, 1, .2, 2, p3-.3, 2) ; Say i-e-i (yay)
	aform = m_formant(p4, kkeytrack, avco, kresonance, kregister, kvowel)

	; Output the audio
	outs(aform, aform)
endin

</CsInstruments>
; ==============================================
<CsScore>
; Play the instrument
; p4 = MIDI note, p5 = vocal register
i"Player" 0 2 36 2
i. + . 39 2
i. . . 43 2
i. . . 48 3
i. . . 51 3
i. . . 55 3
i. . . 59 4
i. . . 60 4
e
</CsScore>
</CsoundSynthesizer>
