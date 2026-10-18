/*
m_fun_uosc - A unison oscillator based on a simple ftable (sing cycle wave)

DESCRIPTION
This unison capable oscillator is based on m_fun_osc, a single cycle wave
based oscillator with basic features. For more info see the description of
m_fun_osc .
NOTE: to use this opcode you must also include m_fun_osc.udo

SYNTAX
aLeft, aRight m_fun_uosc iNumVoices, kDetune, kDepan, aAmp, kFreq, iWave[, \
	kPWM, kPhase, iPhase, iQuality, iPWMType]

INITIALIZATION
iNumVoices - Number of unison voices, should be greater than 1
iWave - Number of the ftable containing the wave to be played
iPhase (optional) - initial phase of the oscillators, if iPhase <0 a random
	phase for each oscillator will be chosen (default: -1)
iQuality (optional) - Playback quality, one of:
	0 = No interpolation
	1 = Linear interpolation
	2 = Cubic interpolation
	Default: 0
iPWMType (optional) - Pulse width modulation type, one of:
	0 = Classic PWM using pdhalf
	1 = Smooth PWM using pdhalfy
	2 = Squeeze
	Default: 0

PERFORMANCE
aLeft, aRight - Stereo output from the oscillator
kDetune - Unison Detune measured in semitones, should be between 0 and 12, i.e.
	no detune to one octave. It is limited internally
kDepan - Pan spread of the unison voices, should be between 0 and 1, though
	limited to that range internally
aAmp - Amplitude, should be between 0 and 1, though other values are allowed,
	negative values cause phase inverted playback. This can also be used to
	apply amplitude modulation (AM) or ring modulation (RM)
kFreq - Frequency or pitch of the oscillator in Hz, should be >0
kPWM (optional) - Pulse width, should be between 0 and 1, though limited
	internally to that range. A pulse width of .5 will play the wave as is.
	(default: 0.5)
kPhase (optional) - Phase of the oscillator, this can be modulated, should be
	between 0 and 1 (default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_fun_uosc, aa, ikkakiVOjooo
	iNumVoices, kDetune, kDepan, aAmp, kFreq, iWave, kPWM, kPhase, iPhase, \
	iQuality, iPWMType, iVoiceInd xin

	; Initialisation
	aOutL init 0 ; Left audio output
	aOutR init 0 ; Right audio output
	aLeft init 0 ; Left local output
	aRight init 0 ; Right local outut
	kRealPhase init 0 ; real phase value
	if (iPhase <0) then ; set a random phase
		kRealPhase = random:i(0, 1) + kPhase
	else
		kRealPhase = iPhase + kPhase
	endif

	; Limit detune
	kDetune = limit:k(kDetune, 0, 12)

	; With <2 voices, only a straight oscillator is played
	if (iNumVoices <2) then
		aOutL = m_fun_osc(aAmp, kFreq, iWave, kPWM, kRealPhase, iQuality, \
			iPWMType)
		aOutR = aOutL
	else ; there are multiple voices
		kIndex init linlin:i(iVoiceInd, 0, 1, 0, (iNumVoices -1))
		kPan = linlin:k(kIndex, (.5 - kDepan/2), (.5 + kDepan/2))
		kTune = linlin:k(kIndex, semitone(-kDetune), semitone(kDetune))
		kRealFreq = kFreq * kTune
		aRealAmp = aAmp / (iNumVoices * .6)
		aOsc = m_fun_osc(aRealAmp, kRealFreq, iWave, kPWM, kRealPhase, \
			iQuality, iPWMType)
		aOutL, aOutR pan2 aOsc, kPan

		; Recursive part
		if (iVoiceInd < (iNumVoices -1)) then
			aLeft, aRight m_fun_uosc iNumVoices, kDetune, kDepan, aAmp, kFreq, \
				iWave, kPWM, kPhase, iPhase, iQuality, iPWMType, (iVoiceInd + 1)
			aOutL += aLeft
			aOutR += aRight
		endif ; recursion check
	endif ; voice count

	; Audio output
	xout(aOutL, aOutR)
endop
