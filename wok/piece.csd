/*
Csound piece by Jeanette C. - written in 2026

Sections in this piece:
ORCHESTRA:
	HEADER - ocr header and includes
	INIT - initialisation and setup instruments
	TESTING - Instruments to test parts of the setup
	UTILITY - Utility and auxiliary instruments
	INSTRUMENTS - the instruments or synth voices that play (sound generation)
	SEQUENCER - Instruments generating score and control
SCORE:
	SETUP - Call all init instruments
	REHEARSAL - call test instruments
	PERFORMANCE - start the piece
*/
<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
</CsOptions>

<CsVersion>
After 6.17
</CsVersion>

<CsLicence>
GNU General Public Licence - Version 3
</CsLicence>

; ==============================================
<CsInstruments>
;=======================================
; SECTION HEADER
sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; Include the necessary UDOs
; Modulators and utilities
#include "m_aid_d2f.udo" ; time conversion utility
#include "m_mod_dadsr_ki.udo" ; k-rate dadsr envelope
#include "m_mod_dadsr_ai.udo" ; a-rate dadsr envelope
#include "m_mod_mover_k.udo" ; k-rate LFO
#include "m_mod_mover_a.udo" ; a-rate LFO
; Metronome and sequencing
#include "m_gig_metro.udo" ; The metronome
#include "m_gig_toyboy.udo" ; A simple sequencer
; Wavetable and oscillators
#include "m_wt_harm_spacer.udo" ; Harm spacer wavetable generator
#include "m_wt_edge.udo" ; Edge wavetable generator
#include "m_wt_wav_import.udo" ; make wavetable from folder of files
#include "m_wt_split_by_wave.udo" ; make wavetable from WaveEdit file
#include "m_ww_flatliner.udo" ; Linear wavetable morpher
#include "m_fun_osc.udo" ; simple table oscillator
#include "m_fun_uosc.udo" ; simple unison table oscillator
; Drum voices
#include "m_drum_kick.udo"
#include "m_drum_snare.udo"
#include "m_drum_tom.udo"
#include "m_drum_clap.udo"
#include "m_drum_hihat.udo"
#include "m_drum_mhat.udo"
; Filters
#include "m_tint_ladder_m2m.udo" ; mono to mono ladder filter
#include "m_tint_ladder_s2s.udo" ; stereo to stereo ladder filter
#include "m_tint_multifilt_m2m.udo" ; multimode/type filter mono->mono
#include "m_tint_multifilt_m2s.udo" ; multimode/type filter mono->stereo
#include "m_tint_multifilt_s2s.udo" ; multimode/type filter stereo->stereo
; Effects and signal routing
#include "m_sg_send_m.udo" ; Send a mono channel
#include "m_sg_send_s.udo" ; Send a stereo channel
#include "m_sg_recv_m.udo" ; Receive a mono channel
#include "m_sg_recv_s.udo" ; Receive a stereo channel
#include "m_sg_hardy_m.udo" ; Mono distortion
#include "m_sg_hardy_s.udo" ; Stereo distortion
#include "m_ws_doublefold.udo" ; Wavefolder

; Set global variables
giRecord init 0 ; if 1, dump everything to files, otherwise play

;=======================================
; SECTION INIT

; Instrument to create the necessary wavetables
instr MakeTable ; make all tables
	; Set up a basic sine table
	iSine = ftgenonce(0, 0, 32678, 10, 1)
	iSineTab = ftgen(0, 0, 2, -2, iSine, iSine)
	chnset(iSineTab,"Table.Sine")

	; Set up the harm spacer table Harm1
	iHarm1TableSize init 64
	iHarm1WaveSize init 1024
	iHarm1MaxHarm init 100
	iHarm1PartStep init 3
	iHarm1StepDev init 4
	iHarm1AmpDev init 1
	iHarm1HaveFund init 0
	iHarm1MinHarm init 2
	iHarm1HaveMinHarm init 0
	iHarm1Curve init 3
	iHarm1StepCurve init 1
	iHarm1 = m_wt_harm_spacer(iHarm1TableSize, iHarm1WaveSize, iHarm1MaxHarm, \
		iHarm1PartStep, iHarm1StepDev, iHarm1AmpDev, iHarm1HaveFund, \
		iHarm1MinHarm, iHarm1HaveMinHarm, iHarm1Curve, iHarm1StepCurve)
	chnset(iHarm1, "Table.Harm1")

	; Set up edge table Edge1
	iEdge1TableSize init 64
	iEdge1WaveSize init 1024
	iEdge1EarliestPeak init 0
	iEdge1LatestPeak init .3
	iEdge1PeakDev init .1
	iEdge1MinUpperHarm init 16
	iEdge1MaxUpperHarm init 96
	iEdge1 = m_wt_edge(iEdge1TableSize, iEdge1WaveSize, iEdge1EarliestPeak, \
		iEdge1LatestPeak, iEdge1PeakDev, iEdge1MinUpperHarm, iEdge1MaxUpperHarm)
	chnset(iEdge1, "Table.Edge1")

	; The AKWF piano table
	iPianoSize init 1024
	SpianoFolder = "AKWF_piano"
	SpianoExt = ".wav"
	iAkwfPiano = m_wt_wav_import(iPianoSize, SpianoFolder, SpianoExt)
	chnset(iAkwfPiano, "Table.AkwfPiano")

	; The AKWF bw_squrounded table
	iSquroundSize init 1024
	SsquroundFolder = "AKWF_bw_squrounded"
	SsquroundExt = ".wav"
	iAkwfBw_squrounded = m_wt_wav_import(iSquroundSize, SsquroundFolder, \
		SsquroundExt)
	chnset(iAkwfBw_squrounded, "Table.AkwfSquRounded")

	; The WaveEdit talking
	iTalkingTableSize init 64
	iTalkingWaveSize init 1024
	StalkingFile = "talking.wav"
	iTalkingInputSize init 256
	iTalking = m_wt_split_by_wave(iTalkingTableSize, iTalkingWaveSize, \
		StalkingFile, iTalkingInputSize)
	chnset(iTalking, "Table.WE_Talking")

	; The WaveEdit organs01
	iOrgansTableSize init 64
	iOrgansWaveSize init 1024
	SorgansFile = "organs01.wav"
	iOrgansInputSize init 256
	iOrgans = m_wt_split_by_wave(iOrgansTableSize, iOrgansWaveSize, \
		SorgansFile, iOrgansInputSize)
	chnset(iOrgans, "Table.WE_Organs")
endin

; Instrument to create scales and other important settings
instr MakeData ; make all other data
	; Create the 8^(1/8) scale
	iScale8 = ftgen(0, 0, -13, -2, 8, 2, 440, 69, 1, 1.042405650664430, \
		1.097398975786775, 1.168716495047216, 1.261203874963742, \
		1.381145167545526, 1.536689780001555, 1.738406185947395, 2)
	chnset(iScale8, "Scale.Eight")

	; Load simple voice patches
	iDaFunk = ftgen(0, 0, -88, -2, 0)
	ftload("dafunk.patch", 1, iDaFunk)
	chnset(iDaFunk,"Patch.DaFunk")
	iQuarter = ftgen(0, 0, -88, -2, 0)
	ftload("quarterback.patch", 1, iQuarter)
	chnset(iQuarter, "Patch.FunkyQuarter")
	iFunkyGuitar = ftgen(0, 0, -88, -2, 0)
	ftload("funkyguitar.patch", 1, iFunkyGuitar)
	chnset(iFunkyGuitar, "Patch.FunkyGuitar")
	iFunkyPumper = ftgen(0, 0, -88, -2, 0)
	ftload("funkypumper.patch", 1, iFunkyPumper)
	chnset(iFunkyPumper, "Patch.FunkyPumper")
	iFunkyPiano = ftgen(0, 0, -88, -2, 0)
	ftload("funkypiano.patch", 1, iFunkyPiano)
	chnset(iFunkyPiano, "Patch.FunkyPiano")
	iNoiseSweeper = ftgen(0, 0, -88, -2, 0)
	ftload("noisesweeper.patch", 1, iNoiseSweeper)
	chnset(iNoiseSweeper, "Patch.NoiseSweeper")
	iFunkyLead = ftgen(0, 0, -88, -2, 0)
	ftload("funkylead.patch", 1, iFunkyLead)
	chnset(iFunkyLead, "Patch.FunkyLead")
	iCrystalBell = ftgen(0, 0, -88, -2, 0)
	ftload("crystalbell.patch", 1, iCrystalBell)
	chnset(iCrystalBell, "Patch.CrystalBell")
	iSawPick = ftgen(0, 0, -88, -2, 0)
	ftload("sawpick.patch", 1, iSawPick)
	chnset(iSawPick, "Patch.SawPick")
	iSineBell = ftgen(0, 0, -88, -2, 0)
	ftload("sinebell.patch", 1, iSineBell)
	chnset(iSineBell, "Patch.SineBell")
	iReesee = ftgen(0, 0, -88, -2, 0)
	ftload("reesee.patch", 1, iReesee)
	chnset(iReesee, "Patch.Reesee")
	iPianoBell = ftgen(0, 0, -88, -2, 0)
	ftload("pianobell.patch", 1, iPianoBell)
	chnset(iPianoBell, "Patch.PianoBell")
	iSineArp = ftgen(0, 0, -88, -2, 0)
	ftload("sinearp.patch", 1, iSineArp)
	chnset(iSineArp, "Patch.SineArp")
	iStrings = ftgen(0, 0, -88, -2, 0)
	ftload("string.patch", 1, iStrings)
	chnset(iStrings, "Patch.Strings")
	iDlaser1 = ftgen(0, 0, -88, -2, 0)
	ftload("dlaser1.patch", 1, iDlaser1)
	chnset(iDlaser1, "Patch.Dlaser1")
	iDlaser2 = ftgen(0, 0, -88, -2, 0)
	ftload("dlaser2.patch", 1, iDlaser2)
	chnset(iDlaser2, "Patch.Dlaser2")
	iDorg = ftgen(0, 0, -88, -2, 0)
	ftload("dorg.patch", 1, iDorg)
	chnset(iDorg, "Patch.Dorg")

	; Load Dub step patches (size 90)
	iDbass1 = ftgen(0, 0, -90, -2, 0)
	ftload("dbass1.patch", 1, iDbass1)
	chnset(iDbass1, "Patch.Dbass1")
	iDbass2 = ftgen(0, 0, -90, -2, 0)
	ftload("dbass2.patch", 1, iDbass2)
	chnset(iDbass2, "Patch.Dbass2")
	iDbass3 = ftgen(0, 0, -90, -2, 0)
	ftload("dbass3.patch", 1, iDbass3)
	chnset(iDbass3, "Patch.Dbass3")
	iDbass4 = ftgen(0, 0, -90, -2, 0)
	ftload("dbass4.patch", 1, iDbass4)
	chnset(iDbass4, "Patch.Dbass4")
	iDbass5 = ftgen(0, 0, -90, -2, 0)
	ftload("dbass5.patch", 1, iDbass5)
	chnset(iDbass5, "Patch.Dbass5")

	; Load drum patches
	iFunkyKick = ftgen(0, 0, -11, -23, "funkykick.patch")
	chnset(iFunkyKick, "Patch.FunkyKick")
	iDubKick = ftgen(0, 0, -11, -23, "dubkick.patch")
	chnset(iDubKick, "Patch.DubKick")
	iFunkySnare = ftgen(0, 0, -15, -23, "funkysnare.patch")
	iDubSnare = ftgen(0, 0, -15, -23, "dubsnare.patch")
	chnset(iDubSnare, "Patch.DubSnare")
	chnset(iFunkySnare, "Patch.FunkySnare")
	iFunkyMhat = ftgen(0, 0, -9, -23, "funkymhat.patch")
	chnset(iFunkyMhat, "Patch.FunkyMhat")
	iDubMhat = ftgen(0, 0, -9, -23, "dubmhat.patch")
	chnset(iDubMhat, "Patch.DubMhat")
	iFunkyHihat = ftgen(0, 0, 8, -23, "funkyhihat.patch")
	chnset(iFunkyHihat, "Patch.FunkyHihat")
	iFunkyClap = ftgen(0, 0, -11, -23, "funkyclap.patch")
	chnset(iFunkyClap, "Patch.FunkyClap")
	iDubClap = ftgen(0, 0, -11, -23, "dubclap.patch")
	chnset(iDubClap, "Patch.DubClap")
	iFunkyCrash = ftgen(0, 0, 8, -23, "funkycrash.patch")
	chnset(iFunkyCrash, "Patch.FunkyCrash")
	iArpKick = ftgen(0, 0, -11, -23, "arpkick.patch")
	chnset(iArpKick, "Patch.ArpKick")
	iFunkyTom = ftgen(0, 0, -11, -23, "funkytom.patch")
	chnset(iFunkyTom, "Patch.FunkyTom")
