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
#include "m_wt_harm_spacer.udo" ; Harm spacer wavetable generator
#include "m_wt_edge.udo" ; Edge wavetable generator
#include "m_wt_wav_import.udo" ; Import external folders of files
#include "m_wt_split_by_wave.udo" ; Import a WaveEdit table
#include "m_sg_send_m.udo"
#include "m_sg_send_s.udo"
#include "m_sg_recv_m.udo"
#include "m_sg_recv_s.udo"
#include "m_mod_dadsr_ki.udo"
#include "m_mod_mover_k.udo"
#include "m_ww_flatliner.udo"
#include "m_fun_osc.udo"
#include "m_fun_uosc.udo"
#include "m_tint_multifilt_m2m.udo"
#include "m_tint_multifilt_s2s.udo"

; Every MIDI channel activates instrument Play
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

	; AKWF piano table
	iPianoSize init 1024
	SpianoFolder = "AKWF_piano"
	SpianoExt = ".wav"
	iAkwfPiano = m_wt_wav_import(iPianoSize, SpianoFolder, SpianoExt)
	chnset(iAkwfPiano, "Table.AkwfPiano")

	; AKWF bw_squrounded table
	iSquroundSize init 1024
	SsquroundFolder = "AKWF_bw_squrounded"
	SsquroundExt = ".wav"
	iSquRounded = m_wt_wav_import(iSquroundSize, SsquroundFolder, \
		SsquroundExt)
	chnset(iSquRounded, "Table.AkwfSquRounded")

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

; The output instrument
; p4 = SchannelName, p5 = iNumberOfChannels
instr Output ; Audio output instrument
	; Read the parameters
	SchannelName = strget(p4)
	iNumChannels init p5

	; Initialise the audio outputs
	aOutL init 0
	aOutR init 0

	if (iNumChannels == 1) then
		aOutL = m_sg_recv_m(SchannelName)
		aOutR = aOutL
	elseif (iNumChannels == 2) then
		aOutL, aOutR m_sg_recv_s SchannelName
	else
		prints("\nOutput: there can only be 1 or 2 channels, not %d",iNumChannels)
		exitnow
	endif

	; Output the audio
	outs(aOutL, aOutR)
endin

