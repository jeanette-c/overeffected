/*
m_wt_wav_import - Import wavetables stored in audio files

DESCRIPTION
This opcode creates a wavetable by importing a folder of audio files, where
each audio file holds one cycle of a waveform. With this opcode you can easily
import one of the AKWF (Adventure Kid WaveForms).
NOTE: Android users may have to use the full path to the folder, beginning with
/storage/emulated/0/

SYNTAX
iWavetable m_wt_wav_import iWaveSize, Sfolder, SfileExtension[, iShuffle]

INITIALIZATION
iWavetable - Output ftable holding the list of all waves, i.e. the number of
	the ftables in which the waves are stored.
	If no wavetable could be created, 0 is returned, but no error is reported.
iWaveSize - Size of a single cycle wave, how many sample points. Advised
	sizes are power of two, i.e. 128, 256, 512, 1024, 2048, 4096, ...
	these can have a few advantages down the line or when exporting waves to
	other synthesizers. A wave size of 0 means, that the size of the original
	samples is used
Sfolder - The folder to load from
SfileExtension - The extension of the audio files to consider. If you want to
	import wav files this will be ".wav", if it should be aiff files it will be
	".aiff", the dot (.) is important!
iShuffle (optional) - If greater zero the wavetable will be shuffled after
	creation (default: 0)

PERFORMANCE

CREDITS
Author: Jeanette C. and Scott Daughtrey (ST Music)
*/

opcode m_wt_wav_import, i, iSSo
	iWaveSize, Sdirectory, Sextension, iShuffle xin

	; Setup and initialisation
	iWaveSize = abs:i(round:i(iWaveSize))

	; Try to read the directory
	Sfiles[] = directory(Sdirectory, Sextension)

	; Check if any files were found
	iNumFiles = lenarray(Sfiles)
	if (iNumFiles == 0) then
		prints("\nERROR m_wt_wav_import: No files were found in folder %s\nHelp: you had a typo, the folder might be empty or unreadable\nor there are no audio files with the extension %s.", Sdirectory, Sextension)
		iWavetable init 0
	else
		iWavetable = ftgen(0, 0, -iNumFiles, -2, 0) ; placeholder wave list
		
		; Create the waves
		iTablePos init 0
		iCurWave init 0 ; ftalb enumber of the currently loaded sample
		iCurRes init 0 ; ftable number of the current resampled wave
		while (iTablePos < iNumFiles) do
			iCurWave = ftgentmp(0, 0, 0, 1, Sfiles[iTablePos], 0, 0, 1)
			iCurSize = nsamp(iCurWave)

			; Resample / copy and write to wavetable
			if (iWaveSize == 0) then
				iCurRes = ftgen(0, 0, -iCurSize, 32, -iCurWave, 1, 1, 0)
			else
				iCurRes = ftgen(0, 0, -iWaveSize, 32, -iCurWave, 1, 1, 0)
			endif
			tabw_i(iCurRes, iTablePos, iWavetable, 0)
			iTablePos += 1
		od

		; Shuffle the table, if required
		if (iShuffle >0) then
			tableshufflei(iWavetable)
		endif
	endif ; if any files were actually read

	; Output the wavetable
	xout(iWavetable)
endop