endin

;=======================================
; SECTION TESTING

; Test a wavetable
; p4 = StableName, p5 = iPitch
instr TestTable ; test wavetable
	; Get the table name, make the full channel name and get the table number
	StableName = strget(p4)
	SchannelName = strcat("Table.", StableName)
	iTable = chnget:i(SchannelName)

	; Set up the table scanner
	kIndex = linseg:k(0, p3/2, 1, p3/2, 0)
	kSmooth init 0
	iXMode init 1
	iWrap init 1
	iOutWave = m_ww_flatliner(iTable, kIndex, kSmooth, iXMode, iWrap)

	; Now play the wave with a simple envelope
	kAmpEnv = linseg:k(0, .01, 1, (p3 - .06), 1, .05, 0) * .5
	iPitch init p5
	aOut = oscil:a(kAmpEnv, iPitch, iOutWave)

	; Output the audio
	outs(aOut, aOut)
endin

; Test a scale
; p4 = SscaleName, p5 = iBasekey, p6 = iNumGrades
instr TestScale ; Test musical scale
	; Read the instrument parameters
	SscaleName = strget(p4)
	SchannelName = strcat("Scale.", SscaleName)
	iBaseKey init p5
	iNumGrades init p6

	; Get the scale
	iScale = chnget:i(SchannelName)

	; Play notes over a complete "octave" interval
	; Set up a metronome to change notes and init the first note
	kTrig = metro((iNumGrades + 1) / p3)
	kIndex init 0
	kFreq init cpstuni(iBaseKey, iScale)

	; Set new frequencies
	kFreq = cpstun(kTrig, (kIndex + iBaseKey), iScale)
	if (kTrig != 0) then
		kIndex += 1
	endif

	; Play the notes
	aNote = vco2(.5, kFreq, 0)
	outs(aNote, aNote)
endin

;=======================================
; SECTION UTILITY

; Play or save the sound of a channel
; p4 = Sname, p5 = iNumChannels
instr OutputChannel ; output audio channels
	; Read the instrument parameters
	Sname = strget(p4)
	iNumChannels init p5
	
	; Initialise the audio signals
	aOutL init 0
	aOutR init 0

	; Receive the audio
	iClear init 1
	if (iNumChannels == 1) then
		aOutL = m_sg_recv_m(Sname, iClear)
		aOutR = aOutL
	else
		aOutL, aOutR m_sg_recv_s Sname, iClear
	endif

	; Now output to file or stereo out
	if (giRecord == 0) then
		outs(aOutL, aOutR)
	else
		Sfilename = strcat(Sname, ".wav")
		if (iNumChannels == 1) then
			fout(Sfilename, -1, aOutL)
		else
			fout(Sfilename, -1, aOutL, aOutR)
		endif
	endif
endin

; Play a sequence with one parameter (i.e. perhaps pitch)
; The played instruments take two params:
; SdataName and SoutputChannelName
; They receive pitch from channel SdataName.Pitch internally
; p4 = SsequenceFile, p5 = SinstrumentName, p6 = SpatchName,
; p7 = SdataName(channel prefix for pitch), p8 = SoutputChannel,
; p9 = iOffset(in steps), p10 = iLoop(0 or 1),
; p11 = iLoopStart(in steps), p12 = iLoopEnd(in steps)
instr Seq1 ; play a sequence with one param
	; Read the input parameters
	SseqFile = strget(p4)
	SinsName = strget(p5)
	SpatchName = strget(p6)
	SdataName = strget(p7)
	Soutput = strget(p8)
	iOffset init p9
	iLoop init p10
	iLoopStart init p11
	iLoopEnd init p12

	; Get the patch table number
	iPatch = chnget:i(strcat("Patch.", SpatchName))

	; Load the sequence and check the table
	iSeq = ftgentmp(0, 0, 0, -23, SseqFile)
	if (ftlen(iSeq) <= 0) then
		prints("\nSeq1 loading %s failed: perhaps the filename is speeled wrong.", SseqFile)
		exitnow
	endif

	; Now get the metronome ticks and tempo
	kTick = chnget:k("Metro.Tick")
	iTempo = chnget:i("Metro.Tempo")
	iTicksPerStep = tab_i(0, iSeq, 0)

	; Play the sequence
	kSeqData[] = m_gig_toyboy(kTick, iSeq, iOffset, iLoop, iLoopStart, iLoopEnd)

	; Wait for events and play 
	if (kSeqData[0] != 0) then
		; Get pitch and note duration
		kNoteDur = (60 / iTempo) * kSeqData[2] / 48
		kPitch = cpsmidinn(kSeqData[3])

		; Send the pitch
		chnset(kPitch, strcat(SdataName, ".Pitch"))

		; Play the instrument
		schedulek(SinsName, 0, kNoteDur, SdataName, Soutput, iPatch)
	endif ; (kSeqData[0] != 0) an event
endin

; Play a sequence with two parameters (i.e. perhaps pitch and velocity)
; The played instruments take two params:
; SdataName and SoutputChannelName
; They receive pitch from channel SdataName.Pitch the second param from
; channel SdataName.Ctrl1
; p4 = SsequenceFile, p5 = SinstrumentName, p6 = SpatchName,
; p7 = SdataName(channel prefix for pitch), p8 = SoutputChannel,
; p9 = iOffset(in steps), p10 = iLoop(0 or 1),
; p11 = iLoopStart(in steps), p12 = iLoopEnd(in steps)
instr Seq2 ; paly a sequence with two params
	; Read the input parameters
	SseqFile = strget(p4)
	SinsName = strget(p5)
	SpatchName = strget(p6)
	SdataName = strget(p7)
	Soutput = strget(p8)
	iOffset init p9
	iLoop init p10
	iLoopStart init p11
	iLoopEnd init p12

	; Get the patch table number
	iPatch = chnget:i(strcat("Patch.", SpatchName))

	; Load the sequence and check the table
	iSeq = ftgentmp(0, 0, 0, -23, SseqFile)
	if (ftlen(iSeq) <= 0) then
		prints("\nSeq1 loading %s failed: perhaps the filename is speeled wrong.", SseqFile)
		exitnow
	endif

	; Now get the metronome ticks and tempo
	kTick = chnget:k("Metro.Tick")
	iTempo = chnget:i("Metro.Tempo")
	iTicksPerStep = tab_i(0, iSeq, 0)

	; Play the sequence
	kSeqData[] = m_gig_toyboy(kTick, iSeq, iOffset, iLoop, iLoopStart, iLoopEnd)

	; Wait for events and play 
	if (kSeqData[0] != 0) then
		; Get note duration, pitch
		kNoteDur = (60 / iTempo) * kSeqData[2] / 48
		kPitch = cpsmidinn(kSeqData[3])

		; Send the data
		chnset(kPitch, strcat(SdataName, ".Pitch"))
		chnset(kSeqData[4], strcat(SdataName, ".Ctrl1"))

		; Play the instrument
		schedulek(SinsName, 0, kNoteDur, SdataName, Soutput, iPatch)
	endif ; (kSeqData[0] != 0) an event
endin

; Play a sequence with three parameters (i.e. perhaps pitch and two controls)
; The played instruments take two params:
; SdataName and SoutputChannelName
; They receive pitch from channel SdataName.Pitch the params from
; channel SdataName.Ctrl1 and SdataName.Ctrl2 respectively.
; p4 = SsequenceFile, p5 = SinstrumentName, p6 = SpatchName,
; p7 = SdataName(channel prefix for pitch), p8 = SoutputChannel,
; p9 = iOffset(in steps), p10 = iLoop(0 or 1),
; p11 = iLoopStart(in steps), p12 = iLoopEnd(in steps)
instr Seq3 ; paly a sequence with three params
	; Read the input parameters
	SseqFile = strget(p4)
	SinsName = strget(p5)
	SpatchName = strget(p6)
	SdataName = strget(p7)
	Soutput = strget(p8)
	iOffset init p9
	iLoop init p10
	iLoopStart init p11
	iLoopEnd init p11

	; Get the patch table
	iPatch init chnget:i(strcat("Patch.", SpatchName))

	; Load the sequence and check the table
	iSeq = ftgentmp(0, 0, 0, -23, SseqFile)
	if (ftlen(iSeq) <= 0) then
		prints("\nSeq1 loading %s failed: perhaps the filename is speeled wrong.", SseqFile)
		exitnow
	endif

	; Now get the metronome ticks and tempo
	kTick = chnget:k("Metro.Tick")
	iTempo = chnget:i("Metro.Tempo")
	iTicksPerStep init tab_i(0, iSeq, 0)

	; Play the sequence
	kSeqData[] = m_gig_toyboy(kTick, iSeq, iOffset, iLoop, iLoopStart, iLoopEnd)

	; Wait for events and play 
	if (kSeqData[0] != 0) then
		; Get note duration, pitch
		kNoteDur = (60 / iTempo) * kSeqData[2] / 48
		kPitch = cpsmidinn(kSeqData[3])

		; Send the data
		chnset(kPitch, strcat(SdataName, ".Pitch"))
		chnset(kSeqData[4], strcat(SdataName, ".Ctrl1"))
		chnset(kSeqData[5], strcat(SdataName, ".Ctrl2"))

		; Play the instrument
		schedulek(SinsName, 0, kNoteDur, SdataName, Soutput, iPatch)
	endif ; (kSeqData[0] != 0) an event
endin

; Play a sequence with two parameters (i.e. perhaps pitch and velocity)
; This is like Seq2, but can only be used with SimpleVoice and it switches
; patch for every note
; The played instruments take two params:
; SdataName and SoutputChannelName
; They receive pitch from channel SdataName.Pitch the second param from
; channel SdataName.Ctrl1
; p4 = SsequenceFile, p5 = SdataChannel, p6 = iOffset(in steps),
; p7 = iLoop(0 or 1), p8 = iLoopStart(in steps), p9 = iLoopEnd(in steps)
instr MSeq2 ; play a sequence with two params and multiple patches
	; Read the input parameters
	SseqFile = strget(p4)
	SdataChannel = strget(p5)
	iOffset init p6
	iLoop init p7
	iLoopStart init p8
	iLoopEnd init p9

	; Set up the patch list
	iPatches[] = fillarray( \
		chnget:i("Patch.SineBell"), \
		chnget:i("Patch.CrystalBell"), \
		chnget:i("Patch.PianoBell"), \
		chnget:i("Patch.SawPick"))
	Soutputs[] = fillarray("SineBell", "CrystalBell", "PianoBell", \
		"SawPick")
	iNumPatches = lenarray(iPatches)
	kPatchIndex init 0

	; Load the sequence and check the table
	iSeq = ftgentmp(0, 0, 0, -23, SseqFile)
	if (ftlen(iSeq) <= 0) then
		prints("\nSeq1 loading %s failed: perhaps the filename is speeled wrong.", SseqFile)
		exitnow
	endif

	; Now get the metronome ticks and tempo
	kTick = chnget:k("Metro.Tick")
	iTempo = chnget:i("Metro.Tempo")
	iTicksPerStep = tab_i(0, iSeq, 0)

	; Play the sequence
	kSeqData[] = m_gig_toyboy(kTick, iSeq, iOffset, iLoop, iLoopStart, iLoopEnd)

	; Wait for events and play 
	if (kSeqData[0] != 0) then
		; Get note duration, pitch
		kNoteDur = (60 / iTempo) * kSeqData[2] / 48
		kPitch = cpsmidinn(kSeqData[3])

		; Send the data
		chnset(kPitch, strcat(SdataChannel, ".Pitch"))
		chnset(kSeqData[4], strcat(SdataChannel, ".Ctrl1"))

		; Play the instrument
		schedulek("SimpleVoice", 0, kNoteDur, SdataChannel, \
			Soutputs[kPatchIndex], iPatches[kPatchIndex])

		; Set new patch index
		kPatchIndex = (kPatchIndex + 1) % iNumPatches
	endif ; (kSeqData[0] != 0) an event
