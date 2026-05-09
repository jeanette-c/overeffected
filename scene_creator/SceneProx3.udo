/*
SceneProx3 - A proximity sensor in up to three directions

DESCRIPTION
This opcode can be used to control events based on the distance between
coordinates given and the listener. If you are working in 2D, just set the Z
coordinate to 0. The opcode has two thresholds, the far threshold determines
when change begins to happen, the output will rise above 0. The close threshold
determines the area in which the maximum output remains at 1.
This opcode required SceneGetListener

SYNTAX
kOut SceneProx3 kX, kY, kZ, iClose, iFar

INITIALIZATION
iClose - Closest distance to cause value change. This must be positive.
	Internally the absolute value will be used
iFar - Farthest distance, for the output to go above 0. This must be positive.
	Internally the absolute value will be used

PERFORMANCE
kOut - Output in the range of 0 to 1
kX, kY, kZ - the coordinates of the moving object. The opcode calculates the
	distance between them and the coordinates of the listener

CREDITS
Author: Jeanette C.
*/

opcode SceneProx3, k, kkkii
	kX, kY, kZ, iClose, iFar xin

	; Initialisation and setup
	iClose = abs:i(iClose)
	iFar = abs:i(iFar)
	kOut init 0

	; Get the listener coordinate and calculate the distance
	kListenX, kListenY, kListenZ SceneGetListener
	kDistX = (kListenX - kX)
	kDistY = (kListenY - kY)
	kDistZ = (kListenZ - kZ)
	kDist = sqrt(kDistX^2 + kDistY^2 + kDistZ^2)

	; Calculate the output
	kOut = linlin:k(limit:k(kDist, iClose, iFar), 0, 1, \
		iFar, iClose)
	
	; Output the proximity value
	xout(kOut)
endop
