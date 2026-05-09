/*
SceneRecvQ - Receive audio from a 4-channel bus

DESCRIPTION
Receive audio from a 4-channel bus, which is four Csound channels.

SYNTAX
aOut1, aOut2, aOut3, aOut4 SceneRecvQ SbusName[, iClear]

INITIALIZATION
SbusName - Name of the bus, the Csound channels will be called
	Scene.Name.In1 to Scene.Name.In4
iClear (optional) - Clear the channels after receiving the audio, necessary,
	if inputs are mixed to the channels.
	0 = Don't clear
	1 = clear
	(default: 1)

PERFORMANCE
aOut1, aOut2, aOut3, aOut4 - the audio outputs

CREDITS
Author: Jeanette C.
*/

opcode SceneRecvQ, aaaa, Sp
	SbusName, iClear xin

	; Initialisation and setup
	iClear = round:i(limit:i(iClear, 0, 1))
	Schannel1 = strcat("Scene.", strcat(SbusName, ".In1"))
	Schannel2 = strcat("Scene.", strcat(SbusName, ".In2"))
	Schannel3 = strcat("Scene.", strcat(SbusName, ".In3"))
	Schannel4 = strcat("Scene.", strcat(SbusName, ".In4"))

	; Get the audio
	aOut1 = chnget:a(Schannel1)
	aOut2 = chnget:a(Schannel2)
	aOut3 = chnget:a(Schannel3)
	aOut4 = chnget:a(Schannel4)
	denorm(aOut1, aOut2, aOut3, aOut4)

	if (iClear >0) then
		chnclear(Schannel1)
		chnclear(Schannel2)
		chnclear(Schannel3)
		chnclear(Schannel4)
	endif

	; Output the audio
	xout(aOut1, aOut2, aOut3, aOut4)
endop
