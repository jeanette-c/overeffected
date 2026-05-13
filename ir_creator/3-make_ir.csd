; This CSD takes the recorded reverb and creates the IR from it. It will be
; saved to ir.wav
; This is a two-step process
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

#include "m_ir_dconv.udo"
#include "m_ir_finalise.udo"

; Finalise the IR and write to disk
; p4 = SsinesweepAudioFile, p5 = iRawLeftFt, p6 = iRawRightFt
instr Finalise
	; Read the instrument parameters
	SsweepFile = strget(p4)
	iRawL init p5
	iRawR init p6
	
	; Set the output file
	SoutFile = "ir.wav"
	
	; Actually finalise the IR
	kReady = m_ir_finalise(SoutFile, SsweepFile, iRawL, iRawR)

	; Turn off this instrument, when the work is done
	if (kReady == 1) then
		turnoff
	endif
endin


; Run the complete deconvolution and finalisation process
instr Run
	; Set input params
	SreverbFile = "reverb.wav"
	SinverseFile = "inv.wav"

	; Deconvolve the recorded reverb to create the raw IR
	iRawLeft, iRawRight, kConved m_ir_dconv SreverbFile, SinverseFile, 0

	; If the deconvolution is complete, run the finalisation
	if (kConved == 1) then
		schedulek("Finalise", 0, 3, "sine.wav", iRawLeft, iRawRight)
		turnoff
	endif
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Run" 0 7
e
</CsScore>
</CsoundSynthesizer>
