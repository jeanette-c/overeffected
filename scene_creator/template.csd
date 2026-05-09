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

seed 0

; Include all opcodes
#include "SceneDist.udo"
#include "SceneRecvS.udo"
#include "SceneRecvQ.udo"
#include "SceneSendS.udo"
#include "SceneDelayS.udo"
#include "SceneDelayQ.udo"
#include "SceneReverbS.udo"
#include "SceneSetListener.udo"
#include "SceneGetListener.udo"
#include "ScenePan.udo"
#include "SceneProx1.udo"
#include "SceneProx3.udo"

; Global instruments

; Global config
; p4 = iTemperature(in Celsius, -40-50), p5 = iHumidity(0-1),
; p6 = iReferenceDistance(.1-10)
instr Config
	; Read the parameters and limit them
	iTemperature init limit:i(p4, -40, 50)
	iHumidity init limit:i(p5, 0, 1)
	iRefDist init limit:i(p6, .1, 10)

	; Calculate the speed of sound
	iSoundSpeed init 331 + (.6 * iTemperature) + (.01 * iHumidity)

	; Send the data to global channels
	chnset(iTemperature, "Config.Temperature")
	chnset(iHumidity, "Config.Humidity")
	chnset(iRefDist, "Config.RefDist")
	chnset(iSoundSpeed, "Config.SoundSpeed")
endin

; Master output
; p4 = iDcRemove (0|1)
instr Master
	; Read the instrument parameters
	iDcRemove = abs:i(p4)

	; Read the audio inputs
	aDelLeft, aDelRight SceneRecvS "MasterDelay"
	aRevLeft, aRevRight SceneRecvS "MasterReverb"
	aRawLeft, aRawRight SceneRecvS "Master"

	; LOOK preprocessing of the bus signals
	aDelPreL = aDelLeft
	aDelPreR = aDelRight
	aRevPreL = aRevLeft
	aRevPreR = aRevRight
	aRawPreL = aRawLeft
	aRawPreR = aRawRight

	; LOOK AUTOMATE Volume, filter and stereo width automation
	; Global
	kVolAuto = 1
	kLpfAuto = (sr * .48)
	kHpfAuto = 20
	kWidthAuto = 1

	; Automations for the raw signals
	kRawVolAuto = 1
	kRawLpfAuto = (sr * .48)
	kRawHpfAuto = 20
	kRawWidthAuto = 1

	; Reverb automation
	kRevVolAuto = 1
	kRevLpfAuto = (sr * .48)
	kRevHpfAuto = 20
	kRevWidthAuto = 1

	; Delay automation
	kDelVolAuto = 1
	kDelLpfAuto = (sr * .48)
	kDelHpfAuto = 20
	kDelWidthAuto = 1
	; No need to edit below

	; Rescale the width automations
	kWidthAuto = (1 - kWidthAuto) / 2
	kRawWidthAuto = (1 - kRawWidthAuto) / 2
	kRevWidthAuto = (1 - kRevWidthAuto) / 2
	kDelWidthAuto = (1 - kDelWidthAuto) / 2

	; Apply the automations
	; Raw signal automation
	aRawFiltL = butterhp(butterlp((aRawPreL * kRawVolAuto), kRawLpfAuto), \
		kRawHpfAuto)
	aRawFiltR = butterhp(butterlp((aRawPreR * kRawVolAuto), kRawLpfAuto), \
		kRawHpfAuto)
	aRawOutL = ntrpol:a(aRawFiltL, aRawFiltR, kRawWidthAuto)
	aRawOutR = ntrpol:a(aRawFiltR, aRawFiltL, kRawWidthAuto)

	; Reverb automation
	aRevFiltL = butterhp(butterlp((aRevPreL * kRevVolAuto), kRevLpfAuto), \
		kRevHpfAuto)
	aRevFiltR = butterhp(butterlp((aRevPreR * kRevVolAuto), kRevLpfAuto), \
		kRevHpfAuto)
	aRevOutL = ntrpol:a(aRevFiltL, aRevFiltR, kRevWidthAuto)
	aRevOutR = ntrpol:a(aRevFiltR, aRevFiltL, kRevWidthAuto)

	; Delay automation
	aDelFiltL = butterhp(butterlp((aDelPreL * kDelVolAuto), kDelLpfAuto), \
		kDelHpfAuto)
	aDelFiltR = butterhp(butterlp((aDelPreR * kDelVolAuto), kDelLpfAuto), \
		kDelHpfAuto)
	aDelOutL = ntrpol:a(aDelFiltL, aDelFiltR, kDelWidthAuto)
	aDelOutR = ntrpol:a(aDelFiltR, aDelFiltL, kDelWidthAuto)

	; Now sum the individual parts and apply overall automation
	aSumL = aRawOutL + aDelOutL + aRevOutL
	aSumR = aRawOutR + aDelOutR + aRevOutR
	aFiltL = butterhp(butterlp((aSumL * kVolAuto), kLpfAuto), kHpfAuto)
	aFiltR = butterhp(butterlp((aSumR * kVolAuto), kLpfAuto), kHpfAuto)
	aMixL = ntrpol:a(aFiltL, aFiltR, kWidthAuto)
	aMixR = ntrpol:a(aFiltR, aFiltL, kWidthAuto)

	; LOOK post process the mixed signals
	aOutL = aMixL
	aOutR = aMixR

	; Apply DC offset removal if desired
	if (iDcRemove >0) then
		aOutL = dcblock2(aOutL)
		aOutR = dcblock2(aOutR)
	endif

	; Now output the overall audio
	outs(aOutL, aOutR)