endin

;=======================================
; SECTION INSTRUMENTS

; A simple dual oscillator voice
; Pitch and controls are sent on SdanaName.* channels and the output
; is sent to SoutputName using m_sg_send_s
; Patches are loaded with ftload
; p4 = SdataName, p5 = SoutputName, p6 = iPatchTableNumber
instr SimpleVoice ; A simple dual oscillator voice
	; Read the patchtable number
	SdataName = strget(p4)
	SoutputName = strget(p5)
	iPatch init p6

	; Setup the array of wavetables
	Stables[] = fillarray("Sine","Harm1","Edge1","AkwfPiano","AkwfSquRounded", \
		"WE_Talking","WE_Organs")

	; Check the patch table
	if (ftexists(iPatch) != 1) then
		prints("\nDual voice %s: the patch table %d does not exist.",SoutputName,iPatch)
		exitnow
	endif

	if (ftlen(iPatch) <88) then
		prints("\nDual voice %s: The patch table %d is too short for a full patch.",SoutputName,iPatch)
		exitnow
	endif

	; Get Pitch and control info from the channels
	iBasePitch = chnget:i(strcat(SdataName, ".Pitch"))
	iVelo = chnget:i(strcat(SdataName, ".Ctrl1"))
	kWheel = chnget:k(strcat(SdataName, ".Ctrl2"))

	; Load the patch
	iWaveIndex = tab_i(0, iPatch, 0)
	iNumVoice1 = tab_i(1, iPatch, 0)
	iDetune1 = tab_i(2, iPatch, 0)
	iDepan1 = tab_i(3, iPatch, 0)
	iTune1 = tab_i(4, iPatch, 0)
	iPWM1 = tab_i(5, iPatch, 0)
	iPhase1 = tab_i(6, iPatch, 0)
	iNumVoice2 = tab_i(7, iPatch, 0)
	iDetune2 = tab_i(8, iPatch, 0)
	iDepan2 = tab_i(9, iPatch, 0)
	iTune2 = tab_i(10, iPatch, 0)
	iPWM2 = tab_i(11, iPatch, 0)
	iPhase2 = tab_i(12, iPatch, 0)
	iNoiseVol = tab_i(13, iPatch, 0)
	iOscMix = tab_i(14, iPatch, 0)
	iMixVol = tab_i(15, iPatch, 0)
	iCutoff = tab_i(16, iPatch, 0)
	iQ = tab_i(17, iPatch, 0)
	iType = tab_i(18, iPatch, 0)
	iModel = tab_i(19, iPatch, 0)
	iCutOffset = tab_i(20, iPatch, 0)
	iTypeOffset = tab_i(21, iPatch, 0)
	iFiltSmooth = tab_i(22, iPatch, 0)
	iDelay1 = tab_i(23, iPatch, 0)
	iAttack1 = tab_i(24, iPatch, 0)
	iDecay1 = tab_i(25, iPatch, 0)
	iSustain1 = tab_i(26, iPatch, 0)
	iRelease1 = tab_i(27, iPatch, 0)
	iCurve1 = tab_i(28, iPatch, 0)
	iDelay2 = tab_i(29, iPatch, 0)
	iAttack2 = tab_i(30, iPatch, 0)
	iDecay2 = tab_i(31, iPatch, 0)
	iSustain2 = tab_i(32, iPatch, 0)
	iRelease2 = tab_i(33, iPatch, 0)
	iCurve2 = tab_i(34, iPatch, 0)
	iDelay3 = tab_i(35, iPatch, 0)
	iAttack3 = tab_i(36, iPatch, 0)
	iDecay3 = tab_i(37, iPatch, 0)
	iSustain3 = tab_i(38, iPatch, 0)
	iRelease3 = tab_i(39, iPatch, 0)
	iCurve3 = tab_i(40, iPatch, 0)
	iRate1 = tab_i(41, iPatch, 0)
	iShape1 = tab_i(42, iPatch, 0)
	iRand1 = tab_i(43, iPatch, 0)
	iSlew1 = tab_i(44, iPatch, 0)
	iLfoPhase1 = tab_i(45, iPatch, 0)
	iRate2 = tab_i(46, iPatch, 0)
	iShape2 = tab_i(47, iPatch, 0)
	iRand2 = tab_i(48, iPatch, 0)
	iSlew2 = tab_i(49, iPatch, 0)
	iLfoPhase2 = tab_i(50, iPatch, 0)
	iVibRate = tab_i(51, iPatch, 0)
	iMasterVol = tab_i(52, iPatch, 0)
	iEnv1Amt = tab_i(53, iPatch, 0)
	iEnv1Velo = tab_i(54, iPatch, 0)
	iEnv2FiltAmt = tab_i(55, iPatch, 0)
	iEnv2FiltVelo = tab_i(56, iPatch, 0)
	iEnv2Osc1Pitch = tab_i(57, iPatch, 0)
	iEnv2Osc2Pitch = tab_i(58, iPatch, 0)
	iEnv2Depan = tab_i(59, iPatch, 0)
	iEnv2Noise = tab_i(60, iPatch, 0)
	iEnv3Wave1 = tab_i(61, iPatch, 0)
	iEnv3Wave2 = tab_i(62, iPatch, 0)
	iLfo1Pwm1 = tab_i(63, iPatch, 0)
	iLfo1Pwm2 = tab_i(64, iPatch, 0)
	iLfo1Wave1 = tab_i(65, iPatch, 0)
	iLfo1Wave2 = tab_i(66, iPatch, 0)
	iLfo1Cut = tab_i(67, iPatch, 0)
	iLfo1CutOff = tab_i(68, iPatch, 0)
	iLfo1Type = tab_i(69, iPatch, 0)
	iLfo1TypeOff = tab_i(70, iPatch, 0)
	iLfo2Pwm1 = tab_i(71, iPatch, 0)
	iLfo2Pwm2 = tab_i(72, iPatch, 0)
	iLfo2Wave1 = tab_i(73, iPatch, 0)
	iLfo2Wave2 = tab_i(74, iPatch, 0)
	iLfo2Cut = tab_i(75, iPatch, 0)
	iLfo2CutOff = tab_i(76, iPatch, 0)
	iLfo2Type = tab_i(77, iPatch, 0)
	iLfo2TypeOff = tab_i(78, iPatch, 0)
	iWheelWave1 = tab_i(79, iPatch, 0)
	iWheelWave2 = tab_i(80, iPatch, 0)
	iWheelDepan = tab_i(81, iPatch, 0)
	iWheelNoiseEnvAmt = tab_i(82, iPatch, 0)
	iWheelVib = tab_i(83, iPatch, 0)
	iWheelCut = tab_i(84, iPatch, 0)
	iWheelType = tab_i(85, iPatch, 0)
	iWaveStart1 = tab_i(86, iPatch, 0)
	iWaveStart2 = tab_i(87, iPatch, 0)


	; Initialise the audio signals
	aOutL init 0 ; Left master out
	aOutR init 0 ; Right master out
	a1 init 1 ; constant 1 for oscillator amplitude, controlled later on

	; Create the envelopes
	kEnv1 = m_mod_dadsr_ki(iDelay1, iAttack1, iDecay1, iSustain1, iRelease1, \
		iCurve1)
	kEnv2 = m_mod_dadsr_ki(iDelay2, iAttack2, iDecay2, iSustain2, iRelease2, \
		iCurve2)
	kEnv3 = m_mod_dadsr_ki(iDelay3, iAttack3, iDecay3, iSustain3, iRelease3, \
		iCurve3)
	
	; Create the LFOs
	kLFO1 = m_mod_mover_k(1, iRate1, iShape1, iRand1, iSlew1, iLfoPhase1)
	kLFO2 = m_mod_mover_k(2, iRate2, iShape2, iRand2, iSlew2, iLfoPhase2)

	; Create the vibrato LFO, a simple triangle
	iTriTable = ftgenonce(0, 0, 8192, -7, -1, 4096, 1, 4096, -1)
	kVibLFO = oscil:k(1, iVibRate, iTriTable)

	; Calculate real parameters with all modulation
	; Wave positions
	kWave1 = iWaveStart1 + (kEnv3 * iEnv3Wave1) + (kLFO1 * iLfo1Wave1 * .5) \
		+ (kLFO2 * iLfo2Wave1 * .5) + (kWheel * iWheelWave1)
	kWave2 = iWaveStart2 + (kEnv3 * iEnv3Wave2) + (kLFO1 * iLfo1Wave2 * .5) \
		+ (kLFO2 * iLfo2Wave2 * .5) + (kWheel * iWheelWave2)
	; Oscillator parameters
	kDepan1 = iDepan1 + (kEnv2 * iEnv2Depan) + (iWheelDepan * kWheel)
	kDepan2 = iDepan2 + (kEnv2 * iEnv2Depan) + (iWheelDepan * kWheel)
	kPitch1 = iBasePitch * semitone(iTune1 + (kVibLFO * iWheelVib * kWheel) \
		+ (kEnv2 * iEnv2Osc1Pitch))
	kPitch2 = iBasePitch * semitone(iTune2 + (kVibLFO * iWheelVib * kWheel) \
		+ (kEnv2 * iEnv2Osc2Pitch))
	kPWM1 = iPWM1 + (kLFO1 * iLfo1Pwm1 * .5) + (kLFO2 * iLfo2Pwm1 * .5)
	kPWM2 = iPWM2 + (kLFO1 * iLfo1Pwm2 * .5) + (kLFO2 * iLfo2Pwm2 * .5)
	; Noise generator
	kNoiseVol = limit:k(iNoiseVol + (kEnv2 * (iEnv2Noise + (iWheelNoiseEnvAmt \
		* kWheel))), 0, 1)
	; Filter params
	kCutoff = iCutoff + (kEnv2 * iEnv2FiltAmt * (1 - iEnv2FiltVelo \
		+ (iEnv2FiltVelo * iVelo)) + (kLFO1 * iLfo1Cut) + (kLFO2 * iLfo2Cut) \
		+ (kWheel * iWheelCut)) * sr/2
	kCutoffR = iCutOffset + ((kLFO1 * iLfo1CutOff) + (kLFO2 * iLfo2CutOff)) \
		* sr/2
	kType = iType + (kLFO1 * iLfo1Type * 1.5) + (kLFO2 * iLfo2Type * 1.5) \
		+ (kWheel * iWheelType * 3)
	kTypeR = iTypeOffset + (kLFO1 * iLfo1TypeOff * 1.5) + (kLFO2 \
		* iLfo2TypeOff * 1.5)
	; Master output
	kMasterVol = iMasterVol * kEnv1 * (1 - iEnv1Velo + (iEnv1Velo * iVelo))

	; get the wavetable
	iWaveTable = chnget:i(strcat("Table.",Stables[iWaveIndex]))

	; Morph the waves
	iOutWave1 = m_ww_flatliner(iWaveTable, kWave1, 0, 1, 0)
	iOutWave2 = m_ww_flatliner(iWaveTable, kWave2, 0, 1, 0)

	; Run the oscillators
	aOsc1L, aOsc1R m_fun_uosc iNumVoice1, iDetune1, kDepan1, a1, kPitch1, iOutWave1, kPWM1, iPhase1, 0, 1
	aOsc2L, aOsc2R m_fun_uosc iNumVoice2, iDetune2, kDepan2, a1, kPitch2, iOutWave2, kPWM2, iPhase2, 0, 1

	; Generate noise
	aNoise = noise(kNoiseVol, 0)

	; Mix the oscillators and noise
	aMixL = ntrpol:a(aOsc1L, aOsc2L, iOscMix)*iMixVol + aNoise
	aMixR = ntrpol:a(aOsc1R, aOsc2R, iOscMix)*iMixVol + aNoise

	; Filter the mixer output
	aFiltL, aFiltR m_tint_multifilt_s2s aMixL, aMixR, kCutoff, iQ, kType, \
		iModel, 0, kCutoffR, 0, kTypeR, iFiltSmooth
	
	; Apply master amp settings
	aOutL = aFiltL * kMasterVol
	aOutR = aFiltR * kMasterVol

	; Output the audio
	m_sg_send_s(aOutL, aOutR, SoutputName)
