/*
m_ir_finalise - Process a stereo raw impulse response into a usable output

DESCRIPTION
m_ir_finalise takes two tables, holding the two channels of a raw IR, and
processes them into one stereo audio file that is usable by Csound and other
software tools to create convolution reverbs.
This means that only the relevant samples will be cut from the raw data and
it will be normalised to the range of -1 to 1, which is the usual range for
audio files.

SYNTAX
kReady m_ir_finalise SoutputAudioFile, SsweepAudioFile, iRawLeftFt, \
	iRawRightFt[, iStopThreshold, iStereoBalance]

INITIALIZATION
SoutputAudioFile - Name of the stereo audio file that the final IR should be
	written to. This is in the format of the Csound orchestra
SsweepAudioFile - Name of the audio file with the original sine sweep
iRawLeftFt, iRawRightFt - The two ftables holding the left and right channel
	of the raw impulse response
iStopThreshold (optional) - Threshold in percent of the maximum volume at
	which the opcode stops copying data. In the range of 0 to .5
	(Default: -1, i.e. 0.001)
iStereoBalance (optional) - If this is non-zero the peak amplitudes of both
	channels will be matched, so the reverb sounds centred in the middle of
	the stereo panorama.
	(Default: 0)

PERFORMANCE
kReady - This is 1 if the process is finished and 0 otherwise

CREDITS
Author: Jeanette C.
*/

opcode m_ir_finalise, k, SSiijo
	SoutFile, SsweepFile, iRawL, iRawR, iStopThresh, iBalance xin
	setksmps 1

	; Initialisation and setup
	kReady init 0 ; ready status of the process

	; Check the input tables
	if (ftexists(iRawL) == 0) then
		prints("\nm_ir_finalise ERROR: The left raw input table number %d does not exist.", iRawL)
		exitnow
	endif
	if (ftexists(iRawR) == 0) then
		prints("\nm_ir_finalise ERROR: The right raw input table number %d does not exist.", iRawR)
		exitnow
	endif

	; Check the threshold values
	if (iStopThresh <0) then
		iStopThresh = .001
	else
		iStopThresh = limit:i(iStopThresh, 0, .5)
	endif

	; Get the length of the original sweep
	iSweepLen = filelen(SsweepFile) * filesr(SsweepFile)

	; Get the length of the raw IR
	iRawLen = ftlen(iRawL)

	; Now check the raw IR for maximum
	iSampleIndex init iSweepLen + 64 ; Plus the convolver partition size
	iMaxL init 0
	iMaxR init 0
	while (iSampleIndex < iRawLen) do
		iSampleL = tab_i(iSampleIndex, iRawL, 0)
		iSampleR = tab_i(iSampleIndex, iRawR, 0)
		iMaxL = max:i(iMaxL, abs:i(iSampleL))
		iMaxR = max:i(iMaxR, abs:i(iSampleR))
		iSampleIndex += 1
	od
	iMax = max:i(iMaxL, iMaxR)

	; Now find the points where the raw IR drops below the threshold
	; Go in reverse to find the first sample above the threshold
	iSampleIndex = iRawLen - 1
	iRevMax init 0
	; Remeber the convolver partition size
	while ((iRevMax == 0) && (iSampleIndex >= (iSweepLen + 64))) do
		iSampleL = tab_i(iSampleIndex, iRawL, 0)
		iSampleR = tab_i(iSampleIndex, iRawR, 0)
		iCurMax = max:i(abs:i(iSampleL), abs:i(iSampleR))
		if (iCurMax >= (iMax * iStopThresh)) then
			iRevMax = iSampleIndex
		endif
		iSampleIndex -= 1
	od

	; Now find the zero crossings after the threshold
	iStopL init 0
	iStopR init 0
	if (iRevMax == 0) then ; Copy to end of table
		iRevMax = iRawLen -1
		iStopL = iRawLen - 1
		iStopR = iRawLen - 1
	else ; find true zero crossings
		iSampleIndex = iRevMax
		iPrevSampleL = tab_i(iRevMax, iRawL, 0)
		iPrevSampleR = tab_i(iRevMax, iRawR, 0)
		while ((iStopL == 0) || (iStopR == 0)) && (iSampleIndex < iRawLen) do
			iSampleL = tab_i(iSampleIndex, iRawL, 0)
			iSampleR = tab_i(iSampleIndex, iRawR, 0)
			if (iStopL == 0) then
				if ((iSampleL * iPrevSampleL) < 0) || (iSampleL == 0) then
					iStopL = iSampleIndex
				endif
			endif

			if (iStopR == 0) then
				if ((iSampleR * iPrevSampleR) <0) || (iSampleR == 0) then
					iStopR = iSampleIndex
				endif
			endif
			iPreSampleL = iSampleL
			iPrevSampleR = iSampleR
			iSampleIndex += 1
		od

		; Make sure we have proper stop indices
		if (iStopL == 0) then
			iStopL = iRawLen -1
		endif
		if (iStopR == 0) then
			iStopR = iRawLen -1
		endif
	endif

	; Now create the final IR tables
	iOutStop = max:i(iStopL, iStopR) + 1
	iOutLen = iOutStop - iSweepLen - 64 ; Remember the convolver partition size
	iOutL = ftgentmp(0, 0, -iOutLen, 2, 0)
	iOutR = ftgentmp(0, 0, -iOutLen, 2, 0)

	; Find the maximum normalisation factor
	;iNormL init 0
	;iNormR init 0
	if (iBalance != 0) then
		iNormL init 1 / iMaxL
		iNormR init 1 / iMaxR
	else
		iNormL init 1 / iMax
		iNormR init 1 / iMax
	endif

	; Copy the slice from the input tables
	iSampleIndex = iSweepLen + 64 ; Plus the convolver partition size
	iOutIndex init 0
	while (iSampleIndex < iOutStop) do
		if (iSampleIndex < iStopL) then
			iSampleL = tab_i(iSampleIndex, iRawL, 0)
		else
			iSampleL = 0
		endif
		if (iSampleIndex < iStopR) then
			iSampleR = tab_i(iSampleIndex, iRawR, 0)
		else
			iSampleR = 0
		endif

		tabw_i((iSampleL * iNormL), iOutIndex, iOutL, 0)
		tabw_i((iSampleR * iNormR), iOutIndex, iOutR, 0)
		iOutIndex += 1
		iSampleIndex += 1
	od

	; Write the output tables to the output audio file
	if (kReady == 0) then
		kSampleIndex init 0
		while (kSampleIndex < iOutLen) do
			aOutL = tab:a(kSampleIndex, iOutL, 0)
			aOutR = tab:a(kSampleIndex, iOutR, 0)
			fout(SoutFile, -1, aOutL, aOutR)
			kSampleIndex += 1
		od

		; Close the file and set ready status
		ficlose(SoutFile)
		kReady = 1
	endif

	; Output the ready status
	xout(kReady)
endop