endin

; Simple stereo delay
; p4 = iLeftDist, p5 = iRightDist, p6 = iLeftFeedback(0-1),
; p7 = iRightFeedback(0-1), p8 = iLeftDamp(100-20000),
; p9 = iRightDamp(100-20000), p10 = iRevSend(0-1)
instr DelayStereo
	; Read the instrument parameters
	; Make sure parameters are in range
	iLeftDist init abs:i(p4)
	iRightDist init abs:i(p5)
	iLeftFeedback init limit:i(p6, 0, 1)
	iRightFeedback init limit:i(p7, 0, 1)
	iLeftDamp init limit:i(p8, 100, 20000)
	iRightDamp init limit:i(p8, 100, 20000)
	iRevSend init limit:i(p10, 0, 1)

	; Get basic constants
	iSoundSpeed init chnget:i("Config.SoundSpeed")
	if (iSoundSpeed == 0) then
		iSoundSpeed = 343
	endif

	; Calculate actual delay parameters
	iDelTimeLeft init iLeftDist / iSoundSpeed
	iDelTimeRight init iRightDist / iSoundSpeed
	iVolFacLeft, iLpfLeft SceneDist iLeftDist
	iVolFacRight, iLpfRight SceneDist iRightDist
	iLpfLeft = iLeftDamp * (iLpfLeft / 20000)
	iLpfRight = iRightDamp * (iLpfRight / 20000)

	; Read the audio inputs
	aInL, aInR SceneRecvS "Delay"

	; Run the delays
	aDelLeft init 0
	aDelRight init 0
	aDelLeft = butterlp(delay((aInL + (aDelRight * iRightFeedback)), \
		iDelTimeLeft), iLpfLeft)
	aDelRight = butterlp(delay((aInR + (aDelLeft * iLeftFeedback)), \
		iDelTimeRight), iLpfRight)
	
	; Send the audio
	aOutL = dcblock2(aDelLeft)
	aOutR = dcblock2(aDelRight)
	
	if (iRevSend != 0) then
		SceneSendS(aOutL, aOutR, iRevSend, "Reverb")
	endif
	
	SceneSendS(aOutL, aOutR, 1, "MasterDelay")
endin