endin

; The dubstep bass voice
; p4 = SdataChannel, p5 = Soutput, p6 = iPatch
instr DubStep ; The dubstep voice
	; Get the channel names and patch table
	Sdata = strget(p4)
	Soutput = strget(p5)
	iPatch init p6

	; Check the patch
	if (ftexists(iPatch) != 1) then
		prints("\nDub step voice %s: the patch table %d does not exist.",Soutput,iPatch)
	 exitnow
	endif

	if (ftlen(iPatch) < 90) then
		prints("\nDubStep voice %s: the patch table %d is too short for a full patch.",Soutput,iPatch)
		exitnow
	endif

	; Get pitch and expression data
	iBasePitch = chnget:i(strcat(Sdata, ".Pitch"))
	iVelo = chnget:i(strcat(Sdata, ".Ctrl1"))
	kWheel = chnget:k(strcat(Sdata, ".Ctrl2"))

	; Initialise the audio outputs
	aOutL init 0
	aOutR init 0

	; Set up the array of wavetables
	Stables[] = fillarray("Sine","Harm1","Edge1","AkwfPiano","AkwfSquRounded", \
		"WE_Talking","WE_Organs")

	; Get the global tempo
	iTempo = chnget:i("Metro.Tempo")
	
	; Load the patch
	iWaveIndex = tab_i(0, iPatch, 0)
	iWaveStart = tab_i(1, iPatch, 0)
	; Oscillator
	iNumVoice = tab_i(2, iPatch, 0)
	iDetune = tab_i(3, iPatch, 0)
	iDepan = tab_i(4, iPatch, 0)
	iTune = tab_i(5, iPatch, 0)
	iPWM = tab_i(6, iPatch, 0)
	iPhase = tab_i(7, iPatch, 0)
	iPwmType = tab_i(8, iPatch, 0)
	; Wavefolder
	iFold1 = tab_i(9, iPatch, 0)
	iFold2 = tab_i(10, iPatch, 0)
	; Bass-oscillator
	iBassMod = tab_i(11, iPatch, 0)
	iBassSub = tab_i(12, iPatch, 0)
	; Mixer
	iBassMix = tab_i(13, iPatch, 0)
	iMixVol = tab_i(14, iPatch, 0)
	; Mod-oscillator (filter)
	iModTune = tab_i(15, iPatch, 0)
	iModTrack = tab_i(16, iPatch, 0)
	iModDepth = tab_i(17, iPatch, 0)
	; Multifilter
	iMulCut = tab_i(18, iPatch, 0)
	iMulQ = tab_i(19, iPatch, 0)
	iMulType = tab_i(20, iPatch, 0)
	iMulModel = tab_i(21, iPatch, 0)
	iMulCutOff = tab_i(22, iPatch, 0)
	iMulTypeOff = tab_i(23, iPatch, 0)
	; LPF
	iLpfCut = tab_i(24, iPatch, 0)
	iLpfQ = tab_i(25, iPatch, 0)
	iLpfSat = tab_i(26, iPatch, 0)
	iLpfModel = tab_i(27, iPatch, 0)
	; Master
	iDist = tab_i(28, iPatch, 0)
	iCross = tab_i(29, iPatch, 0)
	iLowcut = tab_i(30, iPatch, 0)
	iMasterVol = tab_i(31, iPatch, 0)
	; Envelopes
	iDel1 = tab_i(32, iPatch, 0)
	iAtt1 = tab_i(33, iPatch, 0)
	iDec1 = tab_i(34, iPatch, 0)
	iSus1 = tab_i(35, iPatch, 0)
	iRel1 = tab_i(36, iPatch, 0)
	iCurve1 = tab_i(37, iPatch, 0)
	iDel2 = tab_i(38, iPatch, 0)
	iAtt2 = tab_i(39, iPatch, 0)
	iDec2 = tab_i(40, iPatch, 0)
	iSus2 = tab_i(41, iPatch, 0)
	iRel2 = tab_i(42, iPatch, 0)
	iCurve2 = tab_i(43, iPatch, 0)
	iDel3 = tab_i(44, iPatch, 0)
	iAtt3 = tab_i(45, iPatch, 0)
	iDec3 = tab_i(46, iPatch, 0)
	iSus3 = tab_i(47, iPatch, 0)
	iRel3 = tab_i(48, iPatch, 0)
	iCurve3 = tab_i(49, iPatch, 0)
	; LFO with rate in note division
	iNumRate = tab_i(50, iPatch, 0)
	iDenRate = tab_i(51, iPatch, 0)
	iShape = tab_i(52, iPatch, 0)
	iRand = tab_i(53, iPatch, 0)
	iSlew = tab_i(54, iPatch, 0)
	iLfoPhase = tab_i(55, iPatch, 0)
	; Modulation depths
	iEnv1Amt = tab_i(56, iPatch, 0)
	iEnv1Velo = tab_i(57, iPatch, 0)
	iEnv2MulAmt = tab_i(58, iPatch, 0)
	iEnv2MulVelo = tab_i(59, iPatch, 0)
	iEnv2Type = tab_i(60, iPatch, 0)
	iEnv2LpfAmt = tab_i(61, iPatch, 0)
	iEnv2LpfVelo = tab_i(62, iPatch, 0)
	iEnv2Wave = tab_i(63, iPatch, 0)
	iEnv2Pwm = tab_i(64, iPatch, 0)
	iEnv2Fold1 = tab_i(65, iPatch, 0)
	iEnv2Fold2 = tab_i(66, iPatch, 0)
	iEnv3Wave = tab_i(67, iPatch, 0)
	iEnv3Depan = tab_i(68, iPatch, 0)
	iEnv3MulAmt = tab_i(69, iPatch, 0)
	iEnv3Type = tab_i(70, iPatch, 0)
	iEnv3LpfAmt = tab_i(71, iPatch, 0)
	iEnv3Pitch = tab_i(72, iPatch, 0)
	iEnv3Pwm = tab_i(73, iPatch, 0)
	iEnv3Fold1 = tab_i(74, iPatch, 0)
	iEnv3Fold2 = tab_i(75, iPatch, 0)
	iLfoWave = tab_i(76, iPatch, 0)
	iLfoMul = tab_i(77, iPatch, 0)
	iLfoType = tab_i(78, iPatch, 0)
	iLfoLpf = tab_i(79, iPatch, 0)
	iLfoPwm = tab_i(80, iPatch, 0)
	iLfoFold1 = tab_i(81, iPatch, 0)
	iLfoFold2 = tab_i(82, iPatch, 0)
	iLfoMod = tab_i(83, iPatch, 0)
	iWheelWave = tab_i(84, iPatch, 0)
	iWheelDepan = tab_i(85, iPatch, 0)
	iWheelCutOff = tab_i(86, iPatch, 0)
	iWheelTypeOff = tab_i(87, iPatch, 0)
	iWheelLpf = tab_i(88, iPatch, 0)
	iWheelRate = tab_i(89, iPatch, 0)

	; Get the wavetable
	iWaveTable = chnget:i(strcat("Table.",Stables[iWaveIndex]))

	; Set real LFO rate
	kDenRate = iDenRate + round:k(kWheel) * iWheelRate
	kRate = m_aid_d2f(iNumRate, kDenRate, iTempo)

	; Produce modulators
	kEnv1 = m_mod_dadsr_ki(iDel1, iAtt1, iDec1, iSus1, iRel1, iCurve1)
	kEnv2 = m_mod_dadsr_ki(iDel2, iAtt2, iDec2, iSus2, iRel2, iCurve2)
	kEnv3 = m_mod_dadsr_ki(iDel3, iAtt3, iDec3, iSus3, iRel3, iCurve3)
	kLFO = m_mod_mover_k(1, kRate, iShape, iRand, iSlew)

	; Mod oscillator
	kModPitch = ntrpol:k(440, iBasePitch, iModTrack) * semitone(iModTune)
	kMod = oscil:k(1, kModPitch, -1)

	; Calculate real parameters
	kDepan = iDepan + (iEnv3Depan * kEnv3) + (iWheelDepan * kWheel)
	kPitch = iBasePitch * semitone(iTune + (iEnv3Pitch * kEnv3))
	kPWM = iPWM + (iEnv2Pwm * kEnv2 * .5) + (iEnv3Pwm * kEnv3 * .5) \
		+ (iLfoPwm * kLFO * .5)
	kFold1 = iFold1 + (iEnv2Fold1 * kEnv2) + (iEnv3Fold1 * kEnv3) \
		+ (iLfoFold1 * kLFO)
	kFold2 = iFold2 + (iEnv2Fold2 * kEnv2) + (iEnv3Fold2 * kEnv3) \
		+ (iLfoFold2 * kLFO)
	kWave = iWaveStart + (iEnv2Wave * kEnv2) + (iEnv3Wave * kEnv3) \
		+ (iLfoWave * kLFO) + (iWheelWave * kWheel)
	kMulCut = iMulCut + (kEnv2 * iEnv2MulAmt * (1 - iEnv2MulVelo \
		+ (iEnv2MulVelo * iVelo)) + (iEnv3MulAmt * kEnv3) + (iLfoMul * kLFO)) \
		* sr/2
	kMulCutOff = iMulCutOff + ((iWheelCutOff * kWheel) * sr /2)
	kMulType = iMulType + (iEnv2Type * kEnv2 * 3) + (iEnv3Type * kEnv3 * 3) \
		+ (iLfoType * kLFO * 1.5)
	kMulTypeOff = iMulTypeOff + (iWheelTypeOff * kWheel * 3)
	kLpfCut = iLpfCut + (kEnv2 * iEnv2LpfAmt * (1 - iEnv2LpfVelo \
		+ (iEnv2LpfVelo * iVelo)) + (iEnv3LpfAmt * kEnv3) + (iLfoLpf * kLFO) \
		+ (iWheelLpf * kWheel) + ((iModDepth + iLfoMod * kLFO) * kMod)) * sr/2
	kMasterVol = iMasterVol * kEnv1 * (1 - iEnv1Velo + (iEnv1Velo * iVelo))

	; Scan the wave
	iWave = m_ww_flatliner(iWaveTable, kWave, 0, 1, 0)

	; Create the main oscillator
	a1 init 1
	aOscL, aOscR m_fun_uosc iNumVoice, iDetune, kDepan, a1, kPitch, iWave, \
		kPWM, iPhase, 0, 1, iPwmType
	
	; Fold oscillator
	aFoldL = m_ws_doublefold(aOscL, kFold1, kFold2)
	aFoldR = m_ws_doublefold(aOscR, kFold1, kFold2)

	; Multifilter
	aMultL, aMultR m_tint_multifilt_s2s aFoldL, aFoldR, kMulCut, iMulQ, \
		kMulType, iMulModel, 0, kMulCutOff, 0, kMulTypeOff, 0
	
	; LPF
	aLpfL, aLpfR m_tint_ladder_s2s aMultL, aMultR, kLpfCut, iLpfQ, 0, 0, iLpfSat

	; Create the bass oscillator
	aBass init 0
	aBassPhasor = phasor:a(kPitch / iBassSub)
	aBass = table:a((aBassPhasor + iPhase + aBass * iBassMod), -1, 1, 0, 1)

	; Mixer
	aMixL = ntrpol:a(aLpfL, aBass, iBassMix) * iMixVol
	aMixR = ntrpol:a(aLpfR, aBass, iBassMix) * iMixVol
	
	; Distortion and master volume
	aOutL, aOutR m_sg_hardy_s aMixL, aMixR, iDist, iCross, iLowcut
	aOutL *= kMasterVol
	aOutR *= kMasterVol

	; Output the audio
	m_sg_send_s(aOutL, aOutR, Soutput)
