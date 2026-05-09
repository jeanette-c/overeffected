/*
SceneDelayQ - Send to a Real Delay in quad mode

DESCRIPTION
This opcode sends audio to a DelayReal in quad mode, fake 2d. It uses a delay
bus. The default bus name to work with DelayReal in quad mode is DelayQ .
This opcode requires SceneDist.

SYNTAX
SceneDelayQ aInL, aInR, iSendVol, iX, iY, SbusName
SceneDelayQ aInL, aInR, kSendVol, kX, kY, SbusName

INITIALIZATION
iSendVol - Send volume to the delay, in the range 0 to 100
iX, iY - X and Y coordinates of the audio source
SbusName - Name of the delay bus, the default name is DelayQ

PERFORMANCE
aInL, aInR - The audio inputs to the send bus
kSendVol - Send volume to the delay, in the range 0 to 100
kX, kY - X and Y coordinates of the audio source

CREDITS
Author: Jeanette C.
*/

opcode SceneDelayQ, 0, aaiiiS
	aInL, aInR, iSendVol, iX, iY, SbusName xin

	; Initialisation and setup
	iSendVol = limit:i(iSendVol, 0, 100)
	Schannel1 = strcat("Scene.", strcat(SbusName, ".In1"))
	Schannel2 = strcat("Scene.", strcat(SbusName, ".In2"))
	Schannel3 = strcat("Scene.", strcat(SbusName, ".In3"))
	Schannel4 = strcat("Scene.", strcat(SbusName, ".In4"))

	; Initialisae the audio outputs
	aSend1 init 0
	aSend2 init 0
	aSend3 init 0
	aSend4 init 0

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

	; Calculate the predelays
	iDelTime1 = iX / iSpeedOfSound
	iDelTime2 = (iWidth - iX) / iSpeedOfSound
	iDelTime3 = iY / iSpeedOfSound
	iDelTime4 = (iDepth - iY) / iSpeedOfSound
	iVolFac1, iLpf1 SceneDist iX
	iVolFac2, iLpf2 SceneDist (iWidth - iX)
	iVolFac3, iLpf3 SceneDist iY
	iVolFac4, iLpf4 SceneDist (iDepth - iY)

	; Sum the audio inputs
	aIn = (aInL + aInR) * iSendVol

	; Run the delays
	aSend1 = butterlp(delay((aIn * iVolFac1), iDelTime1), iLpf1)
	aSend2 = butterlp(delay((aIn * iVolFac2), iDelTime2), iLpf2)
	aSend3 = butterlp(delay((aIn * iVolFac3), iDelTime3), iLpf3)
	aSend4 = butterlp(delay((aIn * iVolFac4), iDelTime4), iLpf4)

	; Send the audio
	chnmix(aSend1, Schannel1)
	chnmix(aSend2, Schannel2)
	chnmix(aSend3, Schannel3)
	chnmix(aSend4, Schannel4)
endop

opcode SceneDelayQ, 0, aakkkS
	aInL, aInR, kSendVol, kX, kY, SbusName xin

	; Initialisation and setup
	kSendVol = limit:k(kSendVol, 0, 100)
	Schannel1 = strcat("Scene.", strcat(SbusName, ".In1"))
	Schannel2 = strcat("Scene.", strcat(SbusName, ".In2"))
	Schannel3 = strcat("Scene.", strcat(SbusName, ".In3"))
	Schannel4 = strcat("Scene.", strcat(SbusName, ".In4"))

	; Initialisae the audio outputs
	aSend1 init 0
	aSend2 init 0
	aSend3 init 0
	aSend4 init 0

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

	; Calculate the predelays
	iDelMaxX init iWidth / iSpeedOfSound * 1000
	iDelMaxY init iDepth / iSpeedOfSound * 1000
	kDelTime1 = kX / iSpeedOfSound * 1000
	kDelTime2 = (iWidth - kX) / iSpeedOfSound * 1000
	kDelTime3 = kY / iSpeedOfSound * 1000
	kDelTime4 = (iDepth - kY) / iSpeedOfSound * 1000
	kVolFac1, kLpf1 SceneDist kX
	kVolFac2, kLpf2 SceneDist (iWidth - kX)
	kVolFac3, kLpf3 SceneDist kY
	kVolFac4, kLpf4 SceneDist (iDepth - kY)

	; Sum the audio inputs
	aIn = (aInL + aInR) * kSendVol

	; Run the delays
	aSend1 = butterlp(vdelay((aIn * kVolFac1), kDelTime1, iDelMaxX), kLpf1)
	aSend2 = butterlp(vdelay((aIn * kVolFac2), kDelTime2, iDelMaxX), kLpf2)
	aSend3 = butterlp(vdelay((aIn * kVolFac3), kDelTime3, iDelMaxY), kLpf3)
	aSend4 = butterlp(vdelay((aIn * kVolFac4), kDelTime4, iDelMaxY), kLpf4)

	; Send the audio
	chnmix(aSend1, Schannel1)
	chnmix(aSend2, Schannel2)
	chnmix(aSend3, Schannel3)
	chnmix(aSend4, Schannel4)
endop
