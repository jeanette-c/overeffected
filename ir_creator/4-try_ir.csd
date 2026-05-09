; This CSD tests the created IR. It plays fox.wav once through the IR
; And once through the original reverbsc with the same settings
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

instr Play_ir
	; Get an input audio signal
	aIn soundin "../samples/fox.wav"

	; Convolve it with our IR
	aConvL, aConvR pconvolve aIn, "ir.wav", 64

	; Scale down the output and play it
	iVol init .125
	aOutL = aConvL * iVol
	aOutR = aConvR * iVol
	outs(aOutL, aOutR)
endin

; Play the sample with reverbsc directly
instr Play_rev
	aIn soundin "../samples/fox.wav"

	aRevL, aRevR reverbsc aIn, aIn, .5, 5000

	; Upscale the volume
	iVol init 2.9
	aOutL = aRevL * iVol
	aOutR = aRevR * iVol
	outs(aOutL, aOutR)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Play_ir" 0 4
i"Play_rev" 4 4
e
</CsScore>
</CsoundSynthesizer>