endin

; Kick instrument using m_drum_kick
; p4 = SdataChannel, p5 = SoutputChannel, p6 = iPatchTableNumber
instr Kick
	; Read the instrument parameters
	SdataChannel = strget(p4)
	SoutputChannel = strget(p5)
	iPatch init p6

	; Check the correct table size for a kick patch
	if (ftexists(iPatch) != 1) then
		prints("\nKick %s: the patch table does not exist.",SoutputChannel)
		exitnow
	endif

	if (ftlen(iPatch) < 11) then
		prints("\nKick %s: the patch table is too short to hold a kick drum patch.",SoutputChannel)
		exitnow
	endif

	; Get the control data (velocity only, pitch is ignored)
	iVelo init chnget:i(strcat(SdataChannel, ".Ctrl1"))

	; Read the patch parameters
	iMasterVol init tab_i(0, iPatch, 0)
	iPan init limit:i(tab_i(1, iPatch, 0), 0, 1)
	iAmpDecay init tab_i(2, iPatch, 0)
	iPitch init tab_i(3, iPatch, 0)
	iPitchMod init tab_i(4, iPatch, 0)
	iPitchDecay init tab_i(5, iPatch, 0)
	iTone init tab_i(6, iPatch, 0)
	iTransientType init tab_i(7, iPatch, 0)
	iTransientColour init tab_i(8, iPatch, 0)
	iDistortionAmount init tab_i(9, iPatch, 0)
	iDistortionType init tab_i(10, iPatch, 0)

	; Apply velocity
	iAmpDecay *= linlin:i(iVelo, 1, 1.1)
	iMasterVol *= linlin:i(iVelo, 1, 1.3)
	iPitchMod *= linlin:i(iVelo, 1, 1.2)
	iPitchDecay *= linlin:i(iVelo, 1, 1.5)
	iDistortionAmount *= linlin:i(iVelo, 1, 1.2)

	; Produce the audio
	aKick = m_drum_kick(iAmpDecay, iPitch, iPitchMod, iPitchDecay, iTone, \
		iTransientType, iTransientColour, iDistortionAmount, iDistortionType)

	; Apply master volume and pan
	aOutL, aOutR pan2 (aKick * iMasterVol), iPan

	; Output
	m_sg_send_s(aOutL, aOutR, SoutputChannel)
endin

; Snare instrument using m_drum_snare
; p4 = SdataChannel, p5 = SoutputChannel, p6 = iPatchTableNumber
instr Snare
	; Read the instrument parameters
	SdataChannel = strget(p4)
	SoutputChannel = strget(p5)
	iPatch init p6

	; Check the correct table size for a kick patch
	if (ftexists(iPatch) != 1) then
		prints("\nSnare %s: the patch table does not exist.",SoutputChannel)
		exitnow
	endif

	if (ftlen(iPatch) < 15) then
		prints("\nSnare %s: the patch table is too short to hold a snare drum patch.",SoutputChannel)
		exitnow
	endif

	; Get the control data (velocity only, pitch is ignored)
	iVelo init chnget:i(strcat(SdataChannel, ".Ctrl1"))

	; Read the patch parameters
	iMasterVol init tab_i(0, iPatch, 0)
	iPan init limit:i(tab_i(1, iPatch, 0), 0, 1)
	iToneDec init tab_i(2, iPatch, 0)
	iTonePitch1 init tab_i(3, iPatch, 0)
	iTonePitchFac init tab_i(4, iPatch, 0)
	iToneColour init tab_i(5, iPatch, 0)
	iToneMix init tab_i(6, iPatch, 0)
	iTonePitchDec init tab_i(7, iPatch, 0)
	iTonePitchMod init tab_i(8, iPatch, 0)
	iNoiseDec init tab_i(9, iPatch, 0)
	iNoiseFreq init tab_i(10, iPatch, 0)
	iNoiseWidth init tab_i(11, iPatch, 0)
	iSrcMix init tab_i(12, iPatch, 0)
	iDistortionAmount init tab_i(13, iPatch, 0)
	iDistortionType init tab_i(14, iPatch, 0)

	; Apply velocity
	iToneDec *= linlin:i(iVelo, 1, 1.1)
	iMasterVol *= linlin:i(iVelo, 1, 2)
	iDistortionAmount *= linlin:i(iVelo, 1, 1.2)

	; Produce the audio
	aSnare = m_drum_snare(iToneDec, iTonePitch1, iTonePitchFac, iToneColour, \
		iToneMix, iTonePitchDec, iTonePitchMod, iNoiseDec, iNoiseFreq, \
		iNoiseWidth, iSrcMix, iDistortionAmount, iDistortionType)

	; Apply master volume and pan
	aOutL, aOutR pan2 (aSnare * iMasterVol), iPan

	; Output
	m_sg_send_s(aOutL, aOutR, SoutputChannel)
endin

; Hihat instrument using m_drum_mhat
; p4 = SdataChannel, p5 = SoutputChannel, p6 = iPatchTableNumber
instr Mhat
	; Read the instrument parameters
	SdataChannel = strget(p4)
	SoutputChannel = strget(p5)
	iPatch init p6

	; Check the correct table size for a kick patch
	if (ftexists(iPatch) != 1) then
		prints("\nMhat %s: the patch table does not exist.",SoutputChannel)
		exitnow
	endif

	if (ftlen(iPatch) < 9) then
		prints("\nMhat %s: the patch table is too short to hold an metallic hat drum patch.",SoutputChannel)
		exitnow
	endif

	; Get the control data (velocity only, pitch is ignored)
	iVelo init chnget:i(strcat(SdataChannel, ".Ctrl1"))
	iOpen init chnget:i(strcat(SdataChannel, ".Ctrl2"))

	; Read the patch parameters
	iMasterVol init tab_i(0, iPatch, 0)
	iPan init limit:i(tab_i(1, iPatch, 0), 0, 1)
	iDecayTime init tab_i(2, iPatch, 0)
	iDensity init tab_i(3, iPatch, 0)
	iTune init tab_i(4, iPatch, 0)
	iTone init tab_i(5, iPatch, 0)
	iRing init tab_i(6, iPatch, 0)
	iDistortionAmount init tab_i(7, iPatch, 0)
	iDistortionType init tab_i(8, iPatch, 0)

	; Apply velocity
	iDecayTime *= linlin:i(iOpen, 1, 20)
	iMasterVol *= linlin:i(iVelo, 1, 3)
	iDistortionAmount *= linlin:i(iVelo, 1, 1.2)

	; Produce the audio
	aHat = m_drum_mhat(iDecayTime, iDensity, iTune, iTone, iRing, \
		iDistortionAmount, iDistortionType)

	; Apply master volume and pan
	aOutL, aOutR pan2 (aHat * iMasterVol), iPan

	; Output
	m_sg_send_s(aOutL, aOutR, SoutputChannel)
endin

; Hihat instrument using m_drum_hihat
; p4 = SdataChannel, p5 = SoutputChannel, p6 = iPatchTableNumber
instr Hihat
	; Read the instrument parameters
	SdataChannel = strget(p4)
	SoutputChannel = strget(p5)
	iPatch init p6

	; Check the correct table size for a kick patch
	if (ftexists(iPatch) != 1) then
		prints("\nHihat %s: the patch table does not exist.",SoutputChannel)
		exitnow
	endif

	if (ftlen(iPatch) < 8) then
		prints("\nHihat %s: the patch table is too short to hold a hihat patch.",SoutputChannel)
		exitnow
	endif

	; Get the control data (velocity only, pitch is ignored)
	iVelo init chnget:i(strcat(SdataChannel, ".Ctrl1"))
	iOpen init chnget:i(strcat(SdataChannel, ".Ctrl2"))

	; Read the patch parameters
	iMasterVol init tab_i(0, iPatch, 0)
	iPan init limit:i(tab_i(1, iPatch, 0), 0, 1)
	iAmpDecay init tab_i(2, iPatch, 0)
	iTone init tab_i(3, iPatch, 0)
	iPitch init tab_i(4, iPatch, 0)
	iHeft init tab_i(5, iPatch, 0)
	iBright init tab_i(6, iPatch, 0)
	iDistortionAmount init tab_i(7, iPatch, 0)

	; Apply velocity
	iAmpDecay *= linlin:i(iOpen, 1, 40)
	iMasterVol *= linlin:i(iVelo, 1, 3)
	iDistortionAmount *= linlin:i(iVelo, 1, 1.2)

	; Produce the audio
	aHat = m_drum_hihat(iAmpDecay, iTone, iPitch, iHeft, iBright, \
		iDistortionAmount)

	; Apply master volume and pan
	aOutL, aOutR pan2 (aHat * iMasterVol), iPan

	; Output
	m_sg_send_s(aOutL, aOutR, SoutputChannel)
endin

; Clap instrument using m_drum_clap
; p4 = SdataChannel, p5 = SoutputChannel, p6 = iPatchTableNumber
instr Clap
	; Read the instrument parameters
	SdataChannel = strget(p4)
	SoutputChannel = strget(p5)
	iPatch init p6

	; Check the correct table size for a kick patch
	if (ftexists(iPatch) != 1) then
		prints("\nClap %s: the patch table does not exist.",SoutputChannel)
		exitnow
	endif

	if (ftlen(iPatch) < 11) then
		prints("\nClap %s: the patch table is too short to hold a clap patch.",SoutputChannel)
		exitnow
	endif

	; Get the control data (velocity only, pitch is ignored)
	iVelo init chnget:i(strcat(SdataChannel, ".Ctrl1"))

	; Read the patch parameters
	iMasterVol init tab_i(0, iPatch, 0)
	iPan init limit:i(tab_i(1, iPatch, 0), 0, 1)
	iFrequency init tab_i(2, iPatch, 0)
	iWidth init tab_i(3, iPatch, 0)
	iClaps init tab_i(4, iPatch, 0)
	iClapTime init tab_i(5, iPatch, 0)
	iReleaseTime init tab_i(6, iPatch, 0)
	iReleaseFreq init tab_i(7, iPatch, 0)
	iCurveType init tab_i(8, iPatch, 0)
	iDistortionAmount init tab_i(9, iPatch, 0)
	iDistortionType init tab_i(10, iPatch, 0)

	; Apply velocity
	iReleaseTime *= linlin:i(iVelo, 1, 2)
	iMasterVol *= linlin:i(iVelo, 1, 1.3)
	iDistortionAmount *= linlin:i(iVelo, 1, 1.2)

	; Produce the audio
	aClap = m_drum_clap(iFrequency, iWidth, iClaps, iClapTime, iReleaseTime, \
		iReleaseFreq, iCurveType, iDistortionAmount, iDistortionType)

	; Apply master volume and pan
	aOutL, aOutR pan2 (aClap * iMasterVol), iPan

	; Output
	m_sg_send_s(aOutL, aOutR, SoutputChannel)
endin

