/*
Demo of the m_looper loop opcodes
To find points of interest search for the word LOOK, all upper case.
*/
<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
</CsOptions>
; ==============================================
<CsInstruments>

; LOOK Set your samplerate on the line below
sr	=	48000
ksmps	=	4
nchnls	=	2
0dbfs	=	1

; LOOK Here we include the looper opcodes
#include "m_loop_new.udo"
#include "m_loop_delete.udo"
#include "m_loop_save.udo"
#include "m_loop_valid.udo"
#include "m_loop_get_table.udo"
#include "m_loop_play.udo"

; LOOK Produce some live output and record it into a loop
instr Record
	; All about the input
	kamp = line:k(.8, p3, 0)
	ainput = vco2(kamp, 55, 0)

	; LOOK Now sample the audio, ainput, into the looper called s1
	kstat = m_loop_new("s1", ainput)
	
	; Play back the original
	outs(ainput, ainput)
endin

; LOOK Now playback from the looper
instr Play
	; Set up the loop playback
	kPitch = line:k(1, p3, 2)
	iMode init 1 ; Playback backwards
	iRepeat init 3 ; repeat the sample three times
	iBegin init 0 ; playback from the beginning of the sample
	iEnd init 1 ; Playback to the real end of the sample

	; Now play the loop
	aout = m_loop_play("s1", kPitch, iMode, iRepeat, iBegin, iEnd)

	; Save the sample to disk (s1.wav)
	istat = m_loop_save("s1")

	; Get the validity/readiness of the sample/looper
	ivalid = m_loop_valid("s1")
	
	; Get the internal ftable number of the looper
	ifn = m_loop_get_table("s1")

	; Print validyt and ftable number
	prints("\nLooper s1 is Valid: %d, its audio is saved to table %d", ivalid, ifn)

	; Delete the looper
	m_loop_delete("s1")

	; Output the audio from the looper playback
	outs(aout, aout)
endin

; LOOK Check that the looper is really deleted
instr Check
	iValid = m_loop_valid("s1")
	prints("\nValidity of s1 after m_loop_delete: %d", iValid)
endin

</CsInstruments>
; ==============================================
<CsScore>
; Play the instruments
; Record a sound
i"Record" 0 1

; Play back the loop
i"Play" 2 3

; Check if the looper has been deleted
i"Check" 5 .1
e
</CsScore>
</CsoundSynthesizer>
