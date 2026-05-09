/*
SceneProx1 - A proximity sensor in one direction

DESCRIPTION
This opcode can be used to control volume or other events based on proximity of
values. It has a threshold, if the distance between the two values is greater
than that threshold the output will be 0. If the values are closer than the
second threshold the output will be 1.

SYNTAX
kOut SceneProx1 kVal1, kVal2, iClose, iFar

INITIALIZATION
iClose - Closest distance to cause value change. This must be positive.
	Internally the absolute value will be used
iFar - Farthest distance, for the output to go above 0. This must be positive.
	Internally the absolute value will be used

PERFORMANCE
kOut - Output in the range of 0 to 1
kVal1 - First value or coordinate
kVal2 - Second value or coordinate

CREDITS
Author: Jeanette C.
*/

opcode SceneProx1, k, kkii
	kVal1, kVal2, iClose, iFar xin

	; Initialisation and setup
	iClose = abs:i(iClose)
	iFar = abs:i(iFar)
	kOut init 0

	; Calculate the output
	kOut = linlin:k(limit:k(abs:k(kVal1 - kVal2), iClose, iFar), 0, 1, \
		iFar, iClose)
	
	; Output the proximity value
	xout(kOut)
endop
