/*
SceneDelayS - Send to a Real Delay in stereo mode

DESCRIPTION
This opcode sends audio to a DelayReal in stereo mode. It uses a delay bus.
The default bus name to work with DelayReal in stereo mode is DelayS .
This opcode requires SceneDist.

SYNTAX
SceneDelayS aInL, aInR, iSendVol, iX, iY, SbusName
SceneDelayS aInL, aInR, kSendVol, kX, kY, SbusName

INITIALIZATION
iSendVol - Send volume to the delay, in the range 0 to 100
iX, iY - X and Y coordinates of the audio source
SbusName - Name of the delay bus, the default name is DelayS

PERFORMANCE
aInL, aInR - The audio inputs to the send bus
kSendVol - Send volume to the delay, in the range 0 to 100
kX, kY - X and Y coordinates of the audio source

CREDITS
Author: Jeanette C.
*/

opcode SceneDelayS, 0, aaiiiS
	aInL, aInR, iSendVol, iX, iY, SbusName xin

	; Initialisation and setup
	iSendVol = limit:i(iSendVol, 0, 100)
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

	; Calculate the predelays
	iDelTime1 = iX / iSpeedOfSound
	iDelTime2 = (iWidth - iX) / iSpeedOfSound
	iVolFac1, iLpf1 SceneDist iX
	iVolFac2, iLpf2 SceneDist (iWidth - iX)

	; Sum the inputs
	aIn = (aInL + aInR) * iSendVol

	; Run the delays
	aSend1 = butterlp(delay((aIn * iVolFac1), iDelTime1), iLpf1)
	aSend2 = butterlp(delay((aIn * iVolFac2), iDelTime2), iLpf2)

	; Send the audio
	chnmix(aSend1, Schannel1)
	chnmix(aSend2, Schannel2)
endop

opcode SceneDelayS, 0, aakkkS
	aInL, aInR, kSendVol, kX, kY, SbusName xin

	; Initialisation and setup
	kSendVol = limit:k(kSendVol, 0, 100)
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

	; Calculate the predelays
	iDelMaxX init iWidth / iSpeedOfSound * 1000
	kDelTime1 = kX / iSpeedOfSound * 1000
	kDelTime2 = (iWidth - kX) / iSpeedOfSound * 1000
	kVolFac1, kLpf1 SceneDist kX
	kVolFac2, kLpf2 SceneDist (iWidth - kX)

	; Sum the inputs
	aIn = (aInL + aInR) * kSendVol

	; Run the delays
	aSend1 = butterlp(vdelay((aInL * kSendVol * kVolFac1), kDelTime1, iDelMaxX), kLpf1)
	aSend2 = butterlp(vdelay((aInR * kSendVol * kVolFac2), kDelTime2, iDelMaxX), kLpf2)

	; Send the audio
	chnmix(aSend1, Schannel1)
	chnmix(aSend2, Schannel2)
endop
