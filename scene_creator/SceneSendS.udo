/*
SceneSendS - Stereo send with send volume

DESCRIPTION
Send two audio signals through Csound channels with volume control.

SYNTAX
SceneSendS aInL, aInR, iVolume, SbusName[, iMix, iLeftDist, iRightDist]
SceneSendS aInL, aInR kVolume, SbusName[, iMix, kListDist, krightDist]

INITIALIZATION
iVolume - Send volume for both signals
SbusName - base name of the "bus" to send to. Will be send to channels
iMix (optional) - If this is 1, the signals will be mixed to the channels,
	Scene.Name.Left and Scene.Name.Right
	If this is 0 the signals will be sent, overwriting the channel.
	(default: 1)
iLeftDist (optional) - Distance of left side, a predelay
	(default: 0)
iRightDist (optional) - Distance of right side, a predelay
	(default: 0)

PERFORMANCE
aInL, aInR - Left and right audio inputs
kVolume - Send volume for both signals
kLeftDist (optional) - Distance of left side, a predelay
	(default: 0)
kRightDist (optional) - Distance of right side, a predelay
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode SceneSendS, 0, aaiSpoo
	aInL, aInR, iVolume, SbusName, iMix, iLeftDist, iRightDist xin

	; Setup and initialisation
	SleftChannel = strcat("Scene.", strcat(SbusName, ".Left"))
	SrightChannel = strcat("Scene.", strcat(SbusName, ".Right"))
	iMix = round:i(limit:i(iMix, 0, 1))
	iLeftDist = abs:i(iLeftDist)
	iRightDist = abs:i(iRightDist)

	; Get the speed of sound
	iSpeedOfSound = chnget:i("Config.SoundSpeed")
	if (iSpeedOfSound == 0) then
		iSpeedOfSound = 343 ; default
	endif

	; Now use the optional predelays
	if (iLeftDist >0) then
		aOutL = delay(aInL, (iLeftDist / iSpeedOfSound))
	else
		aOutL = aInL
	endif

	if (iRightDist >0) then
		aOutR = delay(aInR, (iRightDist / iSpeedOfSound))
	else
		aOutR = aInR
	endif

	if (iMix == 0) then ; send/overwrite
		chnset((aOutL * iVolume), SleftChannel)
		chnset((aOutR * iVolume), SrightChannel)
	else ; mix to the channel
		chnmix((aOutL * iVolume), SleftChannel)
		chnmix((aOutR * iVolume), SrightChannel)
	endif
endop

opcode SceneSendS, 0, aaKSpOO
	aInL, aInR, kVolume, SbusName, iMix, kLeftDist, kRightDist xin

	; Setup and initialisation
	SleftChannel = strcat("Scene.", strcat(SbusName, ".Left"))
	SrightChannel = strcat("Scene.", strcat(SbusName, ".Right"))
	iMix = round:i(limit:i(iMix, 0, 1))
	kLeftDist = abs:k(kLeftDist)
	kRightDist = abs:k(kRightDist)

	; Get the speed of sound
	iSpeedOfSound = chnget:i("Config.SoundSpeed")
	if (iSpeedOfSound == 0) then
		iSpeedOfSound = 343 ; default
	endif

	; Now use the optional predelays
	if (kLeftDist >0) then
		aOutL = vdelay(aInL, (kLeftDist / iSpeedOfSound * 1000), 5000)
	else
		aOutL = aInL
	endif

	if (kRightDist >0) then
		aOutR = vdelay(aInR, (kRightDist / iSpeedOfSound * 1000), 5000)
	else
		aOutR = aInR
	endif

	if (iMix == 0) then ; send/overwrite
		chnset((aOutL * kVolume), SleftChannel)
		chnset((aOutR * kVolume), SrightChannel)
	else ; mix to the channel
		chnmix((aOutL * kVolume), SleftChannel)
		chnmix((aOutR * kVolume), SrightChannel)
	endif
endop