; Realistic delay, with either stereo or fake 2D mode
; p4 = iMode(0|1), p5-8 = Distance(.1-100), p9-12 = Volume(0-1),
; p13-16 = Feedback(.0001-.999), p17-20 = LowpassCutoff(100-(sr * .49)),
; p21 = ReverbSend(0-1)
instr DelayReal
	; Read the delay parameters
	iMode init limit:i(round:i(p4), 0, 1)
	iLeftDist init limit:i(abs:i(p5), .1, 100)
	iRightDist init limit:i(abs:i(p6), .1, 100)
	iFrontDist init limit:i(abs:i(p7), .1, 100)
	iBackDist init limit:i(abs:i(p8), .1, 100)
	iLeftVol init limit:i(p9, 0, 1)
	iRightVol init limit:i(p10, 0, 1)
	iFrontVol init limit:i(p11, 0, 1)
	iBackVol init limit:i(p12, 0, 1)
	iLeftFb init limit:i(p13, .0001, .9999)
	iRightFb init limit:i(p14, .0001, .9999)
	iFrontFb init limit:i(p15, .0001, .9999)
	iBackFb init limit:i(p16, .0001, .9999)
	iLeftLpf init limit:i(p17, 100, (sr * .499))
	iRightLpf init limit:i(p18, 100, (sr * .499))
	iFrontLpf init limit:i(p19, 100, (sr * .499))
	iBackLpf init limit:i(p20, 100, (sr * .499))
	iRevSend init limit:i(p21, 0, 1)

	; Send the width and depth to channels
	iWidth init iLeftDist + iRightDist
	iDepth init iFrontDist + iBackDist
	chnset((iWidth), "Config.Width")
	chnset((iDepth), "Config.Depth")

	; Get the listener position
	kListenX, kListenY SceneGetListener

	; Read the audio inputs
	aIn1 init 0
	aIn2 init 0
	aIn3 init 0
	aIn4 init 0
	if (iMode == 0) then ; stereo
		aIn1, aIn2 SceneRecvS "DelayS"
	else ; quad mode
		aIn1, aIn2, aIn3, aIn4 SceneRecvQ "DelayQ"
	endif

	; Get basic info
	if (chnget:i("Config.SoundSpeed") == 0) then
		iSpeedOfSound init 343
	else
		iSpeedOfSound = chnget:i("Config.SoundSpeed")
	endif

	; Calculate delay times
	iDelMaxX init iWidth / iSpeedOfSound * 1000
	iDelMaxY init iDepth / iSpeedOfSound * 1000
	kDistRight = iWidth - kListenX
	kDistBack = iDepth - kListenY
	kDelTime1 = kListenX / iSpeedOfSound * 1000
	kDelTime2 = kDistRight / iSpeedOfSound * 1000
	kDelTime3 = kListenY / iSpeedOfSound * 1000
	kDelTime4 = kDistBack / iSpeedOfSound * 1000
	
	; Calculate the lowpass filters and volume decrease
	iCompVol init 30 ; Compensation volume for delay inputs
	kVolFac1, kDamp1 SceneDist kListenX
	kVolFac2, kDamp2 SceneDist kDistRight
	kVolFac3, kDamp3 SceneDist kListenY
	kVolFac4, kDamp4 SceneDist kDistBack
	kVol1 = kVolFac1 * iLeftVol * iCompVol
	kVol2 = kVolFac2 * iRightVol * iCompVol
	kVol3 = kVolFac3 * iFrontVol * iCompVol
	kVol4 = kVolFac4 * iBackVol * iCompVol
	kLpf1 = iLeftLpf * (kDamp1 / (sr * .499))
	kLpf2 = iRightLpf * (kDamp2 / (sr * .499))
	kLpf3 = iFrontLpf * (kDamp3 / (sr * .499))
	kLpf4 = iBackLpf * (kDamp4 / (sr * .499))

	; Initialise the audio signals
	aDel1 init 0
	aDel2 init 0
	aDel3 init 0
	aDel4 init 0
	aFrontL init 0
	aFrontR init 0
	aBackL init 0
	aBackR init 0

	; Run the delays
	aDel1 = butterlp(vdelay(((aIn1 + (aDel2 * iRightFb)) * kVol1), kDelTime1, \
		iDelMaxX), kLpf1)
	aDel2 = butterlp(vdelay(((aIn2 + (aDel1 * iLeftFb)) * kVol2), kDelTime2, \
		iDelMaxX), kLpf2)
	if (iMode != 0) then
		aDel3 = butterlp(vdelay(((aIn3 + (aDel4 * iBackFb)) * kVol3), kDelTime3, \
			iDelMaxY), kLpf3)
		aDel4 = butterlp(vdelay(((aIn4 + (aDel3 * iFrontFb)) * kVol4), \
			kDelTime4, iDelMaxY), kLpf4)

		; Convert to B-format
		aW1, aX1, aY1, aZ1 bformenc1 aDel3, 0, 15
		aW2, aX2, aY2, aZ2 bformenc1 aDel4, 180, -15
		aFrontL, aFrontR bformdec1 1, aW1, aX1, aY1, aZ1
		aBackL, aBackR bformdec1 1, aW2, aX2, aY2, aZ2
	endif

	; Sum the outputs
	aOutL = aDel1 + aFrontL + aBackL + (aIn1 * iLeftVol) + ((aIn3 * iFrontVol) \
		+ (aIn4 * iBackVol)) * .5
	aOutR = aDel2 + aFrontR + aBackR + (aIn2 * iRightVol) + ((aIn3 * \
		iFrontVol) + (aIn4 * iBackVol)) * .5

	; Send the audio outputs
	if (iRevSend != 0) then
		a0 init 0
		SceneReverbS(aDel1, a0, iRevSend, .1, kListenX, "Reverb", 1)
		SceneReverbS(a0, aDel2, iRevSend, (iWidth - .1), kListenX, "Reverb", 1)
	endif

	SceneSendS(aOutL, aOutR, 1, "MasterDelay")
endin

