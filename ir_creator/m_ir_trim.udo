/*
m_ir_trim - Trim a recording of an impulse response

DESCRIPTION
In the wild, you may play the sine sweep from a notebook or even a phone and
perhaps record it with a handheld recorder or something. So the recording isn't
properly sync'ed. With m_ir_trim you can set a start and end time and it will
look for proper times to cut. So be a little generous with your time estimates
and let the opcode do the rest.

SYNTAX
kReady m_ir_trim SrecordingAudioFile, SoutputAudioFile, SsinesweepAudioFile \
	[, iStartTime, iStopTime, iStartThreshhold, iStopThreshhold]

INITIALIZATION
SrecordingAudioFile - The name of the audio file that holds the recording of
	your room
SsinesweepAudioFile - The name of the audio file that holds the original
	sine sweep
SoutputAudioFile - The name of the audio file that the trimmed recording
	should be written to
iStartTime (optional) - The estimated start time in seconds. If not specified
	it defaults to 0
	(Default: 0)
iStopTime (optional) - The estimated stop time in seconds. If not specified
	this defaults to the end of the recording
	(Default: -1, i.e. end of recording)
iStartThreshhold (optional) - The amplitude threshhold to detect the beginning
	of the sine sweep in percent of maximum peak. The range is limited to
	0 to 0.5. If not specified this defaults to .1 (10% of the maximum)
	(Default: -1, i.e. 0.1)
iStopThreshhold (optional) - The amplitude threshhold to detect the end of
	the recording, in percent of the maximum. This is limited to the range of
	0 to 0.5. If not specified this defaults to 0.001 (0.1% of the maximum)
	(Default: -1, i.e. 0.001)

PERFORMANCE
kReady - When the opcode has finished this is set to 1. It is 0 otherwise

CREDITS
Author: Jeanette C.
*/

