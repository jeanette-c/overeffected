/*
This CSD is for mixing, processing and mastering the raw tracks from
piece.csd .
Again, there are different sections. You can use full text search to find
them. Section mames are all capitals.
ORCHESTRA:
	HEADER - includes and global settings
	INIT - initialisation, setup and data load instruments
	UTILITY - general utility instruments
	EFFECTS - effect instruments that process audio
	TRACKS - the track instruments that create the full routing/processing
	MASTER - mastering and running of all processing
SCORE:
	SETUP - calling the init instruments
	PERFORMANCE - running the complete process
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

sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

;=======================================
; SECTION HEADER

; Whether or not to render to disk: 0=live, 1=render
giRecord init 1

; Wehter or not to use true quad 0=HRTF 1=quad
giUseQuad init 1

; Wehter to output the raw sound for testing 0=no, 1=yes
giRaw init 0

; Global skip time, time offset of the piece
giSkip init 0

; Include utility opcodes
#include "m_load_file.udo" ; load an audio file
#include "m_sg_send_s.udo" ; Send to stereo channel
#include "m_sg_recv_s.udo" ; Receive from stereo channel
; Effects opcodes, including compressors
#include "m_ws_fork.udo" ; a frequency splitter for multiband processing
#include "m_sg_eq3_si.udo" ; 3band stereo EQ (i-rate)
#include "m_sg_eq3_s.udo" ; 3band stereo EQ (k-rate)
#include "m_sg_iron_si.udo" ; simple stereo compressor (i-rate)
#include "m_sg_iron_s.udo" ; simple stereo compressor (k-rate)
#include "m_sg_iron_side_si.udo" ; stereo sidechain compressor
#include "m_sg_bussy_s.udo" ; stereo bus compressor
#include "m_sg_bussy_q.udo" ; 4-channel bus compressor
#include "m_aid_late_s.udo" ; latency delay
#include "m_sg_delay_s2s.udo" ; stereo delay
#include "m_sg_tennis_s.udo" ; ping-pong delay
#include "m_sg_reverb_q.udo" ; Quadraphonic reverb
#include "m_sg_flighty_s2s.udo" ; stereo chorus/modulation effect
#include "m_sg_flutterbug_s2s.udo" ; stereo chorus/modulation effect
#include "m_sg_warble_s2s.udo" ; another modulation effect (tape-like)
#include "m_sg_phasey_s.udo" ; stereo phaser opcode
#include "m_risset_int.udo" ; required for barber pole phaser
#include "m_risset_filter.udo" ; barbar pole phaser
#include "m_sg_hardy_m.udo" ; mono distortion (required for stereo version)
#include "m_sg_hardy_s.udo" ; stereo distortion

;=======================================
; SECTION INIT

;=======================================
; SECTION UTILITY

; Fake sidechain instrument, just to have a low input
instr FakeSideChain
	; Produce the signal
	aFake = noise(.001, 0)
	chnset(aFake, "Side.FunkyKick")
	chnset(aFake, "Side.DubKick")
	chnset(aFake, "Side.DubSnare")
endin

;=======================================
; SECTION EFFECTS

; Ping-pong delay instrument
; p4 = SinputChannel, p5 = SoutputChannel, p6 = Sdatachannel
instr FxPingPong ; ping-pong delay
	; Get the channel names
	Sinput = strget(p4)
	Soutput = strget(p5)
	Sdata = strget(p6)

	; Receive the input
	aInL, aInR m_sg_recv_s Sinput

	; Get the delay parameters
	kTime = chnget:k(strcat(Sdata, ".Time"))
	iMaxTime = chnget:i(strcat(Sdata, ".MaxTime"))
	kFeedback = chnget:k(strcat(Sdata, ".Feedback"))
	iMix init 1
	kHaasTime = chnget:k(strcat(Sdata, ".HaasTime"))
	kLowDamp = chnget:k(strcat(Sdata, ".LowDamp"))
	kHighDamp = chnget:k(strcat(Sdata, ".HighDamp"))

	; Process the audio
	aOutL, aOutR m_sg_tennis_s aInL, aInR, kTime, iMaxTime, kFeedback, iMix, \
		kHaasTime, kLowDamp, kHighDamp
	
	; Send the audio out
	m_sg_send_s(aOutL, aOutR, Soutput)
endin

; A simple stereo delay
; p4 = Sinput, p5 = Soutput, p6 = Sdatachannel
instr FxDelay ; a stereo delay m_sg_delay_s2s
	; Get the channel names
	Sinput = strget(p4)
	Soutput = strget(p5)
	Sdata = strget(p6)

	; Get the audio input
	aInL, aInR m_sg_recv_s Sinput

	; Get the effect parameters
	kTimeL = chnget:k(strcat(Sdata, ".TimeL"))
	kTimeR = chnget:k(strcat(Sdata, ".TimeR"))
	iMaxTime = chnget:i(strcat(Sdata, ".MaxTime"))
	kFeedback = chnget:k(strcat(Sdata, ".Feedback"))
	iMix init 1
	kLowDamp = chnget:k(strcat(Sdata, ".LowDamp"))
	kHighDamp = chnget:k(strcat(Sdata, ".HighDamp"))

	; Process the audio
	aOutL, aOutR m_sg_delay_s2s aInL, aInR, kTimeL, kTimeR, iMaxTime, kFeedback, \
		iMix, kLowDamp, kHighDamp
	
	; Send the audio output
	m_sg_send_s(aOutL, aOutR, Soutput)
endin

; Quadraphonic reverb
; p4 = SinputFront, p5 = SinputRear, p6 = SoutputFront, p7 = SoutputRear,
; p8 = SdataChannel
instr FxReverb
	; Get the input parameters
	SinputFront = strget(p4)
	SinputRear = strget(p5)
	SoutputFront = strget(p6)
	SoutputRear = strget(p7)
	Sdata = strget(p8)

	; Get the audio inputs
	aIn1, aIn2 m_sg_recv_s SinputFront
	aIn3, aIn4 m_sg_recv_s SinputRear

	; Get the parameters
	iPredelay = chnget:i(strcat(Sdata, ".Predelay"))
	kFeedback = chnget:k(strcat(Sdata, ".Feedback"))
	kCutoff = chnget:k(strcat(Sdata, ".Cutoff"))
	kMod = chnget:k(strcat(Sdata, ".Mod"))
	kLowCut = chnget:k(strcat(Sdata, ".LowCut"))
	iMix init 1
	iRollOff init chnget:i(strcat(Sdata, ".RollOff"))

	; Process the audio
	aOut1, aOut2, aOut3, aOut4 m_sg_reverb_q aIn1, aIn2, aIn3, aIn4, \
		iPredelay, kFeedback, kCutoff, kMod, kLowCut, iMix
	
	; Apply low frequency roll off filter
	aOut1 = butterhp(aOut1, iRollOff)
	aOut2 = butterhp(aOut2, iRollOff)
	aOut3 = butterhp(aOut3, iRollOff)
	aOut4 = butterhp(aOut4, iRollOff)
	
	; Output the audio
	m_sg_send_s(aOut1, aOut2, SoutputFront)
	m_sg_send_s(aOut3, aOut4, SoutputRear)
endin

; Bus compressor instrument
; p4 = Sinput, p5 = Soutput, p6 = SdataChannel
instr FxBussy ; bus compressor instrument
	; Get the channel names
	Sinput = strget(p4)
	Soutput = strget(p5)
	Sdata = strget(p6)

	; Get the audio input
	aInL, aInR m_sg_recv_s Sinput

	; Get the effect parameters
	iThresh = chnget:i(strcat(Sdata, ".Thresh"))
	iStrength = chnget:i(strcat(Sdata, ".Strength"))
	iAtt = chnget:i(strcat(Sdata, ".Att"))
	iRel = chnget:i(strcat(Sdata, ".Rel"))

	; Process the audio
	aOutL, aOutR m_sg_bussy_s aInL, aInR, iThresh, iStrength, iAtt, iRel

	; Send the audio output
	m_sg_send_s(aOutL, aOutR, Soutput)
endin

; Simple stereo compressor
; p4 = Sinput, p5 = Soutput, p6 = SdataChannel
instr FxComp ; Simple stereo compressor
	; Get the channel names
	Sinput = strget(p4)
	Soutput = strget(p5)
	Sdata = strget(p6)

	; Get the audio intput
	aInL, aInR m_sg_recv_s Sinput

	; Get the effect parameters
	iThresh = chnget:i(strcat(Sdata, ".Thresh"))
	iRatio = chnget:i(strcat(Sdata, ".Ratio"))
	iMakeup = chnget:i(strcat(Sdata, ".Makeup"))
	iAtt = chnget:i(strcat(Sdata, ".Att"))
	iRel = chnget:i(strcat(Sdata, ".Rel"))
	iKnee = chnget:i(strcat(Sdata, ".Knee"))
	iJoin init 1

	; Process the audio
	aOutL, aOutR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee

	; Send the audio output
	m_sg_send_s(aOutL, aOutR, Soutput)
endin

; Sidechain compressor instrument
; p4 = Sinput, p5 = Soutput, p6 = SdataChannel
instr FxCompSC ; Sidechain compressor using m_sg_iron_side_si
	; Get the channel names
	Sinput = strget(p4)
	Soutput = strget(p5)
	Sdata = strget(p6)

	; Get the audio input
	aInL, aInR m_sg_recv_s Sinput

	; Get the effect parameters
	aSide = chnget:a(strcat(Sdata, ".Side"))
	iThresh = chnget:i(strcat(Sdata, ".Thresh"))
	iRatio = chnget:i(strcat(Sdata, ".Ratio"))
	iMakeup = chnget:i(strcat(Sdata, ".Makeup"))
	iAtt = chnget:i(strcat(Sdata, ".Att"))
	iRel = chnget:i(strcat(Sdata, ".Rel"))
	iKnee = chnget:i(strcat(Sdata, ".Knee"))

	; Process the audio
	aOutL, aOutR m_sg_iron_side_si aInL, aInR, aSide, iThresh, iRatio, \
		iMakeup, iAtt, iRel, iKnee
	
	; Send the audio output
	m_sg_send_s(aOutL, aOutR, Soutput)
endin

; Cartesian quad panner lf=0,0, rr=1,1
; p4 = Sinput, p5 = sOutputFront, p6 = SoutputRear, p7 = SdataChannel
instr FxPanCart ; cartesian quad panner
	; Get the channel names
	Sinput = strget(p4)
	SoutFront = strget(p5)
	SoutRear = strget(p6)
	Sdata = strget(p7)

	; Get the audio input
	aInL, aInR m_sg_recv_s Sinput

	; Get the pan parameters
	kXL = chnget:k(strcat(Sdata, ".XL"))
	kXR = chnget:k(strcat(Sdata, ".XR"))
	kYL = 1 - chnget:k(strcat(Sdata, ".YL"))
	kYR = 1 - chnget:k(strcat(Sdata, ".YR"))
	iPanTable = ftgenonce(0, 0, 8193, 9, .25, 1, 0)
	iMode init 1

	; Process the audio
	aL1, aL2, aL3, aL4 pan aInL, kXL, kYL, iPanTable, iMode
	aR1, aR2, aR3, aR4 pan aInR, kXR, kYR, iPanTable, iMode
	aFL = aL1 + aR1
	aFR = aL2 + aR2
	aRL = aL3 + aR3
	aRR = aL4 + aR4

	; Send the audio output
	m_sg_send_s(aFL, aFR, SoutFront)
	m_sg_send_s(aRL, aRR, SoutRear)
endin

; Circular quad panner based on an angel
; p4 = Sinput, p5 = SoutputFront, p6 = SoutputRear, p7 = SdataChannel
instr FxPanCirc ; Circular quad panner
	; Get the channel names
	Sinput = strget(p4)
	SoutFront = strget(p5)
	SoutRear = strget(p6)
	Sdata = strget(p7)

	; Get the audio input
	aInL, aInR m_sg_recv_s Sinput

	; Get the pan parameters
	kAngleL = chnget:k(strcat(Sdata, ".AngleL"))
	kAngleR = chnget:k(strcat(Sdata, ".AngleR"))

	; Calculate the true X and Y coordinates and set the other parameters
	kXL = (sin((kAngleL / 180) * $M_PI) + 1) / 2
	kYL = 1 - ((cos((kAngleL / 180) * $M_PI) + 1) / 2)
	kXR = (sin((kAngleR / 180) * $M_PI) + 1) / 2
	kYR = 1 - ((cos((kAngleR / 180) * $M_PI) + 1) / 2)
	iPanTable = ftgenonce(0, 0, 8193, 9, .25, 1, 0)
	iMode init 1

	; Process the audio
	aL1, aL2, aL3, aL4 pan aInL, kXL, kYL, iPanTable, iMode
	aR1, aR2, aR3, aR4 pan aInR, kXR, kYR, iPanTable, iMode

	; Sum and send the audio output
	aFL = aL1 + aR1
	aFR = aL2 + aR2
	aRL = aL3 + aR3
	aRR = aL4 + aR4
	m_sg_send_s(aFL, aFR, SoutFront)
	m_sg_send_s(aRL, aRR, SoutRear)
endin

;=======================================
; SECTION TRACKS

; Intro crystal harm - the wavetable pad
instr TrackIntroCrystalHarm
	; Get the input
	aInL, aInR m_load_file "IntroCrystalHarm.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 12
	iMakeup init 3
	iAtt init .1
	iRel init .45
	iKnee init 7
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 200
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 350
	iBW2 init .5
	iLevel2 init -6
	iFreq3 init 2000
	iBW3 init 1
	iLevel3 init 6
	iLowCut init 300
	iHighCut init 16000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Quad Pan
	; Slowly circling channels
	iRampUp = chnget:i("Wave.RampUp")
	iPanFreq init 1/16
	kAngleL = oscil:k(360, iPanFreq, iRampUp, .75)
	kAngleR = oscil:k(360, iPanFreq, iRampUp, .25)
	chnset(kAngleL, "CrystalHarm.AngleL")
	chnset(kAngleR, "CrystalHarm.AngleR")
	m_sg_send_s(aLateL, aLateR, "CrystalHarm")
	schedule("FxPanCirc", 0, p3, "CrystalHarm", "CrystalHarmFront", \
		"CrystalHarmRear", "CrystalHarm")
	
	; Get panned signal
	aFrontL, aFrontR m_sg_recv_s "CrystalHarmFront"
	aRearL, aRearR m_sg_recv_s "CrystalHarmRear"

	; Send to reverb
	iRevVol init .1
	iPreDelay init .06
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iRevVol, iPreDelay)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iRevVol, iPreDelay)

	; Output to master
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")

	; Raw output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; Intro bass saw, the pad
instr TrackIntroBassSaw
	aInL, aInR m_load_file "IntroBassSaw.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 20
	iMakeup init -12
	iAtt init .0001
	iRel init .35
	iKnee init 2
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 70
	iBW1 init 1
	iLevel1 init 8
	iFreq2 init 270
	iBW2 init .5
	iLevel2 init -6
	iFreq3 init 1000
	iBW3 init 1
	iLevel3 init 3
	iLowCut init 20
	iHighCut init 2000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Quad pan
	iXL init .25
	iXR init .75
	iY init .5
	chnset(iXL, "IntroBass.XL")
	chnset(iXR, "IntroBass.XR")
	chnset(iY, "IntroBass.YL")
	chnset(iY, "IntroBass.YR")
	m_sg_send_s(aLateL, aLateR, "IntroBass")
	schedule("FxPanCart", 0, p3, "IntroBass", "IntroBassFront", \
		"IntroBassRear", "IntroBass")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "IntroBassFront"
	aRearL, aRearR m_sg_recv_s "IntroBassRear"
	iRevVol init .05
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iRevVol)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")

	; Output raw audio
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; Bomb - the explosive effects sound
instr TrackBomb
	aInL, aInR m_load_file "Bomb.wav", giSkip

	; Volument adjustment
	iVol init .4
	aInL *= iVol
	aInR *= iVol

	; EQ
	iFreq1 init 50
	iBW1 init 1
	iLevel1 init 12
	iFreq2 init 600
	iBW2 init 1
	iLevel2 init -6
	iFreq3 init 4000
	iBW3 init 1
	iLevel3 init -5
	iLowCut init 20
	iHighCut init 4000
	aEQL, aEQR m_sg_eq3_si aInL, aInR, iFreq1, iBW1, iLevel1, iFreq2, iBW2, \
		iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .1 ; two compressors
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Quad Pan
	iXL init .4
	iXR init .6
	iY init 1
	chnset(iXL, "Bomb.XL")
	chnset(iXR, "Bomb.XR")
	chnset(iY, "Bomb.YL")
	chnset(iY, "Bomb.YR")
	m_sg_send_s(aLateL, aLateR, "Bomb")
	schedule("FxPanCart", 0, p3, "Bomb", "BombFront", "BombRear", "Bomb")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "BombFront"
	aRearL, aRearR m_sg_recv_s "BombRear"
	kRevVol = linseg:k(.8, 230, .8, 1, .05)
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", kRevVol)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", kRevVol)
	kSendVol = linseg:k(.8, 230, .8, 1, 1.2)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront", kSendVol)
	m_sg_send_s(aRearL, aRearR, "MasterRear", kSendVol)

	; output raw audio
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; DaFunk - the bass from the funky section
instr TrackDaFunk
	; Get the audio
	aInL, aInR m_load_file "DaFunk.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 12
	iMakeup init -1
	iAtt init .0001
	iRel init .25
	iKnee init 2
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; Sidechaining
	aSide = chnget:a("Side.FunkyKick")
	iSCThresh init -18
	iSCRatio init 12
	iSCMakeup init 1
	iSCAtt init .0001
	iSCRel init .15
	iSCKnee init 0
	aSCL, aSCR m_sg_iron_side_si aCompL, aCompR, aSide, iSCThresh, iSCRatio, \
		iSCMakeup, iSCAtt, iSCRel, iSCKnee
	
	; EQ
	iFreq1 init 60
	iBW1 init 1
	iLevel1 init 8
	iFreq2 init 600
	iBW2 init .5
	iLevel2 init -6
	iFreq3 init 1200
	iBW3 init .5
	iLevel3 init 2
	iLowCut init 30
	iHighCut init 1500
	aEQL, aEQR m_sg_eq3_si aSCL, aSCR, iFreq1, iBW1, iLevel1, iFreq2, iBW2, \
		iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Send to Delay
	m_sg_send_s(aEQL, aEQR, "PPShortIn", .1)

	; Pan the input
	iXL init .25
	iXR init .75
	iY init .1
	chnset(iXL, "DaFunk.XL")
	chnset(iXR, "DaFunk.XR")
	chnset(iY, "DaFunk.YL")
	chnset(iY, "DaFunk.YR")
	m_sg_send_s(aEQL, aEQR, "DaFunkPan")
	schedule("FxPanCart", 0, p3, "DaFunkPan", "DaFunkFront", "DaFunkRear", \
		"DaFunk")
	
	; Send output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "DaFunkFront"
	aRearL, aRearR m_sg_recv_s "DaFunkRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .1
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkyKick the kick from the funky section
instr TrackFunkyKick
	; get the audio intputs
	aInL, aInR m_load_file "FunkyKick.wav", giSkip

	; Compression
	iThresh init -6
	iRatio init 20
	iMakeup init 2
	iAtt init .0001
	iRel init .45
	iKnee init 0
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; Denormalise for sidechaining
	denorm(aCompL, aCompR)
	
	; Sidechain send
	chnset(aCompL, "Side.FunkyKick")

	; EQ
	iFreq1 init 75
	iBW1 init .5
	iLevel1 init 8
	iFreq2 init 400
	iBW2 init 1
	iLevel2 init -8
	iFreq3 init 1200
	iBW3 init .5
	iLevel3 init 3
	iLowCut init 40
	iHighCut init 3000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut

	; Latency adjust
	iLatency init .05 ; one compressor level
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iXL init .45
	iXR init .55
	iY init 0
	chnset(iXL, "FunkyKick.XL")
	chnset(iXR, "FunkyKick.XR")
	chnset(iY, "FunkyKick.YL")
	chnset(iY, "FunkyKick.YL")
	m_sg_send_s(aLateL, aLateR, "FunkyKickPan")
	schedule("FxPanCart", 0, p3, "FunkyKickPan", "FunkyKickFront", \
		"FunkyKickRear", "FunkyKick")
	
	; Send signals to master and reverb
	aFrontL, aFrontR m_sg_recv_s "FunkyKickFront"
	aRearL, aRearR m_sg_recv_s "FunkyKickRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .1
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkySnare - the disco snare from the funky section
instr TrackFunkySnare
	; Get the audio inputs
	aInL, aInR m_load_file "FunkySnare.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 12
	iMakeup init -7
	iAtt init .0001
	iRel init .5
	iKnee init 1
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin

	; EQ
	iFreq1 init 160
	iBW1 init 1
	iLevel1 init 8
	iFreq2 init 2100
	iBW2 init 1
	iLevel2 init 6
	iFreq3 init 2000
	iBW3 init 1
	iLevel3 init 6
	iLowCut init 150
	iHighCut init 20000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency
	
	; Pan
	iXL init .35
	iXR init .65
	iY init 0
	chnset(iXL, "FunkySnare.XL")
	chnset(iXR, "FunkySnare.XR")
	chnset(iY, "FunkySnare.YL")
	chnset(iY, "FunkySnare.YR")
	m_sg_send_s(aLateL, aLateR, "FunkySnarePan")
	schedule("FxPanCart", 0, p3, "FunkySnarePan", "FunkySnareFront", \
		"FunkySnareRear", "FunkySnare")

	; Send the output to the master and reverb
	aFrontL, aFrontR m_sg_recv_s "FunkySnareFront"
	aRearL, aRearR m_sg_recv_s "FunkySnareRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .25
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; The funky tom
instr TrackFunkyTom ; Funky tom
	; Get the audio
	aInL, aInR m_load_file "FunkyTom.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 12
	iMakeup init 0
	iAtt init .0001
	iRel init .2
	iKnee init 0
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 100
	iBW1 init 1
	iLevel1 init -3
	iFreq2 init 400
	iBW2 init 1
	iLevel2 init -3
	iFreq3 init 1500
	iBW3 init 1
	iLevel3 init 3
	iLowCut init 100
	iHighCut init 6000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut

	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iXL init .2
	iXR init .8
	iY init 1
	chnset(iXL, "FunkyTom.XL")
	chnset(iXR, "FunkyTom.XR")
	chnset(iY, "FunkyTom.YL")
	chnset(iY, "FunkyTom.YR")
	m_sg_send_s(aLateL, aLateR, "FunkyTomPan")
	schedule("FxPanCart", 0, p3, "FunkyTomPan", "FunkyTomFront", \
		"FunkyTomRear", "FunkyTom")
	
	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "FunkyTomFront"
	aRearL, aRearR m_sg_recv_s "FunkyTomRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .4
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)

	; Output raw audio
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkyMhat - the acoustic-like hihats from the funky section
instr TrackFunkyMhat
	; Get the audio intputs
	aInL, aInR m_load_file "FunkyMhat.wav", giSkip

	; Phasor
	iPhsCentre init 2000
	iPhsRate init 1/16
	iPhsDepth init .7
	iPhsFb init .9
	iPhsStage init 8
	iPhsMix init .6
	iPhsMode init 1
	iPhsStereo init 1
	aPhsL, aPhsR m_sg_phasey_s aInL, aInR, iPhsCentre, iPhsRate, iPhsDepth, \
		iPhsFb, iPhsStage, iPhsMix, iPhsMode, iPhsStereo

	; Compression
	iThresh init -12
	iRatio init 12
	iMakeup init -1
	iAtt init .0001
	iRel init .1
	iKnee init 2
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aPhsL, aPhsR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 200
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 1000
	iBW2 init 2
	iLevel2 init 3
	iFreq3 init 6000
	iBW3 init 1
	iLevel3 init 3
	iLowCut init 300
	iHighCut init 12000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iTri = chnget:i("Wave.Triangle")
	iPanFreq init 1/8
	kXL = oscil:k(.3, iPanFreq, iTri)
	kXR = 1 - oscil:k(.3, iPanFreq, iTri, .5)
	iY init .2
	chnset(kXL, "FunkyMhat.XL")
	chnset(kXR, "FunkyMhat.XR")
	chnset(iY, "FunkyMhat.YL")
	chnset(iY, "FunkyMhat.YR")
	m_sg_send_s(aLateL, aLateR, "FunkyMhatPan")
	schedule("FxPanCart", 0, p3, "FunkyMhatPan", "FunkyMhatFront", \
		"FunkyMhatRear", "FunkyMhat")
	
	; Send to the master, reverb and delay
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .12)
	aFrontL, aFrontR m_sg_recv_s "FunkyMhatFront"
	aRearL, aRearR m_sg_recv_s "FunkyMhatRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .3
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkyHihat - the 808ish hihats from the funky section
instr TrackFunkyHihat
	; Get the audio input
	aInL, aInR m_load_file "FunkyHihat.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 6
	iMakeup init -11
	iAtt init .0001
	iRel init .2
	iKnee init 4
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 200
	iBW1 init 1
	iLevel1 init -3
	iFreq2 init 1200
	iBW2 init .7
	iLevel2 init 3
	iFreq3 init 3000
	iBW3 init 1
	iLevel3 init 6
	iLowCut init 1200
	iHighCut init 6000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut

	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iTri init chnget:i("Wave.Triangle")
	iPanFreq init 1/8
	kXL = oscil:k(.3, iPanFreq, iTri, .5)
	kXR = 1 - oscil:k(.3, iPanFreq, iTri, 0)
	iY init .8
	chnset(kXL, "FunkyHihat.XL")
	chnset(kXR, "FunkyHihat.XR")
	chnset(iY, "FunkyHihat.YL")
	chnset(iY, "FunkyHihat.Yr")
	m_sg_send_s(aLateL, aLateR, "FunkyHihatPan")
	schedule("FxPanCart", 0, p3, "FunkyHihatPan", "FunkyHihatFront", \
		"FunkyHihatRear", "FunkyHihat")
	
	; Send the output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "FunkyHihatFront"
	aRearL, aRearR m_sg_recv_s "FunkyHihatRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .3
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)
	m_sg_send_s(aLateL, aLateR, "MasterFront")

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkyClap - the MFB-like clap from the funky section
instr TrackFunkyClap
	; Get the audio inputs
	aInL, aInR m_load_file "FunkyClap.wav", giSkip

	; Distort
	iDist init .2
	iCross init 200
	iDistLowCut init 100
	aDistL, aDistR m_sg_hardy_s aInL, aInR, iDist, iCross, iDistLowCut

	; Compression
	iThresh init -18
	iRatio init 12
	iMakeup init -9
	iAtt init .002
	iRel init .5
	iKnee init 2
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aDistL, aDistR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 150
	iBW1 init 1
	iLevel1 init -4
	iFreq2 init 1000
	iBW2 init .5
	iLevel2 init 4
	iFreq3 init 1200
	iBW3 init 1
	iLevel3 init 4
	iLowCut init 600
	iHighCut init 12000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iXL init .1
	iXR init .9
	iY init 0
	chnset(iXL, "FunkyClap.XL")
	chnset(iXR, "FunkyClap.XR")
	chnset(iY, "FunkyClap.YL")
	chnset(iY, "FunkyClap.YR")
	m_sg_send_s(aLateL, aLateR, "FunkyClapPan")
	schedule("FxPanCart", 0, p3, "FunkyClapPan", "FunkyClapFront", \
		"FunkyClapRear", "FunkyClap")
	
	; OUtput to master and reverb
	aFrontL, aFrontR m_sg_recv_s "FunkyClapFront"
	aRearL, aRearR m_sg_recv_s "FunkyClapRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .8
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)
	m_sg_send_s(aLateL, aLateR, "MasterFront")

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkyCrash - the 808ish crash from the funky section
instr TrackFunkyCrash
	; Get the audio inputs
	aInL, aInR m_load_file "FunkyCrash.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 8
	iMakeup init -7
	iAtt init .0001
	iRel init .1
	iKnee init 4
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 200
	iBW1 init 1
	iLevel1 init -3
	iFreq2 init 700
	iBW2 init .2
	iLevel2 init 4
	iFreq3 init 3000
	iBW3 init 1
	iLevel3 init 2
	iLowCut init 200
	iHighCut init 12000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iRampUp init chnget:i("Wave.RampUp")
	iPanFreq init 1/4
	kAngleL = oscil:k(360, iPanFreq, iRampUp, .375)
	kAngleR = oscil:k(360, iPanFreq, iRampUp, .875)
	chnset(kAngleL, "FunkyCrash.AngleL")
	chnset(kAngleR, "FunkyCrash.AngleR")
	m_sg_send_s(aLateL, aLateR, "FunkyCrashPan")
	schedule("FxPanCirc", 0, p3, "FunkyCrashPan", "FunkyCrashFront", \
		"FunkyCrashRear", "FunkyCrash")

	; Output to master, reverb and delay
	aFrontL, aFrontR m_sg_recv_s "FunkyCrashFront"
	aRearL, aRearR m_sg_recv_s "FunkyCrashRear"
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .15)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .6
	iRevDel init .06
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)
	m_sg_send_s(aLateL, aLateR, "MasterFront")

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkyQuarter - the 5th rhythm saw from the funky section
instr TrackFunkyQuarter
	; Get the audio intputs
	aInL, aInR m_load_file "FunkyQuarter.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 6
	iMakeup init -16
	iAtt init .001
	iRel init .1
	iKnee init 4
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 100
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 700
	iBW2 init .4
	iLevel2 init -5
	iFreq3 init 900
	iBW3 init 1
	iLevel3 init 3
	iLowCut init 400
	iHighCut init 12000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \	
	iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iXL init .3
	iXR init .7
	iY init .7
	chnset(iXL, "FunkyQuarter.XL")
	chnset(iXR, "FunkyQuarter.XR")
	chnset(iY, "FunkyQuarter.YL")
	chnset(iY, "FunkyQuarter.YR")
	m_sg_send_s(aLateL, aLateR, "FunkyQuarterPan")
	schedule("FxPanCart", 0, p3, "FunkyQuarterPan", "FunkyQuarterFront", \
		"FunkyQuarterRear", "FunkyQuarter")

	; Output to master, delay and reverb
	aFrontL, aFrontR m_sg_recv_s "FunkyQuarterFront"
	aRearL, aRearR m_sg_recv_s "FunkyQuarterRear"
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .2)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .1
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)
	m_sg_send_s(aLateL, aLateR, "MasterFront")

	; Raw audio output
	if (giRaw == 1 ) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkyGuitar - the wah guitar sound from the funky section
instr TrackFunkyGuitar
	; Get the audio inputs
	aInL, aInR m_load_file "FunkyGuitar.wav", giSkip

	; Distortion
	iDist init .1
	iCross init 200
	iDistLowCut init 100
	aDistL, aDistR m_sg_hardy_s aInL, aInR, iDist, iCross, iDistLowCut

	; Compression
	iThresh init -12
	iRatio init 6
	iMakeup init -8
	iAtt init .01
	iRel init .35
	iKnee init 3
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aDistL, aDistR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 200
	iBW1 init 1
	iLevel1 init -3
	iFreq2 init 450
	iBW2 init .3
	iLevel2 init -6
	iFreq3 init 1000
	iBW3 init 1
	iLevel3 init 4
	iLowCut init 400
	iHighCut init 8000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iTri init chnget:i("Wave.Triangle")
	iPanFreq init 1/8
	kXL = oscil:k(.5, iPanFreq, iTri)
	kXR = kXL + .5
	kY = .7 + oscil:k(.3, iPanFreq*2, iTri, .25)
	chnset(kXL, "FunkyGuitar.XL")
	chnset(kXR, "FunkyGuitar.XR")
	chnset(kY, "FunkyGuitar.YL")
	chnset(kY, "FunkyGuitar.YR")
	m_sg_send_s(aLateL, aLateR, "FunkyGuitarPan")
	schedule("FxPanCart", 0, p3, "FunkyGuitarPan", "FunkyGuitarFront", \
		"FunkyGuitarRear", "FunkyGuitar")

	; Output to master, delay and reverb
	aFrontL, aFrontR m_sg_recv_s "FunkyGuitarFront"
	aRearL, aRearR m_sg_recv_s "FunkyGuitarRear"
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .08)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .4
	iRevDel init .04
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)
	m_sg_send_s(aLateL, aLateR, "MasterFront")

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkyPumper - the sidechain compression sound from the funky seciton
instr TrackFunkyPumper
	; Get the audio inputs
	aInL, aInR m_load_file "FunkyPumper.wav", giSkip + .125

	; Risset phaser
	iLevel init 4
	iRate init .125
	iOctave init 5
	iCentre init 880
	iQ init 80
	iDirection init 1
	iWindow = ftgenonce(0, 0, 16384, 20, 6, 1, 1)
	iRise = ftgenonce(0, 0, 16384, -5, 1, 16384, 1024)
	aPhaseL = m_risset_filter(aInL, iLevel, iRate, iOctave, iCentre, iQ, \
		iDirection, iWindow, iRise)
	aPhaseR = m_risset_filter(aInR, iLevel, iRate, iOctave, iCentre, iQ, \
		iDirection, iWindow, iRise)
	iPhaseMix init .5
	aPhaseMixL = ntrpol:a(aInL, aPhaseL, iPhaseMix)
	aPhaseMixR = ntrpol:a(aInR, aPhaseR, iPhaseMix)

	; Compression
	iThresh init -12
	iRatio init 8
	iMakeup init 4
	iAtt init .1
	iRel init .35
	iKnee init 5
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aPhaseMixL, aPhaseMixR, iThresh, iRatio, \
		iMakeup, iAtt, iRel, iKnee, iJoin
	
	; Sidechaining
	aSide = chnget:a("Side.FunkyKick")
	iSCThresh init -24
	iSCRatio init 16
	iSCMakeup init 4
	iSCAtt init .001
	iSCRel init .13
	iSCKnee init 0
	aSCL, aSCR m_sg_iron_side_si aCompL, aCompR, aSide, iSCThresh, iSCRatio, \
		iSCMakeup, iSCAtt, iSCRel, iSCKnee
	
	; EQ
	iFreq1 init 150
	iBW1 init 1
	iLevel1 init -4
	iFreq2 init 500
	iBW2 init .8
	iLevel2 init -3
	iFreq3 init 1000
	iBW3 init 1
	iLevel3 init 3
	iLowCut init 200
	iHighCut init 20000
	aEQL, aEQR m_sg_eq3_si aSCL, aSCR, iFreq1, iBW1, iLevel1, iFreq2, iBW2, \
		iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Pan
	iRampUp init chnget:i("Wave.RampUp")
	iPanFreq init 1/8
	kAngleL = oscil:k(360, iPanFreq, iRampUp)
	kAngleR = oscil:k(360, iPanFreq, iRampUp, 1/6)
	chnset(kAngleL, "FunkyPumper.AngleL")
	chnset(kAngleR, "FunkyPumper.AngleR")
	m_sg_send_s(aEQL, aEQR, "FunkyPumperPan")
	schedule("FxPanCirc", 0, p3, "FunkyPumperPan", "FunkyPumperFront", \
		"FunkyPumperRear", "FunkyPumper")
	
	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "FunkyPumperFront"
	aRearL, aRearR m_sg_recv_s "FunkyPumperRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .3
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkyPiano - the piano-like sound from the funky section
instr TrackFunkyPiano
	; Get the audio inputs
	aInL, aInR m_load_file "FunkyPiano.wav", giSkip

	; Chorus
	iChorAmt init .25
	iChorMix init .4
	aChorL, aChorR m_sg_flighty_s2s aInL, aInR, iChorAmt, iChorMix

	; Compression
	iThresh init -12
	iRatio init 8
	iMakeup init 0
	iAtt init .0001
	iRel init .35
	iKnee init 5
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aChorL, aChorR, iThresh, iRatio, iMakeup, \
		iAtt, iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 200
	iBW1 init 1
	iLevel1 init -3
	iFreq2 init 1200
	iBW2 init .8
	iLevel2 init -3
	iFreq3 init 3000
	iBW3 init 1
	iLevel3 init 4
	iLowCut init 300
	iHighCut init 20000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iXL init 0
	iXR init 1
	iY init .65
	chnset(iXL, "FunkyPiano.XL")
	chnset(iXR, "FunkyPiano.XR")
	chnset(iY, "FunkyPiano.YL")
	chnset(iY, "FunkyPiano.YR")
	m_sg_send_s(aLateL, aLateR, "FunkyPianoPan")
	schedule("FxPanCart", 0, p3, "FunkyPianoPan", "FunkyPianoFront", \
		"FunkyPianoRear", "FunkyPiano")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "FunkyPianoFront"
	aRearL, aRearR m_sg_recv_s "FunkyPianoRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iLongVol init .03
	iRevVol init .7
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iLongVol)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iLongVol)
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)
	m_sg_send_s(aLateL, aLateR, "MasterFront")

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; NoiseSweeper - The downwards white noise sweep
instr TrackNoiseSweeper
	; Get the audio inputs
	aInL, aInR m_load_file "NoiseSweeper.wav", giSkip

	; Volume
	iVol init .25

	; Chorus
	iChorAmt init .7
	iChorMix init .5
	aChorL, aChorR m_sg_flighty_s2s (aInL * iVol), (aInR * iVol), iChorAmt, \
		iChorMix

	; Latency adjustment
	iLatency init .1 ; two compressors
	aLateL, aLateR m_aid_late_s aChorL, aChorR, iLatency

	; Quad pan
	iWidthFreq init 1/4
	kXL = oscil:k(.1, iWidthFreq, -1) + .2
	kXR = 1 - oscil:k(.2, iWidthFreq, -1, .5)
	kY = oscil:k(.5, 1/8, -1) + .5
	chnset(kXL, "NoiseSweeper.XL")
	chnset(kXR, "NoiseSweeper.XR")
	chnset(kY, "NoiseSweeper.YL")
	chnset(kY, "NoiseSweeper.YR")
	m_sg_send_s(aLateL, aLateR, "NoiseSweeper")
	schedule("FxPanCart", 0, p3, "NoiseSweeper", "NoiseSweeperFront", \
		"NoiseSweeperRear", "NoiseSweeper")

	; Output to master
	aFrontL, aFrontR m_sg_recv_s "NoiseSweeperFront"
	aRearL, aRearR m_sg_recv_s "NoiseSweeperRear"
	iRevVol init .6
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iRevVol)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; Strings
instr TrackStrings ; The high strings
	; Get the audio
	aInL, aInR m_load_file "Strings.wav", giSkip

	; Flutterbug chorus
	iFlutterFreq init .25
	iFlutterFb init .4
	iFlutterDepth init .5
	iFlutterMix init .7
	aFlutterL, aFlutterR m_sg_flutterbug_s2s aInL, aInR, iFlutterFreq, \
		iFlutterFb, iFlutterDepth, iFlutterMix
	
	; Compression
	iThresh init -12
	iRatio init 8
	iMakeup init 2
	iAtt init .1
	iRel init .3
	iKnee init 7
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aFlutterL, aFlutterR, iThresh, iRatio, \
		iMakeup, iAtt, iRel, iKnee, iJoin
	
	; Sidechaining
	aSide = chnget:a("Side.FunkyKick")
	iSCThresh init -18
	iSCRatio init 12
	iSCMakeup init 1
	iSCAtt init .0001
	iSCRel init .15
	iSCKnee init 2
	aSCL, aSCR m_sg_iron_side_si aCompL, aCompR, aSide, iSCThresh, iSCRatio, \
		iSCMakeup, iSCAtt, iSCRel, iSCKnee
	
	; Latency adjustment
	iLatency init 0
	aLateL, aLateR m_aid_late_s aSCL, aSCR, iLatency

	; Pan
	iXL init 0
	iXR init 1
	iY init .2
	chnset(iXL, "Strings.XL")
	chnset(iXR, "Strings.XR")
	chnset(iY, "Strings.YL")
	chnset(iY, "Strings.YR")
	m_sg_send_s(aLateL, aLateR, "StringsPan")
	schedule("FxPanCart", 0, p3, "StringsPan", "StringsFront", "StringsRear", \
		"Strings")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "StringsFront"
	aRearL, aRearR m_sg_recv_s "StringsRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iLongVol init .08
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iLongVol)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iLongVol)
	iRevVol init .4
	iRevDel init .04
	m_sg_send_s(aFrontL, aFrontR, "SrhotRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)

	; Output raw audio
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; FunkyLead - The sine-lead from the funky section
instr TrackFunkyLead
	; Get the audio inputs
	aInL, aInR m_load_file "FunkyLead.wav", giSkip

	; Distort
	iDist init .02
	iCross init 200
	iLowCut init 200
	aDistL, aDistR m_sg_hardy_s aInL, aInR, iDist, iCross, iLowCut

	; Compression
	iThresh init -12
	iRatio init 20
	iMakeup init -9
	iAtt init .0001
	iRel init .35
	iKnee init 5
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aDistL, aDistR, iThresh, iRatio, iMakeup, \
		iAtt, iRel, iKnee, iJoin
	
	; Latecny adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aCompL, aCompR, iLatency

	; Pan
	iTri init chnget:i("Wave.Triangle")
	iPanFreq init 1/8
	kXL = .4 + oscil:k(.1, iPanFreq, iTri)
	kXR = kXL + .2
	iY init .4
	chnset(kXL, "FunkyLead.XL")
	chnset(kXR, "FunkyLead.XR")
	chnset(iY, "FunkyLead.YL")
	chnset(iY, "FunkyLead.YR")
	m_sg_send_s(aLateL, aLateR, "FunkyLeadPan")
	schedule("FxPanCart", 0, p3, "FunkyLeadPan", "FunkyLeadFront", \
		"FunkyLeadRear", "FunkyLead")

	; Output to master, reverb and delay
	aFrontL, aFrontR m_sg_recv_s "FunkyLeadFront"
	aRearL, aRearR m_sg_recv_s "FunkyLeadRear"
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .2)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iLongVol init .05
	iLongDel init .06
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iLongVol, iLongDel)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iLongVol, iLongDel)
	m_sg_send_s(aLateL, aLateR, "MasterFront")
	iRevVol init .8
	iRevDel init .1
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; CrystalBell - the Harm1 crystal bell sound
instr TrackCrystalBell
	; Get the audio inputs
	aInL, aInR m_load_file "CrystalBell.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 6
	iMakeup init -2
	iAtt init .0001
	iRel init .35
	iKnee init 5
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, \
		iAtt, iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 150
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 800
	iBW2 init 1
	iLevel2 init -3
	iFreq3 init 4000
	iBW3 init 1
	iLevel3 init 4
	iLowCut init 500
	iHighCut init 20000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iAngleL init 45
	iAngleR init 65
	chnset(iAngleL, "CrystalBelle.AngleL")
	chnset(iAngleR, "CrystalBelle.AngleR")
	m_sg_send_s(aLateL, aLateR, "CrystalBellePan")
	schedule("FxPanCirc", 0, p3, "CrystalBellePan", "CrystalBelleFront", \
		"CrystalBelleRear", "CrystalBelle")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "CrystalBelleFront"
	aRearL, aRearR m_sg_recv_s "CrystalBelleRear"
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .1)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .2
	iRevDel init .06
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iRevVol, iRevDel)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; SawPick - the saw-like pluc sound
instr TrackSawPick
	; Get the audio input
	aInL, aInR m_load_file "SawPick.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 6
	iMakeup init 4
	iAtt init .0001
	iRel init .35
	iKnee init 5
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, \
		iAtt, iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 150
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 800
	iBW2 init 1
	iLevel2 init -3
	iFreq3 init 4000
	iBW3 init 1
	iLevel3 init 4
	iLowCut init 500
	iHighCut init 20000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency


	; Pan
	iAngleL init 135
	iAngleR init 155
	chnset(iAngleL, "SawPick.AngleL")
	chnset(iAngleR, "SawPick.AngleR")
	m_sg_send_s(aLateL, aLateR, "SawPickPan")
	schedule("FxPanCirc", 0, p3, "SawPickPan", "SawPickFront", \
		"SawPickRear", "SawPick")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "SawPickFront"
	aRearL, aRearR m_sg_recv_s "SawPickRear"
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .1)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .2
	iRevDel init .06
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iRevVol, iRevDel)
	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; SineBell - a simple bell tone based on two sines
instr TrackSineBell
	; Get the audio input
	aInL, aInR m_load_file "SineBell.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 6
	iMakeup init -3
	iAtt init .0001
	iRel init .35
	iKnee init 5
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, \
		iAtt, iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 150
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 800
	iBW2 init 1
	iLevel2 init -3
	iFreq3 init 4000
	iBW3 init 1
	iLevel3 init 4
	iLowCut init 500
	iHighCut init 20000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iAngleL init 225
	iAngleR init 245
	chnset(iAngleL, "SineBell.AngleL")
	chnset(iAngleR, "SineBell.AngleR")
	m_sg_send_s(aLateL, aLateR, "SineBellPan")
	schedule("FxPanCirc", 0, p3, "SineBellPan", "SineBellFront", \
		"SineBellRear", "SineBell")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "SineBellFront"
	aRearL, aRearR m_sg_recv_s "SineBellRear"
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .1)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .2
	iRevDel init .06
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iRevVol, iRevDel)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; The piano-table based bell
instr TrackPianoBell ; The AKWF piano bell
	; Get the audio
	aInL, aInR m_load_file "PianoBell.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 6
	iMakeup init -5
	iAtt init .0001
	iRel init .35
	iKnee init 5
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, \
		iAtt, iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 150
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 800
	iBW2 init 1
	iLevel2 init -3
	iFreq3 init 4000
	iBW3 init 1
	iLevel3 init 4
	iLowCut init 500
	iHighCut init 20000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency


	; Pan
	iAngleL init 315
	iAngleR init 335
	chnset(iAngleL, "PianoBell.AngleL")
	chnset(iAngleR, "PianoBell.AngleR")
	m_sg_send_s(aLateL, aLateR, "PianoBellPan")
	schedule("FxPanCirc", 0, p3, "PianoBellPan", "PianoBellFront", \
		"PianoBellRear", "PianoBell")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "PianoBellFront"
	aRearL, aRearR m_sg_recv_s "PianoBellRear"
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .1)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .2
	iRevDel init .06
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iRevVol, iRevDel)
	; Output raw audcio
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; SineArp - simple sine pluck
instr TrackSineArp ; Simple sine pluck
	aInL, aInR m_load_file "SineArp.wav", giSkip

	; Chorus
	iChorAmt init .25
	iChorMix init .3
	aChorL, aChorR m_sg_flighty_s2s aInL, aInR, iChorAmt, iChorMix

	; Amplify
	iVol init 1.8
	aChorL *= iVol
	aChorR *= iVol

	; Latency adjustment
	iLatency init .1 ; two compressors
	aLateL, aLateR m_aid_late_s aChorL, aChorR, iLatency

	; Pan
	iRampDown init chnget:i("Wave.RampDown")
	iPanFreq init 1/8
	kAngleL = oscil:k(360, iPanFreq, iRampDown, .25)
	kAngleR = oscil:k(360, iPanFreq, iRampDown, .75)
	chnset(kAngleL, "SineArp.AngleL")
	chnset(kAngleR, "SineArp.AngleR")
	m_sg_send_s(aLateL, aLateR, "SineArpPan")
	schedule("FxPanCirc", 0, p3, "SineArpPan", "MasterFront", "MasterRear", \
		"SineArp")

	; Output to delay
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .18)

	; Output raw audio
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; Reesee - A reese bass
instr TrackReesee
	; Get the audio input
	aInL, aInR m_load_file "Reesee.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 12
	iMakeup init 0
	iAtt init .01
	iRel init .35
	iKnee init 3
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 65
	iBW1 init 1
	iLevel1 init 6
	iFreq2 init 400
	iBW2 init .5
	iLevel2 init -6
	iFreq3 init 900
	iBW3 init 1
	iLevel3 init -3
	iLowCut init 20
	iHighCut init 5000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iXL init .25
	iXR init .75
	iYL init .75
	iYR init .25
	chnset(iXL, "Reesee.XL")
	chnset(iXR, "Reesee.XR")
	chnset(iYL, "Reesee.YL")
	chnset(iYR, "Reesee.YR")
	m_sg_send_s(aLateL, aLateR, "ReeseePan")
	schedule("FxPanCart", 0, p3, "ReeseePan", "MasterFront", "MasterRear", \
		"Reesee")

	; Output to master
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .5)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; ArpKick - 808ish kick from the arp section
instr TrackArpKick
	; Get the audio input
	aInL, aInR m_load_file "ArpKick.wav", giSkip

	; Compression
	iThresh init -16
	iRatio init 16
	iMakeup init -1
	iAtt init .0001
	iRel init .1
	iKnee init 2
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 50
	iBW1 init 1
	iLevel1 init 4
	iFreq2 init 250
	iBW2 init .5
	iLevel2 init -6
	iFreq3 init 1000
	iBW3 init 1
	iLevel3 init 3
	iLowCut init 20
	iHighCut init 1200
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \	
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut

	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iRampDown init chnget:i("Wave.RampDown")
	iPanFreq init 1/16
	kAngleL = oscil:k(360, iPanFreq, iRampDown, 0)
	kAngleR = oscil:k(360, iPanFreq, iRampDown, .9)
	chnset(kAngleL, "ArpKick.AngleL")
	chnset(kAngleR, "ArpKick.AngleR")
	m_sg_send_s(aLateL, aLateR, "ArpKickPan")
	schedule("FxPanCirc", 0, p3, "ArpKickPan", "ArpKickFront", "ArpKickRear", \
		"ArpKick")

	; Output to Master
	aFrontL, aFrontR m_sg_recv_s "ArpKickFront"
	aRearL, aRearR m_sg_recv_s "ArpKickRear"
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .1)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .5
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; The dubstep kick
instr TrackDubKick ; The dubstep kick
	; Get the audio input
	aInL, aInR m_load_file "DubKick.wav", giSkip

	; Compression
	iThresh init -18
	iRatio init 20
	iMakeup init 3
	iAtt init .0001
	iRel init .05
	iKnee init 0
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 65
	iBW1 init 1
	iLevel1 init 12
	iFreq2 init 500
	iBW2 init 1
	iLevel2 init -6
	iFreq3 init 1000
	iBW3 init 1
	iLevel3 init 4
	iLowCut init 20
	iHighCut init 12000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Denormalise for sidechaining
	denorm(aEQL, aEQR)
	
	; Send a sidechain signal
	chnset(aEQL, "Side.DubKick")
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iXL init .4
	iXR init .6
	iY init .6
	chnset(iXL, "DubKick.XL")
	chnset(iXR, "DubKick.XR")
	chnset(iY, "DubKick.YL")
	chnset(iY, "DubKick.YR")
	m_sg_send_s(aLateL, aLateR, "DubKickPan")
	schedule("FxPanCart", 0, p3, "DubKickPan", "DubKickFront", "DubKickRear", \
		"DubKick")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "DubKickFront"
	aRearL, aRearR m_sg_recv_s "DubKickRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .2
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)

	; Output raw audio
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; The substep snare
instr TrackDubSnare ; The dubstep snare
	; Get the audio input
	aInL, aInR m_load_file "DubSnare.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 20
	iMakeup init -7
	iAtt init .0001
	iRel init .1
	iKnee init 1
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 220
	iBW1 init .5
	iLevel1 init 8
	iFreq2 init 1800
	iBW2 init .5
	iLevel2 init 6
	iFreq3 init 3500
	iBW3 init 1
	iLevel3 init 5
	iLowCut init 150
	iHighCut init 20000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Denormalise for sidechaining
	denorm(aEQL, aEQR)
	
	; Send a sidechain signal
	chnset(aEQL, "Side.DubSnare")
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iXL init .3
	iXR init .7
	iY init .2
	chnset(iXL, "DubSnare.XL")
	chnset(iXR, "DubSnare.XR")
	chnset(iY, "DubSnare.YL")
	chnset(iY, "DubSnare.YR")
	m_sg_send_s(aLateL, aLateR, "DubSnarePan")
	schedule("FxPanCart", 0, p3, "DubSnarePan", "DubSnareFront", \
		"DubSnareRear", "DubSnare")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "DubSnareFront"
	aRearL, aRearR m_sg_recv_s "DubSnareRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .3
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)

	; Output raw audio
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; The dubstep clap to double the snare
instr TrackDubClap ; dubstep clap for snare doubling
	; Get the audio input
	aInL, aInR m_load_file "DubClap.wav", giSkip

	; Fake stereo
	aFakeL, aFakeR hilbert aInL

	; Compression
	iThresh init -18
	iRatio init 20
	iMakeup init -6
	iAtt init .1
	iRel init .02
	iKnee init 3
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aFakeL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	; EQ
	iFreq1 init 200
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 1300
	iBW2 init .8
	iLevel2 init 6
	iFreq3 init 2000
	iBW3 init 1
	iLevel3 init 12
	iLowCut init 800
	iHighCut init 5000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Sidechain compression
	aSide = chnget:a("Side.DubSnare")
	iSCThresh init -18
	iSCRatio init 20
	iSCMakeup init -1
	iSCAtt init .0001
	iSCRel init .12
	iSCKnee init 2
	aSCL, aSCR m_sg_iron_side_si aEQL, aEQR, aSide, iSCThresh, iSCRatio, \
		iSCMakeup, iSCAtt, iSCRel, iSCKnee
	
	; Pan
	iXL init .2
	iXR init .8
	iY init .8
	chnset(iXL, "DubClap.XL")
	chnset(iXR, "DubClap.XR")
	chnset(iY, "DubClap.YL")
	chnset(iY, "DubClap.YR")
	m_sg_send_s(aSCL, aSCR, "DubClapPan")
	schedule("FxPanCart", 0, p3, "DubClapPan", "DubClapFront", "DubClapRear", \
		"DubClap")
	
	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "DubClapFront"
	aRearL, aRearR m_sg_recv_s "DubClapRear"
	iMasterVol init .5
	m_sg_send_s(aFrontL, aFrontR, "MasterFront", iMasterVol)
	m_sg_send_s(aRearL, aRearR, "MasterRear", iMasterVol)
	iRevVol init 1
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)
	m_sg_send_s(aSCL, aSCR, "MasterFront")

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; The dubstep metallic hats
instr TrackDubMhat ; dubstep metallic hats
	; Get the input
	aInL, aInR m_load_file "DubMhat.wav", giSkip

	; Distortion
	iDistAmt init .4
	iDistCross init 200
	iDistLowCut init 500
	aDistL, aDistR m_sg_hardy_s aInL, aInR, iDistAmt, iDistCross, iDistLowCut

	; Compression
	iThresh init -12
	iRatio init 12
	iMakeup init -5
	iAtt init .0001
	iRel init .2
	iKnee init 2
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aDistL, aDistR, iThresh, iRatio, iMakeup, \
		iAtt, iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 300
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 900
	iBW2 init .5
	iLevel2 init -6
	iFreq3 init 3000
	iBW3 init 1
	iLevel3 init 2
	iLowCut init 700
	iHighCut init 16000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	iTri init chnget:i("Wave.Triangle")
	iPanFreq init 1/8
	kAngleL = oscil(90, iPanFreq, iTri, 5/6)
	kAngleR = oscil:k(90, iPanFreq, iTri, 11/12)
	chnset(kAngleL, "DubMhat.AngleL")
	chnset(kAngleR, "DubMhat.AngleR")
	m_sg_send_s(aLateL, aLateR, "DubMhatPan")
	schedule("FxPanCirc", 0, p3, "DubMhatPan", "DubMhatFront", "DubMhatRear", \
		"DubMhat")

	; Output to master, delay and reverb
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .03)
	aFrontL, aFrontR m_sg_recv_s "DubMhatFront"
	aRearL, aRearR m_sg_recv_s "DubMhatRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .15
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol)

	; Output raw audio
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; The dubstep bass tracks
instr TrackDbass1 ; 1/8th wobble bass
	; Get the audio input
	aInL, aInR m_load_file "Dbass1.wav", giSkip

	; Compression
	iThresh init -16
	iRatio init 20
	iMakeup init 4
	iAtt init .0001
	iRel init .2
	iKnee init 1
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 75
	iBW1 init 1
	iLevel1 init 8
	iFreq2 init 400
	iBW2 init 1.5
	iLevel2 init -8
	iFreq3 init 1200
	iBW3 init 1
	iLevel3 init 10
	iLowCut init 30
	iHighCut init 16000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut

	; Sidechain compression
	aSide = chnget:a("Side.DubKick")
	iSCThresh init -12
	iSCRatio init 8
	iSCMakeup init -1
	iSCAtt init .0001
	iSCRel init .15
	iSCKnee init 3
	aSCL, aSCR m_sg_iron_side_si aEQL, aEQR, aSide, iSCThresh, iSCRatio, \
		iSCMakeup, iSCAtt, iSCRel, iSCKnee
	
	; Pan
	iTri init chnget:i("Wave.Triangle")
	iXL init .1
	iXR init .9
	kY = .25 + oscil:k(.5, 1/4, iTri)
	chnset(iXL, "Dbass1.XL")
	chnset(iXR, "Dbass1.XR")
	chnset(kY, "Dbass1.YL")
	chnset(kY, "Dbass1.YR")
	m_sg_send_s(aSCL, aSCR, "Dbass1Pan")
	schedule("FxPanCart", 0, p3, "Dbass1Pan", "Dbass1Front", "Dbass1Rear", \
		"Dbass1")
	
	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "Dbass1Front"
	aRearL, aRearR m_sg_recv_s "Dbass1Rear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .4
	iRevDel init .04
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)
	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

instr TrackDbass2 ; plucky talking bass
	; Get the audio input
	aInL, aInR m_load_file "Dbass2.wav", giSkip

	; Compression
	iThresh init -16
	iRatio init 20
	iMakeup init 4
	iAtt init .0001
	iRel init .2
	iKnee init 1
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 75
	iBW1 init 1
	iLevel1 init 8
	iFreq2 init 400
	iBW2 init 1.5
	iLevel2 init -8
	iFreq3 init 1200
	iBW3 init 1
	iLevel3 init 10
	iLowCut init 30
	iHighCut init 16000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut

	; Sidechain compression
	aSide = chnget:a("Side.DubKick")
	iSCThresh init -12
	iSCRatio init 8
	iSCMakeup init -6
	iSCAtt init .0001
	iSCRel init .15
	iSCKnee init 3
	aSCL, aSCR m_sg_iron_side_si aEQL, aEQR, aSide, iSCThresh, iSCRatio, \
		iSCMakeup, iSCAtt, iSCRel, iSCKnee
	
	; Pan
	kXL = .1 + port(randi:k(.6, 1, .11), .05)
	kXR = kXL + .2
	kYL = .1 + port(randi:k(.6, 1, .13), .05)
	kYR = kYL + .2
	chnset(kXL, "Dbass2.XL")
	chnset(kXR, "Dbass2.XR")
	chnset(kYL, "Dbass2.YL")
	chnset(kYR, "Dbass2.YR")
	m_sg_send_s(aSCL, aSCR, "Dbass2Pan")
	schedule("FxPanCart", 0, p3, "Dbass2Pan", "Dbass2Front", "Dbass2Rear", \
		"Dbass2")
	
	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "Dbass2Front"
	aRearL, aRearR m_sg_recv_s "Dbass2Rear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .5
	iRevDel init .04
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)
	m_sg_send_s(aSCL, aSCR, "MasterFront")

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

instr TrackDbass3 ; bent talking bass
	; Get the audio intputs
	aInL, aInR m_load_file "Dbass3.wav", giSkip

	; Compression
	iThresh init -16
	iRatio init 20
	iMakeup init 4
	iAtt init .0001
	iRel init .2
	iKnee init 1
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 75
	iBW1 init 1
	iLevel1 init 8
	iFreq2 init 400
	iBW2 init 1.5
	iLevel2 init -8
	iFreq3 init 1200
	iBW3 init 1
	iLevel3 init 10
	iLowCut init 30
	iHighCut init 16000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut

	; Sidechain compression
	aSide = chnget:a("Side.DubKick")
	iSCThresh init -12
	iSCRatio init 8
	iSCMakeup init -3
	iSCAtt init .0001
	iSCRel init .15
	iSCKnee init 3
	aSCL, aSCR m_sg_iron_side_si aEQL, aEQR, aSide, iSCThresh, iSCRatio, \
		iSCMakeup, iSCAtt, iSCRel, iSCKnee
	
	; Pan
	iXL init 0
	iXR init 1
	iY init .95
	chnset(iXL, "Dbass3.XL")
	chnset(iXR, "Dbass3.XR")
	chnset(iY, "Dbass3.YL")
	chnset(iY, "Dbass3.YR")
	m_sg_send_s(aSCL, aSCR, "Dbass3Pan")
	schedule("FxPanCart", 0, p3, "Dbass3Pan", "Dbass3Front", "Dbass3Rear", \
		"Dbass3")
	
	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "Dbass3Front"
	aRearL, aRearR m_sg_recv_s "Dbass3Rear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .3
	iRevDel init .03
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

instr TrackDbass4 ; octave glide bass
	; Get the audio intput
	aInL, aInR m_load_file "Dbass4.wav", giSkip

	; Compression
	iThresh init -16
	iRatio init 20
	iMakeup init 4
	iAtt init .0001
	iRel init .2
	iKnee init 1
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 75
	iBW1 init 1
	iLevel1 init 8
	iFreq2 init 400
	iBW2 init 1.5
	iLevel2 init -8
	iFreq3 init 1200
	iBW3 init 1
	iLevel3 init 10
	iLowCut init 30
	iHighCut init 16000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut

	; Sidechain compression
	aSide = chnget:a("Side.DubKick")
	iSCThresh init -12
	iSCRatio init 8
	iSCMakeup init 0
	iSCAtt init .0001
	iSCRel init .15
	iSCKnee init 3
	aSCL, aSCR m_sg_iron_side_si aEQL, aEQR, aSide, iSCThresh, iSCRatio, \
		iSCMakeup, iSCAtt, iSCRel, iSCKnee
	
	; Pan
	iTri init chnget:i("Wave.Triangle")
	iXL init .4
	iXR init .6
	kY = oscil:k(1, 1/8, iTri)
	chnset(iXL, "Dbass4.XL")
	chnset(iXR, "Dbass4.XR")
	chnset(kY, "Dbass4.YL")
	chnset(kY, "Dbass4.YR")
	m_sg_send_s(aSCL, aSCR, "Dbass4Pan")
	schedule("FxPanCart", 0, p3, "Dbass4Pan", "Dbass4Front", "Dbass4Rear", \
		"Dbass4")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "Dbass4Front"
	aRearL, aRearR m_sg_recv_s "Dbass4Rear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .5
	iRevDel init .02
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)
	iLongVol init .04
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", iLongVol)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", iLongVol)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

instr TrackDbass5 ; dubstep bass 5 sweeping talking
	; Audio input
	aInL, aInR m_load_file "Dbass5.wav", giSkip

	; Compression
	iThresh init -16
	iRatio init 20
	iMakeup init 4
	iAtt init .0001
	iRel init .2
	iKnee init 1
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 75
	iBW1 init 1
	iLevel1 init 8
	iFreq2 init 400
	iBW2 init 1.5
	iLevel2 init -8
	iFreq3 init 1200
	iBW3 init 1
	iLevel3 init 10
	iLowCut init 30
	iHighCut init 16000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut

	; Sidechain compression
	aSide = chnget:a("Side.DubKick")
	iSCThresh init -12
	iSCRatio init 8
	iSCMakeup init 4
	iSCAtt init .0001
	iSCRel init .15
	iSCKnee init 3
	aSCL, aSCR m_sg_iron_side_si aEQL, aEQR, aSide, iSCThresh, iSCRatio, \
		iSCMakeup, iSCAtt, iSCRel, iSCKnee
	
	; Pan
	iRampUp init chnget:i("Wave.RampUp")
	iPanFreq init 1/16
	kAngleL = oscil:k(360, iPanFreq, iRampUp)
	kAngleR = oscil:k(360, iPanFreq, iRampUp, .5)
	chnset(kAngleL, "Dbass5.AngleL")
	chnset(kAngleR, "Dbass5.AngleR")
	m_sg_send_s(aSCL, aSCR, "Dbass5Pan")
	schedule("FxPanCirc", 0, p3, "Dbass5Pan", "Dbass5Front", "Dbass5Rear", \
		"Dbass5")
	
	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "Dbass5Front"
	aRearL, aRearR m_sg_recv_s "Dbass5Rear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .5
	iRevDel init .04
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)
	
	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; Dubstep square laser
instr TrackDlaser1 ; Dubstep square laser
	; Audio input
	aInL, aInR m_load_file "Dlaser1.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 12
	iMakeup init 0
	iAtt init .0001
	iRel init .2
	iKnee init 4
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 200
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 600
	iBW2 init .2
	iLevel2 init -8
	iFreq3 init 3000
	iBW3 init 1
	iLevel3 init 6
	iLowCut init 500
	iHighCut init 20000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	kXL = .1 + port(randomi:k(.6, 1, .17), .1)
	kXR = kXL + .2
	kYR = .1 + port(randomi:k(.6, 1, .23), .1)
	kYL = kYR + .2
	chnset(kXL, "Dlaser1.XL")
	chnset(kXR, "Dlaser1.XR")
	chnset(kYL, "Dlaser1.YL")
	chnset(kYR, "Dlaser1.YR")
	m_sg_send_s(aLateL, aLateR, "Dlaser1Pan")
	schedule("FxPanCart", 0, p3, "Dlaser1Pan", "Dlaser1Front", "Dlaser1Rear", \
		"Dlaser1")

	; Output to master, delay and reverb
	aFrontL, aFrontR m_sg_recv_s "Dlaser1Front"
	aRearL, aRearR m_sg_recv_s "Dlaser1Rear"
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .03)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .3
	iRevDel init .06
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; Dubstep laser 2 - saw laser
instr TrackDlaser2 ; dubstep saw laser
	; Get audio input
	aInL, aInR m_load_file "Dlaser2.wav", giSkip

	; Compression
	iThresh init -12
	iRatio init 12
	iMakeup init 0
	iAtt init .0001
	iRel init .2
	iKnee init 4
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aInL, aInR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 200
	iBW1 init 1
	iLevel1 init -6
	iFreq2 init 600
	iBW2 init .2
	iLevel2 init -8
	iFreq3 init 3000
	iBW3 init 1
	iLevel3 init 6
	iLowCut init 500
	iHighCut init 20000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Latency adjustment
	iLatency init .05 ; one compressor
	aLateL, aLateR m_aid_late_s aEQL, aEQR, iLatency

	; Pan
	kXL = .1 + port(randi:k(.6, 1, .23), .1)
	kXR = kXL + .2
	kYL = .1 + port(randi:k(.6, 1, .29), .1)
	kYR = kYL + .2
	chnset(kXL, "Dlaser2.XL")
	chnset(kXR, "Dlaser2.XR")
	chnset(kYL, "Dlaser2.YL")
	chnset(kYR, "Dlaser2.YR")
	m_sg_send_s(aLateL, aLateR, "Dlaser2Pan")
	schedule("FxPanCart", 0, p3, "Dlaser2Pan", "Dlaser2Front", "Dlaser2Rear", \
		"Dlaser2")

	; Output to master, delay and reverb
	m_sg_send_s(aLateL, aLateR, "PPShortIn", .04)
	aFrontL, aFrontR m_sg_recv_s "Dlaser2Front"
	aRearL, aRearR m_sg_recv_s "Dlaser2Rear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .3
	iRevDel init .06
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; The dubstep organ
instr TrackDorg ; The dubstep organ
	; Audio input
	aInL, aInR m_load_file "Dorg.wav", giSkip

	; Distortion
	iDistAmt init .15
	iDistCross init 600
	iDistLowCut init 80
	aDistL, aDistR m_sg_hardy_s aInL, aInR, iDistAmt, iDistCross, iDistLowCut

	; Chorus
	iChorAmt init .2
	iChorMix init .3
	aChorL, aChorR m_sg_flighty_s2s aDistL, aDistR, iChorAmt, iChorMix

	; Compression
	iThresh init -12
	iRatio init 12
	iMakeup init 3
	iAtt init .0001
	iRel init .1
	iKnee init 2
	iJoin init 1
	aCompL, aCompR m_sg_iron_si aChorL, aChorR, iThresh, iRatio, iMakeup, iAtt, \
		iRel, iKnee, iJoin
	
	; EQ
	iFreq1 init 80
	iBW1 init 1
	iLevel1 init -2
	iFreq2 init 600
	iBW2 init .5
	iLevel2 init -4
	iFreq3 init 3000
	iBW3 init 2
	iLevel3 init 6
	iLowCut init 200
	iHighCut init 18000
	aEQL, aEQR m_sg_eq3_si aCompL, aCompR, iFreq1, iBW1, iLevel1, iFreq2, \
		iBW2, iLevel2, iFreq3, iBW3, iLevel3, iLowCut, iHighCut
	
	; Sidechain compresion
	aSide = chnget:a("Side.DubKick")
	iSCThresh init -18
	iSCRatio init 20
	iSCMakeup init 4
	iSCAtt init .0001
	iSCRel init .12
	iSCKnee init 0
	aSCL, aSCR m_sg_iron_side_si aEQL, aEQR, aSide, iSCThresh, iSCRatio, \
		iSCMakeup, iSCAtt, iSCRel, iSCKnee
	
	; Pan
	iXL init .05
	iXR init .95
	iY init .7
	chnset(iXL, "Dorg.XL")
	chnset(iXR, "Dorg.XR")
	chnset(iY, "Dorg.YL")
	chnset(iY, "Dorg.YR")
	m_sg_send_s(aSCL, aSCR, "DorgPan")
	schedule("FxPanCart", 0, p3, "DorgPan", "DorgFront", "DorgRear", \
		"Dorg")
	
	; Output to Master, delay and reverb
	m_sg_send_s(aSCL, aSCR, "PPShortIn", .03)
	aFrontL, aFrontR m_sg_recv_s "DorgFront"
	aRearL, aRearR m_sg_recv_s "DorgRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .3
	iRevDel init .02
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)

	; Raw audio output
	if (giRaw == 1) then
		m_sg_send_s(aInL, aInR, "MasterFront")
	endif
endin

; The clucking at the end
instr TrackPock ; Clucking at the end
	; Read the audio
	aInL, aInR m_load_file "Pock.wav", 0

	; Pan the sound
	kXL = line:k(0, p3, .8)
	kXR = kXL + .2
	iY init 1
	chnset(kXL, "Pock.XL")
	chnset(kXR, "Pock.XR")
	chnset(iY, "Pock.YL")
	chnset(iY, "Pock.YR")
	m_sg_send_s(aInL, aInR, "PockPan")
	schedule("FxPanCart", 0, p3, "PockPan", "MasterFront", "MasterRear", \
		"Pock")
endin

; The shocking cluck
instr TrackShock ; Shocking cluck before dubstep
	aInL, aInR m_load_file "Shock.wav", 0

	; Pan
	iXL init .4
	iXR init .6
	iY init .85
	chnset(iXL, "Shock.XL")
	chnset(iXR, "Shock.XR")
	chnset(iY, "Shock.YL")
	chnset(iY, "Shock.YR")
	m_sg_send_s(aInL, aInR, "ShockPan")
	schedule("FxPanCart", 0, p3, "ShockPan", "ShockFront", "ShockRear", \
		"Shock")
	
	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "ShockFront"
	aRearL, aRearR m_sg_recv_s "ShockRear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	iRevVol init .5
	iRevDel init .1
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", iRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", iRevVol, iRevDel)
endin

; The first narration
instr TrackWok1 ; the first narration
	aInL, aInR m_load_file "Wok1.wav", giSkip

	; Process
	iFFTSize init 1024
	iOverLap init 256
	iWinSize init iFFTSize
	iWinType init 1
	fInL = pvsanal(aInL, iFFTSize, iOverLap, iWinSize, iWinType)
	fInR = pvsanal(aInR, iFFTSize, iOverLap, iWinSize, iWinType)

	; Shift
	kShift = linseg:k(-300, 19, -300, 4, -100, 7, 0, 2, -200, 8, -200, 4, -400)
	iLowest init 200
	iKeepForm init 0
	fShiftL = pvshift(fInL, kShift, iLowest, iKeepForm)
	fShiftR = pvshift(fInR, kShift, iLowest, iKeepForm)

	; Convert back to audio
	iOutVol init 1.4
	aOutL = pvsynth(fShiftL) * iOutVol
	aOutR = pvsynth(fShiftR) * iOutVol

	; Pan
	iXL init .3
	iXR init .7
	kY = linseg:k(0, 19, 0, 4, .3, 7, .3, 2, .9, 8, .9, 4, .5)
	chnset(iXL, "Wok1.XL")
	chnset(iXR, "Wok1.XR")
	chnset(kY, "Wok1.YL")
	chnset(kY, "Wok1.YR")
	m_sg_send_s(aOutL, aOutR, "Wok1Pan")
	schedule("FxPanCart", 0, p3, "Wok1Pan", "Wok1Front", "Wok1Rear", "Wok1")

	; Output to master and reverb
	aFrontL, aFrontR m_sg_recv_s "Wok1Front"
	aRearL, aRearR m_sg_recv_s "Wok1Rear"
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	kRevVol = linseg:k(.5, 19, .5, 4, .2, 7, .2, 2, .5, 8, .5, 4, .1)
	iRevDel init .12
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", kRevVol, iRevDel)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", kRevVol, iRevDel)
endin

; The second narration in the arp section
instr TrackWok2 ; arp-section narration
	aInL, aInR m_load_file "Wok2.wav", 0

	; Change volume
	iVol init .6
	aInL *= iVol
	aInR *= iVol

	; Pan
	kAngleL = linseg:k(-5, 10, -5, 10, 175)
	kAngleR = kAngleL + 10
	chnset(kAngleL, "Wok2.AngleL")
	chnset(kAngleR, "Wok2.AngleR")
	m_sg_send_s(aInL, aInR, "Wok2Pan")
	schedule("FxPanCirc", 0, p3, "Wok2Pan", "Wok2Front", "Wok2Rear", "Wok2")

	; Output to master, reverb and delay
	aFrontL, aFrontR m_sg_recv_s "Wok2Front"
	aRearL, aRearR m_sg_recv_s "Wok2Rear"
	kDelVol = linseg:k(0, 3.75, 0, .05, .9, 2.2, .9, 2, .08)
	m_sg_send_s(aInL, aInR, "PPShortIn", kDelVol)
	m_sg_send_s(aFrontL, aFrontR, "MasterFront")
	m_sg_send_s(aRearL, aRearR, "MasterRear")
	kLongVol = linseg:k(.3, 3.7, .02, 2, .02, 2, 0)
	iLongDel init .04
	m_sg_send_s(aFrontL, aFrontR, "LongRevInFront", kLongVol, iLongDel)
	m_sg_send_s(aRearL, aRearR, "LongRevInRear", kLongVol, iLongDel)
	kShortVol = linseg:k(.02, 4, .6, 2, .6, 2, .8)
	iShortDel init .12
	m_sg_send_s(aFrontL, aFrontR, "ShortRevInFront", kShortVol, iShortDel)
	m_sg_send_s(aRearL, aRearR, "ShortRevInRear", kShortVol, iShortDel)
endin

;=======================================
; SECTION MASTER

; Start certain global delays
instr RunDelays
	; Get basic waveforms
	iTri = chnget:i("Wave.Triangle")
	iRampUp = chnget:i("Wave.RampUp")
	iRampDown = chnget:i("Wave.RampDown")

	; Start a shorter ping-pong delay
	chnset(3/8, "PPShort.Time")
	chnset(1/2, "PPShort.MaxTime")
	chnset(.5, "PPShort.Feedback")
	chnset(1/16, "PPShort.HaasTime")
	chnset(600, "PPShort.LowDamp")
	chnset(16000, "PPShot.HighDamp")
	schedule("FxPingPong", 0, p3, "PPShortIn", "PPShortPan", "PPShort")

	; Now pan the PPShort delays
	iPPShortFreq init 1/16
	kPPShortAngleL = oscil:k(360, iPPShortFreq, iRampDown, .75)
	kPPShortAngleR = oscil:k(360, iPPShortFreq, iRampDown, .25)
	chnset(kPPShortAngleL, "PPShortPan.AngleL")
	chnset(kPPShortAngleR, "PPShortPan.AngleR")
	schedule("FxPanCirc", 0, p3, "PPShortPan", "MasterFront", "MasterRear", \
		"PPShortPan")
endin

; The mastering stage
instr Master
	; Start global processors
	; Long reverb
	chnset(0, "LongRev.Predelay")
	chnset(.9, "LongRev.Feedback")
	chnset(6000, "LongRev.Cutoff")
	chnset(1.3, "LongRev.Mod")
	chnset(100, "LongRev.LowCut")
	chnset(500, "LongRev.RollOff")
	schedule("FxReverb", 0, p3, "LongRevInFront", "LongRevInRear", \
		"MasterFront", "MasterRear", "LongRev")
	
	; Short reverb
	chnset(0, "ShortRev.Predelay")
	chnset(.4, "ShortRev.Feedback")
	chnset(4000, "ShortRev.Cutoff")
	chnset(1.2, "ShortRev.Mod")
	chnset(100, "ShortRev.LowCut")
	chnset(200, "ShortRev.RollOff")
	schedule("FxReverb", 0, p3, "ShortRevInFront", "ShortRevInRear", \
		"MasterFront", "MasterRear", "ShortRev")

	; Receive from mastering inputs
	aInFL, aInFR m_sg_recv_s "MasterFront"
	aInRL, aInRR m_sg_recv_s "MasterRear"

	; Initialise the audio outputs
	aOutFL init 0
	aOutFR init 0
	aOutRL init 0
	aOutRR init 0
	aOutL init 0 ; for live stereo output
	aOutR init 0 ; for live stereo output

	; Apply input volume
	iInputVol init .6

	; Copy input to output, no processing yet
	aOutFL = aInFL * iInputVol
	aOutFR = aInFR * iInputVol
	aOutRL = aInRL * iInputVol
	aOutRR = aInRR * iInputVol

	; OUtput the audio
	if (giRecord == 1) then
		if (giUseQuad == 1) then
			fout("Piece_Quad.wav", -1, aOutFL, aOutFR, aOutRL, aOutRR)
		else ; HRTF
			Sleft = "hrtf-48000-left.dat"
			Sright = "hrtf-48000-right.dat"
			aFLL, aFLR hrtfstat aOutFL, -45, 0, Sleft, Sright
			aFRL, aFRR hrtfstat aOutFR, 45, 0, Sleft, Sright
			aRLL, aRLR hrtfstat aOutRL, -135, 0, Sleft, Sright
			aRRL, aRRR hrtfstat aOutRR, 135, 0, Sleft, Sright
			aOutL = (aFLL + aFRL + aRLL + aRRL)
			aOutR = (aFLR + aFRR + aRLR + aRRR)
			fout("Piece_Stereo.wav", -1, aOutL, aOutR)
		endif
	else
		if (giRaw == 1) then
			aOutL = aInFL
			aOutR = aInFR
		else
			aOutL = (aInFL + aInRL) * .5
			aOutR = (aInFR + aInRR) * .5
		endif
		outs(aOutL, aOutR)
	endif
endin

; Run the complete process
instr Run
	; A triangle LFO for general parameter sweeping
	iTri = ftgenonce(0, 0, 8192, 7, 0, 2048, 1, 2048, 0)
	kTestLFO = oscil:k(1, .2, iTri)
	chnset(kTestLFO, "Test.LFO")

	; Ramp up and down waves
	iRampUp = ftgen(0, 0, 8192, 7, 0, 8192, 1)
	iRampDown = ftgen(0, 0, 8192, 7, 0, 8192, 1)
	chnset(iRampUp, "Wave.RampUp")
	chnset(iRampDown, "Wave.RampDown")
	chnset(iTri, "Wave.Triangle")
	
	; Start global instruments
	schedule("Master", 0, p3)
	schedule("RunDelays", 0, p3)
	;schedule("FakeSideChain", 0, p3)

	; Run the tracks
	schedule("TrackIntroCrystalHarm", .1, p3)
	schedule("TrackIntroBassSaw", .1, p3)
	schedule("TrackWok1", 0, 46)
	schedule("TrackBomb", .1, p3)
	schedule("TrackDaFunk", .1, p3)
	schedule("TrackFunkyKick", .1, p3)
	schedule("TrackFunkySnare", .1, p3)
	schedule("TrackFunkyTom", .1, p3)
	schedule("TrackFunkyMhat", .1, p3)
	schedule("TrackFunkyHihat", .1, p3)
	schedule("TrackFunkyClap", .1, p3)
	schedule("TrackFunkyCrash", .1, p3)
	schedule("TrackFunkyQuarter", .1, p3)
	schedule("TrackFunkyGuitar", .1, p3)
	schedule("TrackFunkyPumper", .1, p3)
	schedule("TrackFunkyPiano", .1, p3)
	schedule("TrackNoiseSweeper", .1, p3)
	schedule("TrackSineArp", .1, p3)
	schedule("TrackStrings", .1, p3)
	schedule("TrackFunkyLead", .1, p3)
	schedule("TrackCrystalBell", .1, p3)
	schedule("TrackSawPick", .1, p3)
	schedule("TrackSineBell", .1, p3)
	schedule("TrackPianoBell", .1, p3)
	schedule("TrackReesee", .1, p3)
	schedule("TrackWok2", 162.1, 22)
	schedule("TrackArpKick", .1, p3)
	schedule("TrackShock", 183.6, .6)
	schedule("TrackDubKick", .1, p3)
	schedule("TrackDubSnare", .1, p3)
	schedule("TrackDubClap", .1, p3)
	schedule("TrackDubMhat", .1, p3)
	schedule("TrackDbass1", .1, p3)
	schedule("TrackDbass2", .1, p3)
	schedule("TrackDbass3", .1, p3)
	schedule("TrackDbass4", .1, p3)
	schedule("TrackDbass5", .1, p3)
	schedule("TrackDlaser1", .1, p3)
	schedule("TrackDlaser2", .1, p3)
	schedule("TrackDorg", .1, p3)
	schedule("TrackPock", 252.4, 2)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Run" 0 260
e
</CsScore>
</CsoundSynthesizer>
