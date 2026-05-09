/*
m_pstn_tone - Generate telephone progress tones (dial tone, busy signal...)

DESCRIPTION
m_Scene_p;stn_tone generates telephone progress tones for north America,
the UK and a subset of other European systems. Except for relative volumes
these tones are based on the relevant specifications.

SYNTAX
aTone m_pstn_tone Sregion, Ssignal

INITIALIZATION
Sregion - A code denoting a country or region. The code is case insensitive.
	These specific systems were chosen, because they are widely spread.
	The following codes are allowed:
	EU - for a selection of European countries
	FR - for France
	JP  - for Japan
	LU - for Luxemburg
	UK - for the United Kingdom
	US - for north America
	ZA - for South Africa
Ssignal - The desired telephone progrss tone, this is case insensitive.
	Possible values are:
	dial - for dial tone
	ring - for ringing or ringback tone
	busy - for busy signal
	info - for special information (not available in the UK, Japan and the U.S.)

PERFORMANCE
aTone - The tone output

CREDITS
Author: Jeanette C.
*/

opcode m_pstn_tone, a, SS
	Sregion, Stone xin

	; Convert region to upper case and tone to lower case for easier
	; comparison
	SregionUpper = strupper(Sregion)
	StoneLower = strlower(Stone)

	; Check for the region either UK or US
	if (strcmp(SregionUpper,"UK") == 0) then
		if (strcmp(StoneLower,"ring") == 0) then
			kGate = loopseg(1/3, 0, 0, 1, .4, 1, 0, 0, .2, 0, 0, 1, .4, 1, 0, \
				0, 2, 0, 0)
			aTone1 = oscili:a(kGate, 400, -1)
			aTone2 = oscili:a(kGate, 450, -1)
			aTone = (aTone1 + aTone2) * .5
		elseif (strcmp(StoneLower,"dial") == 0) then
			aTone1 = oscili:a(.5, 350, -1)
			aTone2 = oscili:a(.5, 440, -1)
			aTone = (aTone1 + aTone2)
		elseif (strcmp(StoneLower,"busy") == 0) then
			kGate = loopseg(4/3, 0, 0, 1, .5, 1, 0, 0, .5, 0, 0)
			aTone = oscili:a(kGate, 400, -1)
		elseif (strcmp(StoneLower,"info") == 0) then
			aTone = 0
		endif
	elseif (strcmp(SregionUpper,"US") == 0) then
		if (strcmp(StoneLower,"ring") == 0) then
			kGate = loopseg(1/6, 0, 0, 1, 2, 1, 0, 0, 4, 0, 0)
			aTone1 = oscili:a(kGate, 440, -1)
			aTone2 = oscili:a(kGate, 480, -1)
			aTone = (aTone1 + aTone2) * .5
		elseif (strcmp(StoneLower,"dial") == 0) then
			aTone1 = oscili:a(.5, 350, -1)
			aTone2 = oscili:a(.5, 440, -1)
			aTone = (aTone1 + aTone2)
		elseif (strcmp(StoneLower,"busy") == 0) then
			kGate = loopseg(2, 0, 0, 1, .5, 1, 0, 0, .5, 0, 0)
			aTone1 = oscili:a(kGate, 480, -1)
			aTone2 = oscili:a(kGate, 620, -1)
			aTone = (aTone1 + aTone2) * .5
		elseif (strcmp(StoneLower,"info") == 0) then
			aTone = 0
		endif
	elseif (strcmp(SregionUpper, "EU") == 0) then
		if (strcmp(StoneLower, "dial") == 0) then
			aTone = oscili:a(1, 425, -1)
		elseif (strcmp(StoneLower, "ring") == 0) then
			kGate = loopseg(.2, 0, 0, 1, 1, 1, 0, 0, 4, 0, 0)
			aTone = oscili:a(kGate, 425, -1)
		elseif (strcmp(StoneLower, "busy") == 0) then
			kGate = loopseg(5/3, 0, 0, 1, .5, 1, 0, 0, .5, 0, 0)
			aTone = oscili:a(kGate, 425, -1)
		elseif (strcmp(StoneLower,"info") == 0) then
			kGate = loopseg(.5, 0, 0, 1, 1, 1, 0, 0, 1, 0, 0, 1, 0)
			kFreq = loopseg(.5, 0, 0, 900, 1/3, 900, 0, 1400, 1/3, 1400, 0, \
				1800, 1/3, 1800, 0, 900, 1)
			aTone = oscili:a(kGate, kFreq, -1)
		endif
	elseif (strcmp(SregionUpper, "JP") == 0) then
		if (strcmp(StoneLower, "dial") == 0) then
			aTone = oscili:a(1, 400, -1)
		elseif (strcmp(StoneLower, "ring") == 0) then
			kGate = loopseg(1/3, 0, 0, 1, 1, 1, 0, 0, 2, 0, 0)
			aModulator = oscil:a(1, 15, -1)
			aTone = oscil:a(aModulator*kGate, 400, -1)
		elseif (strcmp(StoneLower, "busy") == 0) then
			kGate = loopseg(1, 0, 0, 1, .5, 1, 0, 0, .5, 0, 0)
			aTone = oscili:a(kGate, 400, -1)
		elseif (strcmp(StoneLower,"info") == 0) then
			aTone = 0
		endif
	elseif (strcmp(SregionUpper, "LU") == 0) then
		if (strcmp(StoneLower, "dial") == 0) then
			aTone1 = oscili:a(.4, 425, -1)
			aTone2 = oscili:a(.2, 2125, -1)
			aTone = aTone1 + aTone2
		elseif (strcmp(StoneLower, "ring") == 0) then
			kGate = loopseg(.2, 0, 0, 1, 1, 1, 0, 0, 4, 0, 0)
			aTone1 = oscili:a((kGate * .4), 425, -1)
			aTone2 = oscili:a((kGate * .2), 2125, -1)
			aTone = aTone1 + aTone2
		elseif (strcmp(StoneLower, "busy") == 0) then
			kGate = loopseg((1 /.96), 0, 0, 1, .48, 1, 0, 0, .48, 0, 0)
			aTone1 = oscili:a((kGate * .4), 425, -1)
			aTone2 = oscili:a((kGate * .2), 2125, -1)
			aTone = aTone1 + aTone2
		elseif (strcmp(StoneLower,"info") == 0) then
			kGate = loopseg(.5, 0, 0, 1, 1, 1, 0, 0, 1, 0, 0, 1, 0)
			kFreq = loopseg(.5, 0, 0, 950, 1/3, 950, 0, 1400, 1/3, 1400, 0, \
				1800, 1/3, 1800, 0, 900, 1)
			aTone = oscili:a(kGate, kFreq, -1)
		endif
	elseif (strcmp(SregionUpper, "FR") == 0) then
		if (strcmp(StoneLower, "dial") == 0) then
			aTone = oscili:a(1, 440, -1)
		elseif (strcmp(StoneLower, "ring") == 0) then
			kGate = loopseg(.2, 0, 0, 1, 1.5, 1, 0, 0, 3.5, 0, 0)
			aTone = oscili:a(kGate, 440, -1)
		elseif (strcmp(StoneLower, "busy") == 0) then
			kGate = loopseg(1, 0, 0, 1, .5, 1, 0, 0, .5, 0, 0)
			aTone = oscili:a(kGate, 440, -1)
		elseif (strcmp(StoneLower,"info") == 0) then
			kGate = loopseg(.5, 0, 0, 1, .3, 1, 0, 0, .03, 0, 0, 1, .3, 1, 0, \
				0, .03, 0, 0, 1, .3, 1, 0, 0, 1.01, 0, 0, 1, 0)
			kFreq = loopseg(.5, 0, 0, 950, 1/3, 950, 0, 1400, 1/3, 1400, 0, \
				1800, 1/3, 1800, 0, 900, 1)
			aTone = oscili:a(kGate, kFreq, -1)
		endif
	elseif (strcmp(SregionUpper, "ZA") == 0) then
		if (strcmp(StoneLower, "dial") == 0) then
			aModulator = oscili:a(1, 33, -1)
			aTone = oscili:a(aModulator, 400, -1)
		elseif (strcmp(StoneLower, "ring") == 0) then
			kGate = loopseg(1/3, 0, 0, 1, .4, 1, 0, 0, .2, 0, 0, 1, .4, 1, 0, \
				0, 2, 0, 0)
			aModulator = oscili:a(1, 33, -1)
 			aTone = oscili:a((kGate * aModulator), 400, -1)
		elseif (strcmp(StoneLower, "busy") == 0) then
			kGate = loopseg(1, 0, 0, 1, .5, 1, 0, 0, .5, 0, 0)
			aTone = oscili:a(kGate, 400, -1)
		elseif (strcmp(StoneLower,"info") == 0) then
			kGate = loopseg(.5, 0, 0, 1, 1, 1, 0, 0, 1, 0, 0, 1, 0)
			kFreq = loopseg(.5, 0, 0, 950, 1/3, 950, 0, 1400, 1/3, 1400, 0, \
				1800, 1/3, 1800, 0, 900, 1)
			aTone = oscili:a(kGate, kFreq, -1) ; JBS
		endif
	endif

	xout aTone
endop
