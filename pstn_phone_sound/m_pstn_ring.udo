/*
m_pstn_ring - produce several telephone ringing sounds

DESCRIPTION
Produce several telephone ringing sounds (bells). this opcode will produce
several typical digital "bells", as well as emulations of old style real
bells.
N.B.: this opcode requires the UDO m_segk to be included:
#include "m_segk.udo"

SYNTAX
aOut m_pstn_ring Sregion, iType, iPitch, iSpeed

INITIALIZATION
Sregion - A geographical region (classic phone rings were bound to the rhythm
	of the ringback tone a caller hears). Possible values:
	EU = Most of Europe
	FR = France
	JP = Japan
	LU = Luxemburg
	UK = United Kingdom
	US = North America
	ZA = South Africa
iType - Type of the ring/bell. Possible values:
	0 = fast major third ring
	1 = medium major second ring
	2 = slow/medium tritone ring
	3 = MegaSet :) this doesn't react to region, pitch or speed
	4 = True bell in major third
	5 = Slightly detuned true bell
iPitch - Relative pitch of the ring (not all rings react to this),
	values between 0 and 1
iSpeed - Relative speed of the ring, not all rings react to this.
	Values between 0 and 1

PERFORMANCE
aOut - Ringing sound of a telephone

CREDITS
Author: Jeanette C.
*/