; A simple dual oscillator voice
; Pitch and controls are sent on SdanaName.* channels and the output
; is sent to SoutputName using m_sg_send_s
; Patches are stored to SimpleVoice.patch and can be loaded with ftload.
; Reserve an ftable of size 88
; p4 = SdataName, p5 = SoutputName
instr SimpleVoice ; A simple dual oscillator voice
	; Read the patchtable number
	SdataName = strget(p4)
	SoutputName = strget(p5)

	; JBS Set the safe/write flag
	iSave init 0

	; Setup the array of wavetables
	Stables[] = fillarray("Sine","Harm1","Edge1","AkwfPiano","AkwfSquRounded", \
		"WE_Talking","WE_Organs")

	; Get Pitch and control info from the channels
	iBasePitch = chnget:i(strcat(SdataName, ".Pitch"))
	iVelo = chnget:i(strcat(SdataName, ".Ctrl1"))
	kWheel = chnget:k(strcat(SdataName, ".Ctrl2"))

	; Set params live
	iWaveIndex init 0 ; 0=sine, 1=harm1, 2=edge1, 3=AkwfPiano, \
		; 4=AkwfSquRounded, 5=WE_Talking, 6=WE_Organs
	iWaveStart1 init 0 ; 0-1 table position
	iWaveStart2 init 0 ; 0-1
	iNumVoice1 init 0 ; 1-int
	iDetune1 init 0 ;0-.3 is good
	iDepan1 init 0 ; 0-1
	iTune1 init 0 ; -12 to +12 sort of
	iPWM1 init .5 ; 0-1, .01 to .99
	iPhase1 init 0 ; 0-1
	iNumVoice2 init 1 ; 1-int
	iDetune2 init 0 ; 0-.3
	iDepan2 init 0 ; 0-1
	iTune2 init 0 ; -12 to +12 sort of
	iPWM2 init .5 ; 0-1, .01-.99
	iPhase2 init 0 ; 0-1
	iNoiseVol init 0 ; 0-1
	iOscMix init 0 ; 0-1, .5 both at same level
	iMixVol init .3 ; 0-1
	iCutoff init 22000 ; 20-sr/2
	iQ init 0 ; 0-1
	iType init 0 ;0-3 lp,bp,hp,br
	iModel init 2 ;zdf2pole,svf,steiner,nlsvf,analog_svf,sallen-key,k35
	iCutOffset init 0 ; -x-+x
	iTypeOffset init 0 ; 0-3
	iFiltSmooth init 0 ;0-1, 0=smooth, 1=stepped
	iDelay1 init 0 ;0-x
	iAttack1 init 0 ;0-x
	iDecay1 init .1 ;0-x
	iSustain1 init 1 ;0-1
	iRelease1 init .02 ;0-x
	iCurve1 init -.2 ;-1-+1
	iDelay2 init 0 ;0-x
	iAttack2 init 0 ;0-x
	iDecay2 init 1 ;0-x
	iSustain2 init 0 ;0-1
	iRelease2 init .02 ;0-x
	iCurve2 init 0 ;-1-+1
	iDelay3 init 0 ;0-x
	iAttack3 init 0 ;0-x
	iDecay3 init 1 ;0-x
	iSustain3 init 0 ;0-1
	iRelease3 init .02 ;0-x
	iCurve3 init 0 ;-1-+1
	iRate1 init 1 ;.01-x
	iShape1 init 0 ;0-4 sine,tri,ramp_up,square,ramp_down
	iRand1 init 0 ;0-1
	iSlew1 init 0 ;0-1
	iLfoPhase1 init 0 ;0-1
	iRate2 init 1 ;.01-x
	iShape2 init 0 ;0-4 sine,tri,ramp_up,square,ramp_down
	iRand2 init 0 ;0-1
	iSlew2 init 0 ;0-1
	iLfoPhase2 init 0 ;0-1
	iVibRate init 1 ;.01-x
	iMasterVol init .3 ;0-1
	iEnv1Amt init 1 ; not really useful sorry
	iEnv1Velo init 0 ;0-1
	iEnv2FiltAmt init 0 ; -1-+1
	iEnv2FiltVelo init 0 ;0-1
	iEnv2Osc1Pitch init 0 ;-12 to +12
	iEnv2Osc2Pitch init 0 ; -12 to +12
	iEnv2Depan init 0 ;-1-+1
	iEnv2Noise init 0 ;0-1
	iEnv3Wave1 init 0 ;-1-+1
	iEnv3Wave2 init 0 ;-1-+1
	iLfo1Pwm1 init 0 ; -1-+1
	iLfo1Pwm2 init 0 ;-1-+1
	iLfo1Wave1 init 0 ; -1-+1
	iLfo1Wave2 init 0 ; -1-+1
	iLfo1Cut init 0 ;-1-+1
	iLfo1CutOff init 0 ; -1-+1
	iLfo1Type init 0 ;-1-+1
	iLfo1TypeOff init 0 ; -1-+1
	iLfo2Pwm1 init 0 ; -1-+1
	iLfo2Pwm2 init 0 ;-1-+1
	iLfo2Wave1 init 0 ; -1-+1
	iLfo2Wave2 init 0 ; -1-+1
	iLfo2Cut init 0 ;-1-+1
	iLfo2CutOff init 0 ; -1-+1
	iLfo2Type init 0 ;-1-+1
	iLfo2TypeOff init 0 ; -1-+1
	iWheelWave1 init 0 ;-1-+1
	iWheelWave2 init 0 ;-1-+1
	iWheelDepan init 0 ;-1-+1
	iWheelNoiseEnvAmt init 0 ;-1-+1
	iWheelVib init 0 ;0-x semitones
	iWheelCut init 0 ;-1-+1
	iWheelType init 0 ;-1-+1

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
	aMixL = ntrpol:a(aOsc1L, aOsc2L, iOscMix) + aNoise
	aMixR = ntrpol:a(aOsc1R, aOsc2R, iOscMix) + aNoise

	; Filter the mixer output
	aFiltL, aFiltR m_tint_multifilt_s2s aMixL, aMixR, kCutoff, iQ, kType, \
		iModel, 0, kCutoffR, 0, kTypeR, iFiltSmooth
	
	; Apply master amp settings
	aOutL = aFiltL * kMasterVol
	aOutR = aFiltR * kMasterVol

	; Save the parameters
	if (iSave != 0) then
		iPatch = ftgentmp(0, 0, -88, -2, 0)

		; Write all params to the patch table
		tabw_i(iWaveIndex, 0, iPatch, 0)
		tabw_i(iNumVoice1, 1, iPatch, 0)
		tabw_i(iDetune1, 2, iPatch, 0)
		tabw_i(iDepan1, 3, iPatch, 0)
		tabw_i(iTune1, 4, iPatch, 0)
		tabw_i(iPWM1, 5, iPatch, 0)
		tabw_i(iPhase1, 6, iPatch, 0)
		tabw_i(iNumVoice2, 7, iPatch, 0)
		tabw_i(iDetune2, 8, iPatch, 0)
		tabw_i(iDepan2, 9, iPatch, 0)
		tabw_i(iTune2, 10, iPatch, 0)
		tabw_i(iPWM2, 11, iPatch, 0)
		tabw_i(iPhase2, 12, iPatch, 0)
		tabw_i(iNoiseVol, 13, iPatch, 0)
		tabw_i(iOscMix, 14, iPatch, 0)
		tabw_i(iMixVol, 15, iPatch, 0)
		tabw_i(iCutoff, 16, iPatch, 0)
		tabw_i(iQ, 17, iPatch, 0)
		tabw_i(iType, 18, iPatch, 0)
		tabw_i(iModel, 19, iPatch, 0)
		tabw_i(iCutOffset, 20, iPatch, 0)
		tabw_i(iTypeOffset, 21, iPatch, 0)
		tabw_i(iFiltSmooth, 22, iPatch, 0)
		tabw_i(iDelay1, 23, iPatch, 0)
		tabw_i(iAttack1, 24, iPatch, 0)
		tabw_i(iDecay1, 25, iPatch, 0)
		tabw_i(iSustain1, 26, iPatch, 0)
		tabw_i(iRelease1, 27, iPatch, 0)
		tabw_i(iCurve1, 28, iPatch, 0)
		tabw_i(iDelay2, 29, iPatch, 0)
		tabw_i(iAttack2, 30, iPatch, 0)
		tabw_i(iDecay2, 31, iPatch, 0)
		tabw_i(iSustain2, 32, iPatch, 0)
		tabw_i(iRelease2, 33, iPatch, 0)
		tabw_i(iCurve2, 34, iPatch, 0)
		tabw_i(iDelay3, 35, iPatch, 0)
		tabw_i(iAttack3, 36, iPatch, 0)
		tabw_i(iDecay3, 37, iPatch, 0)
		tabw_i(iSustain3, 38, iPatch, 0)
		tabw_i(iRelease3, 39, iPatch, 0)
		tabw_i(iCurve3, 40, iPatch, 0)
		tabw_i(iRate1, 41, iPatch, 0)
		tabw_i(iShape1, 42, iPatch, 0)
		tabw_i(iRand1, 43, iPatch, 0)
		tabw_i(iSlew1, 44, iPatch, 0)
		tabw_i(iLfoPhase1, 45, iPatch, 0)
		tabw_i(iRate2, 46, iPatch, 0)
		tabw_i(iShape2, 47, iPatch, 0)
		tabw_i(iRand2, 48, iPatch, 0)
		tabw_i(iSlew2, 49, iPatch, 0)
		tabw_i(iLfoPhase2, 50, iPatch, 0)
		tabw_i(iVibRate, 51, iPatch, 0)
		tabw_i(iMasterVol, 52, iPatch, 0)
		tabw_i(iEnv1Amt, 53, iPatch, 0)
		tabw_i(iEnv1Velo, 54, iPatch, 0)
		tabw_i(iEnv2FiltAmt, 55, iPatch, 0)
		tabw_i(iEnv2FiltVelo, 56, iPatch, 0)
		tabw_i(iEnv2Osc1Pitch, 57, iPatch, 0)
		tabw_i(iEnv2Osc2Pitch, 58, iPatch, 0)
		tabw_i(iEnv2Depan, 59, iPatch, 0)
		tabw_i(iEnv2Noise, 60, iPatch, 0)
		tabw_i(iEnv3Wave1, 61, iPatch, 0)
		tabw_i(iEnv3Wave2, 62, iPatch, 0)
		tabw_i(iLfo1Pwm1, 63, iPatch, 0)
		tabw_i(iLfo1Pwm2, 64, iPatch, 0)
		tabw_i(iLfo1Wave1, 65, iPatch, 0)
		tabw_i(iLfo1Wave2, 66, iPatch, 0)
		tabw_i(iLfo1Cut, 67, iPatch, 0)
		tabw_i(iLfo1CutOff, 68, iPatch, 0)
		tabw_i(iLfo1Type, 69, iPatch, 0)
		tabw_i(iLfo1TypeOff, 70, iPatch, 0)
		tabw_i(iLfo2Pwm1, 71, iPatch, 0)
		tabw_i(iLfo1Pwm2, 72, iPatch, 0)
		tabw_i(iLfo2Wave1, 73, iPatch, 0)
		tabw_i(iLfo2Wave2, 74, iPatch, 0)
		tabw_i(iLfo2Cut, 75, iPatch, 0)
		tabw_i(iLfo2CutOff, 76, iPatch, 0)
		tabw_i(iLfo2Type, 77, iPatch, 0)
		tabw_i(iLfo2TypeOff, 78, iPatch, 0)
		tabw_i(iWheelWave1, 79, iPatch, 0)
		tabw_i(iWheelWave2, 80, iPatch, 0)
		tabw_i(iWheelDepan, 81, iPatch, 0)
		tabw_i(iWheelNoiseEnvAmt, 82, iPatch, 0)
		tabw_i(iWheelVib, 83, iPatch, 0)
		tabw_i(iWheelCut, 84, iPatch, 0)
		tabw_i(iWheelType, 85, iPatch, 0)
		tabw_i(iWaveStart1, 86, iPatch, 0)
		tabw_i(iWaveStart2, 87, iPatch, 0)
		
		; Write the patch to disk
		ftsave("SimpleVoice.patch", 1, iPatch)
	endif ; (iSave != 0)

	; Output the audio
	m_sg_send_s(aOutL, aOutR, SoutputName)