opcode m_ir_trim, k, SSSojjj
	SinputFile, SoutputFile, SsweepFile, iStartTime, iStopTime, iStartThresh, \
	iStopThresh xin

	; Initialisation and setup
	kReady init 0

	; Get the file lengths and samplerates for calculations
	iInputLen = filelen(SinputFile)
	iInputSr = filesr(SinputFile)
	iSweepLen = filelen(SsweepFile)

	; Now set and limit the input parameters
	if ((iStartTime < 0) || (iStartTime > (iInputLen - iSweepLen))) then
		iStartTime = 0
		prints("\nm_ir_trim INFO: setting start time to %f seconds.",iStartTime)
	endif

	if ((iStopTime < (iStartTime + iSweepLen)) || (iStopTime > iInputLen)) then
		iStopTime = iInputLen
		prints("\nm_ir_trim INFO: setting stop time to %f seconds.",iStopTime)
	endif

	if (iStartThresh <0) then
		iStartThresh = .1
	else
		iStartThresh = limit:i(iStartThresh, 0, .5)
	endif

	if (iStopThresh <0) then
		iStopThresh = .001
	else
		iStopThresh = limit:i(iStopThresh, 0, .5)
	endif

	; Calculate original start and stop indices
	iStartIndex = round:i(iStartTime * iInputSr)
	iStopIndex = round:i(iStopTime * iInputSr)

	; Load the recording file into two tables (one for each channel)
	iLeftFt = ftgentmp(0, 0, (iInputLen*iInputSr), 1, SinputFile, 0, 0, 1)
	iRightFt = ftgentmp(0, 0, (iInputLen*iInputSr), 1, SinputFile, 0, 0, 2)

	; Find the peak amplitude in the file channels
	iSampleIndex init iStartIndex
	iMaxL init 0
	iMaxR init 0
	while (iSampleIndex <= iStopIndex) do
		iSampleL = tab_i(iSampleIndex, iLeftFt, 0)
		iSampleR = tab_i(iSampleIndex, iRightFt, 0)
		iMaxL = max:i(abs:i(iSampleL), iMaxL)
		iMaxR = max:i(abs:i(iSampleR), iMaxR)
		iSampleIndex += 1
	od

	; Choose the maximum of them both
	iMax = max:i(iMaxL, iMaxR)

	; Find first values above start threshhold
	iFirstPeakL init 0
	iFirstPeakR init 0
	iSampleIndex = iStartIndex
	while ((iFirstPeakL == 0) || (iFirstPeakR == 0)) && (iSampleIndex <= iStopIndex) do
		iSampleL = tab_i(iSampleIndex, iLeftFt, 0)
		iSampleR = tab_i(iSampleIndex, iRightFt, 0)
		
		; Check if a sample is above the start threshhold
		if (iFirstPeakL == 0) then
			if (abs:i(iSampleL) >= (iStartThresh * iMax)) then
				iFirstPeakL = iSampleIndex
			endif
		endif
		if (iFirstPeakR == 0) then
			if (abs:i(iSampleR) >= (iStartThresh * iMax)) then
				iFirstPeakR = iSampleIndex
			endif
		endif
		iSampleIndex += 1
	od

	; Find the first zero-crossing
	iFirstZeroL init 0
	iFirstZeroR init 0
	iPrevL init 0
	iPrevR init 0
	if (iFirstPeakL == 0) then
		iFirstZeroL = iStartIndex
	else
		iPrevL = tab_i(iFirstPeakL, iLeftFt, 0)
		iSampleIndex = iFirstPeakL
		while ((iFirstZeroL == 0) && (iSampleIndex >= iStartIndex)) do
			iSampleL = tab_i(iSampleIndex, iLeftFt, 0)
			if ((iSampleL * iPrevL) <= 0) then
				iFirstZeroL = iSampleIndex
			endif
			iPrevL = iSampleL
			iSampleIndex -= 1
		od

		if (iFirstZeroL == 0) then
			iFirstZeroL = iStartIndex
		endif
	endif

	; Check the right side
	if (iFirstPeakR == 0) then
		iFirstZeroR = iStartIndex
	else
		iPrevR = tab_i(iFirstPeakR, iRightFt, 0)
		iSampleIndex = iFirstPeakR
		while ((iFirstZeroR == 0) && (iSampleIndex >= iStartIndex)) do
			iSampleR = tab_i(iSampleIndex, iRightFt, 0)
			if ((iSampleR * iPrevR) <= 0) then
				iFirstZeroR = iSampleIndex
			endif
			iPrevR = iSampleR
			iSampleIndex -= 1
		od

		if (iFirstZeroR == 0) then
			iFirstZeroR = iStartIndex
		endif
	endif

	; Find the last value above the stop threshhold
	iLastPeakL init 0
	iLastPeakR init 0
	iSampleIndex = iStopIndex
	while ((iLastPeakL == 0) || (iLastPeakR == 0)) && (iSampleIndex >= max:i(iFirstPeakL, iFirstPeakR)) do
		iSampleL = tab_i(iSampleIndex, iLeftFt, 0)
		iSampleR = tab_i(iSampleIndex, iRightFt, 0)
		if (iLastPeakL == 0) then
			if (abs:i(iSampleL) >= (iStopThresh * iMax)) then
				iLastPeakL = iSampleIndex
			endif
		endif
		if (iLastPeakR == 0) then
			if (abs:i(iSampleR) >= (iStopThresh * iMax)) then
				iLastPeakR = iSampleIndex
			endif
		endif

		iSampleIndex -= 1
	od

	; Find the last zero-crossing
	iLastZeroL init 0
	iLastZeroR init 0
	if (iLastPeakL == 0) then
		iLastZeroL = iStopIndex
	else
		iPrevL = tab_i(iLastPeakL, iLeftFt, 0)
		iSampleIndex = iLastPeakL
		while ((iLastZeroL == 0) && (iSampleIndex <= iStopIndex)) do
			iSampleL = tab_i(iSampleIndex, iLeftFt, 0)
			if ((iSampleL * iPrevL) <= 0) then
				iLastZeroL = iSampleIndex
			endif
			iSampleIndex += 1
		od

		if (iLastZeroL == 0) then
			iLastZeroL = iStopIndex
		endif
	endif

	if (iLastPeakR == 0) then
		iLastZeroR = iStopIndex
	else
		iPrevR = tab_i(iLastPeakR, iRightFt, 0)
		iSampleIndex = iLastPeakR
		while ((iLastZeroR == 0) && (iSampleIndex <= iStopIndex)) do
			iSampleR = tab_i(iSampleIndex, iRightFt, 0)
			if ((iSampleR * iPrevR) <= 0) then
				iLastZeroR = iSampleIndex
			endif
			iPrevR = iSampleR
			iSampleIndex += 1
		od

		if (iLastZeroR == 0) then
			iLastZeroR = iStopIndex
		endif
	endif

	; Check first and last zeroes, if they match start and stop, inform the
	; user to adjust trim times
	if (min:i(iFirstZeroL, iFirstZeroR) == iStartIndex) then
		prints("\nm_ir_trim WARNING: the first zero-crossing detected at start of range.\nYou might want to choose an earlier start time.")
	endif

	if (max:i(iLastZeroL, iLastZeroR) == iStopIndex) then
		prints("\nm_ir_trim WARNING: the last zero-crossing detected at end of range.\nYou might want to choose a later stop time.")
	endif

	; Now create the output tables
	iOutStart init min:i(iFirstZeroL, iFirstZeroR)
	iOutStop init max:i(iLastZeroL, iLastZeroR)
	iOutLen = (iOutStop - iOutStart + 1)
	iOutL = ftgentmp(0, 0, -iOutLen, 2, 0)
	iOutR = ftgentmp(0, 0, -iOutLen, 2, 0)

	; Copy inpu8t to output
	iSampleIndex = iOutStart
	iOutIndex init 0
	while (iSampleIndex <= iOutStop) do
		if ((iSampleIndex >= iFirstZeroL) && (iSampleIndex <= iLastZeroL)) then
			iSampleL = tab_i(iSampleIndex, iLeftFt, 0)
		else
			iSampleL = 0
		endif

		if ((iSampleIndex >= iFirstZeroR) && (iSampleIndex <= iLastZeroR)) then
			iSampleR = tab_i(iSampleIndex, iRightFt, 0)
		else
			iSampleR = 0
		endif

		tabw_i(iSampleL, iOutIndex, iOutL, 0)
		tabw_i(iSampleR, iOutIndex, iOutR, 0)
		iOutIndex += 1
		iSampleIndex += 1
	od

	; Write the output file
	if (kReady == 0) then
		kSampleIndex = 0
		while (kSampleIndex < iOutLen) do
			aOutL = tab:a(kSampleIndex, iOutL, 0)
			aOutR = tab:a(kSampleIndex, iOutR, 0)
			fout(SoutputFile, -1, aOutL, aOutR)
			kSampleIndex += 1
		od

		; We are done
		kReady = 1
	endif

	; output the ready status
	xout(kReady)
endop
