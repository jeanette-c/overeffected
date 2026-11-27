/*
A simple soundboard or mini sample player that plays from a predefined list
of samples. It is activated by keys on the computer keyboard.
The letters starting from lowercase 'a' will choose the samples.
<ENTER> will stop playback and <ESCAPE> will terminate the program.

Optionally it includes a bell that can ring every x seconds and at or after
n times ringing, it will ring one octave above. Good for time keeping.
(c) Jeanette C. 2026 licensed under the GPL, see below.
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

; Terminate the program
instr Exit
	exitnow
endin

; Play a sound file using the FileName channel
instr Player
	; Get the audio file to play
	Sfile = chnget:S("FileName")
	
	; Get the spin down channel
	kTempoSwitch init 1
	kSpinDown = chnget:k("SpinDown")
	if ((changed(kSpinDown) != 0) && (kSpinDown == 0)) then
		kTempoSwitch = 0
	endif
	kPitch = port(kTempoSwitch, .2, 1)

	; Get the number of channels
	iChannels = filenchnls(Sfile)
	
	; Play the audio
	if (iChannels == 2) then
		aOutL, aOutR diskin2 Sfile, kPitch
	elseif (iChannels == 1) then
		aOutL diskin2 Sfile, kPitch
		aOutR = aOutL
	else
		printks("\nPlayer ERROR: can only play mono/stereo files, but %s has %d channels", 1/kr, Sfile, iChannels)
		turnoff
	endif

	outs(aOutL, aOutR)
endin

; The main instrument that runs the UI and starts/stops the sample player
instr UI
	; Setup and initialisation
	iPlayer = nstrnum("Player") ; instrument number of sample player
	kSampleIndex init 0 ; Which sample to play
	kTime timeinsts
	; Set up the channel for the spin down effect
	chnset(k(1), "SpinDown")

	; Get the array of samples
	Ssamples[] = directory("samples",".wav")
	iNumSamples = lenarray(Ssamples)

	; Print basic usage info
	prints("\nESC=quit ENTER=stop a-z=play sample")

	; Wait for key presses
	kKey sensekey

	; Now parse the key
	if ((changed:k(kKey) != 0) && (kKey != -1)) then
		if ((kKey == 10) || (kKey == 13)) then ; ENTER = stop and spin down
			; Only spin down if a player is running
			if (active:k(iPlayer) != 0) then
				chnset(k(0), "SpinDown")
				schedulek(-iPlayer, .4, -1)
			endif
		elseif (kKey == 27) then ; ESCAPE = terminate
			printks("\nSoundboard is exiting after %d secs...", 1/kr, kTime)
			
			; First make sure no playback is running
			if (active:k(iPlayer) != 0) then
				chnset(k(0), "SpinDown")
				schedulek(-iPlayer, .4, -1)
			endif
			schedulek("Exit", 1, .1)
		elseif (kKey >= 97) then ; it's a letter, start playback
			if ((kKey - 97) > (iNumSamples - 1)) then
				printks("\nWARNING: there is no sample at index %d",1/kr, (kKey - 97))
			else
				if (active:k(iPlayer) != 0) then ; stop an old player
					chnset(k(0), "SpinDown")
					schedulek(-iPlayer, .4, -1)
					kSampleIndex = kKey - 97
					chnset(Ssamples[kSampleIndex],"FileName")
					schedulek(iPlayer, .5, -1)
				else
					kSampleIndex = kKey - 97
					chnset(Ssamples[kSampleIndex],"FileName")
					schedulek(iPlayer, 0, -1)
				endif
			endif
		endif
	endif
endin

; The clock part
; Ring a bell
; p4 = iIntervalSeconds, p5 = iTimes
instr Bell
	; Read the instrument parameters
	iIntervalSeconds init p4
	iTimes init p5

	; Set up the clock
	kFreq init 880
	kCount init 0
	kTrig = metro(1/iIntervalSeconds)
	kEnv = expcurve(triglinseg:k(kTrig, 0, .001, 1, 1, 0), 16) * .1
	aOut = oscil:a(kEnv, kFreq, -1)

	; Change the frequency for the last bell
	if (kTrig != 0) then
		kCount += 1
		if (kCount == (iTimes -1)) then
			kFreq = 1760
		endif
	endif

	; Output the audio
	outs(aOut, aOut)
endin

</CsInstruments>
; ==============================================
<CsScore>
; Just start the UI and keep it running
i"UI" 0 z

; Optionally keep time - ring the bell every iIntervalSeconds and when bell
; rings the iTimes'th time, ring it one octave above to denote time
; p4 = iIntervalSeconds p5 = iTimes
;i"Bell" 0 z 300 10
e
</CsScore>
</CsoundSynthesizer>
