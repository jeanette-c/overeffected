/*
Demo of the PSTN collection - a collection emulating modern landline
telephones.
To find points of interest, search for the word LOOK, all upper case.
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

; LOOK Set your samplerate on the line below
sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; LOOK Here we include all the PSTN opcodes and m_segk for the bell sound
#include "m_segk.udo"
#include "m_pstn_dtmf.udo"
#include "m_pstn_phone.udo"
#include "m_pstn_ring.udo"
#include "m_pstn_tone.udo"

; LOOK In this instrument we play the audio through the telephone speaker
instr Speaker
	; Get the audio input and then clear the channel
	aIn = chnget:a("Speaker")
	chnclear("Speaker")

	; LOOK Here we set up the phone speaker
	kBandwidth init .8
	kNoise init .9
	iHollow init .5

	; Now process the audio through the speaker
	aPhone = m_pstn_phone(aIn, kBandwidth, kNoise, iHollow)

	; Pan and output the audio
	aLeft, aRight pan2 aPhone, .7
	outs(aLeft, aRight)
endin

; Play an audiofile through the phone speaker
; p4 = Saudiofile
instr PlayPhone
	; Get the filename
	Saudiofile = strget(p4)

	; Read the audio
	aIn diskin2 Saudiofile, 1

	; Pass it to the phone speaker
	chnmix(aIn, "Speaker")
endin

; LOOK Here we ring the phone
instr Ring
	; LOOK Set up the ring
	Sregion = "UK"
	iType init 0 ; fast major third ring
	iPitch init .5 ; medium pitch
	iSpeed init 1 ; fast ring speed

	; Now produce the ringing
	aRing = m_pstn_ring(Sregion, iType, iPitch, iSpeed)

	; Pan and output the audio
	aLeft, aRight pan2 (aRing * .2), .85
	outs(aLeft, aRight)
endin

; LOOK Here we play call progress tones to the phone speaker
; p4 = Sregion, p5 = Ssignal
instr PlayTone
	; Get the instrument parameters
	Sregion = strget(p4)
	Ssignal = strget(p5)

	; LOOK Now we play the signal
	aSignal = m_pstn_tone(Sregion, Ssignal)

	; Send the audio to the speaker
	chnmix(aSignal, "Speaker")
endin

; Play an audiofile unprocessed
; p4 = Saudiofile
instr PlayRaw
	; Get the audiofile name
	Saudiofile = strget(p4)

	; Read the audio
	aIn diskin2 Saudiofile, 1

	; Pan and output the audio
	aLeft, aRight pan2 (aIn * .6), .3
	outs(aLeft, aRight)
endin

; LOOK Here we dial one digit
; p4 = iKey (0-9 for 0-9, 10=#, 11=*, 12-15 = A-D)
instr DialDigit
	; Get the key to be dialed
	iKey init p4
	iLength init p3 ; how long to press the key

	; Now we translate the value to a string
	if ((iKey >= 0) && (iKey <= 9)) then
		Skey = sprintf("%d", iKey)
	elseif (iKey == 10) then
		Skey = "#"
	elseif (iKey == 1) then
		Skey = "*"
	elseif (iKey == 12) then
		Skey = "A"
	elseif (iKey == 13) then
		Skey = "B"
	elseif (iKey == 14) then
		Skey = "C"
	elseif (iKey == 15) then
		Skey = "D"
	endif

	; LOOK Now we press the key to dial
	aKey = m_pstn_dtmf(Skey, iLength)

	; Play it to the phone speaker
	chnmix((aKey * .7), "Speaker")
endin

; This instrument sets up a whole telephone number
instr DialNumber
	; Create a semi random number, at least the right country code for the UK
	iNumber[] = fillarray(0, 0, 4, 4, 3, 2, 8, 7, 5, 0, 9, 4, 6, 1, 7, 2)
	iNumberLen = lenarray(iNumber)

	; Now create a trigger when to press the digits
	kDialRate = line:k(3.5, p3, 2)
	kDeviation = line:k(.02, p3, .25) ; more erratic towards the end
	kKeyTrig = gausstrig:k(1, kDialRate, kDeviation)

	; If we have a trigger we dial one digit
	kDigitIndex init 0
	kPressDuration init 0
	if (kKeyTrig != 0) then
		if (kDigitIndex < iNumberLen) then; more digits to dial
			kPressDuration = random:k(1/10, 1/6)
			schedulek("DialDigit", 0, kPressDuration, iNumber[kDigitIndex])
			kDigitIndex += 1
		endif
	endif
endin

</CsInstruments>
; ==============================================
<CsScore>
; Play the phone conversation
; First run the phone speaker for the whole session
i"Speaker" 0 34
; Now pick up the handset
i"PlayTone" 0 3 "EU" "dial"
; Dial the number
i"DialNumber" 3 7.5
; Get the ringing signal
i"PlayTone" 10 8 "UK" "Ring"
; As an effect we hear the other party's phone ringing for real
i"Ring" 10.2 8
; Now play the conversation
i"PlayRaw" 18 2.3 "01.wav"
i"PlayPhone" 21 2.1 "02.wav"
i"PlayRaw" 23.3 3.8 "03.wav"
i"PlayPhone" 27.3 1.7 "04.wav"
i"PlayRaw" 29.2 1.3 "05.wav"
; And play the busy signal, as a sign that someone hung up
i"PlayTone" 30.6 3.4 "EU" "busy"
e
</CsScore>
</CsoundSynthesizer>