endin

; MIDI activated so
; p4 = iMIDINote, p5 = iMIDIVelocity
instr Play ; The dual voice MIDI player
	; Get the MIDI data
	iPitch init cpsmidi()
	iVelo init veloc(0, 1)
	kWheel = midictrl(1, 0, 1) ; Modwheel

	; Set up basic channel name
	SdataName = "SimpleVoice"
	SoutputName = "SimpleVoice"

	; Send MIDI data to channels
	chnset(iPitch, strcat(SdataName, ".Pitch"))
	chnset(iVelo, strcat(SdataName, ".Ctrl1"))
	chnset(kWheel, strcat(SdataName, ".Ctrl2"))

	; Get the instrument number of the Simple Voice
	iInstNum = nstrnum("SimpleVoice")
	prints("\nJBS SimpleVoice is number %f",iInstNum)

	; Play the instrument
	schedule("SimpleVoice", 0, p3, SdataName, SoutputName, 0)

	if (lastcycle() != 0) then
		schedulek(-iInstNum, 0, p3, SdataName, SoutputName, 0)
	endif
endin

</CsInstruments>
; ==============================================
<CsScore>
i"MakeTable" 0 .1
i"Output" .2 3600 "SimpleVoice" 2
e
</CsScore>
</CsoundSynthesizer>
