/*
SceneReverbS - Send to a stereo reverb

DESCRIPTION
This opcode sends audio to a stereo reverb, or any other stereo bus.
The default bus name to work with the ReverbStereo instrument is Reverb .
This opcode requires SceneDist.

SYNTAX
SceneReverbS aInL, aInR, iSendVol, iX, iY, SbusName[, iNoDelay]
SceneReverbS aInL, aInR, kSendVol, kX, kY, SbusName[, iNoDelay]

INITIALIZATION
iSendVol - Send volume to the bus, in the range 0 to 100
iX, iY - X and Y coordinates of the audio source
SbusName - Name of the audio bus, the default name for reverb is Reverb
iNoDelay - Whether or not to send with a predelay, where:
	0 = Use a delay
	1 = Don't use a delay
	(default: 0)

PERFORMANCE
aInL, aInR - The audio inputs to the send bus
kSendVol - Send volume to the bus, in the range 0 to 100
kX, kY - X and Y coordinates of the audio source

CREDITS
Author: Jeanette C.
*/

opcode SceneReverbS, 0, aaiiiSo
	aInL, aInR, iSendVol, iX, iY, SbusName, iNoDelay xin

	; Initialisation and setup
	iSendVol = limit:i(iSendVol, 0, 100)
	iVolComp init 40
	Schannel1 = strcat("Scene.", strcat(SbusName, ".Left"))
	Schannel2 = strcat("Scene.", strcat(SbusName, ".Right"))
	aSend1 init 0 ; The left send
	aSend2 init 0 ; The right send

	; Get basic info
	if (chnget:i("Config.SoundSpeed") == 0) then
		iSpeedOfSound init 343
	else
		iSpeedOfSound init chnget:i("Config.SoundSpeed")
	endif

	; Room details
	iWidth init chnget:i("Config.Width")
	iDepth init chnget:i("Config.Depth")

	; Now limit the x and y coordinates to resonable values
	iX = limit:i(iX, .1, (iWidth - .1))
	iY = limit:i(iY, .1, (iDepth - .1))
	iVolLeft = linlin:i(iX, .1, 1, .1, (iWidth - .1)) * iSendVol
	iVolRight = linlin:i(iX, 1, .1, .1, (iWidth - .1)) * 1.4 * iSendVol

	; Calculate the predelays
	iDelTime1 = iX / iSpeedOfSound
	iDelTime2 = (iWidth - iX) / iSpeedOfSound
	iVolFac1, iLpf1 SceneDist iX
	iVolFac2, iLpf2 SceneDist (iWidth - iX)

	; Run the delays
	if (iNoDelay == 0) then ; use a delay
		aSend1 = delay((aInL * iVolFac1), iDelTime1)
		aSend2 = delay((aInR * iVolFac2), iDelTime2)
	else ; don't use a predelay
		aSend1 = aInL * iVolFac1
		aSend2 = aInR * iVolFac2
	endif

	; Now adjust with side specific send volume
	aSend1 *= iVolLeft * iVolComp
	aSend2 *= iVolRight * iVolComp

	; Send the audio
	chnmix(aSend1, Schannel1)
	chnmix(aSend2, Schannel2)
endop

opcode SceneReverbS, 0, aakkkSo
	aInL, aInR, kSendVol, kX, kY, SbusName, iNoDelay xin

	; Initialisation and setup
	kSendVol = limit:k(kSendVol, 0, 100)
	iVolComp init 40
	Schannel1 = strcat("Scene.", strcat(SbusName, ".Left"))
	Schannel2 = strcat("Scene.", strcat(SbusName, ".Right"))
	aSend1 init 0 ; The left send
	aSend2 init 0 ; The right send

	; Get basic info
	if (chnget:i("Config.SoundSpeed") == 0) then
		iSpeedOfSound init 343
	else
		iSpeedOfSound init chnget:i("Config.SoundSpeed")
	endif

	; Room details
	iWidth init chnget:i("Config.Width")
	iDepth init chnget:i("Config.Depth")

	; Now limit the x and y coordinates to resonable values
	kX = limit:k(kX, .1, (iWidth - .1))
	kY = limit:k(kY, .1, (iDepth - .1))
	kVolLeft = linlin:k(kX, .1, 1, .1, (iWidth - .1)) * kSendVol
	kVolRight = linlin:k(kX, 1, .1, .1, (iWidth - .1)) * 1.4 * kSendVol

	; Calculate the predelays
	iDelMaxX = iWidth / iSpeedOfSound * 1000
	kDelTime1 = kX / iSpeedOfSound * 1000
	kDelTime2 = (iWidth - kX) / iSpeedOfSound * 1000
	kVolFac1, kLpf1 SceneDist kX
	kVolFac2, kLpf2 SceneDist (iWidth - kX)

	; Run the delays
	if (iNoDelay == 0) then ; use a delay
		aSend1 = vdelay((aInL * kVolFac1), kDelTime1, iDelMaxX)
		aSend2 = vdelay((aInR * kVolFac2), kDelTime2, iDelMaxX)
	else ; don't use a predelay
		aSend1 = aInL * kVolFac1
		aSend2 = aInR * kVolFac2
	endif

	; Now adjust with side specific send volume
	aSend1 *= kVolLeft * iVolComp
	aSend2 *= kVolRight * iVolComp

	; Send the audio
	chnmix(aSend1, Schannel1)
	chnmix(aSend2, Schannel2)
endop
