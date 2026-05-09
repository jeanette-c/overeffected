/*
m_eurosignal - Play a number encoded for EuroSignal

DESCRIPTION
This opcode plays a sequence of numbers encoded according to EuroSignal. In
conformance with the original standard, it will require a sequence length
which is a multiple of six. Six digits make up one number. Full numbers are
separated by a rest or free signal. A full number requires 820ms.
If the table does not exist, has the wrong length or format, this opcode will
turn off the calling instrument and print an error message.
For references see https://en.wikipedia.org/wiki/Eurosignal

SYNTAX
aOut m_eurosignal iSequenceTable[, iWaveTable]

INITIALIZATION
iSequenceTable - An f-table containing a sequence of digits 0 to 9. If you
	want an empty sequence put in six times -1
iWaveTable (optional) - The table number of a different waveform. If this
	is given, it must point to an existing f-table holding a wave shape.
	(Default: 0)

PERFORMANCE
aOut - The audio encoded number sequence at full volume, i.e. amplitude of 1

CREDITS
Author: Jeanette C.
*/

opcode m_eurosignal, a, io
	iSequenceTable, iWaveTable xin

	; Initialisation and setup
	if (ftexists(iSequenceTable) != 1) then
		prints("\nm_eurosignal ERROR: The given table %d does not exist.", \
			iSequenceTable)
		turnoff
	endif

	; Now check the table length
	iSeqLen = ftlen(iSequenceTable)
	if ((iSeqLen % 6) != 0) then
		prints("\nm_eurosignal ERROR: A sequence of digits must have a multiple ofsix gitis, this sequence is %d digits long.", iSeqLen)
		turnoff
	endif

	; Initialise the output signal
	aOut init 0

	; Set up the waveform
	if (iWaveTable == 0) || (ftexists(iWaveTable) != 1) then
		iWave = ftgenonce(0, 0, 32768, 10, 1)
	else
		iWave = iWaveTable
	endif

	; Now check the sequence table for a correct format
	iCurNum init 0
	iIndex init 0
	while iIndex < iSeqLen do
		iCurNum = tab_i(iIndex, iSequenceTable, 0)
		if (iCurNum != int(iCurNum)) || (iCurNum <-1) || (iCurNum >9) then
			prints("\nm_eurosignal ERROR: wrong number sequence. Digit %d is %f, but should be a whole number between -1 and 9", \
				(iIndex + 1), iCurNum)
			turnoff
		endif
		iIndex += 1
	od

	; Now setup the the frequency table from 0 to 9, then f[i] and f[r]
	iFreqTable = ftgenonce(0, 0, -12, -2, 979.8, 903.1, 832.5, 767.4, 707.4, \
		652.0, 601.0, 554.0, 510.7, 470.8, 1153.1, 1062.9)
	
	; Set up the time sequence
	iTimeSeq = ftgenonce(0, 0, -7, -2, .1, .1, .1, .1, .1, .1, .22)
	
	; Now playt the number
	kTrig = seqtime(1, 0, 7, 0, iTimeSeq)
	kNumberIndex init 0 ; index within one 6-digit number
	kSeqIndex init 0 ; Index into the full sequence
	kCurNum init 0
	kPrevNum init -2
	kToneFreq init 0
	if (kTrig != 0) then
		if (kNumberIndex == 6) then ; rest signal
			kToneFreq = tab(11, iFreqTable, 0)
			kPrevNum = -2
		else ; Play the number
			kCurNum = tab(kSeqIndex, iSequenceTable, 0)
			if (kCurNum == -1) then
				kCurNum = 10
			elseif (kCurNum == kPrevNum) then ; Play a repetition
				kCurNum = 10 ; repeat signal
			endif
			kPrevNum = kCurNum
			kToneFreq = tab(kCurNum, iFreqTable, 0)
			kSeqIndex = (kSeqIndex + 1) % iSeqLen
		endif
		kNumberIndex = (kNumberIndex + 1) % 7
	endif

	; Now play and output the sound
	aOut = oscil:a(1, kToneFreq, iWave)
	xout(aOut)
endop
