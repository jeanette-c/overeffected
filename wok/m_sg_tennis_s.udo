/*
m_sg_tennis_s - A stereo input ping-pong delay

DESCRIPTION
A stereo to stereo ping-pong delay with feedback and high- and low frequency
damping.

SYNTAX
aOutL, aOutR m_sg_tennis_s aInL, aInR, kDelayTime, iMaxDelayTime, kFeedback[, \
	kMix, kHaasTime, kLowDamp, kHighDamp]

INITIALIZATION
iMaxDelayTime - The maximum delay time, internally limited to be greater then
	0.001 seconds

PERFORMANCE
aOutL, aOutR - The stereo output of the delay
aInL, aInR - The audio inputs into the delay
kDelayTime - The delay time. Internally limited to the range of 0.001 to
	iMaxDelayTime seconds
kFeedback - Feedback into the delay, internally limited to the range of -1 to 1
kMix (optional) - Dry/wet mix in the range of 0 to 1, where:
	0 = just raw, unprocessed audio
	1 = fully wet, delay only
	anything in between is a mix of the two
	(default: 1)
kHaasTime (optional) - A slight time shift to the right delay channel to
	achieve a Haas effect. This time is in seconds and is internally limited to
	the range of 0 to .025.
	(default: 0)
kLowDamp (optional) - Low frequency damping, internally limited to the range
	of 20 to half the samplerate
	(default: 0, i.e. 20)
kHighDamp (optional) - High frequency damping, internally limited to the range
	of 20 to half the samplerate
	(default: 0 i.e. samplerate / 2)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_tennis_s, aa, aakikPOOO
	aInL, aInR, kDelayTime, iMaxDelayTime, kFeedback, kMix, kHaas, kLfDamp, \
	kHfDamp xin

	; Initialisation and setup
	; Limit the maximum delay time
	if (iMaxDelayTime <.001) then
		iMaxDelayTime = .001
	endif
	; And now the actual delay time, make sure it doesn't change too abruptly
	kDelayTime = port(limit:k(kDelayTime, .001, iMaxDelayTime), .01)
	kFeedback = limit:k(kFeedback, -1, 1) ; limit to -1 to 1
	kMix = limit:k(kMix, 0, 1) ; limit to 0-1 range
	kHaas = port(limit:k(kHaas, 0, .025), .01)

	; Set high and low frequency damping
	kLfDamp = limit:k(kLfDamp, 20, (sr / 2))
	if (kHfDamp == 0) then ; set it to sr / 2, the default
		kHfDamp = sr / 2
	else ; Limit the range to 20 to sr / 2
		kHfDamp = limit:k(kHfDamp, 20, (sr / 2))
	endif

	aOutL init 0 ; Left audio output
	aOutR init 0 ; Right audio output
	aDelayOutL init 0 ; The left delay output
	aDelayOutR init 0 ; The right delay output
	aFilterOutL init 0 ; Left output from the filters/damping
	aFilterOutR init 0 ; Right output from the filters/damping
	aHaasOutR init 0 ; output of the slightly shifted Haas delay
	
	; Process the audio, i.e. run the delay
	; NOTE: vdelay takes times in milliseconds
	aDelayOutL = vdelay((aInR + (aFilterOutR * kFeedback)), \
		a(kDelayTime * 1000), (iMaxDelayTime * 1000))
	aHassOutR = vdelay(aInL, a(kHaas * 1000), 26)
	aDelayOutR = vdelay((aHassOutR + (aFilterOutL * kFeedback)), \
		a(kDelayTime * 1000), (iMaxDelayTime * 1000))
	aFilterOutL = butterhp(butterlp(aDelayOutL, kHfDamp), kLfDamp)
	aFilterOutR = butterhp(butterlp(aDelayOutR, kHfDamp), kLfDamp)

	; Mix the delay outputs and dry signal
	aOutL = ntrpol:a(aInL, aFilterOutL, kMix)
	aOutR = ntrpol:a(aInR, aFilterOutR, kMix)

	; Output the audio
	xout(aOutL, aOutR)
endop
