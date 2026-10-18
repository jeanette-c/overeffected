/*
m_wt_harm_spacer - Create a wavetable of waves with variable harmonics

DESCRIPTION
Create a wavetable based on simple additive synthesis, with sine waves at
harmonic intervals. Allowing to set the space between the harmonics and
slightly vary the amplitudes.

SYNTAX
iWavetable m_wt_harm_spacer iTableSize, iWaveSize, iMaxHarmonics, \
	iPartialStep, iStepDeviation [, iAmpDeviation, iHaveFundamental, \
	iMinHarmonic, iHaveMinHarmonic, iAmpCurve, iCurveSteepness, iShuffle]

INITIALIZATION
iWavetable - Output ftable holding the list of all waves, i.e. the number of
	the ftables in which the waves are stored
iTableSize - Size of the wavetable, i.e. how many single cycle waves should
	be created
iWaveSize - Size of a single cycle wave, how many sample points. Advised
	sizes are power of two, i.e. 128, 256, 512, 1024, 2048, 4096, ...
	these can have a few advantages down the line or when exporting waves to
	other synthesizers
iMaxHarmonics - the highest allowed harmonic in the created waves
iPartialStep - The average space between the harmonics. 1 will create every
	harmonic (like a sawtooth), 2 will create only every second harmonic,
	like a square or triangle, etc.
iStepDeviation - Deviation from the average step. Step sizes will only increase
iAmpDeviation (optional) - Deviation from the harmonic strengths or amplitudes. 
	If 0, the amplitudes will strictly follow the desired amp curve
	(Default: 0)
iHaveFundamental (optional) - Whether or not the fundamental (first harmonic)
	has to be present. 1 means yes, 0 means no
	(default: 1)
iMinHarmonic (optional) - The number of the minimum harmonic. If the
	fundamental is present, you can have a space between that  and the
	overtones. 1 is the fundamental, 2 the octave, ...
	(default: 1)
iHaveMinHarmonic (optional) - Whether or not the minimum harmonic always has
	to be present. 1 means yes, 0 means no
	(default: 1)
iAmpCurve (optional) - Type of the desired amplitude curve
	0 = linear (like a sawtooth or square)
	1 = squared (like a triangle, a softer sound)
	2 = logarithmic (should be brighter than a saw, more buzzy)
	3 = exponential (should result in very soft, mellow sounds)
	(Default: 0)
iCurveSteepness (optional) - Steepness of the exponential/logarithmic amplitude
	curve, internally limited to >=1
	(default: 1)
iShuffle (optional) - If greater zero the wavetable will be shuffled after
	creation (default: 0)

PERFORMANCE

CREDITS
Author: Jeanette C. and Scott Daughtrey (ST Music)
*/

opcode m_wt_harm_spacer, i, iiiiiopppopo
	iTableSize, iWaveSize, iMaxHarmonic, iPartialStep, iStepDeviation, \
	iAmpDeviation, iHaveFundamental, iMinHarmonic, iHaveMinHarmonic, \
	iAmpCurve, iCurveSteepness, iShuffle xin

	; Initialisation and setup
	SopcodeName init "m_wt_harm"
	iMaxHarmonic = abs:i(round:i(iMaxHarmonic))
	iMinHarmonic = abs:i(round:i(iMinHarmonic))
	iWaveSize = abs:i(round:i(iWaveSize))
	iTableSize = abs:i(round:i(iTableSize))

	; Create the wavetable function
	if ((iWaveSize <= 2) || (iTableSize <1)) then
		if (iWaveSize <= 2) then
			prints("\nERROR %s: you need a wave size of at least 2.", SopcodeName)
		endif

		if (iTableSize <1) then
			prints("\nERROR %s: you need a table size of at least 1.", SopcodeName)
		endif

		iWavetable init 0
	else ; Create a wavetable
		iWavetable = ftgen(0, 0, -int(iTableSize), -2, 0)

		; Enforce parameter limits
		if (iMaxHarmonic <= 2) then
			iRealMaxHarm = 2
		else
			iRealMaxHarm = iMaxHarmonic
		endif

		if (iPartialStep <1) then
			iRealPartStep init 1
		else
			iRealPartStep init iPartialStep
		endif

		iRealStepDev init int(abs:i(iStepDeviation))

		iRealAmpDev = abs:i(limit:i(iAmpDeviation, -1, 1))

		if (iMinHarmonic <1) then
			iRealMinHarm init 1
		elseif (iMinHarmonic > (iRealMaxHarm - iRealPartStep)) then
			iRealMinHarm init (iRealMaxHarm - iRealPartStep)
		else
			iRealMinHarm init round:i(iMinHarmonic)
		endif

		iRealAmpCurve init limit:i(int(iAmpCurve), 0, 3)

		if (iCurveSteepness <1) then
			iRealSteepness = 1
		else
			iRealSteepness = iCurveSteepness
		endif

		; Table of exponential values
		iExpFn = ftgentmp(0, 0, 4096, "exp", 0, iRealSteepness, 0)

		; Create the waves
		iTablePos init 0
		iWritePos init 0
		iCurHarm init 1
		iCurAmp init 1
		iAmpFactor init 0
		iHarmParams = ftgentmp(0, 0, -(iRealMaxHarm * 3), -2, 0)
		while (iTablePos < int(iTableSize)) do
			; Whether or not to write the fundamental
			if (iHaveFundamental == 1) then ; write the fundamental
				vtabwi(0, iHarmParams, 1, 1, 0)
				iWritePos = 1
			else
				iWritePos = 0
			endif
		
			; Set the minimum harmonic
			if (iHaveMinHarmonic == 0) then ; randomise
				iCurHarm = int(random:i(0, (iRealPartStep + .99))) + iRealMinHarm
			else
				iCurHarm = iRealMinHarm
			endif

			if ((iCurHarm == 1) && (iHaveFundamental == 1)) then
				iCurHarm += iRealPartStep + int(random:i(0, (iRealStepDev + .99)))
			endif

			; Create the waveform
			while (iCurHarm <= iRealMaxHarm) do
				; Calculate the amp
				iAmpFactor = 1 - gauss:i(.5, .5/3.83)
				if (iRealAmpCurve == 0) then ; linear
					iCurAmp = iAmpFactor / iCurHarm
				elseif (iRealAmpCurve == 1) then ; squared roll-off
					iCurAmp = iAmpFactor / iCurHarm^2
				elseif (iRealAmpCurve == 2) then ; logarithmic
					iLogIndex = limit:i((1 - (1 / iCurHarm)), 0, 1)
					iCurAmp = iAmpFactor * tab_i(iLogIndex, iExpFn, 1)
				else ; Exponential
					iExpIndex = limit:i((1 - (1 / iCurHarm)), 0, 1)
					iCurAmp = iAmpFactor * (1 - tab_i(iExpIndex, iExpFn, 1))
				endif

				; Write the current harmonic
				vtabwi(iWritePos, iHarmParams, iCurAmp, iCurHarm, 0)

				; Prepare for next run
				iWritePos += 1
				iCurHarm += iRealPartStep + int(random:i(0, (iRealStepDev + .99)))
			od

			; Generate the wave
			iCurWave = ftgen(0, 0, -round:i(iWaveSize), 34, iHarmParams, iRealMaxHarm, 1)
			tabw_i(iCurWave, iTablePos, iWavetable, 0)
			iTablePos += 1
		od
	endif

	; Optionally shuffle the table
	if (iShuffle != 0) then
		tableshufflei(iWavetable)
	endif

	; Ouput the wave list table
	xout(iWavetable)
endop
