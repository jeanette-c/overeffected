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

instr Beta
	;kAlpha init 1
	kBeta = line:k(1, p3, .001)
	kAlpha = 1 - (oscil:k(.45, 2000, -1) + .5)
	aOut = betarand:a(1, kAlpha, kBeta) - .5
	outs(aOut, aOut)
endin

instr Dust
	kCtl = linseg:k(0, p3/3, 0, p3/3, 1, p3/3, 1)
	kDens = linlin:k(kCtl, 50, 20000)
	aOut = dust:a(.5, kDens)
	outs(aOut, aOut)
endin

instr Noise
	aOut = fractalnoise(1/18.3, 2)
	outs(aOut, aOut)
endin

instr Randh
	kCps = line:k(100, p3, 8000)
	aOut = randh:k(.5, kCps)
	outs(aOut, aOut)
endin

instr Spline
	iMin init 0
	iMax init .8
	kMinRate = line:k(60, p3, 16000)
	kMaxRate = line:k(200, p3, 20000)
	aOut = rspline:a(iMin, iMax, kMinRate, kMaxRate)
	outs(aOut, aOut)
endin

instr Gendy
	iAmp init .5
	kAmpDist init 6
	kDurDist init 0
	kAmpPar = oscil:k(.45, 1000, -1) +.55
	kDurPar init 0
	kMinFreq = line:k(1000, p3, 2000)
	kMaxFreq = 6000;kMinFreq
	kAmpScale init 1
	kDurScale init 1
	aOut = gendy:a(iAmp, kAmpDist, kDurDist, kAmpPar, kDurPar, kMinFreq, \
		kMaxFreq, kAmpScale, kDurScale)
	kMin = line:k(0, p3, 1)
	kFix = bpf:k(kMin, 0, .22, .1, .206, .2, .175, .3, .208, .4, .136, .5, .139, .6, .126, .7, .104, .8, .087, .9, .054, 1, .0049)
	aOut *= kFix
	outs(aOut, aOut)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Spline" 0 8
e
</CsScore>
</CsoundSynthesizer>
