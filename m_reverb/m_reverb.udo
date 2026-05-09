/*
m_reverb - a reverberator built on reverbsc with freeze and shimmer

DESCRIPTION
m_reverb is a reverberator built on Csound's reverbsc opcode with optional
shimmer and reverb freeze.

SYNTAX
aout_l, aout_r m_reverb ain_l, ain_r, klevel, kfeedback, kdamp, kshimmer, \
		kfreeze_trigger, kfreeze_off, iwindow[, iLowDamp]

INITIALIZATION
iwindow - Number of the window function for the pitchshifter, a triangle is
	suggested
iLowDamp (optional) - Highpass filter frequency for the low frequency damping.
	If it is 0, it will internally default to 40Hz. This is in the range of
	0-10000
	(default: 0)

PERFORMANCE
aout_l, aout_r - Stereo output of the reverb unit
ain_l, ain_r - Stereo input into the reverb unit
klevel - Output level of the reverb effect (0 = bypass/off)
kfeedback - Feedback or reverb time, between 0 <= feedback < 1
kdamp - Low frequency damping in Hertz
kshimmer - Level of the shimmer effect, between 0 and 1
kfreeze_trigger - Start/stop input into the freeze. Start and stop have a
	fade time.
	1: record into freeze
	!=1: don't record into freeze
kfreeze_off - If set to one, will stop the frozen audio with a fade

CREDITS
Author: Jeanette C. with many thanks to the Csound community for their great
support!
*/

opcode m_reverb, aa, aakkkkkkio
	ainl, ainr, klevel, kfbk, kdamp, kshimmer, kfreeze_trigger, \
	kfreeze_off, iwin, iHpf xin

	; Limit some parameters to secure ranges and setup some basics
	kfreeze_time init 0
	kfbk = limit:k(kfbk, 0, .9)
	kshimmer = limit:k(kshimmer, 0, (.9 - kfbk * .5555))
	
	if (iHpf <= 0) then
		iHpf = 40
	else
		iHpf = limit:i(iHpf, 20, 10000)
	endif

	denorm(ainl, ainr)

	; Reverberate the sound
	aPitchL init 0
	aPitchR init 0
	aRevL, aRevR reverbsc (ainl*klevel+aPitchL*kshimmer*.2), \
		(ainr*klevel+aPitchR*kshimmer*.2), kfbk, kdamp

	; Pitch shift the sound
	aPitchL = PitchShifter(aRevL, 2, (kshimmer*.5), .1, iwin)
	aPitchR = PitchShifter(aRevR, 2, (kshimmer*.5), .1, iwin)

	; Freezing
	; Fade in and out, when conditions are right
	if (kfreeze_trigger >0) then
		kfreeze_time = 1
	endif
	kfreeze_trigger = port(kfreeze_trigger, .02)

	if (kfreeze_off == 1) then
		kfreeze_time = kfbk
		kfreeze_time = port(kfreeze_time, .5)
	endif

	; Set the input signal
	aFinL = aRevL * kfreeze_trigger
	aFinR = aRevR * kfreeze_trigger
	aFreezeL, aFreezeR reverbsc aFinL, aFinR, kfreeze_time, kdamp

	; Now sum, highpass filter and output the audio
	aMixL = (aRevL+aFreezeL*.5) + aPitchL *.5
	aMixR = (aRevR+aFreezeR*.5) + aPitchR *.5
	aOutL = butterhp(aMixL, iHpf)
	aOutR = butterhp(aMixR, iHpf)
	xout(aOutL, aOutR)
endop
