; This CSD creates the original exponential sine sweep (ESS) and its inverse
; These are required for the whole process
<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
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

#include "m_ir_init.udo"

instr Prepare_sweeps
	; Create the basics for a 3 second sine sweep
	m_ir_init(3, "sine.wav", "inv.wav")
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Prepare_sweeps" 0 1
e
</CsScore>
</CsoundSynthesizer>