; A virtual analogue tom instrument
; p4 = SdataChannel, p5 = Soutput, p6 = iPatchTableNumber
instr Tom ; A virtual tom instrument
	; Get the channel names and patc
	Sdata = strget(p4)
	Soutput = strget(p5)
	iPatch init p6

	; Check the patch table has enough space for a tom patch
	if (ftexists(iPatch) != 1) then
		prints("\nTom %s: the patch table does not exist.",Soutput)
		exitnow
	endif

	if (ftlen(iPatch) <11) then
		prints("\nTom %s: the patch table is too short to hold a tom patch.",Soutput)
		exitnow
	endif
	
	; Get the control data
	iPitch = chnget:i(strcat(Sdata, ".Pitch"))
	iVelo = chnget:i(strcat(Sdata, ".Ctrl1"))

	; Read the patch
	iMasterVol init tab_i(0, iPatch, 0)
	iPan init tab_i(1, iPatch, 0)
	iToneDecay init tab_i(2, iPatch, 0)
	iToneDamp init tab_i(3, iPatch, 0)
	iPitchFac init tab_i(4, iPatch, 0)
	iToneColour init tab_i(5, iPatch, 0)
	iToneMix init tab_i(6, iPatch, 0)
	iPitchMod init tab_i(7, iPatch, 0)
	iPitchModDecay init tab_i(8, iPatch, 0)
	iCrossMod init tab_i(9, iPatch, 0)
	iNoiseMix init tab_i(10, iPatch, 0)

	; Adjust values according to velocity
	iMasterVol *= linlin:i(iVelo, .5, 1)
	iToneColour *= linlin:i(iVelo, .5, 1)
	iPitchMod *= linlin:i(iVelo, .7, 1)

	; Produce the audio
	aTom = m_drum_tom(iToneDecay, iToneDamp, iPitch, iPitchFac, iToneColour, \
		iToneMix, iPitchMod, iPitchModDecay, iCrossMod, iNoiseMix)

	; Pan the sound
	aOutL, aOutR pan2 (aTom * iMasterVol), iPan

	; Send out the audio
	m_sg_send_s(aOutL, aOutR, Soutput)
endin

; An explosion like sound
; p4 = iVolume
instr Bomb ; An explosion like sound
	; Get the volume
	iMasterVol init p4

	; Noise amp envelope
	kNoiseEnv = expcurve(line:k(1, p3, 0), 8)

	; Generate the brown noise
	aNoise1 = fractalnoise(kNoiseEnv, 2)
	aNoise2 = fractalnoise(kNoiseEnv, 2)

	; Clip the audio
	iClipMeth init 0
	iClipLimit init .5
	iClipArg init .5
	aClip1 = clip(aNoise1, iClipMeth, iClipLimit, iClipArg)
	aClip2 = clip(aNoise2, iClipMeth, iClipLimit, iClipArg)

	; Filter the audio
	kCutoff = linlin:k(expcurve(line:k(1, p3, 0), 8), 50, 2000)
	aFilt1 = butterlp(aClip1, kCutoff)
	aFilt2 = butterlp(aClip2, kCutoff)

	; Amp env for the output
	kAmpEnv = logcurve(line:k(1, p3, 0), 2)

	; Output the audio
	aOutL = aFilt1 * kAmpEnv * iMasterVol
	aOutR = aFilt2 * kAmpEnv * iMasterVol
	m_sg_send_s(aOutL, aOutR, "Bomb")
endin

; The Harm1 intro pad
; p4 = SdataName (reads SdataName.Pitch and SdataName.Velo),
; p5 = Sname(name of this sound channel)
instr CrystalHarm ; the intro Harm1 pad
	; Read the instrument parameters
	SdataName = strget(p4)
	Sname = strget(p5)

	; Get pitch and velocity
	kPitch = chnget:k(strcat(SdataName, ".Pitch"))
	kPitch /= 1.5 ; Because it's sounding higher
	kVelo = chnget:k(strcat(SdataName, ".Velo"))
	
	; Get the wavetable
	iTable = chnget:i("Table.Harm1")

	; Set up the envelopes and modulators
	; Amplitude envelope
	iAmpAtt init linlin:i(i(kVelo), .3, .05)
	iAmpRel init .5
	kAmpMax = linlin:k(kVelo, .1, .3)
	aAmpEnv = transegr:a(0, iAmpAtt, 2, 1, (p3 - iAmpAtt - iAmpRel), 0, 1, \
		iAmpRel, 1, 0) * kAmpMax
	; Wave scan LFO
	kScanFreq = linlin:k(kVelo, .05, .2)
	iTri = ftgenonce(0, 0, 8192, 7, 0, 4096, 1, 4096, 0)
	iScanPhase = linrand:i(.5)
	kScan = oscil:k(1, kScanFreq, iTri, iScanPhase)
	; Filter envelope
	iMinCutoff init linlin:i(i(kVelo), 80, 200)
	iMaxCutoff init linlin:i(i(kVelo), 1500, 4000)
	iCutAtt init 1
	kCutoff = transeg:k(iMinCutoff, iCutAtt, -2, iMaxCutoff, (p3 - iCutAtt), \
		0, iMaxCutoff)
	
	; Generate the sound
	iWave = m_ww_flatliner(iTable, kScan, 0, 1, 1)
	iNumVoices init 3
	kDetune = linlin:k(kVelo, .02, .1)
	kDepan = linlin:k(kVelo, .5, 1)
	aOscL, aOscR m_fun_uosc iNumVoices, kDetune, kDepan, aAmpEnv, kPitch, iWave

	; Filter the sound
	aFiltL, aFiltR m_tint_ladder_s2s aOscL, aOscR, kCutoff, .25, 0, 0, 0, 4

	; Output the audio
	aOutL = aFiltL
	aOutR = aFiltR
	m_sg_send_s(aOutL, aOutR, Sname)
endin

; The Edge1 based bass pad
; p4 = SdataName, p5 = SchannelName
instr BassSaw ; The Edge1 bass pad
	; Get the channel names
	SdataName = strget(p4)
	SchannelName = strget(p5)

	; Get Pitch and control params
	kPitch = chnget:k(strcat(SdataName, ".Pitch"))
	iPitch init chnget:i(strcat(SdataName, ".Pitch"))
	iBright = chnget:i(strcat(SdataName, ".Bright"))
	kBright = chnget:k(strcat(SdataName, ".Bright"))
	iVelo init chnget:i(strcat(SdataName, ".Velo"))
	kTempo = chnget:k("Metro.Tempo")

	; Get the wavetable
	iTable = chnget:i("Table.Edge1")

	; Create the modulators
	iAmpAtt init linlin:i(iVelo, 1, .005)
	iAmpRel init linlin:i(iVelo, .5, .1)
	kMaxAmp = linlin:k(iVelo, .2, .07)
	aAmpEnv = madsr:a(iAmpAtt, .05, 1, iAmpRel) * kMaxAmp
	; Wave scanning
	iDecWave init linlin:i(iVelo, 2, .5)
	iMinWave init linlin:i(iVelo, .4, 0)
	iMaxWave init linlin:i(iVelo, 1, .4)
	kWaveEnv = linseg:k(iMinWave, iDecWave, iMaxWave, (p3 - iDecWave), iMaxWave)
	; Filter envelope
	iMinCutoff init linlin:i(iBright, (iPitch * 2), (iPitch * 3))
	iMaxCutoff init linlin:i(iBright, (iPitch * 16), 5000)
	iAttFilt init linlin:i(iVelo, 2, .001)
	iDecFilt init linlin:i(iVelo, 4, .3)
	kFiltEnv = linlin:k(expcurve(madsr:k(iAttFilt, iDecFilt, 0, iAmpRel), \
		8), iMinCutoff, iMaxCutoff)
	; Filter randomiser - a 1/8th random LFO
	kTrigFreq = m_aid_d2f(1, 16, kTempo)
	kCutTrig = metro(kTrigFreq)
	iMinMinCut = linlin:i(iVelo, 1.5, 1)
	kMinCut = linlin:k(kBright, iMinMinCut, 1)
	kMaxCut = linlin:k(iVelo, 6, 1)
	kCutModL = trandom(kCutTrig, kMinCut, kMaxCut)
	kCutModR = trandom(kCutTrig, kMinCut, kMaxCut)
	kCutoffL = kFiltEnv * kCutModL
	kCutoffR = kFiltEnv * kCutModR

	; Scan the table
	iOutWave = m_ww_flatliner(iTable, kWaveEnv, 0, 1, 0)

	; Play the wave
	iNumVoices init linlin:i(iVelo, 4, 1)
	iDetune init linlin:i(iVelo, .2, .01)
	iDepan init linlin:i(iVelo, 1, 0)
	aOscL, aOscR m_fun_uosc iNumVoices, iDetune, iDepan, aAmpEnv, kPitch, \
		iOutWave

	; Filter the audio
	iQ init linlin:i(iVelo, .8, .6)
	iSaturation init linlin:i(iVelo, 0, .7)
	iModel init 4
	aFiltL = m_tint_ladder_m2m(aOscL, kCutoffL, iQ, iSaturation, iModel)
	aFiltR = m_tint_ladder_m2m(aOscR, kCutoffR, iQ, iSaturation, iModel)

	; Send the audio out
	aOutL = aFiltL
	aOutR = aFiltR
	m_sg_send_s(aOutL, aOutR, SchannelName)
endin

;=======================================
; SECTION SEQUENCER

; First chord of the intro
instr SeqIntro1 ; first chord of the intro
	; three CrystalHarm voices and one BassSaw voice
	iPrehold init 4 ; 4 secs before glide
	iGlideTime init 8 ; 8 secs glide
	iPosthold init 4 ; 4 secs after glide

	; General shape of pitch envelope
	kPitchAmp = linseg:k(0, iPrehold, 0, iGlideTime, 1, iPosthold, 1)

	; Velocity
	kCVVelo = linseg:k(0, iPrehold, 0, iGlideTime, .4, iPosthold, .8)

	; CrystlHam voices
	kCV1 = linlin:k(kPitchAmp, 602.449361, 440)
	kCV2 = linlin:k(kPitchAmp, 602.449361, 514.235258)
	kCV3 = linlin:k(kPitchAmp, 602.449361, 764.898722)

	; Send the data to channels
	chnset(kCVVelo, "IntroCrystal1.Velo")
	chnset(kCVVelo, "IntroCrystal2.Velo")
	chnset(kCVVelo, "IntroCrystal3.Velo")
	chnset(kCV1, "IntroCrystal1.Pitch")
	chnset(kCV2, "IntroCrystal2.Pitch")
	chnset(kCV3, "IntroCrystal3.Pitch")

	; The bass pad controls
	kBV = linlin:k(kPitchAmp, 50.204113, 55)
	chnset(kBV,"BassSaw1.Pitch")
	chnset(0,"BassSaw1.Bright")
	chnset(0,"BassSaw1.Velo")

	; Turn on the instruments
	schedule("CrystalHarm", 0, p3, "IntroCrystal1", "IntroCrystalHarm")
	schedule("CrystalHarm", 0, p3, "IntroCrystal2", "IntroCrystalHarm")
	schedule("CrystalHarm", 0, p3, "IntroCrystal3", "IntroCrystalHarm")
	schedule("BassSaw", 0, p3, "BassSaw1","IntroBassSaw")
endin

