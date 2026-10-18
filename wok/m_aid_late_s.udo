/*
m_aid_late_s - Stereo latency compensator

DESCRIPTION
This opcode just delays the input by a certain amount of time. It helps, to
synchronise sounds to others that have latency. A good use-case is, if you have
some sounds that are passed through one of the compressors. A compressor
needs a bit of look-ahead time, which delays the output by that time.

SYNTAX
aOutL, aOutR m_aid_late_s aInL, aInR, iTimeShift

INITIALIZATION
iTimeShift - Delay time in seconds. This is limited to the range of 0 to 2
	seconds

PERFORMANCE
aOutL, aOutR - Audio outputs of the latency compensator
aInL, aInR - Audio input signals

CREDITS
Author: Jeanette C.
*/

opcode m_aid_late_s, aa, aai
	aInL, aInR, iTime xin

	; Initialisation and setup
	aOutL init 0 ; Left audio output
	aOutR init 0 ; Right audio output
	iTime = limit:i(iTime, 0, 2)

	; Delay the audio, if necessary
	if (iTime == 0) then
		aOutL = aInL
		aOutR = aInR
	else
		aOutL = delay(aInL, iTime)
		aOutR = delay(aInR, iTime)
	endif

	; Output the audio
	xout(aOutL, aOutR)

endop
