/*
m_mod_mover_a - A simple LFO five waveforms and noise (audiorate output)

DESCRIPTION
m_mod_mover_a is a simple LFO. It has five waveforms and noise. You can blend or
switch between the waveforms. There is a slew rate limiter/lag processor and
a retrigger input. You can change the waveform ordering and phases in expert
mode.
This version of the LFO outputs an audiorate signal.

SYNTAX
aLFO m_mod_mover_a kAmount, kRate, kShape, kNoiseBlend[, kSlew, kSmoothness, \
	kTrig, iWaveOrder]

INITIALIZATION
iWaveOrder (optional) - This denotes an ftable specifying a different order
	of shapes with phase changes. You may repeat the same waveform. Tip: two
	square waves in succession with different phases can give interesting
	rhythmic effects. Here's the format of the table:
	size: 10 (at least, but only 10 entries will be used)
	Format:
	iShape1, iPhase1, iShape2, iPhase2, ... iShape5, iPhase5
	Shapes are in the range 0 to 4 with:
	0 = sine
	1 = triangle
	2 = ramp up
	3 = square
	4 = ramp down
	Phases go from 0 to 1
	Both shapeX and phaseX will be limited to their respective ranges internally
	(default: 0)

PERFORMANCE
aLFO - Output of the LFO
kAmount - Amount of the LFO, usually greater than 0
kRate - Rate of the LFO in Hertz
kShape - Shape of the LFO, between 0 and 4, if not changed with iWaveOrder,
	the order is:
	0 = sine
	1 = triangle
	2 = ramp up
	3 = square
	4 = ramp down
kNoiseBlend - How much noise to blend in, in the range of 0 to 1
kSlew (optional) - Slew rate, portamento or lag of the LFO, between 0 and 1
	(default: 0)
kOffset (optional) - Internal wave offset of the LFO, 0 makes a bipolar LFO
	that goes up and down below 0, 1 makes the LFO unipolar
	(default: 0)
kSmoothness (optional) - Smoothness of the morphing, 0 will blend seamlessly
	between the wave shapes and 1 will switch between the shapes
	(default: 0)
kTrig (optional) - Trigger input of the LFO. If this receives a trigger,
	the LFO will be reset
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_mod_mover_a, a, kkkkOOOOo
	kAmount, kFreq, kShape, kNoise, kSlew, kOffset, kSmooth, kTrig, iOrder xin

	; Initialisation and setup
	kOut init 0 ; LFO output
	kNoise = limit:k(kNoise, 0, 1)
	kSlew = limit:k(kSlew, 0, 1)
	kSmooth = limit:k(kSmooth, 0, 1)
	kOffset = limit:k(kOffset, 0, 1)

	; Phasors
	aWavePhasor = trigphasor:a(kTrig, (kFreq / sr), 0, 1)
	aNoisePhasor = trigphasor:a(kTrig, (kFreq / (1024 * kr)), 0, 1)

	; Set up the waveshapes
	iWaveSize init 4096
	iSine = ftgenonce(0, 0, iWaveSize, 10, 1)
	iTri = ftgenonce(0, 0, iWaveSize, 7, 0, (iWaveSize / 4), 1, (iWaveSize \
		/ 2), -1, (iWaveSize / 4), 0)
	iRampUp = ftgenonce(0, 0, iWaveSize, 7, 0, (iWaveSize / 2), 1, 0, -1, \
		(iWaveSize / 2), 0)
	iSquare = ftgenonce(0, 0, iWaveSize, 7, 1, (iWaveSize / 2), 1, 0, -1, \
		(iWaveSize / 2), -1)
	iRampDown = ftgenonce(0, 0, iWaveSize, 7, 0, (iWaveSize / 2), -1, 0, 1, \
		(iWaveSize / 2), 0)
	iNoise = ftgenonce(0, 0, 2048, 21, 3, 1)

	; Wave ordering
	iWavetable = ftgentmp(0, 0, -5, -2, 0)
	if ((iOrder == 0) || (ftexists(iOrder) != 1)) then
		tabw_i(iSine, 0, iWavetable, 0)
		tabw_i(iTri, 1, iWavetable, 0)
		tabw_i(iRampUp, 2, iWavetable, 0)
		tabw_i(iSquare, 3, iWavetable, 0)
		tabw_i(iRampDown, 4, iWavetable, 0)
	else
		if (ftlen(iOrder) <10) then ; not long enough, use internal shapes
			tabw_i(iSine, 0, iWavetable, 0)
			tabw_i(iTri, 1, iWavetable, 0)
			tabw_i(iRampUp, 2, iWavetable, 0)
			tabw_i(iSquare, 3, iWavetable, 0)
			tabw_i(iRampDown, 4, iWavetable, 0)
		else ; do the reordering
			iTablePos init 0 ; wavetable index
			iCurShape init 0 ; current source shape
			iCurRealShape init 0 ; number of the actual ftables
			icurPhase init 0 ; current phase
			iCurWave init 0 ; number of the output table
			while (iTablePos <5) do
				iCurShape = limit:i(round:i(tab_i((2 * iTablePos), iOrder, 0)), 0, 4)
				iCurPhase = limit:i(tab_i((2 * iTablePos + 1), iOrder, 0), 0, 1)
				if (iCurShape == 0) then
					iCurRealShape = iSine
				elseif (iCurShape == 1) then
					iCurRealShape = iTri
				elseif (iCurShape == 2) then
					iCurRealShape = iRampUp
				elseif (iCurShape == 3) then
					iCurRealShape = iSquare
				else
					iCurRealShape = iRampDown
				endif
				; Create the wave and add it to the table
				iCurWave = ftgentmp(0, 0, iWaveSize, -31, iCurRealShape, 1, 1, iCurPhase)
				tabw_i(iCurWave, iTablePos, iWavetable, 0)
				iTablePos += 1
			od
		endif
	endif

	; Smooth the amount control
	if (kSmooth == 0) then
		kRealShape = limit:k(kShape, 0, 3.999)
	else
		kRealShape = kShape + (round(kShape/kSmooth) * kSmooth - kShape)
		kRealShape = limit:k(kRealShape, 0, 3.999)
	endif

	; Morph the waveshape and produce wave and noise outputs
	iOutWave = ftgentmp(0, 0, iWaveSize, 2, 0)
	ftmorf(kRealShape, iWavetable, iOutWave)
	aWaveOut = tablei:a(aWavePhasor, iOutWave, 1, 0, 1)
	aNoiseOut = table:a(aNoisePhasor, iNoise, 1, 0, 1)

	; Blend wave and noise outputs, apply offset and slew
	aBlended = ntrpol:a(aWaveOut, aNoiseOut, kNoise)
	aBlended = (aBlended + kOffset) / (1 + kOffset)
	kPortFreq = linlin:k(kSlew, 1000, (kFreq / 8))
	kMakeup = 1 / limit:k((kPortFreq / kFreq), 0, 1)
	aOut = tone((aBlended * kMakeup), kPortFreq)* kAmount

	; Output the LFO
	xout(aOut)
endop
