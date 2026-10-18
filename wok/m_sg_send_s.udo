/*
m_sg_send_s - Send a stereo audio signal

DESCRIPTION
Send a stereo audio input to a mixer channel. The audio can be sent, i.e. it
will override any existing inputs or it can be mixed in. Mixing inputs can be
very useful to send multiple sources to one effect or an output instrument,
i.e. master bus.
NOTE: Internally the audio is sent to the Csound channels m_send.Name.Left
and m_send.Name.Right, where Name is the name you chose.

SYNTAX
m_sg_send_s aInLeft, aInRight, Sname[, kSendVolume, kPreDelay, iMix]

INITIALIZATION
Sname - Name of the mixer channel
iMix (optional) - Whether to mix the inputs into the channels or override the
	mix channels. This control is rounded and limited internally:
	0 = override
	1 = mix
	(default: 1)

PERFORMANCE
aInLeft, aInRight - The audio signals to send
kSendVolume (optional) - The volume at which the audio should be sent to the
	channel. At its default of 1, the audio will be sent as is. At lower
	values the audio will be sent more softly. This is useful to send to
	effects like reverbs or delays.
	(default: 1)
kPreDelay (optional) - A pre-delay in seconds. This defaults to 0, i.e. no
	pre-delay. This is very useful in combination with reverbs to achieve
	different depths or distance. This is internally limited to a range of
	0 to 1
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_send_s, 0, aaSPOp
	aInL, aInR, Sname, kSendVol, kPreDel, iMix xin

	; Round the mix input
	iMix = limit:i(round:i(iMix), 0, 1)
	kPreDel = limit:k(kPreDel, 0, 1) * 1000 ; Bec;ause vdelay uses delaytimes
		; in milliseoncs

	; Create the channel name
	Schannel = strcat("m_send.", Sname)
	Sleft = strcat(Schannel, ".Left")
	Sright = strcat(Schannel, ".Right")

	; Apply the send volume
	aDelayedL = vdelay((aInL * kSendVol), a(kPreDel), 1000)
	aDelayedR = vdelay((aInR * kSendVol), a(kPreDel), 1000)

	if (iMix == 0) then ; override
		chnset(aDelayedL, Sleft)
		chnset(aDelayedR, Sright)
	else ; mix the input into the channel
		chnmix(aDelayedL, Sleft)
		chnmix(aDelayedR, Sright)
	endif
endop
