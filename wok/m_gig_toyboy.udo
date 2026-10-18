/*
m_gig_toyboy - A simple table based sequence player

DESCRIPTION
The m_gig_toyboy can play a sequence stored in a table. It is simple. Every
event can have multiple fixed parameters, like pitch, velocity, brightness or
even pinkness, it's up to you. This opcode is menat to work with the
m_gig_metro, but will work with any metro or trigger generator.
NOTE: complete legato is not possible. When events overlap, the sequencer
will internally shorten an event by one tick. So be sure to use more than one
tick per step.

Here is the table format:
0 = clock divider: how many input ticks form one step
1 = number of params: how many parameters are you recording. i.e. 1 if you
	only store pitch or note number, 2 if you also store velocity, etc.
2 = Length of the sequence in steps
This is followed by the events themselves. An event has the following format:
start: event start in steps since the start of the sequence, i.e. the
	absolute number of steps
	If a start value is -1, this marks the end of the sequence. No further
	values will be read.
duration: the duration of the event in steps
param1, param2, ... paramN: the parameters of values that were recorded for
	this event.

NOTE: There is no opcode yet to record these sequences. You can write your own
Csound code, wait for a UDO or write a sequence in an editor by hand.

SYNTAX
kOutputs[] m_gig_toyboy kTick, iSequencerTable[, iOffset, iLoop, iLoopStart, \
	iLoopEnd]

INITIALIZATION
iSequencerTable - The table holding the sequence, as described above
iOffset (optional) - The playback offset in steps. This offset will only be
	used for the first play through.
	(Default: 0)
iLoop (optional) - Whether to loop the sequence or not.
	0 = don't loop
	1 = loop
	(Default: 0)
iLoopStart (optional) - Start of the loop, measured in steps of the sequence,
	see the description above
	(Default: 0)
iLoopEnd (optional) - End of the loop, measured in steps of the sequence. See
	the description above. If this is -1, play to the end of the sequence
	(Default: -1)

PERFORMANCE
kOutputs[] - The output of the sequencer. This array holds the following:
	The event start trigger - this is 1, when a new event starts
	The event end trigger - this is 1 when the current event ends
	The event duration - duration measured in input ticks
	The event parameters, i.e. your recorded data, perhaps a note, velocity
		and others
kTick - Tick or trigger from the metronome or trigger generator. This works
	well with the ticks from m_gig_metro

CREDITS
Author: Jeanette C.
*/

