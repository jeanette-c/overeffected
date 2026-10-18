/*
m_sg_iron_s - a simple stereo compressor

DESCRIPTION
m_sg_iron_s is a simple stereo audio compressor. This compressor has a latency
of 0.05 seconds, i.e. audio after the compressor is delayed by 0.05 seconds.
You can link the two channels, so that compression effect is equal on both
sides.

SYNTAX
aOutL, aOutR m_sg_iron_s aInL, aInR, kThreshhold, kRatio[, kMakeupGain, \
	kAttack, kRelease, kKneeRadius, kJoin]

INITIALIZATION

PERFORMANCE
aOutL, aOutR - The compressed audio output signals
aInL, aInR - The audio input signals
kThreshhold - The threshold below which the audio is affected. This should
	be in the range of 0 to -36dB
kRatio - Compression ratio. At 1 there is no effect. At values >1 the audio is
	compressed, at values <1 the audio is expanded. Should be in the range of
	.1 to 50
kMakeupGain (optional) - Just an output gain, to make up for reduced volume.
	At 0 there is no extra gain. Should be in the range of -20 to +20
	(default: 0)
kAttack (optional) - Attack time of the compressor. At 0 the default attack
	time of 0.0001 seconds is chose. Should be in the range of 0 to 0.5
	(default: 0)
kRelease (optional) - The release time of the compressor. At 0 the default
	release time of 0.35 seconds is chosen. Should be in the range of 0 to 1
	(default: 0)
kKneeRadius (optional) - Knee radius of the compressor. The lower the radius,
	the harsher or more pronounced is the compression effect. At -1 the default
	radius of 5 is set. This should be in the range of -1 to 7.5
	(default: -1)
kJoin (optional) - the link or join mode of the compressor, where:
	0 = not linked, the compressor acts as two mono compressors
	1 = linked, both channels are sidechained by a a mix of the audio
	(default: 1 - joined)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_iron_s, aa, aakkOOOJP
	aInL, aInR, kThresh, kRatio, kMakeup, kAtt, kRel, kRadius, kJoin xin

	; Initialisation and setup
	aOutL init 0 ; Left audio output
	aOutR init 0 ; Right audio output
	aSideL init 0 ; Left sidechain
	aSideR init 0 ; Right sidechain
	iLookAhead init .05 ; compressors look-ahead time
	kThresh = limit:k(kThresh, -36, 0)
	kRatio = limit:k(kRatio, .1, 50)
	kMakeup = limit:k(kMakeup, -20, 20)
	kAtt = limit:k(kAtt, .0001, .5)
	kRel = limit:k(kRel, 0, 1)
	kRadius = limit:k(kRadius, -1, 7.5)
	kJoin = limit:k(round:k(kJoin), 0, 1)

	; Set specific defaults
	if (kRel <.0001) then
		kRealRel = .5
	else
		kRealRel = kRel
	endif

	if (kRadius <0) then
		kRealRadius = 5
	else
		kRealRadius = kRadius
	endif

	; Calculate low and high knee
	kLoknee = kThresh - kRealRadius
	kHiknee = kThresh + kRealRadius

	; Calculate the make up volume factor
	kVol = 10^(kMakeup / 20)

	; Select the sidechain
	if (kJoin == 0) then
		aSideL = aInL
		aSideR = aInR
	else ; joined mode
		aSideL = (aInL + aInR) / 2
		aSideR = (aInL + aInR) / 2
	endif

	; Now process the audio
	aOutL = compress2(aInL, aSideL, -90, kLoknee, kHiknee, kRatio, \
		kAtt, kRealRel, iLookAhead)
	aOutR = compress2(aInR, aSideR, -90, kLoknee, kHiknee, kRatio, \
		kAtt, kRealRel, iLookAhead)
	
	; Apply the makeup gain
	aOutL *= kVol
	aOutR *= kVol

	; Output the audio
	xout(aOutL, aOutR)
endop