opcode m_pstn_ring, a, Siii
	Sregion, iType, iPitch, iSpeed xin

	; Initialisation and setup
	; Limit and safeguard the parameters
	iType = limit:i(round:i(iType), 0, 4)
	iPitch = limit:i(iPitch, 0, 1)
	iSpeed = limit:i(iSpeed, 0, 1)

	; Create a sqaure wave (pitch change in digital rings)
	iPulse = ftgenonce(0, 0, 4096, 7, 0, 2048, 0, 0, 1, 2048, 1)
	
	; Convert region to upper case for easier comparison
	SregionUpper = strupper(Sregion)

	; Set up ringing envelope
	kRegionalGate init 0
	kSpeed init 0 ; actual ringing speed
	aRing init 0 ; output
	
	; Check for regions
	if (strcmp(SregionUpper,"EU") == 0) then
		kRegionalGate = loopseg(.2, 0, 0, 1, .99, 1, .01, 0, 4, 0, 0)
	elseif (strcmp(SregionUpper,"FR") == 0) then
		kRegionalGate = loopseg(.2, 0, 0, 1, 1.49, 1, .01, 0, 3.5, 0, 0)
	elseif (strcmp(SregionUpper,"JP") == 0) then
		kRegionalGate = loopseg(1/3, 0, 0, 1, .99, 1, .01, 0, 2, 0, 0)
	elseif (strcmp(SregionUpper,"LU") == 0) then
		kRegionalGate = loopseg(.2, 0, 0, 1, .99, 1, .01, 0, 4, 0, 0)
	elseif (strcmp(SregionUpper,"UK") == 0) then
		kRegionalGate = loopseg(1/3, 0, 0, 1, .39, 1, .01, 0, .2, 0, 0, 1, .39, 1, .01, 0, 2, 0, 0)
	elseif (strcmp(SregionUpper,"US") == 0) then
		kRegionalGate = loopseg(1/6, 0, 0, 1, 1.99, 1, .01, 0, 4, 0, 0)
	elseif (strcmp(SregionUpper,"ZA") == 0) then
		kRegionalGate = loopseg(1/3, 0, 0, 1, .39, 1, .01, 0, .2, 0, 0, \
			1, .39, 1, .01, 0, 2, 0, 0)
	endif

	; Check for the ring types
	if (iType == 0) then ; fast major third
		kSpeed = 20 + (10 * iSpeed)
		kPitchEnv = oscil:k(.25, kSpeed, iPulse)
		kPitchEnv += 1 ; get a major third
		kPitch = (880 + iPitch * 880) * kPitchEnv
		aSine = oscil:a(1.1, kPitch, -1)
		aClipped = clip(aSine, 1, 1)
		aRing = aClipped * kRegionalGate
	elseif (iType == 1) then ; medium major second
		kSpeed = 8 + (4 * iSpeed)
		kPitchEnv = oscil:k(1/7, kSpeed, iPulse)
		kPitchEnv += 1
		kPitch = (600 + (600 * iPitch)) * kPitchEnv
		aSine = oscil:a(1.5, kPitch, -1)
		aClipped = clip(aSine, 0, 1)
		aRing = aClipped * kRegionalGate
	elseif (iType == 2) then ; medium-slow tritone ring
		kSpeed = 4 + (4 * iSpeed)
		kPitchEnv = oscil:k(13/32, kSpeed, iPulse)
		kPitchEnv += 1
		kPitch = (330 + (330 * iPitch)) * kPitchEnv
		aSine = oscil:a(1.3, kPitch, -1)
		aClipped = clip(aSine, 0, 1)
		aRing = aClipped * kRegionalGate
	elseif (iType == 3) then ; let's call it MegaSet :)
		kPitchEnv = loopseg(2.5, 0, 0, 1, 1/3, 1, 0, \
			semitone(2), 1/3, semitone(2), 0, semitone(3), 1/3, semitone(3))
		kPitch = cpspch(10.03) * kPitchEnv
		kGate = loopseg(.3125, 0, 0, 1, (3/8-.01), 1, .01, 0, 5/8, 0)
		aSine = oscil:a(2.5, kPitch, -1)
		aClipped = clip(aSine, 2, 1)
		aRing = aClipped * kGate
	elseif (iType == 4) then ; medium major third true bell
		kSpeed = 6 + (3 * iSpeed)

		; The two triggers for the bells
		kHit1 = metro(kSpeed)
		kHit2 = metro(kSpeed, .5)
		
		; Now multiply by regional gate, so they only hit on a positve signal
		kHit1 *= kRegionalGate
		kHit2 *= kRegionalGate
		
		; Basic pitch for the bells
		kPitch = 600 + (100 * iPitch)

		; The two volume curves for the bells
		kAmp1, kfin1 m_segk 1, .7, 0, 1, kHit1
		kAmp2, kfin2 m_segk 1, .7, 0, 1, kHit2

		; Vibrato for the bells, for more natural sound
		kVibrato = oscil:k(2, .5, -1)

		; The audio of the bells
		aBell1 = foscil(logcurve(kAmp1, 2), (kPitch + kVibrato), 2, 7, \
			kAmp1*3, -1)
		aBell2 = foscil(logcurve(kAmp2, 1.5), (kPitch*semitone(4) - kVibrato), \
			2, 7, kAmp2*2.8, -1)
		aRing = (aBell1 + aBell2)*.5
	elseif (iType == 5) then ; slightly detuned true bell
		kSpeed = 6 + (4 * iSpeed)
		
		; Set up the beaters
		kHit1 = metro(kSpeed)
		kHit2 = metro(kSpeed, .5)
		kHit1 *= kRegionalGate
		kHit2 *= kRegionalGate

		; setup basic pitch
		kPitch = 250 + (250 * iPitch)

		; Amplitudes of the bells
		kAmp1, kfin1 m_segk 1, .8, 0, 1, kHit1
		kAmp2, kfin2 m_segk 1, .6, 0, 1, kHit2

		; Vibrato to make the bells more natural
		kkVibrato = oscil:k(1, .5, -1)

		; Actual bell audio
		aBell1 = foscil(logcurve(kAmp1, 3), (kPitch + kVibrato), 2, 9, \
			kAmp1*3, -1)
		aBell2 = foscil(logcurve(kAmp2, 3), (kPitch*.98 + kVibrato), 2, 9, \
			kAmp2*2.6, -1)
		aRing = butterhp((aBell1 + aBell2)*.5, (kPitch * 3))
	endif

	; Output the audio
	xout aRing
endop
