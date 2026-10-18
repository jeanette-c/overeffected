/*
m_load_file - Load a mono or stereo audio file and output two channels

DESCRIPTION
This UDO loads a mono or stereo audio file and outputs two channels

SYNTAX
aOutL, aOutR m_load_file Sfilename[, iSkipTime]

INITIALIZATION
Sfilename - The name of the audio file to load
iSkipTime (optional) - Time to skip at the beginning of file in seconds.
	(Default: 0)

PERFORMANCE
aOutL, aOutR - The two audio output channels

CREDITS
Author: Jeanette C.
*/

opcode m_load_file, aa, So
	Sfilename, iSkipTime xin

	; Get file information
	if (filevalid(Sfilename) != 1) then
		prints("\nm_load_file ERROR: Cannot load the file %s, not valid.",Sfilename)
		exitnow
	endif

	iNumChan = filenchnls(Sfilename)
	if (iNumChan >2) then
		prints("\nm_load_file ERROR: the file %s has more than two channels.",Sfilename)
		exitnow
	endif

	; Initialis the audio outputs
	aOutL init 0
	aOutR init 0

	if (iNumChan == 1) then
		aOutL diskin2 Sfilename, 1, iSkipTime
		aOutR = aOutL
	else
		aOutL, aOutR diskin2 Sfilename, 1, iSkipTime
	endif

	; Output the audio
	xout(aOutL, aOutR)
endop
