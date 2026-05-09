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

#include "m_vin_noise.udo"

instr Play
	iType init 3
	kInt = linseg:k(0, p3/3, 0, p3/3, 1, p3/3, 1)
	kHD = 0;linseg:k(0, p3/3, 0, p3/3, 1, p3/3, 1)
	kLD = linseg:k(0, p3/3, 0, p3/3, 1, p3/3, 1)
	kHfPitch = 0
	kHfVol = 1
	iSubType init 2
	aOut = m_vin_noise(iType, kInt, kHD, kLD, kHfPitch, kHfVol, iSubType)
	outs(aOut, aOut)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Play" 0 12
e
</CsScore>
</CsoundSynthesizer>
