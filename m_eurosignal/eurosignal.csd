/*
m_eurosignal - encode phone numbers into EuroSignal paging code
This demo shows the the opcode with a simple sequence of numbers. For even
easier use (no change of realtime audio settings), this demo renders to
the file EuroSignal.wav
To find points of interest search for the word LOOK, all upper case.
*/
<CsoundSynthesizer>
<CsOptions>
-d --messagelevel=2
; Live output to soundcard
-o dac
; Output to file
;-o eurosignal.wav
</CsOptions>

<CsVersion>
After 6.17
</CsVersion>

<CsLicence>
GNU General Public Licence - Version 3
</CsLicence>

; ==============================================
<CsInstruments>

sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; LOOK Here we include the UDO
#include "m_eurosignal.udo"

instr Play
	; LOOK A list of six full "phone numbers". Each number has six digits
	; A sequence of -1 means no number
	iSeq = ftgenonce(0, 0, -36, -2, 0, 1, 7, 3, 3, 9, \
		-1, -1, -1, -1, -1, -1, \
		3, 5, 5, 5, 5, 7, \
		2, 6, 8, 1, 0, 4, \
		7, 9, 0, 3, 1, 1, \
		-1, -1, -1, -1, -1, -1)
	
	; Now encode the numbers using the default sine wave generator
	aRaw = m_eurosignal(iSeq)

	; Just process a bit "for that old radio sound"
	aOut = mirror:a((aRaw * .6), -.5, .5)
	outs(aOut, aOut)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Play" 0 8
e
</CsScore>
</CsoundSynthesizer>
