<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
-+rtmidi=alsaseq -M14
</CsOptions>

<CsVersion>
After 6.17
</CsVersion>

<CsLicence>
GNU General Public Licence - Version 3
</CsLicence>

; ==============================================
<CsInstruments>

sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; Include the necessary UDOs
; Modulators and utilities
#include "m_aid_d2f.udo" ; time conversion utility
#include "m_mod_dadsr_ki.udo" ; k-rate dadsr envelope
#include "m_mod_mover_k.udo" ; k-rate LFO
; Wavetable and oscillators
#include "m_wt_harm_spacer.udo" ; Harm spacer wavetable generator
#include "m_wt_edge.udo" ; Edge wavetable generator
#include "m_wt_wav_import.udo" ; make wavetable from folder of files
#include "m_wt_split_by_wave.udo" ; Import a WaveEdit table
#include "m_ww_flatliner.udo" ; Linear wavetable morpher
#include "m_fun_osc.udo" ; simple table oscillator
#include "m_fun_uosc.udo" ; simple unison table oscillator
; Filters
#include "m_tint_ladder_m2m.udo" ; mono to mono ladder filter
#include "m_tint_ladder_s2s.udo" ; stereo to stereo ladder filter
#include "m_tint_multifilt_m2m.udo" ; multimode/type filter mono->mono
#include "m_tint_multifilt_s2s.udo" ; multimode/type filter stereo->stereo
; Effects and signal routing
#include "m_sg_send_s.udo" ; Send a stereo channel
#include "m_sg_recv_s.udo" ; Receive a stereo channel
#include "m_sg_hardy_m.udo" ; Mono distortion
#include "m_sg_hardy_s.udo" ; Stereo distortion
#include "m_ws_doublefold.udo" ; wavefolder

; MIDI channel assignment
massign 1, "Play"
massign 2, "Play"
massign 3, "Play"
massign 4, "Play"
massign 5, "Play"
massign 6, "Play"
massign 7, "Play"
massign 8, "Play"
massign 9, "Play"
massign 10, "Play"
massign 11, "Play"
massign 12, "Play"
massign 13, "Play"
massign 14, "Play"
massign 15, "Play"
massign 16, "Play"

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
	StalkingFile = "/home/sounds/raw_samples/waveeditonline/TALKING.WAV"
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

; Audio output instrument
; p4 = SchannelName
instr Output
	; Get the channel Name
	Schannel = strget(p4)

	; Receive the audio and 0output it
	aInL, aInR m_sg_recv_s Schannel
	outs(aInL, aInR)
endin

