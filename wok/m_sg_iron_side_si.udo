/*
m_sg_iron_side_si - a simple stereo compressor (with sidechain)

DESCRIPTION
m_sg_iron_side_si is a simple stereo audio compressor, with a sidechain. This
compressor has a latency of 0.05 seconds, i.e. audio after the compressor is
delayed by 0.05 seconds.
This version of the opcode only offers i-time parameters and thus should be
a little faster.

SYNTAX
aOutL, aOutR m_sg_iron_side_si aInL, aInR, aSide, iThreshhold, iRatio[, \
	iMakeupGain, iAttack, iRelease, iKneeRadius]

INITIALIZATION
iThreshhold - The threshold below which the audio is affected. This should
	be in the range of 0 to -36dB
iRatio - Compression ratio. At 1 there is no effect. At values >1 the audio is
	compressed, at values <1 the audio is expanded. Should be in the range of
	.1 to 50
iMakeupGain (optional) - Just an output gain, to make up for reduced volume.
	At 0 there is no extra gain. Should be in the range of -20 to +20
	(default: 0)
iAttack (optional) - Attack time of the compressor. At 0 the default attack
	time of 0.0001 seconds is chose. Should be in the range of 0 to 0.5
	(default: 0)
iRelease (optional) - The release time of the compressor. At 0 the default
	release time of 0.35 seconds is chosen. Should be in the range of 0 to 1
	(default: 0)
iKneeRadius (optional) - Knee radius of the compressor. The lower the radius,
	the harsher or more pronounced is the compression effect. At -1 the default
	radius of 5 is set. This should be in the range of -1 to 7.5
	(default: -1)

PERFORMANCE
aOutL, aOutR - The compressed audio output signals
aInL, aInR - The audio input signals
aSide - The sidechain input of the compressor

CREDITS
Author: Jeanette C.
*/

opcode m_sg_iron_side_si, aa, aaaiioooj
	aInL, aInR, aSide, iThresh, iRatio, iMakeup, iAtt, iRel, iRadius xin

	; Initialisation and setup
	aOutL init 0 ; Left audio output
	aOutR init 0 ; Right audio output
	iLookAhead init .05 ; compressors look-ahead time
	iThresh = limit:i(iThresh, -36, 0)
	iRatio = limit:i(iRatio, .1, 50)
	iMakeup = limit:i(iMakeup, -20, 20)
	iAtt = limit:i(iAtt, .0001, .5)
	iRel = limit:i(iRel, 0, 1)
	iRadius = limit:i(iRadius, -1, 7.5)

	; Set specific defaults
	if (iRel <.0001) then
		iRealRel = .5
	else
		iRealRel = iRel
	endif

	if (iRadius <0) then
		iRealRadius = 5
	else
		iRealRadius = iRadius
	endif

	; Calculate low and high knee
	iLoknee = iThresh - iRealRadius
	iHiknee = iThresh + iRealRadius

	; Calculate the make up volume factor
	iVol = 10^(iMakeup / 20)

	; Now process the audio
	aOutL = compress2(aInL, aSide, -90, iLoknee, iHiknee, iRatio, \
		iAtt, iRealRel, iLookAhead)
	aOutR = compress2(aInR, aSide, -90, iLoknee, iHiknee, iRatio, \
		iAtt, iRealRel, iLookAhead)
	
	; Apply the makeup gain
	aOutL *= iVol
	aOutR *= iVol

	; Output the audio
	xout(aOutL, aOutR)
endop
