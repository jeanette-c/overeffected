/*
m_sg_recv_s - Receive a stereo audio signal

DESCRIPTION
Receive two audio signals that have been sent with m_sg_send_s. This opcode
optionally allows to clear the channels afterwards. Clearing a channel after
receiving it is useful when the channel's input is mixed and this is the last
point in the audio chain where it is needed.
NOTE: Internally this opcode reads from the Csound channels m_send.Name.Left
and m_send.Name.Right where Name is the name you chose.

SYNTAX
aOutL, aOutR m_sg_recv_s Sname[, iClear, iPreDelay]

INITIALIZATION
Sname - Name of the channel to receive
iClear (optional) - Whether or not to clear the channel. This is internally
	rounded and limited
	0 = Don't clear
	1 = clear
	(default: 1)
iPreDelay (optional)  - An optional, static predelay for receiving audio. This
	can be used for latency compensation. If this is positive it's a time in
	seconds, if it's negative it's the delay in samples
	(default: 0)

PERFORMANCE
aOutL, aOutR - the received audio signals

CREDITS
Author: Jeanette C.
*/

opcode m_sg_recv_s, aa, Spo
	Sname, iClear, iPreDelay xin

	; Initialisation and setup
	aInL init 0 ; Left input read from the channel
	aInR init 0 ; Right input read from the channel
	aOutL init 0 ; Left audio output
	aOutR init 0 ; Right audio output

	; Limit and round the clear input
	iClear = limit:i(round:i(iClear), 0, 1)

	; Create the channel names
	SchannelL = strcat(strcat("m_send.", Sname), ".Left")
	SchannelR = strcat(strcat("m_send.", Sname), ".Right")

	; Receive the audiio signal
	aInL = chnget:a(SchannelL)
	aInR = chnget:a(SchannelR)

	; Delay if necessary
	if (iPreDelay == 0) then ; no delay
		aOutL = aInL
		aOutR = aInR
	else ; pre delay
		if (iPreDelay <0) then
			iPreDelay = round:i(-iPreDelay) / sr
		endif
		aOutL = delay(aInL, iPreDelay)
		aOutR = delay(aInR, iPreDelay)
	endif

	; Optionally clear the channels
	if (iClear == 1) then
		chnclear(SchannelL)
		chnclear(SchannelR)
	endif

	; Output the audio
	xout(aOutL, aOutR)
endop
