/*
m_ir_init - Create the initial data for creating a room IR

DESCRIPTION
This UDO will create the three dataset to create a room IR, which is:
* a sine sweep of given length
* a inverse/reverse of that sine sweep
* a table with scaling factors
The sine sweep will be played through a speaker and recorded via microphones.
The resultant recording of the sweep being played to the room is either
directly in sync with the original sweep or it has to be edited, i.e. the right
offset in the recording has to be found. Also the recording should end when
the volume drops below a certain threshhold (usually -90dB or -70dB).
The resulting IR will be crated with the m_make_ir UDO.

SYNTAX
m_ir_init iSweepLength, SsweepAudioFile, SinverseAudioFile[, iInitialFreq, \
	iFinalFreq]

INITIALIZATION
iSweepLength - Length of the sine sweep in seconds. This is in the range of
	0.001 to 60 and it is internally limited to this range
SsweepAudioFile - Name of the audiofile, where the sweep will be stored. The
	audio file will be in the sample format of the Csound orchestra
SinverseAudioFile - Name of the audiofile, where the inverse sine sweep will
	be stored. The audio file will be in the sample format of the Csound
	orchestra
iIOnitialFreq (optional) - Lowest frequency of the sine sweep. If this is below
	0 or above the highest frequency, it will default to 20Hz
	(Default: -1, i.e. 20Hz)
iFinalFreq (optional) - Highest frequency of the sine sweep. If this is below
	0 or the lowest frequency or above half the samplerate, it will default
	to half of the samplerate of the Csound orchestra
	(Default: -1, i.e. samplerate / 2)

PERFORMANCE

CREDITS
Author: Jeanette C.
*/

opcode m_ir_init, 0, iSSjj
	iSweepLength, SsweepFile, SinverseFile, iInitFreq, \
	iFinalFreq xin

	; Setup and initialisation
	iSweepLength = limit:i(iSweepLength, .001, 60)
	if ((iInitFreq <= 0) || (iInitFreq >= iFinalFreq) \
		|| (iInitFreq >= (sr / 2))) then
		iInitFreq = 20
	endif

	if ((iFinalFreq <0) || (iFinalFreq > (sr / 2)) \
		|| (iFinalFreq <= iInitFreq)) then
		iFinalFreq = sr / 2
	endif
	
	; Create the three f-tables
	iTableLen = ceil:i(iSweepLength * sr)
	iSweepFt = ftgentmp(0, 0, -iTableLen, 2, 0)
	iScaleFt = ftgentmp(0, 0, -iTableLen, 2, 0)
	iInverseFt = ftgentmp(0, 0, -iTableLen, 2, 0)

	; Now fill the tables, this has to be done in two loops
	iRate = log(iFinalFreq / iInitFreq)
	iSampleIndex init 0
	while (iSampleIndex < iTableLen) do
		iScaleValue = exp((iSampleIndex * iRate) / (iSweepLength * sr))
		iSineValue = sin((2 * $M_PI * iInitFreq * iSweepLength / iRate) \
			* (iScaleValue -1))
		tabw_i(iSineValue, iSampleIndex, iSweepFt, 0)
		tabw_i(iScaleValue, iSampleIndex, iScaleFt, 0)
		iSampleIndex += 1
	od

	; Now write the reverse/inverse sweep
	iReverseIndex init iTableLen - 1
	iSampleIndex = 0
	while (iReverseIndex >= 0) do
		iInvValue = tab_i(iReverseIndex, iSweepFt, 0)
		iScaleValue = tab_i(iSampleIndex, iScaleFt, 0)
		tabw_i((iInvValue / iScaleValue), iSampleIndex, iInverseFt, 0)
		iSampleIndex += 1
		iReverseIndex -= 1
	od

	; Now save the three tables to disk
	iResult = ftaudio(iSweepFt, SsweepFile, -1)
	if (iResult == 0) then
		prints("\nm_ir_init ERROR: saving the sine sweep to the audio file %s failed.", SsweepFile)
	endif

	iResult = ftaudio(iInverseFt, SinverseFile, -1)
	if (iResult == 0) then
		prints("\nm_ir_init ERROR: saving the inverse sine sweep to the audio file %s failed.", SinverseFile)
	endif
endop
