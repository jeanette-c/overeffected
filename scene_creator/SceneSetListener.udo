/*
SceneSetListener - Set or send the coordinates of the listener

DESCRIPTION
This opcode copies the coordinates of the listener to two channels, so they
are available throughout the orchestra. They are easily retrieved by
SceneGetListener .

SYNTAX
SceneSetListener iListenerX, iListenerY[, iListenerZ]
SceneSetListener kListenerX, kListenerY[, kListenerZ]

INITIALIZATION
iListenerX, iListenerY, iListenerZ - The coordinates of the listener. The Z
	coordinate is optional

PERFORMANCE
kListenerX, kListenerY, kListenerZ - The coordinates of the listener. The Z
	coordinate is optional

CREDITS
Author: Jeanette C.
*/

opcode SceneSetListener, 0, iio
	iListenerX, iListenerY, iListenerZ xin

	; Send the coordinates to the channels
	chnset(iListenerX, "Config.ListenerX")
	chnset(iListenerY, "Config.ListenerY")
	chnset(iListenerZ, "Config.ListenerZ")
endop

opcode SceneSetListener, 0, kkO
	kListenerX, kListenerY, kListenerZ xin

	; Send the coordinates to the channels
	chnset(kListenerX, "Config.ListenerX")
	chnset(kListenerY, "Config.ListenerY")
	chnset(kListenerZ, "Config.ListenerZ")
endop