; The dubstep bass voice
; p4 = SdataChannel, p5 = Soutput, p6 = iPatch
instr DubStep ; The dubstep voice
	; Get the channel names and patch table
	Sdata = strget(p4)
	Soutput = strget(p5)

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
	iTempo init 120 ; JBS = chnget:i("Metro.Tempo")

	; Set the save flag
	iSave init 0

	; Set the patch data
	iWaveIndex init 0 ; 0=sine, 1=harm1, 2=edge1, 3=AkwfPiano, \
		; 4=AkwfSquRounded, 5=WE_Talking, 6=WE_Organs
	iWaveStart init 0 ; 0-1
	; Oscillator
	iNumVoice init 1 ; 1-x
	iDetune init 0 ; 0-x, 0-.3 is good
	iDepan init 0 ; 0-1
	iTune init 0 ; -12-+12 suggested
	iPWM init .5 ; 0-1
	iPhase init 0 ; 0-1
	iPwmType init 0 ; 0=classic 1=smooth 2=squeeze
	; Wavefolder
	iFold1 init 0 ; 0-1, 0=nofold
	iFold2 init 0 ; 0-1, 0=nofold
	; Bass-oscillator
	iBassMod init 0 ; 0-.1
	iBassSub init 1 ; 1-x pitch divider
	; Mixer
	iBassMix init 0 ; 0-1, 0=no bass, 1=bass only
	iMixVol init .3 ; 0-x, 0-1 suggested
	; Mod-oscillator (filter)
	iModTune init 0 ; semitones from note 69=440 or keyboard pitch
	iModTrack init 0 ; 0-1 keyboard tracking
	iModDepth init 0 ; static filter FM depth
	; Multifilter
	iMulCut init 22000 ; 0-sr/2
	iMulQ init 0 ; 0-1
	iMulType init 0 ;0=lpf, 1=bpf, 2=hpf, 3=br
	iMulModel init 0 ; 0-6
	iMulCutOff init 0 ; Hz
	iMulTypeOff init 0 ; 0-3
	; LPF
	iLpfCut init 12000 ; 0-sr/2
	iLpfQ init 0 ; 0-1
	iLpfSat init 0 ; 0-1 saturation
	iLpfModel init 3 ; 0-6
	; Master
	iDist init 0 ; 0-1
	iCross init 40 ; 40-xHz crossover freq
	iLowcut init 30 ; 30-xHz lowcut filter
	iMasterVol init .5 ; 0-1
	; Envelopes
	iDel1 init 0 ; 0-x
	iAtt1 init 0 ; 0-x
	iDec1 init .1 ; 0-x
	iSus1 init 1 ; 0-1
	iRel1 init .02 ; 0-x
	iCurve1 init -.2 ; -1-+1
	iDel2 init 0 ; 0-x
	iAtt2 init 0 ; 0-x
	iDec2 init .2 ; 0-x
	iSus2 init 0 ; 0-1
	iRel2 init .02 ; 0-x
	iCurve2 init -.2 ; -1-+1
	iDel3 init 0 ; 0-x
	iAtt3 init 0 ; 0-x
	iDec3 init 1 ; 0-x
	iSus3 init 0 ; 0-1
	iRel3 init .02 ; 0-x
	iCurve3 init -.2 ; -1-+1
	; LFO with rate in note division
	iNumRate init 1 ; 1-x numerator
	iDenRate init 4 ; 1-x denominator
	iShape init 0 ;0-4 sine,tri,ramp_up,square,ramp_down
	iRand init 0 ;0-1
	iSlew init 0 ;0-1
	iLfoPhase init 0 ;0-1
	; Modulation depths
	iEnv1Amt init 1 ; 0-1
	iEnv1Velo init 0 ; 0-1
	iEnv2MulAmt init 0 ; -1-+1
	iEnv2MulVelo init 0 ; 0-1
	iEnv2Type init 0 ; -1-+1
	iEnv2LpfAmt init 0 ; -1-+1
	iEnv2LpfVelo init 0 ; 0-1
	iEnv2Wave init 0 ; -1-+1
	iEnv2Pwm init 0  ; -1-+1
	iEnv2Fold1 init 0 ; -1-+1
	iEnv2Fold2 init 0 ; -1-+1
	iEnv3Wave init 0 ; -1-+1
	iEnv3Depan init 0 ; -1-+1
	iEnv3MulAmt init 0 ; -1-+1
	iEnv3Type init 0 ; -1-+1
	iEnv3LpfAmt init 0 ; -1-+1
	iEnv3Pitch init 0 ; -12-+12
	iEnv3Pwm init 0 ; -1-+1
	iEnv3Fold1 init 0 ; -1-+1
	iEnv3Fold2 init 0 ; -1-+1
	iLfoWave init 0 ; -1-+1
	iLfoMul init 0 ; -1-+1
	iLfoType init 0 ; -1-+1
	iLfoLpf init 0 ; -1-+1
	iLfoPwm init 0 ; -1-+1
	iLfoFold1 init 0 ; -1-+1
	iLfoFold2 init 0 ; -1-+1
	iLfoMod init 0 ; -1-+1
	iWheelWave init 0 ; -1-+1
	iWheelDepan init 0 ; -1-+1
	iWheelCutOff init 0 ; -1-+1
	iWheelTypeOff init 0 ; -1-+1
	iWheelLpf init 0 ; -1-+1
	iWheelRate init 0 ; -x-+x integers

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

	; Save the patch
	if (iSave != 0) then
		iPatch = ftgentmp(0, 0, -90, -2, 0)
		tabw_i(iWaveIndex, 0, iPatch, 0)
		tabw_i(iWaveStart, 1, iPatch, 0)
		; Oscillator
		tabw_i(iNumVoice, 2, iPatch, 0)
		tabw_i(iDetune, 3, iPatch, 0)
		tabw_i(iDepan, 4, iPatch, 0)
		tabw_i(iTune, 5, iPatch, 0)
		tabw_i(iPWM, 6, iPatch, 0)
		tabw_i(iPhase, 7, iPatch, 0)
		tabw_i(iPwmType, 8, iPatch, 0)
		; Wavefolder
		tabw_i(iFold1, 9, iPatch, 0)
		tabw_i(iFold2, 10, iPatch, 0)
		; Bass-oscillator
		tabw_i(iBassMod, 11, iPatch, 0)
		tabw_i(iBassSub, 12, iPatch, 0)
		; Mixer
		tabw_i(iBassMix, 13, iPatch, 0)
		tabw_i(iMixVol, 14, iPatch, 0)
		; Mod-oscillator (filter)
		tabw_i(iModTune, 15, iPatch, 0)
		tabw_i(iModTrack, 16, iPatch, 0)
		tabw_i(iModDepth, 17, iPatch, 0)
		; Multifilter
		tabw_i(iMulCut, 18, iPatch, 0)
		tabw_i(iMulQ, 19, iPatch, 0)
		tabw_i(iMulType, 20, iPatch, 0)
		tabw_i(iMulModel, 21, iPatch, 0)
		tabw_i(iMulCutOff, 22, iPatch, 0)
		tabw_i(iMulTypeOff, 23, iPatch, 0)
		; LPF
		tabw_i(iLpfCut, 24, iPatch, 0)
		tabw_i(iLpfQ, 25, iPatch, 0)
		tabw_i(iLpfSat, 26, iPatch, 0)
		tabw_i(iLpfModel, 27, iPatch, 0)
		; Master
		tabw_i(iDist, 28, iPatch, 0)
		tabw_i(iCross, 29, iPatch, 0)
		tabw_i(iLowcut, 30, iPatch, 0)
		tabw_i(iMasterVol, 31, iPatch, 0)
		; Envelopes
		tabw_i(iDel1, 32, iPatch, 0)
		tabw_i(iAtt1, 33, iPatch, 0)
		tabw_i(iDec1, 34, iPatch, 0)
		tabw_i(iSus1, 35, iPatch, 0)
		tabw_i(iRel1, 36, iPatch, 0)
		tabw_i(iCurve1, 37, iPatch, 0)
		tabw_i(iDel2, 38, iPatch, 0)
		tabw_i(iAtt2, 39, iPatch, 0)
		tabw_i(iDec2, 40, iPatch, 0)
		tabw_i(iSus2, 41, iPatch, 0)
		tabw_i(iRel2, 42, iPatch, 0)
		tabw_i(iCurve2, 43, iPatch, 0)
		tabw_i(iDel3, 44, iPatch, 0)
		tabw_i(iAtt3, 45, iPatch, 0)
		tabw_i(iDec3, 46, iPatch, 0)
		tabw_i(iSus3, 47, iPatch, 0)
		tabw_i(iRel3, 48, iPatch, 0)
		tabw_i(iCurve3, 49, iPatch, 0)
		; LFO with rate in note division
		tabw_i(iNumRate, 50, iPatch, 0)
		tabw_i(iDenRate, 51, iPatch, 0)
		tabw_i(iShape, 52, iPatch, 0)
		tabw_i(iRand, 53, iPatch, 0)
		tabw_i(iSlew, 54, iPatch, 0)
		tabw_i(iLfoPhase, 55, iPatch, 0)
		; Modulation depths
		tabw_i(iEnv1Amt, 56, iPatch, 0)
		tabw_i(iEnv1Velo, 57, iPatch, 0)
		tabw_i(iEnv2MulAmt, 58, iPatch, 0)
		tabw_i(iEnv2MulVelo, 59, iPatch, 0)
		tabw_i(iEnv2Type, 60, iPatch, 0)
		tabw_i(iEnv2LpfAmt, 61, iPatch, 0)
		tabw_i(iEnv2LpfVelo, 62, iPatch, 0)
		tabw_i(iEnv2Wave, 63, iPatch, 0)
		tabw_i(iEnv2Pwm, 64, iPatch, 0)
		tabw_i(iEnv2Fold1, 65, iPatch, 0)
		tabw_i(iEnv2Fold2, 66, iPatch, 0)
		tabw_i(iEnv3Wave, 67, iPatch, 0)
		tabw_i(iEnv3Depan, 68, iPatch, 0)
		tabw_i(iEnv3MulAmt, 69, iPatch, 0)
		tabw_i(iEnv3Type, 70, iPatch, 0)
		tabw_i(iEnv3LpfAmt, 71, iPatch, 0)
		tabw_i(iEnv3Pitch, 72, iPatch, 0)
		tabw_i(iEnv3Pwm, 73, iPatch, 0)
		tabw_i(iEnv3Fold1, 74, iPatch, 0)
		tabw_i(iEnv3Fold2, 75, iPatch, 0)
		tabw_i(iLfoWave, 76, iPatch, 0)
		tabw_i(iLfoMul, 77, iPatch, 0)
		tabw_i(iLfoType, 78, iPatch, 0)
		tabw_i(iLfoLpf, 79, iPatch, 0)
		tabw_i(iLfoPwm, 80, iPatch, 0)
		tabw_i(iLfoFold1, 81, iPatch, 0)
		tabw_i(iLfoFold2, 82, iPatch, 0)
		tabw_i(iLfoMod, 83, iPatch, 0)
		tabw_i(iWheelWave, 84, iPatch, 0)
		tabw_i(iWheelDepan, 85, iPatch, 0)
		tabw_i(iWheelCutOff, 86, iPatch, 0)
		tabw_i(iWheelTypeOff, 87, iPatch, 0)
		tabw_i(iWheelLpf, 88, iPatch, 0)
		tabw_i(iWheelRate, 89, iPatch, 0)

		; Save the patch
		ftsave("DubStep.patch", 1, iPatch)
	endif

	; Output the audio
	m_sg_send_s(aOutL, aOutR, Soutput)
endin

; The play instrument
; p4 = iMIDINote, p5 = iMIDIVelocity
instr Play ; The MIDI play wrapper
	; Get the MIDI info
	iPitch init cpsmidi()
	iVelo init veloc(0, 1)
	kWheel = midictrl(1, 0, 1) ; Modwheel

	; Set basic channel names
	Sdata = "Dub1"
	Soutput = "Dub"

	; Send velocity and modwheel
	chnset(iPitch, strcat(Sdata, ".Pitch"))
	chnset(iVelo, strcat(Sdata, ".Ctrl1"))
	chnset(kWheel, strcat(Sdata, ".Ctrl2"))

	; Get the instrument number of the dubstep voice
	iInstNum = nstrnum("DubStep")
	
	; Play the instrument
	schedule("DubStep", 0, p3, Sdata, Soutput, 0)
	
	; Stop the instrument
	if (lastcycle() != 0) then
		schedulek(-iInstNum, 0, p3, Sdata, Soutput, 0)
	endif
endin

</CsInstruments>
; ==============================================
<CsScore>
i"MakeTable" 0 .1
i"Output" .1 3600 "Dub"
e
</CsScore>
</CsoundSynthesizer>