opcode m_gig_toyboy, k[], kioooj
	kInTick, iSeqTable, iOffset, iLoop, iLoopStart, iLoopEnd xin

	; Initialisation and setup
	iSeqTable = round:i(iSeqTable)
	iOffset = round:i(iOffset)
	iLoop = round:i(iLoop)
	iLoopStart = round:i(iLoopStart)
	iLoopEnd = round:i(iLoopEnd)

	; Check the sequencer table
	if (iSeqTable <= 0) then
		prints("\nm_gig_toyboy ERROR: The given sequencer table number %d is out of bounds. It must be >0",iSeqTable)
		exitnow
	else
		if (ftexists(iSeqTable) == 0) then
			prints("\nm_big_toyboy ERROR: The given sequencer table %d does not exist.",iSeqTable)
		endif
	endif

	; Check the sequencer table for basic info
	iTableLen = ftlen(iSeqTable)
	iDivider = tab_i(0, iSeqTable, 0)
	iNumParams = tab_i(1, iSeqTable, 0)
	iEventSize = iNumParams + 2 ; start and duration
	iSeqLen = tab_i(2, iSeqTable, 0)

	; Initialise the offset and loop points
	if (iOffset >= iSeqLen) then
		prints("\nm_gig_toyboy WARNING: The offset %d is after the end of the sequence, setting offset to 0", iOffset)
		iOffset = 0
	endif

	if (iLoop >0) then
		if (iLoopStart >= iSeqLen) then
			prints("\nm_gig_toyboy WARNING: Loop start %d is after the end of the sequence, resetting to 0",iLoopStart)
			iLoopStart = 0
		endif

		if (iLoopEnd <0) then
			iLoopEnd = iSeqLen -1
		elseif (iLoopEnd >= iSeqLen) then
			prints("\nm_gig_toyboy WARNING: The loopend %d is after the end of the sequence, resetting to the end of the sequence",iLoopEnd)
			iLoopEnd = iSeqLen -1
		elseif (iLoopEnd == iLoopStart) then
			prints("\nm_gig_toyboy WARNING: Loopstart and end are at the same position. Setting loop end to the end of the sequence")
			iLoopEnd = iSeqLen -1
		endif

		if (iLoopEnd < iLoopStart) then
			prints("\nm_gig_toyboy WARNING: Loop end is before loop start, swapping the loop oints.")
			iTmp = iLoopStart
			iLoopStart = iLoopEnd
			iLoopEnd = iLoopStart
		endif
	else ; Use the loop oints for full playback
		iLoopStart = 0
		iLoopEnd = iSeqLen -1
	endif

	; Now find start and stop indicesin the sequencer table
	iSeqIndex init 3
	iCurStep init -1
	iOffsetIndex init 0 ; Event index fitting offset
	iOffsetOffset init 0 ; steps to wait before offset
	while ((iSeqIndex + iEventSize) <= iTableLen) do
		iPrevStep = iCurStep
		iCurStep = tab_i(iSeqIndex, iSeqTable, 0)
		if (iCurStep >= iOffset) then
			iOffsetIndex = iSeqIndex
			iOffsetOffset = (iCurStep - iOffset)
			iSeqIndex = iTableLen
		endif
		iSeqIndex += iEventSize
	od

	; Find the last event of the whole sequence
	iSeqIndex init 3
	iCurStep init -1
	iLastIndex init 0
	iLastEvent init 0
	while ((iSeqIndex + iEventSize) <= iTableLen) do
		iPrevStep = iCurStep
		iCurStep = tab_i(iSeqIndex, iSeqTable, 0)
		if (iCurStep <0) then
			iLastIndex = iSeqIndex - -iEventSize
			iLastEvent = iPrevStep
			iSeqIndex = iTableLen
		elseif (iCurStep < iPrevStep) then
			prints("\nm_gig_toyboy ERROR: Sequencer event at index %d has start time less than the previous event.",iSeqIndex)
			exitnow
		else
			iLastIndex = iSeqIndex
			iLastEvent = iCurStep
		endif
		iSeqIndex += iEventSize
	od

	; Find the loop start index and offset
	iCurStep init 0
	iLoopStartIndex init 0
	iLoopStartOffset init 0
	iSeqIndex init 3
	while ((iSeqIndex + iEventSize) <= iTableLen) do
		iCurStep = tab_i(iSeqIndex, iSeqTable, 0)
		if (iCurStep >= iLoopStart) then
			iLoopStartIndex = iSeqIndex
			iLoopStartOffset = (iCurStep - iLoopStart)
			iSeqIndex = iTableLen
		endif
		iSeqIndex += iEventSize
	od

	; Find the end of the loop
	iSeqIndex init iLoopStartIndex
	iCurStep init -1
	iPrevStep init 0
	iLoopEndIndex init 0
	iLoopEndOffset init 0
	while ((iSeqIndex + iEventSize) <= iTableLen) do
		iPrevStep = iCurStep
		iCurStep = tab_i(iSeqIndex, iSeqTable, 0)
		if (iCurStep >= iLoopEnd) then
			iLoopEndIndex = iSeqIndex - iEventSize
			iLoopEndOffset = (iLoopEnd - iPrevStep)
			iSeqIndex = iTableLen
		endif
		iSeqIndex += iEventSize
	od

	; If loop end index is 0, match for last event
	if (iLoopEndIndex == 0) then
		iLoopEndIndex = iLastIndex
		iLoopEndOffset = (iLoopEnd - iLastEvent)
	endif

	; Set the end Index for the first playthrough
	if (iLoop != 0) then
		if (iOffset >= iLoopEnd) then
			iFirstEndIndex = iLastIndex
			iFirstEndOffset = (iSeqLen - iLastEvent -1) ; remeber: counting from 0
		else
			iFirstEndIndex = iLoopEndIndex
			iFirstEndOffset = iLoopEndOffset
		endif
	else
		iFirstEndIndex = iLastIndex
		iFirstEndOffset = (iSeqLen - iLastEvent - 1) ; Remeber counting from 0
	endif

	; Initialise the k-rate variables
	kOutputs[] init (iNumParams + 3) ; start and end trigs and duration in ticks
	kEventIndex init iOffsetIndex ; Index of the current event
	kCurStart init tab_i(iOffsetIndex, iSeqTable, 0)
	kNewStart init 0 ; start of next event
	kOnWait init iOffsetOffset * iDivider ; ticks to wait for start of event
	kOffWait init tab_i((iOffsetIndex + 1), iSeqTable, 0) * iDivider -1

	kTickCount init 0 ; Ticks since last event start
	kOn init 0 ; 1 when a note is on
	kFirstRound init 1 ; Whether this is the first time around
	kParamIndex init 0 ; parameter index for read/write
	kParam init 0 ; parameter read from table

	; Set Outputs[0] and Outputs[1], the triggers to 0
	kOutputs[0] = 0
	kOutputs[1] = 0

	; Check for new evetns
	if (kInTick != 0) then ; We have a tick
		; If an event is active or not
		if (kOn == 0) then ; no current event, wait for next one
			if (kTickCount == kOnWait) then ; we have a new event
				kOn = 1 ; an event is active
				kTickCount = 0 ; reset tick counter for next event
				kOutputs[0] = 1 ; send new event trigger
				kOffWait = tab:k((kEventIndex + 1), iSeqTable, 0) * iDivider
				kOutputs[2] = kOffWait

				; Get the recorded parameters
				kParamIndex = 0
				while (kParamIndex < iNumParams) do
					kParam = tab:k((kEventIndex + 2 + kParamIndex), iSeqTable, 0)
					kOutputs[3 + kParamIndex] = kParam
					kParamIndex += 1
				od

				; Get new event
				kEventIndex += iEventSize
				if (iLoop != 1) then ; we are not looping
					if (kEventIndex > iFirstEndIndex) then ; at end
						kOnWait = -1
					else ; a normal event
						kNewStart = tab:k(kEventIndex, iSeqTable, 0)
						kOnWait = (kNewStart - kCurStart) * iDivider
						kCurStart = kNewStart
					endif ; (kEventIndex > iFirstEndIndex
				else ; We are looping
					if (kFirstRound == 1) then ; first time around
						if (kEventIndex > iFirstEndIndex) then
							kEventIndex = iLoopStartIndex
							kOnWait = (iFirstEndOffset + iLoopStartOffset + 1) * iDivider
							kCurStart = iLoopStartOffset
							kFirstRound = 0
						else ; a normal event
							kNewStart = tab:k(kEventIndex, iSeqTable, 0)
							kOnWait = (kNewStart - kCurStart) * iDivider
							kCurStart = kNewStart
						endif ; (kEventIndex > iFirstEndIndex)
					else ; normal round from loop start to loop end
						if (kEventIndex > iLoopEndIndex) then
							kEventIndex = iLoopStartIndex
							kOnWait = (iLoopEndOffset + iLoopStartOffset + 1) * iDivider
							kCurStart = iLoopStartOffset
						else ; Normal event in normal loop
							kNewStart = tab:k(kEventIndex, iSeqTable, 0)
							kOnWait = (kNewStart - kCurStart) * iDivider
							kCurStart = kNewStart
						endif ; (kEventIndex > iLoopEndIndex)
					endif ; (kFirstRound == 1)
				endif ; (iLoop != 1)

				if (kOffWait >= kOnWait) then
					kOffWait = kOnWait - 1
				endif
				kOutputs[2] = kOffWait

				; Now set the off wait
				;JBSkOffWait = tab:k((kEventIndex + 1), iSeqTable, 0) * iDivider
			endif ; (kTickCount == kOnWait
		else ; a note IS playing, we are waiting for the event end
			if (kTickCount == kOutputs[2]) then ; The event ends
				kOn = 0
				kOutputs[1] = 1 ; The event off trigger
			endif ; (kTickCount == kOffWait)
		endif ; (kOn == 0)
		kTickCount += 1 ; Increase the tick count
	endif ; (kInTick != 0)

	; Output the event and event trigger
	xout(kOutputs)
endop
