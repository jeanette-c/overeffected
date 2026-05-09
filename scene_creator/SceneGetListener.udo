/*
SceneGetListener - Get the coordinates of the listener

DESCRIPTION
This opcode retrieves the coordinates of the listener in a scene as set by
SceneSetListener. This opcode has two versions, one running at i-rate
for a static listener and one running at k-rate for a moving listener.

SYNTAX
iListenerX, iListenerY[, iListenZ] SceneGetListener
kListenerX, kListenerY[, kListenZ] SceneGetListener

INITIALIZATION
iListenerX, iListenerY, iListenZ - The coordinates of the listener. The Z
	coordinate is optional

PERFORMANCE
kListenerX, kListenerY, kListenZ - The listeners coordinates. The Z coordinate
	is optional

CREDITS
Author: Jeanette C.
*/

opcode SceneGetListener, ii, 0
	; Retrieve the coordinates from the channels
	iListenerX = chnget:i("Config.ListenerX")
	iListenerY = chnget:i("Config.ListenerY")

	; Output the coordinates
	xout(iListenerX, iListenerY)
endop

opcode SceneGetListener, kk, 0
	; Retrieve the coordinates from the channels
	kListenerX = chnget:k("Config.ListenerX")
	kListenerY = chnget:k("Config.ListenerY")

	; Output the coordinates
	xout(kListenerX, kListenerY)
endop

opcode SceneGetListener, iii, 0
	; Retrieve the coordinates from the channels
	iListenerX = chnget:i("Config.ListenerX")
	iListenerY = chnget:i("Config.ListenerY")
	iListenerZ = chnget:i("Config.ListenerZ")

	; Output the coordinates
	xout(iListenerX, iListenerY, iListenerZ)
endop

opcode SceneGetListener, kkk, 0
	; Retrieve the coordinates from the channels
	kListenerX = chnget:k("Config.ListenerX")
	kListenerY = chnget:k("Config.ListenerY")
	kListenerZ = chnget:k("Config.ListenerZ")

	; Output the coordinates
	xout(kListenerX, kListenerY, kListenerZ)
endop
