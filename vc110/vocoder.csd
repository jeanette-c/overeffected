/*
Demo for the m_vc110 and m_vcz11 vocoder opcodes
To find points of interest search for the word LOOK, all upper case.
*/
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

; LOOK Set your samplerate on the line below
sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; LOOK Here we include the two opcodes
#include "m_vc110.udo"
#include "m_vcz11.udo"

; Produce a carrier and modulator signal
instr Sources
	; Loop fox.wav
	aModulator diskin2 "../m_freqinverter/fox.wav", 1, 0, 1

	; A few sawtooth waves as carriers
	aVco1 = vco2(.3, cpspch(6.00))
	aVco2 = vco2(.3, cpspch(7.07))
	aVco3 = vco2(.3, cpspch(8.03))
	aCarrier1 = aVco1
	aCarrier2 = (aVco1 + aVco2 + aVco3) / 3

	; Now send the modulator and carriers to a Csound channel
	chnset(aModulator, "Mod")
	chnset(aCarrier1, "Car1")
	chnset(aCarrier2, "Car2")
endin

; LOOK Demonstrate the m_vc110 vocoder
; p4 = ScarrierName, p5 = iQ, p6 = iInternalNoise, p7 = iMode, p8 = Smessage
instr Vc110
	; Read the instrument parameters
	ScarrierName = strget(p4)
	Smessage = strget(p8)
	prints("\nm_vc110: %s", Smessage)

	; Get the modulator and carrier audio signals
	aModulator = chnget:a("Mod")
	aCarrier = chnget:a(ScarrierName)

	; LOOK Here we set up m_vc110
	kQ init p5 ; good values between 4 and 12
	kFormantShift = line:k(-500, p3, 500) ; good range -500 to 500
	kInternalNoise init p6 ; 0=original, 1=internal nosie
	kMode init p7

	; Now process the audio through the vocoder
	aVocoder = m_vc110(aCarrier, aModulator, kQ, kFormantShift, \
		kInternalNoise, kMode)
	
	; Output the audio
	outs(aVocoder, aVocoder)
endin

; LOOK Demonstrate the m_vcz11 vocoder
; p4 = ScarrierName, p5 = iQ, p6 = iInternalNoise, p7 = iMode, p8 = Smessage
instr Vcz11
	; Read the instrument parameters
	ScarrierName = strget(p4)
	Smessage = strget(p8)
	prints("\nm_vcz11: %s", Smessage)

	; Get the modulator and carrier audio signals
	aModulator = chnget:a("Mod")
	aCarrier = chnget:a(ScarrierName)

	; LOOK Here we set up m_vc110
	kQ init p5 ; good values between 12 and 24
	kFormantShift = line:k(-500, p3, 500) ; good range -500 to 500
	kInternalNoise init p6 ; 0=original, 1=internal nosie
	kMode init p7

	; Now process the audio through the vocoder
	aVocoder = m_vcz11(aCarrier, aModulator, kQ, kFormantShift, \
		kInternalNoise, kMode)
	
	; Output the audio
	outs(aVocoder, aVocoder)
endin

</CsInstruments>
; ==============================================
<CsScore>
; Produce the modulator and carrier audio
i"Sources" 0 90

; Show m_vc110
; p4 = carrier name, p5 = q-factor, p6 = internal noise switch, p7 = mode,
; p8 = print message
i"Vc110" 0 10 "Car1" 8 0 0 "Classic vocoder mode"
i. + 5 "Car1" 8 0 1 "carrier filtered by vocoder filterbank"
i. . 10 "Car1" 8 0 2 "Modulator filtered by vocoder filterbank"
i. . 10 "Car2" 4 0 0 "classic vocoder with lower Q value"
i. . 10 "Car2" 12 0 0 "Classic vocoder with higher Q value"
i. . 10 "Car2" 8 1 0 "Classic vocoder with internal noise"

; Show m_vc110
; p4 = carrier name, p5 = q-factor, p6 = internal noise switch, p7 = mode,
; p8 = print message
i"Vcz11" 45 10 "Car1" 16 0 0 "Classic vocoder mode"
i. + 5 "Car1" 16 0 1 "carrier filtered by vocoder filterbank"
i. . 10 "Car1" 16 0 2 "Modulator filtered by vocoder filterbank"
i. . 10 "Car2" 8 0 0 "classic vocoder with lower Q value"
i. . 10 "Car2" 24 0 0 "Classic vocoder with higher Q value"
i. . 10 "Car2" 16 1 0 "Classic vocoder with internal noise"
e
</CsScore>
</CsoundSynthesizer>
