/*
m_sg_recv_m - Receive a mono audio signal

DESCRIPTION
Receive a mono audio signal that has been sent with m_sg_send_m. This opcode
optionally allows to clear the channel afterwards. Clearing a channel after
receiving it is useful when the channel's input is mixed and this is the last
point in the audio chain where it is needed.
NOTE: Internally this opcode reads from the Csound channel m_send.Name.Mono,
where Name is the name you chose.

SYNTAX
aOut m_sg_recv_m Sname[, iClear, iPreDelay]

INITIALIZATION
Sname - Name of the channel to receive
iClear (optional) - Whether or not to clear the channel. This is internally
	rounded and limited
	0 = Don't clear
	1 = clear
	(default: 1)
iPreDelay (optional) - An optional, static predelay for receiving audio. This
	can be used for latency compensation. If this is positive it's a time in
	seconds, if it's negative it's the delay in samples
	(default: 0)

PERFORMANCE
aOut - The received audio signal

CREDITS
Author: Jeanette C.
*/

opcode m_sg_recv_m, a, Spo
	Sname, iClear, iPreDelay xin

	; Limit and round the clear input
	iClear = limit:i(round:i(iClear), 0, 1)

	; Initialisation and setup
	aOut init 0 ; output signal
	aIn init 0 ; audio signal read from the channel

	; Create the channel name
	Schannel = strcat(strcat("m_send.", Sname), ".Mono")

	; Receive the audiio signal
	aIn = chnget:a(Schannel)

	; Delay if required
	if (iPreDelay == 0) then
		aOut = aIn
	else
		if (iPreDelay <0) then ; delay time in samples
			iPreDelay = round:i(-iPreDelay) / sr
		endif
		aOut = delay(aIn, iPreDelay)
	endif

	; Optionally clear the channel
	if (iClear == 1) then
		chnclear(Schannel)
	endif

	; Output the audio
	xout(aOut)
endop
