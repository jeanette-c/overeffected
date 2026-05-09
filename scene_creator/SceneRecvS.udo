/*
SceneRecvS - Receive audio from a stereo bus

DESCRIPTION
Receive audio from a stereo bus, which is two Csound channels.

SYNTAX
aOutL, aOutR SceneRecvS SbusName[, iClear]

INITIALIZATION
SbusName - Name of the bus, the Csound channels will be called
	Scene.Name.Left and Scene.Name.Right
iClear (optional) - Clear the channels after receiving the audio, necessary,
	if inputs are mixed to the channels.
	0 = Don't clear
	1 = clear
	(default: 1)

PERFORMANCE
aOutL, aOutR - The audio outputs

CREDITS
Author: Jeanette C.
*/

opcode SceneRecvS, aa, Sp
	SbusName, iClear xin

	; Initialisation and setup
	iClear = round:i(limit:i(iClear, 0, 1))
	SleftChannel = strcat("Scene.", strcat(SbusName, ".Left"))
	SrightChannel = strcat("Scene.", strcat(SbusName, ".Right"))

	aOutL = chnget:a(SleftChannel)
	aOutR = chnget:a(SrightChannel)
	denorm(aOutL, aOutR)

	if (iClear >0) then
		chnclear(SleftChannel)
		chnclear(SrightChannel)
	endif

	; Output the audio
	xout(aOutL, aOutR)
endop
