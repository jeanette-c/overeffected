; This CSD plays the exponential sine sweep through reverbsc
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

; Play the sine sweep through reverbsc
instr Play
	; Load the sweep
	aIn diskin2 "sine.wav", 1, 0, 0

	; Play it through reverbsc
	aL, aR reverbsc aIn, aIn, .5, 5000

	; Mix input and output
	aOutL = (aIn + aL)*.5
	aOutR = (aIn + aR)*.5

	; Just look at RMS to stop, when the volume drops
	; Until then write audio to disk
	kRmsL = rms(aOutL)
	kRmsR = rms(aOutR)
	if ((kRmsL <.0001) && (kRmsR <.0001) && (timeinsts() >.1)) then
		turnoff
	else
		fout("reverb.wav", -1, aOutL, aOutR)
	endif
	outs(aOutL, aOutR)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Play" 0 6
e
</CsScore>
</CsoundSynthesizer>
