/*
m_wt_split_by_wave - Import a wavetable from an audio file (based on wave size)

DESCRIPTION
This UDO will split an audio file into a wavetable. You specify the size of one
wave inside the original audio file and you can choose the number of waves to
"import".

SYNTAX
iWavetable m_wt_split_by_wave iTableSize, iWaveSize, SwaveFile, \
	iInputWaveSize[, iFirstWave, iShuffle]

INITIALIZATION
iWavetable - Output ftable holding the list of all waves, i.e. the number of
	the ftables in which the waves are stored
iTableSize - Size of the wavetable, i.e. how many single cycle waves should
	be created. If this is set to 0 the maximum number of waves will be taken
	from the input file
iWaveSize - Size of a single cycle wave, how many sample points. Advised
	sizes are power of two, i.e. 128, 256, 512, 1024, 2048, 4096, ...
	This is the wave size of the created table, NOT the input table. If this is
	set to 0, the size of the created waves is the same as the size of the
	imported waves
SwaveFile - The name of the audio file holding the wavetable that you want to
	import
iInputWaveSize - Size of an input wave, i.e. the number of samples per wave.
	If this will not yield a whole number of waves, an error is returned and
	no table will be created. So total number of samples in the audio file
	divided by this value must be a whole number, like 37, NOT a decimal number
	like 41.71
iFirstWave (optional) - This is the first wave you want to import from the
	audio file. You don't have to import the whole wavetable. By default this
	opcode will begin at the beginning of the file. If this value is greater
	than the number of waves, it will be ignored, i.e. the whole wavetable
	will be imported
	(default: 0)
iShuffle (optional) - If greater zero the wavetable will be shuffled after
	creation (default: 0)

PERFORMANCE

CREDITS
Author: Scott Daughtrey (ST Music) and Jeanette C.
*/

opcode m_wt_split_by_wave, i, iiSioo
	iTableSize, iWaveSize, SwaveFile, iInputWaveSize, iFirstWave, iShuffle xin

	; Initialisation and setup
	SopcodeName init "m_wt_split_by_wave"
	; Limit and round input numbers
	iTableSize = abs:i(round:i(iTableSize))
	iWaveSize = abs:i(round:i(iWaveSize))
	iInputWaveSize = abs:i(round:i(iInputWaveSize))
	iWavetable init -1

	; Read the audiofile into a table
	if (filevalid(SwaveFile) == 0) then ; file cannot be read
		prints("\nERROR %s: the audiofile %s cannot be read.\nMaybe you misspelled the name or you don't have permission to read it.", SopcodeName, SwaveFile)
		igoto Output
	endif
	
	; the file can be read
	if (iInputWaveSize <16) then ; this must be at least 16
		prints("\nERROR %s: The minimum input wave size is 16.\nYou said that the waves in %s are of size %d", \
			SopcodeName, SwaveFile, iInputWaveSize)
		igoto Output
	endif
	
	; The wave size is properly given
	; Read the data into an ftable, make sure to just grab 1 channel
	iRawData = ftgentmp(0, 0, 0, -1, SwaveFile, 0, 0, 1)

	; Check that the wave size is feasible
	if ((nsamp(iRawData) % iInputWaveSize) != 0) then ; not an exact match
		prints("\nERROR %s: Wrong wave size or the file %s is corrupt.\nThe file contains %d samples. Split into waves of size %d, which does not work.", \
			SopcodeName, SwaveFile, nsamp(iRawData), iInputWaveSize)
		igoto Output
	endif

	; The wave size fits a proper table size
	; Calculate the input and output wave size and table size
	iNumberOfWaves = nsamp(iRawData) / iInputWaveSize
	
	if (iWaveSize <16) then
		iWaveSize = iInputWaveSize
	endif

	; Now for table sizes
	if (iFirstWave >= iNumberOfWaves) then ; ignore first wave
		iImportWaves = iNumberOfWaves
		iFirstWave = 0
	else
		iImportWaves = iNumberOfWaves - iFirstWave
	endif
	
	if ((iTableSize > iImportWaves) || (iTableSize < 1)) then
		iTableSize = iImportWaves
	endif

	; Now create the wavetable, an empty list table
	iWavetable = ftgen(0, 0, -iTableSize, 2, 0)

	; Go through the input table and create the single cycle waves
	iCurPos init iFirstWave
	iCurWritePos init 0
	while (iCurWritePos < iTableSize) do
		; Create a temp table and copy a slice from the raw wavetable
		iCurTmpWave = ftgentmp(0, 0, -iInputWaveSize, 2, 0)
		vcopy_i(iCurTmpWave, iRawData, iInputWaveSize, 0, \
			(iCurPos * iInputWaveSize))

		; Now copy or resample the copied wave
		if (iWaveSize == iInputWaveSize) then ; no resampling
			iCurWave = ftgen(0, 0, -iWaveSize, 2, 0)
			tableicopy(iCurWave, iCurTmpWave)
		else ; resample
			iCurWave = ftgen(0, 0, -iWaveSize, 32, -iCurTmpWave, 1, 1, 0)
		endif

		; Write the ftable number of this wave to the list table and go on
		tabw_i(iCurWave, iCurWritePos, iWavetable, 0)
		iCurPos += 1
		iCurWritePos += 1
	od

	; Optionally shuffle the table
	if (iShuffle != 0) then
		tableshufflei(iWavetable)
	endif

	; Output the wavetable
Output:
	xout(iWavetable)
endop