; The intro chord sequence
instr SeqIntro2 ; The intro chord sequence
	; Three CyrstlHarm voices and one BassSaw voice

	; Get the Eight scale
	iScale8 init chnget:i("Scale.Eight")

	; Get the metronome Ticks and tempo
	kTick = chnget:k("Metro.Tick")
	kTempo = chnget:k("Metro.Tempo")

	; Load the sequences
	iBassSeq = ftgentmp(0, 0, 0, -23, "introbass.seq")
	iHarm1Seq = ftgentmp(0, 0, 0, -23, "introharm1.seq")
	iHarm2Seq = ftgentmp(0, 0, 0, -23, "introharm2.seq")
	iHarm3Seq = ftgentmp(0, 0, 0, -23, "introharm3.seq")

	; Run the sequencers
	iOffset init 0
	iLoop init 1
	kHarm1Seq[] = m_gig_toyboy(kTick, iHarm1Seq, iOffset, iLoop)
	kHarm2Seq[] = m_gig_toyboy(kTick, iHarm2Seq, iOffset, iLoop)
	kHarm3Seq[] = m_gig_toyboy(kTick, iHarm3Seq, iOffset, iLoop)
	kBassSeq[] = m_gig_toyboy(kTick, iBassSeq, iOffset, iLoop)

	; Play instruments when events are there
	if (kHarm1Seq[0] != 0) then
		; Duration for this note, there are 48 ticks per quarter note
		kHarm1Dur = (60 / kTempo) * (kHarm1Seq[2] / 48)
		
		; Send the parameters
		kHarm1Pitch = cpstun(kHarm1Seq[0], kHarm1Seq[3], iScale8)
		chnset(kHarm1Pitch,"IntroCrystal1.Pitch")
		chnset(kHarm1Seq[4],"IntroCrystal1.Velo")

		; Play the note
		schedulek("CrystalHarm", 0, kHarm1Dur, "IntroCrystal1", "IntroCrystalHarm")
	endif

	if (kHarm2Seq[0] != 0) then
		; Duration for this note, there are 48 ticks per quarter note
		kHarm2Dur = (60 / kTempo) * (kHarm2Seq[2] / 48)
		
		; Send the parameters
		kHarm2Pitch = cpstun(kHarm2Seq[0], kHarm2Seq[3], iScale8)
		chnset(kHarm2Pitch,"IntroCrystal2.Pitch")
		chnset(kHarm2Seq[4],"IntroCrystal2.Velo")

		; Play the note
		schedulek("CrystalHarm", 0, kHarm2Dur, "IntroCrystal2", "IntroCrystalHarm")
	endif

	if (kHarm3Seq[0] != 0) then
		; Duration for this note, there are 48 ticks per quarter note
		kHarm3Dur = (60 / kTempo) * (kHarm3Seq[2] / 48)
		
		; Send the parameters
		kHarm3Pitch = cpstun(kHarm3Seq[0], kHarm3Seq[3], iScale8)
		chnset(kHarm3Pitch,"IntroCrystal3.Pitch")
		chnset(kHarm3Seq[4],"IntroCrystal3.Velo")

		; Play the note
		schedulek("CrystalHarm", 0, kHarm3Dur, "IntroCrystal3", "IntroCrystalHarm")
	endif

	if (kBassSeq[0] != 0) then
		; Duration for this note, there are 48 ticks per quarter note
		kBassDur = (60 / kTempo) * (kBassSeq[2] / 48)
		
		; Send the parameters
		kBassPitch = cpstun(kBassSeq[0], kBassSeq[3], iScale8)
		chnset(kBassPitch,"IntroBassSaw1.Pitch")
		chnset(kBassSeq[4],"IntroBassSaw1.Bright")
		chnset(kBassSeq[5],"IntroBassSaw1.Velo")

		; Play the note
		schedulek("BassSaw", 0, kBassDur, "IntroBassSaw1", "IntroBassSaw")
	endif
endin

; Last chord of the intro
instr SeqIntro3 ; Last chord of the intro
	; Three CyrstalHarm voices and one BassSaw voice
	; Basic envelope setup
	iPrehold init 4
	iGlideTime init 8
	iPosthold init 4

	; Create the shape of the pitch envelope
	kPitchEnv = linseg:k(0, iPrehold, 0, iGlideTime, 1, iPosthold, 1)

	; Set up the CrystalHarm voices
	kCV1 = linlin:k(kPitchEnv, 257.117629, 261.625565)
	kCV2 = linlin:k(kPitchEnv, 554.929705, 660)
	kCV3 = linseg:k(764.898722, iPrehold, 764.898722, iGlideTime, 783.990871, \
		(iPosthold/2 - .05), 783.990871, .1, 440, (iPosthold/2 - .05), 440)
	kCVelo = linlin:k(kPitchEnv, 1, 0)

	; Send the data to channels
	chnset(kCV1, "IntroCrystal1.Pitch")
	chnset(kCV2, "IntroCrystal2.Pitch")
	chnset(kCV3, "IntroCrystal3.Pitch")
	chnset(kCVelo, "IntroCrystal1.Velo")
	chnset(kCVelo, "IntroCrystal2.Velo")
	chnset(kCVelo, "IntroCrystal3.Velo")

	; Set up the bass voice
	chnset(55, "BassSaw1.Pitch")
	chnset(0,"BassSaw1.Bright")
	chnset(0,"BassSaw1.Velo")

	; Turn on the instruments
	schedule("CrystalHarm", 0, p3, "IntroCrystal1", "IntroCrystalHarm")
	schedule("CrystalHarm", 0, p3, "IntroCrystal2", "IntroCrystalHarm")
	schedule("CrystalHarm", 0, p3, "IntroCrystal3", "IntroCrystalHarm")
	schedule("BassSaw", 0, p3, "BassSaw1", "IntroBassSaw")
endin

; Play the complete intro
instr PlayIntro ; Play the complete intro
	; Play the first chord
	schedule("SeqIntro1", 0, 16)
	schedule("SeqIntro2", 16, 32)
	schedule("SeqIntro3", 48, 16)
	; Play the noise sweep
	schedule("Seq2", 0, 4, "intronoisesweeper1.seq", "SimpleVoice", \
		"NoiseSweeper", "NoiseSweeper1", "NoiseSweeper", 0, 1, 0, 7)
endin

; Funky section part 1
instr SeqFunky1 ; Play the first part of the funky section (pure a)
	; Run the sequences
	schedule("Seq2", 0, p3, "funkybass1.seq", "SimpleVoice", "DaFunk", \
		"DaFunk1", "DaFunk", 0, 1, 0, 31)
	schedule("Seq2", 0, p3, "funkykick1.seq", "Kick", "FunkyKick", \
		"FunkyKick1", "FunkyKick", 0, 1, 0, 15)
	schedule("Seq2", 0, p3, "funkysnare1.seq", "Snare", "FunkySnare", \
		"FunkySnare1", "FunkySnare", 0, 1, 0, 127)
	schedule("Seq3", 0, p3, "funkymhat1.seq", "Mhat", "FunkyMhat", \
		"FunkyMhat1", "FunkyMhat", 0, 1, 0, 31)
	schedule("Seq3", 0, p3, "funkyhihat1.seq", "Hihat", "FunkyHihat", \
		"FunkyHihat1", "FunkyHihat", 0, 1, 0, 15)
	schedule("Seq2", 0, p3, "funkyclap1.seq", "Clap", "FunkyClap", \
		"FunkyClap1", "FunkyClap", 0, 1, 0, 31)
	schedule("Seq2", 0, p3, "funkyquarter1.seq", "SimpleVoice", \
		"FunkyQuarter", "FunkyQuarter1", "FunkyQuarter", 0, 1, 0, 31)
	schedule("Seq2", 0, p3, "funkyguitar1.seq", "SimpleVoice", "FunkyGuitar", \
		"FunkyGuitar1", "FunkyGuitar", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "funkypumper1.seq", "SimpleVoice", "FunkyPumper", \
		"FunkyPumper1", "FunkyPumper", 0, 1, 0, 63)
endin

; Play the second part of the funky section
instr SeqFunky2 ; Play the second part of the funky section (ballad theme)
	schedule("Seq2", 0, p3, "funkybass2.seq", "SimpleVoice", "DaFunk", \
		"FunkyBass1", "DaFunk", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "funkykick1.seq", "Kick", "FunkyKick", \
		"FunkyKick1", "FunkyKick", 0, 1, 0, 15)
	schedule("Seq2", 0, p3, "funkysnare1.seq", "Snare", "FunkySnare", \
		"FunkySnare1", "FunkySnare", 0, 1, 0, 127)
	schedule("Seq3", 0, p3, "funkymhat1.seq", "Mhat", "FunkyMhat", \
		"FunkyMhat1", "FunkyMhat", 0, 1, 0, 31)
	schedule("Seq3", p3/2, p3/2, "funkyhihat1.seq", "Hihat", "FunkyHihat", \
		"FunkyHihat1", "FunkyHihat", 0, 1, 0, 15)
	schedule("Seq2", p3/2, p3/2, "funkyclap2.seq", "Clap", "FunkyClap", \
		"FunkyClap1", "FunkyClap", 0, 1, 0, 31)
	schedule("Seq2", 0, p3, "funkypiano12.seq", "SimpleVoice", "FunkyPiano", \
		"FunkyPiano1", "FunkyPiano", 0, 1, 0, 63)
	schedule("Seq2", .013, p3, "funkypiano22.seq", "SimpleVoice", "FunkyPiano", \
		"FunkyPiano2", "FunkyPiano", 0, 1, 0, 63)
	schedule("Seq2", .023, p3, "funkypiano32.seq", "SimpleVoice", "FunkyPiano", \
		"FunkyPiano3", "FunkyPiano", 0, 1, 0, 63)
	schedule("Seq2", p3/2, p3/2, "funkyguitar2.seq", "SimpleVoice", "FunkyGuitar", \
		"FunkyGuitar1", "FunkyGuitar", 0, 1, 0, 127)
	schedule("Seq2", p3/2, p3/2, "funkyquarter2.seq", "SimpleVoice", \
		"FunkyQuarter", "FunkyQuarter1", "FunkyQuarter", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "funkynoisesweeper2.seq", "SimpleVoice", \
		"NoiseSweeper", "NoiseSweeper1", "NoiseSweeper", 0, 1, 0, 63)
	schedule("Seq1", p3/2, p3/2, "funkysinearp2.seq", "SimpleVoice", "SineArp", \
		"SineArp1", "SineArp", 0, 1, 0, 127)
	schedule("Seq1", 0, p3, "funkystrings2.seq", "SimpleVoice", "Strings", \
		"Strings1", "Strings", 0, 1, 0, 127)
endin

; Play the third part of the funky section
instr SeqFunky3 ; Play the third part of the funky section
	schedule("Seq2", 0, p3, "funkybass3.seq", "SimpleVoice", "DaFunk", \
		"FunkyBass1", "DaFunk", 0, 1, 0, 63)
	schedule("Seq2", 0, (p3-1.5), "funkykick1.seq", "Kick", "FunkyKick", \
		"FunkyKick1", "FunkyKick", 0, 1, 0, 15)
	schedule("Seq2", 0, (p3-1), "funkysnare1.seq", "Snare", "FunkySnare", \
		"FunkySnare1", "FunkySnare", 0, 1, 0, 127)
	schedule("Seq3", 0, p3, "funkymhat1.seq", "Mhat", "FunkyMhat", \
		"FunkyMhat1", "FunkyMhat", 0, 1, 0, 31)
	schedule("Seq3", 0, p3, "funkyhihat3.seq", "Hihat", "FunkyHihat", \
		"FunkyHihat1", "FunkyHihat", 0, 1, 0, 22)
	schedule("Seq2", p3/2, p3/2, "funkyclap1.seq", "Clap", "FunkyClap", \
		"FunkyClap1", "FunkyClap", 0, 1, 0, 31)
	schedule("Seq2", 0, p3, "funkycrash3.seq", "Hihat", "FunkyCrash", \
		"FunkyCrash1", "FunkyCrash", 0, 1, 0, 31)
	schedule("Seq2", (p3-2), 2, "funkytom.seq", "Tom", "FunkyTom", \
		"FunkyTom1", "FunkyTom", 0, 1, 0, 31)
	schedule("Seq2", 0, p3, "funkypiano13.seq", "SimpleVoice", "FunkyPiano", \
		"FunkyPiano1", "FunkyPiano", 0, 1, 0, 63)
	schedule("Seq2", 0, p3, "funkypiano23.seq", "SimpleVoice", "FunkyPiano", \
		"FunkyPiano2", "FunkyPiano", 0, 1, 0, 63)
	schedule("Seq2", 0, p3, "funkypiano33.seq", "SimpleVoice", "FunkyPiano", \
		"FunkyPiano3", "FunkyPiano", 0, 1, 0, 63)
	schedule("Seq2", 0, p3, "funkyguitar3.seq", "SimpleVoice", "FunkyGuitar", \
		"FunkyGuitar1", "FunkyGuitar", 0, 1, 0, 127)
	schedule("Seq1", 0, p3, "funkystrings13.seq", "SimpleVoice", "Strings", \
		"Strings1", "Strings", 0, 1, 0, 63)
	schedule("Seq1", 0, p3, "funkystrings23.seq", "SimpleVoice", "Strings", \
		"Strings2", "Strings", 0, 1, 0, 63)
	chnset(.5, "FunkyLead1.Ctrl2")
	schedule("Seq1", p3/2, p3/2, "funkylead3.seq", "SimpleVoice", "FunkyLead", \
		"FunkyLead1", "FunkyLead", 0, 1, 0, 63)
