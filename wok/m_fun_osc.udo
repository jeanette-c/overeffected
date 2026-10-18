/*
m_fun_osc - An oscillator based on a simple ftable (single cycle wave)

DESCRIPTION
This opcode is a simplified oscillator based on ftable (single cycle waveform)
playback. It implements k-rate modulation of amplitude, frequency, phase and
pulse width. No audiorate modulation, no windowing or sync, as m_fun_play.

SYNTAX
aOut m_fun_osc aAmp, kFreq, iWave[, kPwm, kPhase, iQuality, iPWMType]

INITIALIZATION
iWave - Number of the ftable to be played (a stored waveform). If iWave marks
	an invalid table, this opcode will output silence, but not report an error
iQuality (optional) - Playback quality one of:
	0 = no interpolation (play the ftable/wave as is
	1 = linear interpolation
	2 = cubic interpolation
	Default: 0 = no interpolation
iPWMType (optional) - Pulse width modulation type, one of:
	0 = classic (classic PWM sound)
	1 = pdhalfy (a smoother version)
	2 = squeeze
	Default: 0 = classic PWM

PERFORMANCE
aOut - Output audio signal of the oscillator. If the input wave is invalid,
	the output will be silent, but no error will be reported.
aAmp - Amplitude, should be between 0 and 1, though values outside this range
	are permitted (negative values give phase inverted playback). You can also
	use this to achieve amplitude modulation (AM) and ring modulation (RM)
kFreq - Frequency of the oscillator in Hz (should be greater than 0)
kPwm (optional) - Pulse width, should be between .01 and .99, will be limited
	internally, to hear the wave as is, set this to .5 (default: 0.5)
kPhase (optional) - Phase value, can be modulated, should be between 0 and 1,
	but values outside this range are allowed (default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_fun_osc, a, akiVOoo
	aAmp, kFreq, iWave, kPWM, kPhase, iQuality, iPWMType xin

	; Initialisation and setup
	aOut init 0 ; Output of the oscillator
	iWave = abs:i(round:i(iWave))

	; Check that the input wave is valid
	if (ftexists(iWave) == 1) then
		aPhsFM = phasor:a(kFreq)
	
		; Check the PWM type
		aPhsPWM init 0 ; PWM phasor variable
		if (iPWMType <= 0) then ; classic pdhalf PWM sound
			kRealPWM = linlin:k(kPWM, -.99, .99)
			aPhsPWM = pdhalf(aPhsFM, kRealPWM)
		elseif (iPWMType == 1) then ; pdhalfy, softer PWM
			kRealPWM = linlin:k(kPWM, -.99, .99)
			aPhsPWM = pdhalfy(aPhsFM, kRealPWM)
		else ; Squeeze PWM
			kRealPWM = .5 / limit:k(kPWM, .01, .99)
			aPhsPWM = limit:a((aPhsFM * kRealPWM), 0, 1)
		endif

		; PM
		aPhsPM = aPhsPWM + a(kPhase)

		; Read the table, depending on quality choose a table opcode
		if (iQuality <= 0) then ; no interpolation
			aOut = table:a(aPhsPM, iWave, 1, 0, 1)
		elseif (iQuality == 1) then ; linear interpolation
			aOut = tablei:a(aPhsPM, iWave, 1, 0, 1)
		else ; Cubic interpolation
			aOut = table3:a(aPhsPM, iWave, 1, 0, 1)
		endif

		; Scale the audio
		aOut *= aAmp
	else ; the wavetable is invalid
		prints("\nWARNING m_fun_osc: The wave or wavetable number %d does not exist.\nHelp: Perhaps you had a typo, the wave was deleted or does not yet exist.", iWave)
	endif

	; Output the audio
	xout(aOut)
endop
