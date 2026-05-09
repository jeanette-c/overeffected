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

#include "m_vin_hum.udo"

; p4 = iHumType
instr Play
	iHumPitch init 50
	iHumLow init .8
	iHumHigh init .2
	iHumType init p4 ; taken from instrument parameter
	iAge init 0
	aOut = m_vin_hum(iHumPitch, iHumLow, iHumHigh, iHumType, iAge)
	aOut *= .3

	outs(aOut, aOut)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Play" 0 4 0 ; buzz
i"Play" + . 1 ; sawtooth
i"Play" . . 2 ; pulse train
i"Play" . . 3 ; sine
e
</CsScore>
</CsoundSynthesizer>