endin

; Play the complete funky section
instr PlayFunky ; Play the complete funky section
	schedule("SeqFunky1", 0, 8) ; 4 bars
	schedule("SeqFunky2", 8, 32) ; 2x8 bars
	schedule("SeqFunky3", 40, 32) ; 2x8 bars
	schedule("SeqFunky1", 72, 8) ; 4 bars
endin

; Play the arp section
instr PlayArp ; Play the arp section
	schedule("Seq1", 0, p3, "arpreesee1.seq", "SimpleVoice", "Reesee", \
		"ArpReesee1", "Reesee", 0, 1, 0, 63)
	schedule("Seq2", 0, p3, "arpkick1.seq", "Kick", "ArpKick", "ArpKick1", \
		"ArpKick", 0, 1, 0, 63)
	schedule("MSeq2", 0, p3, "arppoly1.seq", "Poly1", 0, 1, 0, 13)
	schedule("Seq3", 0, p3, "arphihat1.seq", "Hihat", "FunkyHihat", \
		"FunkyHihat1", "FunkyHihat", 0, 1, 0, 7)
	schedule("Seq3", 0, p3, "arpmhat1.seq", "Mhat", "FunkyMhat", \
		"FunkyMhat1", "FunkyMhat", 0, 1, 0, 15)
	schedule("Seq1", 0, 8, "arpnoise1.seq", "SimpleVoice", "NoiseSweeper", \
		"NoiseSweeper1", "NoiseSweeper", 0, 1, 0, 31)
	schedule("Bomb", (p3/2), 4, .3)
endin

; The first part of the dubstep section
instr SeqDub1 ; Part 1 of the dubstep section
	; Launch the sequences
	schedule("Seq2", 0, p3, "dubkick1.seq", "Kick", "DubKick", "DubKick1", \
		"DubKick", 0, 1, 0, 63)
	schedule("Seq2", 0, p3, "dubsnare1.seq", "Snare", "DubSnare", "DubSnare1", \
		"DubSnare", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "dubclap1.seq", "Clap", "DubClap", "DubClap1", \
		"DubClap", 0, 1, 0, 3)
	schedule("Seq3", 0, p3, "dubmhat1.seq", "Mhat", "DubMhat", "DubMhat1", \
		"DubMhat", 0, 1, 0, 191)
	schedule("Seq2", 0, p3, "dubdbass11.seq", "DubStep", "Dbass1", "Dbass11", \
		"Dbass1", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "dubdbass21.seq", "DubStep", "Dbass2", "Dbass21", \
		"Dbass2", 0, 1, 0, 383)
	schedule("Seq2", 0, p3, "dubdbass31.seq", "DubStep", "Dbass3", "Dbass31", \
		"Dbass3", 0, 1, 0, 63)
	schedule("Seq2", 0, p3, "dubdbass41.seq", "DubStep", "Dbass4", "Dbass41", \
		"Dbass4", 0, 1, 0, 31)
	schedule("Seq2", 0, p3, "dubdbass51.seq", "DubStep", "Dbass5", "Dbass51", \
		"Dbass5", 0, 1, 0, 383)
	schedule("Seq2", 0, p3, "dubdlaser11.seq", "SimpleVoice", "Dlaser1", \
		"Dlaser11", "Dlaser1", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "dubdlaser21.seq", "SimpleVoice", "Dlaser2", \
		"Dlaser21", "Dlaser2", 0, 1, 0, 127)
endin

; The second part of the dubstep section
instr SeqDub2
	; Launch the sequences
	schedule("Seq2", 0, p3, "dubkick2.seq", "Kick", "DubKick", "DubKick1", \
		"DubKick", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "dubsnare2.seq", "Snare", "DubSnare", "DubSnare1", \
		"DubSnare", 0, 1, 0, 7)
	schedule("Seq2", 0, p3, "dubclap2.seq", "Clap", "DubClap", "DubClap1", \
		"DubClap", 0, 1, 0, 31)
	schedule("Seq3", 0, p3, "dubhats2.seq", "Hihat", "FunkyHihat", \
		"FunkyHihat1", "FunkyHihat", 0, 1, 0, 15)
	schedule("Seq3", 0, p3, "dubmhat2.seq", "Mhat", "DubMhat", "DubMhat1", \
		"DubMhat", 0, 1, 0, 31)
	schedule("Seq2", 0, p3, "dubdbass22.seq", "DubStep", "Dbass2", "Dbass21", \
		"Dbass2", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "dubdbass32.seq", "DubStep", "Dbass3", "Dbass31", \
		"Dbass3", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "dubdbass42.seq", "DubStep", "Dbass4", "Dbass41", \
		"Dbass4", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "dubdbass52.seq", "DubStep", "Dbass5", "Dbass51", \
		"Dbass5", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "dubdlaser12.seq", "SimpleVoice", "Dlaser1", \
		"Dlaser11", "Dlaser1", 0, 1, 0, 127)
	schedule("Seq2", 0, p3, "dubdlaser22.seq", "SimpleVoice", "Dlaser2", \
		"Dlaser21", "Dlaser2", 0, 1, 0, 127)
	schedule("Seq3", 0, p3, "dubdorg12.seq", "SimpleVoice", "Dorg", "Dorg1", \
		"Dorg", 0, 1, 0, 127)
	schedule("Seq3", 0, p3, "dubdorg22.seq", "SimpleVoice", "Dorg", "Dorg2", \
		"Dorg", 0, 1, 0, 127)
	schedule("Seq3", 0, p3, "dubdorg32.seq", "SimpleVoice", "Dorg", "Dorg3", \
		"Dorg", 0, 1, 0, 127)
	schedule("Seq1", (p3-2), 2, "dubnoise.seq", "SimpleVoice", "NoiseSweeper", \
		"Noise1", "NoiseSweeper", 0, 1, 0, 15)
	schedule("Seq1", (p3/2), (p3/2), "funkylead3.seq", "SimpleVoice", \
		"FunkyLead", "FunkyLead1", "FunkyLead", 0, 1, 0, 63)
endin

; Playt the full dubstep section
instr PlayDub ; Play the full dubstep section
	schedule("SeqDub1", 0, 32)
	schedule("SeqDub2", 32, 32)
endin

; Play the full piece
instr Run ; Play the whole piece
	; Set up the metronome
	kTempo init 120 ; 120 BPM
	iNumBeats init 4 ; 4 beats per bar
	iBeatLength init 4 ; quarter note beats
	kSwing = linseg:k(.55, 146.2, .55, 178.2, .5, (p3 - 178.2), .5)
	aKlick, kNewBar, kMeasureNum, kTick m_gig_metro kTempo, iNumBeats, \
		iBeatLength, kSwing, 1
	chnset(aKlick, "Metro.Klick")
	chnset(kNewBar, "Metro.NewBar")
	chnset(kMeasureNum, "Metro.BarNum")
	chnset(kTick,"Metro.Tick")
	chnset(kTempo, "Metro.Tempo")

	; Start the output channels
	schedule("OutputChannel", 0, p3, "IntroCrystalHarm", 2)
	schedule("OutputChannel", 0, p3, "IntroBassSaw", 2)
	schedule("OutputChannel", 0, p3, "Bomb", 2)
	schedule("OutputChannel", 0, p3, "DaFunk", 2)
	schedule("OutputChannel", 0, p3, "FunkyKick", 2)
	schedule("OutputChannel", 0, p3, "FunkySnare", 2)
	schedule("OutputChannel", 0, p3, "FunkyMhat", 2)
	schedule("OutputChannel", 0, p3, "FunkyHihat", 2)
	schedule("OutputChannel", 0, p3, "FunkyClap", 2)
	schedule("OutputChannel", 0, p3, "FunkyCrash", 2)
	schedule("OutputChannel", 0, p3, "FunkyTom", 2)
	schedule("OutputChannel", 0, p3, "FunkyQuarter", 2)
	schedule("OutputChannel", 0, p3, "FunkyGuitar", 2)
	schedule("OutputChannel", 0, p3, "FunkyPumper", 2)
	schedule("OutputChannel", 0, p3, "FunkyPiano", 2)
	schedule("OutputChannel", 0, p3, "NoiseSweeper", 2)
	schedule("OutputChannel", 0, p3, "FunkyLead", 2)
	schedule("OutputChannel", 0, p3, "CrystalBell", 2)
	schedule("OutputChannel", 0, p3, "SawPick", 2)
	schedule("OutputChannel", 0, p3, "SineBell", 2)
	schedule("OutputChannel", 0, p3, "Reesee", 2)
	schedule("OutputChannel", 0, p3, "ArpKick", 2)
	schedule("OutputChannel", 0, p3, "PianoBell", 2)
	schedule("OutputChannel", 0, p3, "SineArp", 2)
	schedule("OutputChannel", 0, p3, "Strings", 2)
	schedule("OutputChannel", 0, p3, "DubKick", 2)
	schedule("OutputChannel", 0, p3, "DubSnare", 2)
	schedule("OutputChannel", 0, p3, "DubClap", 2)
	schedule("OutputChannel", 0, p3, "DubMhat", 2)
	schedule("OutputChannel", 0, p3, "Dbass1", 2)
	schedule("OutputChannel", 0, p3, "Dbass2", 2)
	schedule("OutputChannel", 0, p3, "Dbass3", 2)
	schedule("OutputChannel", 0, p3, "Dbass4", 2)
	schedule("OutputChannel", 0, p3, "Dbass5", 2)
	schedule("OutputChannel", 0, p3, "Dlaser1", 2)
	schedule("OutputChannel", 0, p3, "Dlaser2", 2)
	schedule("OutputChannel", 0, p3, "Dorg", 2)

	; Play the parts
	schedule("PlayIntro", .1, 64)
	schedule("Bomb", 60.1, 5, .8)
	schedule("PlayFunky", 66.1, 80); 66.1
	schedule("PlayArp", 146.1, 32) ; 146.1
	schedule("Seq1", 177.1, 2, "arpnoise1.seq", "SimpleVoice", "NoiseSweeper", \
		"Noise1", "NoiseSweeper", 0, 1, 0, 15)
	schedule("PlayDub", 184, 64) ; 184
	schedule("Bomb", 248, 4)
endin

</CsInstruments>
; ==============================================
<CsScore>
;=======================================
; SECTION SETUP
; Create all initial data: wavetables, scales, etc.
i"MakeTable" 0 .1
i"MakeData" 0 .1

;=======================================
; SECTION REHEARSAL
; Testing parts of the whole
;i"TestTable" .2 10 "Harm1" 110 ; table-name freq
;i"TestScale" .2 10 "Eight" 45 8; scale-name, startnote, numgrades

;=======================================
; SECTION PERFORMANCE
i"Run" .2 260 ; 248
e
</CsScore>
</CsoundSynthesizer>
