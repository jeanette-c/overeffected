/*
m_mod_dadsr_ki - A k-rate DADSR envelope with static times

DESCRIPTION
This Delay Attack Decay Sustain Release envelope works at i-time, which means
once a note has begun its times (delay, attack, decay and release) can not be
modulated. You can however set the curve type fo the envelope segments. This
version of the envelope outputs a k-rate signal (control rate).

SYNTAX
kEnvelope m_mod_dadsr_ki iDelay, iAttack, iDecay, iSustain, iRelease[,
	iCurveShape

INITIALIZATION
iDelay - Predelay time in seconds, limited to values greater than .0000001
iAttack - Attack time in seconds, limited to values greater than .0000001
iDecay - Decay time in seconds, limited to values greater than .0000001
iSustain - Sustain amount, limited to the range of 0 to 1
iRelease - Release time in seconds, limited to values greater than .0000001
iCurveShape (optional) - The shape or type of the curves. This is internally
	limited to the range of -1 to 1. (For the underlying transegr opcode, this
	compares to the range of -16 to 16)
	-1 = exponential
	0 = linear
	1 = logarithmic
	(default: 0)

PERFORMANCE
kEnvelope - The resulting DADSR envelope signal

CREDITS
Author: Jeanette C.
*/

opcode m_mod_dadsr_ki, k, iiiiio
	iDelay, iAttack, iDecay, iSustain, iRelease, iType xin

	; Initialisation and setup
	kEnvelope init 0
	iShortest init .0000001 ; Shortest alllowed time
	
	; Limit the input parameters
	iDelay = max:i(iDelay, iShortest)
	iAttack = max:i(iAttack, iShortest)
	iDecay = max:i(iDecay, iShortest)
	iSustain = limit:i(iSustain, 0, 1)
	iRealse = max:i(iRelease, iShortest)
	iType = linlin:i(limit:i(iType, -1, 1), -16, 16, -1, 1)

	; Produce the envelope
	kEnvelope = transegr:k(0, iDelay, 0, 0, iAttack, iType, 1, iDecay, iType, \
		iSustain, 0, 0, iSustain, iRelease, iType, 0)

	; Output the envelope
	xout(kEnvelope)
endop
