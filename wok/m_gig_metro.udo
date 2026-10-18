/*
m_gig_metro - A metronome

DESCRIPTION
m_gig_metro is a simple metronome

SYNTAX
aOut, kTrig, kMeasure, kTick m_gig_metro kTempo, iNumBeats, iBeatLength \
	[, kSwing, kSwingDivision, iStyle, iVolume]

INITIALIZATION
iNumBeats - Number of beats per measure, i.e. the number of clicks output
	per measure
iBeatLength - Note length, setting the length of one beat relative to the
	tempo, where:
	4 = quarter notes
	8 = eighth notes
	16 = 16th notes
	...
	Internally limited to 1, 2, 3, 4, 6, 8, 12, 16, 24, 32 and 48
iStyle (optional) - Audio output style, the click sound
	0 = sine pulses
	1 = square pulses
	2 = noise
	(default: 0 - sine)
iVolume (optional) - Output volume of the metronome
	(default: 1)

PERFORMANCE
aOut - Audio output, these are audible clicks or pulses defined by iStyle
kTrig - control rate triggers, a trigger signal will be fired on every beat
kMeasure - The number of the current measure since the start of this metronome,
	counted from 0
kTick - Output trigger from the internal clock, the clock outputs 48 pulses
	per quarter note
kTempo - The tempo of the metronome in Beats per minute, that is quarter notes
	per minute. If set to 120 you will have 120 quarter notes per minute and
	240 eighth notes per minute
kSwing (optional) - Swing of the metronome, internally limited to the range of
	0.25 and 0.75. When set below 0, it means there is no swing, i.e. a swing
	of 0.5
	(default: -1)
kSwingDivision (optional) - At which note division to swing:
	0 = 1/16th notes
	1 = 1/8th note
	2 = 1/4 note
	3 = 1/2 note
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_gig_metro, akkk, kiiJOop
	kTempo, iNumBeats, iBeatLength, kSwing, kSwingDiv, iStyle, iVolume xin

	; Initialisation and setup
	aOut init 0
	kTrig init 0
	kMeasure init 0
	kClockFreq = (kTempo * 48) / 60 ; frequency of the clock
	iStyle = limit:i(round:i(iStyle), 0, 2)
		; like the MIDI clock
	iClickInterval = round:i(96 / iBeatLength) * 2 ; how many clock ticks make a
		; beat
	iMeasureInterval = iClickInterval * round:i(iBeatLength) ; how many clock
		; ticks make one measure
	kClockCounter init 0 ; count clock pulses
	kBeatCounter init 0 ; count  beats in the measure for the audio output
	kTick init 0 ; one tick, the shortest time unit

	; Limit kSwing
	if (kSwing <0) then ; set to .5
		kSwing = .5
	else
		kSwing = limit:k(kSwing, .25, .75)
	endif

	; Set swing division
	kSwingDiv = limit:k(round:k(kSwingDiv), 0, 3)
	kSwingTicks = bpf:k(kSwingDiv, 0, 12, 1, 24, 2, 48, 3, 96)
	kClockDiv init i(kSwing) * 2
	kSwingCycle init 0 ; part of the swing cycle 0 or 1
	kSwingCounter init 0 ; count since the last swing change
	kTick = metro(kClockFreq / kClockDiv)

	; Count clock pulses to get the outputs
	kTrig = 0 ; reset the trigger output
	if (kTick != 0) then ; a clock tick is happening
		; Adjust the swing
		kSwingCounter = kSwingCounter % kSwingTicks
		if (kSwingCounter == 0) then
			if (kSwingCycle == 0) then
				kClockDiv = (kSwing * 2)
				kSwingCycle = 1
			else ; the other half of the swing cycle
				kClockDiv = 2 - (kSwing * 2)
				kSwingCycle = 0
			endif
		endif
		kSwingCounter += 1

		if ((kClockCounter % iClickInterval) == 0) then ; it's a click
			kTrig = 1
		endif

		if ((kClockCounter % iMeasureInterval) == 0) then ; another measure
			kMeasure += 1
			kClockCounter = 0 ; reset
		endif
		kClockCounter += 1
	endif ; a clock tick happens

	; Trigger an audio output
	; Set up audio related variables
	kEmphasis init 0 ; first beat emphasis
	if (kTrig != 0) then
		if (kBeatCounter == 0) then ; emphasis
			kEmphasis = 1
		else
			kEmphasis = 0
		endif

		; set the beat counter
		if ((kBeatCounter + 1) == iNumBeats) then ; reset to 0
			kBeatCounter = 0
		else ; just count up
			kBeatCounter += 1
		endif ; set the beat counter
	endif ; if there is a beat trigger

	; Set the envelope
	aClickEnv = lagud:a(a(kTrig), 0, .04)
	kClickVol = ((kEmphasis == 1) ? iVolume : (iVolume * .75)) ; lower volume 
	; on anything but the first beat

	; Produce the audio depending on the style
	if (iStyle == 0) then ; sine
		kClickFreq = ((kEmphasis == 1) ? 1320 : 880)
		aOut = oscili:a((aClickEnv * kClickVol), kClickFreq, -1)
	elseif (iStyle == 1) then ; square
		kClickFreq = ((kEmphasis == 1) ? 1320 : 880)
		aOut = vco2(kClickVol, kClickFreq, 2, .5)
		aOut *= aClickEnv
	elseif (iStyle == 2) then ; noise
		kBeta = ((kEmphasis == 1) ? -.7 : .5)
		aOut = noise((aClickEnv * kClickVol), kBeta)
	endif

	; Output the values
	xout(aOut, kTrig, kMeasure, kTick)
endop