; Stereo reverb using reverbsc
; p4 = iFeedback (0-1), p5 = iCutoff (200 - (sr * .499)),
; p6 = iModulation (0-10), p7 = iHpf (20-400)
instr ReverbStereo
	; Read the instrument parameters
	iFeedback init limit:i(p4, .001, .999)
	iCutoff init limit:i(p5, 200, (sr * .499))
	iModulation init limit:i(p6, 0, 10)
	iHpf init limit:i(p7, 20, 400)

	; Read the audio inputs
	aInL, aInR SceneRecvS "Reverb"

	; Initialise the audio outputs
	aOutL init 0
	aOutR init 0
	
	; Run the reverb and highpass the output
	aRevL, aRevR reverbsc aInL, aInR, iFeedback, iCutoff, sr, iModulation
	aOutL = butterhp(aRevL, iHpf)
	aOutR = butterhp(aRevR, iHpf)

	; Send the output to master
	SceneSendS(aOutL, aOutR, 1, "MasterReverb")
endin

; 3D reverb (for binaural 3D only)
instr Reverb3D
endin

;=======================================

; LOOK SOURCE Run your audio sources here

; Test instrument
instr Test
	; Produce a simple sawtooth
	kEnv = linseg:k(0, .01, 1, (p3 - .02), 1, .01, 0) * .5
	aOsc = vco2(kEnv, 220)

	; Set up the listener and movement
	iWidth = chnget:i("Config.Width")
	iDepth = chnget:i("Config.Depth")
	iListenerX init (iWidth / 2)
	iListenerY init (iDepth / 3)
	SceneSetListener iListenerX, iListenerY

	; Set start and end point for the movement
	iStartX = limit:i((iListenerX - 8), .1, iListenerX)
	iStartY = limit:i((iListenerY - 3), .1, iListenerY)
	iEndX = limit:i((iListenerX + 8), iListenerX, (iWidth - 1))
	iEndY = limit:i((iListenerY - 6), .1, iListenerY)
	kX = line:k(iStartX, p3, iEndX)
	kY = line:k(iStartY, p3, iEndY)

	; Now pan the audio
	aOutL, aOutR ScenePan aOsc, kX, kY, 1

	; Send the audio out
	iDelSend init 4
	iRevSend init .4
	SceneDelayQ(aOutL, aOutR, iDelSend, kX, kY, "DelayQ")
	SceneReverbS(aOutL, aOutR, iRevSend, kX, kY, "Reverb")
	SceneSendS(aOutL, aOutR, 1, "Master")
endin

;=======================================

; LOOK SCENE Instrument to play the whole scene
instr PlayScene
	; Calculate running time
	iSourceLen init p3
	iFxLen init (p3 + 10 - .01)
	xtratim(10) ; 10 extra seconds to allow reverb and delay to subside

	; Run global instruments
	; Configuration for basic conditions
	; p4 = Temperatur in Celsius (-40 to 50), p5 = Humidity (0 to 1),
	; p6 = Reference distance in meters (.1 to 10)
	schedule("Config", 0, .01, 20, .1, 1)

	; Master output
	; p4 = DC remove: 0=no DC remove, 1=remove DC offset
	schedule("Master", .01, iFxLen, 1)

	; Stereo delay
	; p4 = Left distance in meters, p5 = right distance in meters,
	; p6 = left feedback (0 to 1), p7 = right feedback (0 to 1),
	; p8 = left damping cutoff in Hz (100 to 20000),
	; pp = right damping cutoff in Hz (100 to 20000),
	; p10 = reverb send (0 to 1)
	;schedule("DelayStereo", .01, iFxLen, , , , , , , )

	; Realistic delay, with either stereo or fake 2D mode
	; p4 = iMode (0|1), p5-8 = Distance (.1-100), p9-12 = Volume (0-1),
	; p13-16 = Feedback (.0001-.999), p17-20 = LowpassCutoff
	; (100-(sr * .49)), p21 = ReverbSend (0-1)
	;schedule("DelayReal", .01, iFxLen, , , , , , , , , , , , , , , , , , )
	schedule("DelayReal", .01, iFxLen, 1, 23, 37, 17, 31, 1, 1, 1, 1, \
		.5, .3, .4, .6, 24000, 24000, 12000, 24000, .2)
	
	; Stereo reverb
	; p4 = iFeedback (0-1), p5 = iCutoff (200 - (sr * .499)),
	; p6 = iModulation (0-10), p7 = iHpf (20-400)
	;schedule("ReverbStereo", .01, iFxLen, , , , )
	schedule("ReverbStereo", .01, iFxLen, .7, 18000, 1, 80)

	; LOOK Run the audio sources
	schedule("Test", .01, 2)
	schedule("Test", 2.5, 2)
	schedule("Test", 5, 2)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"PlayScene" 0 7.5
e
</CsScore>
</CsoundSynthesizer>
