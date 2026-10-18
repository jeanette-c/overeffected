/*
m_sg_delay_s2s - a simple feedback delay (stereo to stereo version)

DESCRIPTION
This is a simple feedback delay with two inputs and two outputs. It's a duo
mono delay, i.e. the left delay only feeds into the left and the right into the
right delay line. In this delay, the
left input goes into the left delay and the right input into the right delay.
So you could reproduce the effect by running each input into a mono to mono
delay and then pan the results hard left and hard right.

SYNTAX
aOutL, aOutR m_sg_delay_s2s aInL, aInR, kDelayTimeL, kDelayTimeR, \
	iMaxDelayTime, kFeedback[, kMix, kLowDamp, kHighDamp]

INITIALIZATION
iMaxDelayTime - Maximum delay time in seconds for both delays

PERFORMANCE
aOutL, aOutR - Audio outputs from the delay
aInL, aInR - Audio input signals
kDelayTimeL, kDelayTimeR - Actual delay times in seconds. This will be limited
	to the range of 0.001 to the maximum delay time
kFeedback - Feedback of the delay, this is limited to the range of -1 to 1,
	where 0 means no feedback
kMix (optional) - Dry/wet mix, where
	0 = dry output only
	1 = delayed signal output only
	anything in between being a mix of dry and wet signal
	(default: 1)
kLowDamp (optional) - Low frequency damping, internally limited to the range
	of 20 to half the samplerate
	(default: 0, i.e. 20)
kHighDamp (optional) - High frequency damping, internally limited to the range
	of 20 to half the samplerate
	(default: 0 i.e. samplerate / 2)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_delay_s2s, aa, aakkikPOO
	aInL, aInR, kDelayTimeL, kDelayTimeR, iMaxDelayTime, kFeedback, kMix, \
	kLfDamp, kHfDamp xin

	; Initialisation and setup
	aOutL init 0 ; Left audio output
	aOutR init 0 ; Right audio output
	aDelayOutL init 0 ; The left delay output
	aDelayOutR init 0 ; The right delay output
	aFilterOutL init 0 ; Left output from the filters/damping
	aFilterOutR init 0 ; Right output from the filters/damping

	; Limit the maximum delay time to at least .001 seconds
	if (iMaxDelayTime <.001) then
		iMaxDelayTime = .001
	endif

	; Delay time must be between .001 and iMaxDelayTime seconds and should not
	; change too abruptly
	kDelayTimeL = port(limit:k(kDelayTimeL, .001, iMaxDelayTime), .01)
	kDelayTimeR = port(limit:k(kDelayTimeR, .001, iMaxDelayTime), .01)
	kFeedback = limit:k(kFeedback, -1, 1)
	kMix = limit:k(kMix, 0, 1)

	; Set high and low frequency damping
	kLfDamp = limit:k(kLfDamp, 20, (sr / 2))
	if (kHfDamp == 0) then ; set it to sr / 2, the default
		kHfDamp = sr / 2
	else ; Limit the range to 20 to sr / 2
		kHfDamp = limit:k(kHfDamp, 20, (sr / 2))
	endif

	; Process the audio, i.e. run the delay
	; NOTE: vdelay takes times in milliseconds
	aDelayOutL = vdelay((aInL + (aFilterOutL * kFeedback)), \
		a(kDelayTimeL * 1000), (iMaxDelayTime * 1000))
	aDelayOutR = vdelay((aInR + (aFilterOutR * kFeedback)), \
		a(kDelayTimeR * 1000), (iMaxDelayTime * 1000))
	aFilterOutL = butterhp(butterlp(aDelayOutL, kHfDamp), kLfDamp)
	aFilterOutR = butterhp(butterlp(aDelayOutR, kHfDamp), kLfDamp)
	
	; Mix the delay outputs and dry signal
	aOutL = ntrpol:a(aInL, aFilterOutL, kMix)
	aOutR = ntrpol:a(aInR, aFilterOutR, kMix)

	; Output the audio
	xout(aOutL, aOutR)
endop
