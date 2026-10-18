/*
This CSD is for the final "master" processing of the piece.
It has no section headings in the orchestra.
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

sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; Whether or not to render to quad 0=stereo, 1=quad
giQuad init 1

; Wehter or not to use HRTF 0=stereo, 1=binaural
giBin init 0

; Whether to record a live mix
giRecord init 1

; Include the necessary opcodes
#include "m_sg_send_s.udo" ; send two channels
#include "m_sg_recv_s.udo" ; receive two channsl
#include "m_sg_bussy_q.udo" ; 4-channel bus compressor
#include "m_sg_eq3_s.udo" ; stereo 3band EQ

; Run the master processing chain
instr Master
	; Read the audio from disk
	aIn1, aIn2, aIn3, aIn4 diskin2 "Piece_Quad.wav", 1, 0 ; JBS

	; EQ
	kFreq1 = linseg:k(90, 65.1, 90, 1, 70, 79.5, 70, 1.5, 150, 33, 150, 1, 60)
	kBW1 = linseg:k(1, 145.6, 1, 1.5, .5, 33, .5, 1, 2)
	kLevel1 = linseg:k(3, 65.1, 3, 1, 3, 79.5, 3, 1.5, 1, 33, 1, 1, 3)
	kFreq2 = linseg:k(1000, 65.1, 1000, 1, 450, 79.5, 450, 1.5, 300, 33, 300, 1, 500)
	kBW2 = linseg:k(.3, 65.1, .3, 1, .8, 79.5, .8, 1.5, .4, 33, .4, 1, .6)
	kLevel2 = linseg:k(-3, 65.1, -3, 1, -2, 79.5, -2, 1.5, -4, 33, -4, 1, -6)
	kFreq3 = linseg:k(10000, 65.1, 10000, 1, 13000, 79.5, 13000, 1.5, 10000, \
		33, 10000, 1, 7000)
	kBW3 = linseg:k(2, 65.1, 2, 1, 2, 79.5, 2, 1.5, 1.5, 33, 1.5, 1, 1)
	kLevel3 = linseg:k(4, 65.1, 4, 1, 4, 79.5, 4, 1.5, 6, 33, 6, 1, 4)
	iLowCut init 20
	iHighCut init 22000
	aEQ1, aEQ2 m_sg_eq3_s aIn1, aIn2, kFreq1, kBW1, kLevel1, kFreq2, kBW2, \
		kLevel2, kFreq3, kBW3, kLevel3, iLowCut, iHighCut
	aEQ3, aEQ4 m_sg_eq3_s aIn3, aIn4, kFreq1, kBW1, kLevel1, kFreq2, kBW2, \
		kLevel2, kFreq3, kBW3, kLevel3, iLowCut, iHighCut
	
	; Compression
	kThresh = linseg:k(-12, 65.1, -12, 1, -9, 79.5, -9, 1.5, -6, 36.8, -6, \
		.3, -9)
	kStrength = linseg:k(1, 65.1, 1, 1, 1, 79.5, 1, 1.5, 0, 36.8, 0, .3, 2)
	iAtt init 3
	iRel init 0
	aComp1, aComp2, aComp3, aComp4 m_sg_bussy_q aEQ1, aEQ2, aEQ3, aEQ4, \
		kThresh, kStrength, iAtt, iRel

	; Assign the final outputs
	kVol = linseg:k(2.5, 65.1, 2.5, 1, 1.7, 79.5, 1.7, 1.5, 1.6, 36.8, 1.6, \
		.3, 2.34) * .5
	aOut1 = aComp1 * kVol
	aOut2 = aComp2 * kVol
	aOut3 = aComp3 * kVol
	aOut4 = aComp4 * kVol

	; Output the channels
	m_sg_send_s(aOut1, aOut2, "OutFront")
	m_sg_send_s(aOut3, aOut4, "OutRear")
endin

; Quad output instrument
instr OutQuad ; Quadrophonic output
	aIn1, aIn2 m_sg_recv_s "OutFront"
	aIn3, aIn4 m_sg_recv_s "OutRear"

	; Write to disk
	fout("Master_Quad.wav", -1, aIn1, aIn2, aIn3, aIn4)
endin

; Stereo live output
instr OutStereo ; Live stereo output
	; Get the audio input
	aIn1, aIn2 m_sg_recv_s "OutFront"
	aIn3, aIn4 m_sg_recv_s "OutRear"

	; Encode to b-format
	aBform1[] init 4
	aBform2[] init 4
	aBform3[] init 4
	aBform4[] init 4
	aBform1 bformenc1 aIn1, 45, 0
	aBform2 bformenc1 aIn2, -45, 0
	aBform3 bformenc1 aIn3, 135, 0
	aBform4 bformenc1 aIn4, -135, 0

	; Sum the b-format
	aBform[] init 4
	aBform[0] = aBform1[0] + aBform2[0] + aBform3[0] + aBform4[0]
	aBform[1] = aBform1[1] + aBform2[1] + aBform3[1] + aBform4[1]
	aBform[2] = aBform1[2] + aBform2[2] + aBform3[2] + aBform4[2]
	aBform[3] = aBform1[3] + aBform2[3] + aBform3[3] + aBform4[3]

	; Now decode to four channel
	aOut[] init 2
	if (giBin == 0) then
		iSetup init 1
	else
		iSetup init 21
	endif
	aOut = bformdec2(iSetup, aBform, 0, 4, 400, 0, "hrtf-48000-left.dat", \
		"hrtf-48000-right.dat")
	
	; OUtput
	if (giRecord == 0) then
		outs(aOut[0], aOut[1])
	else
		fout("Master_Stereo.wav", -1, aOut[0], aOut[1])
	endif
endin

; Run the proper output
instr Out ; Run the proper output
	if (giQuad == 0) then
		schedule("OutStereo", 0, p3)
	else
		schedule("OutQuad", 0, p3)
	endif
endin

; Run the whole process
instr Run ; run all instruments
	; Start the processor
	schedule("Master", 0, p3)

	; Start the output
	schedule("Out", 0, p3)
endin

</CsInstruments>
; ==============================================
<CsScore>
i"Run" 0 260
e
</CsScore>
</CsoundSynthesizer>
