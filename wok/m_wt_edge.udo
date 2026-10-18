/*
m_wt_edge - Create a wavetable with shapes between sawtooth and triangle

DESCRIPTION
m_wt_edge creates a wavetable made up of shapes between sawtooth and triangle
with a twist. You can determine the number and randomness of harmonics, both
upper harmonics (brightness) and lower harmonics (removing the fundamental and
more).

SYNTAX
iWavetable m_wt_edge iTableSize, iWaveSize, iEarliestPeak, iLatestPeak, \
	iPeakDeviation, iMinUpperHarmonic, iMaxUpperHarmonic[, iMinLowerHarmonic, \
	iMaxLowerHarmonic, iShuffle]

INITIALIZATION
iWavetable - Output ftable holding the list of all waves, i.e. the number of
	the ftables in which the waves are stored
iTableSize - Size of the wavetable, i.e. how many single cycle waves should
	be created
iWaveSize - Size of a single cycle wave, how many sample points. Advised
	sizes are power of two, i.e. 128, 256, 512, 1024, 2048, 4096, ...
	these can have a few advantages down the line or when exporting waves to
	other synthesizers
iEarliestPeak - The earliest point, where a waveform should change direction
	downwards, between 0 and 1 (internally limited to that range)
iLatestPeak - The latest point, where a waveform should change direction
	downwards, between 0 and 1 (internally limited to that range)
iPeakDeviation - Deviation between the steps, between 0 and 1 (internally
	limited to that range)
iMinUpperHarmonic - The minimum number of harmonics (brightness), between 1
	and 96 (internally limited to that range), 1 will be a sine wave, higher
	number of harmonics can lead to aliasing with higher notes. If the lowest
	possible harmonic is greater than this, this will equal the lowest harmonic
	and thus create a sine wave. If the minimum and maximum number of upper
	harmonics aren't equal, the brightness will be randomised between those
	two values
iMaxUpperHarmonic - The maximum upper harmonic, between 1 and 96, internally
	limited to that range. If this equals the minimum number of harmonics, every
	wave will have the same number of upper harmonics (brightness). If this
	is lower than minimum number of harmonics, those values will be swapped
	internally
iMinLowerHarmonic (optional) - The minimum lowest harmonic. If this is 1
	then you can hear the fundamental.
	The range is 1 and 95 (limited internally to that range)
	(default: 1)
iMaxLowerHarmonic (optional) - The maximum lowest harmonic. If this is not
	equal to the minimum lowest harmonic, the low harmonic will be randomised
	between those two. The range is 1 to 96 (limited internally to that range)
	(default: 1)
iShuffle (optional) - If greater zero the wavetable will be shuffled after
	creation (default: 0)

PERFORMANCE

CREDITS
Author: Scott Daughtrey (ST Music) and Jeanette C.
*/

opcode m_wt_edge, i, iiiiiiippo
	iTableSize, iWaveSize, iMinPeak, iMaxPeak, iPeakDev, iMinUpper, iMaxUpper, \
	iMinLower, iMaxLower, iShuffle xin

	; Initialisation and setup
	SopcodeName init "m_wt_edge"
	if ((iWaveSize <= 2) || (iTableSize <1)) then ; no table
		if (iWaveSize <= 2) then
			prints("\nERROR %s: You need a minimum wave size of 2.", SopcodeName)
		endif

		if (iTableSize <1) then
			prints("\nERROR %s: you need a minimum table size of 1", SopcodeName)
		endif

		iWavetable init 0
	else
		; round of wavesize and create wavetable function
		iWaveSize = round:i(iWaveSize)
		iWavetable = ftgen(0, 0, -int(iTableSize), -2, 0)

		; Limited and round parameters
		iMinPeak = limit:i(iMinPeak, 0, 1)
		iMaxPeak = limit:i(iMaxPeak, 0, 1)
		iPeakDev = limit:i(iPeakDev, 0, 1)
		iMinUpper = round:i(limit:i(iMinUpper, 1, 96))
		iMaxUpper = round:i(limit:i(iMaxUpper, 1, 96))
		iMinLower = round:i(limit:i(iMinLower, 1, 95))
		iMaxLower = round:i(limit:i(iMaxLower, 1, 95))

		; Check harmonics
		if (iMinUpper <= iMaxUpper) then
			iRealMinUpper = iMinUpper
			iRealMaxUpper = iMaxUpper
		else ; swap min and max harmonics
			iRealMinUpper = iMaxUpper
			iRealMaxUpper = iMinUpper
		endif
		iRealMinUpper = round:i(iRealMinUpper)
		iRealMaxUpper = round:i(iRealMaxUpper)

		if (iMinLower <= iMaxLower) then
			iRealMinLower = iMinLower
			iRealMaxLower = iMaxLower
		else ; swap them
			iRealMinLower = iMaxLower
			iRealMaxLower = iMinLower
		endif
		iRealMinLower = round:i(iRealMinLower)
		iRealMaxLower = round:i(iRealMaxLower)

		; Calculate harmonic random ranges
		iUpperDev = iRealMaxUpper - iRealMinUpper
		iLowerDev = iRealMaxLower - iRealMinLower

		; Calculate peak increase and deviation
		iRealMinPeak = round:i(linlin:i(iMinPeak, 1, 1023))
		iRealMaxPeak = round:i(linlin:i(iMaxPeak, 1, 1023))
		iPeakStep = (iRealMaxPeak - iRealMinPeak) / iTableSize
		iLowPeakDev = (-iPeakStep / 2) * iPeakDev
		iHighPeakDev = (iPeakStep / 2) * iPeakDev

		; Create the wavetable
		; Set up variables for the loop
		iTablePos init 0 ; wave position in the wavetable
		iCurPeak init 0 ; current peak point
		iCurPeakDev init 0 ; current peak randomness
		iDownSlope init 0
		iCurRawTable init 0
		iCurFinalTable init 0
		iCurMinHarm init 0
		iCurMaxHarm init 0
		while (iTablePos < iTableSize) do
			if (iCurPeakDev != 0) then ; calculate peak randomness
				iCurPeakDev = random:i(iLowPeakDev, iHighPeakDev)
			endif
			iCurPeak = iRealMinPeak + round:i((iPeakStep * iTablePos) + \
				iCurPeakDev)
			iDownSlope = 1023 - iCurPeak

			; Create the raw table
			iCurRawTable = ftgentmp(0, 0, 2048, 7, 0, iCurPeak, 1, iDownSlope, 0, iDownSlope, -1, iCurPeak, 0)

			; Calculate upper and lower harmonics
			iCurMinHarm = round:i(random:i(iRealMinLower, iRealMaxLower))
			iCurMaxHarm = round:i(random:i(iRealMinUpper, iRealMaxUpper))
			if (iCurMaxHarm < iCurMinHarm) then ; upper harmonics must be >= lower
				iCurMaxHarm = iCurMinHarm
			endif

			; Create the final wave
			iCurFinalTable = ftgen(0, 0, -iWaveSize, 30, iCurRawTable, iCurMinHarm, iCurMaxHarm)
			tabw_i(iCurFinalTable, iTablePos, iWavetable, 0)

			iTablePos += 1
		od

		; Shuffle the table if required
		if (iShuffle != 0) then
			tableshufflei(iWavetable)
		endif
	endif ; if wave and table size are illegal

	; Output the wavetable
	xout(iWavetable)
endop
