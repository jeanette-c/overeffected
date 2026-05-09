/*
m_pstn_dtmf - output dtmf digits

DESCRIPTION
This opcode produces a touch-tone or DTMF digit as dialed from a telephone
keypad.

SYNTAX
aout m_pstn_dtmf Sdigit, ilength

INITIALIZATION
Sdigit - Digit you like to produce, allowed values: 0-9, #, *, A-D
ilength - length of the tone in seconds

PERFORMANCE
aout - Audio output, a digit tone, as dialed from a telephone keypad

CREDITS
Author: Jeanette C., based on the English Wikipedia article on DTMF.
*/

opcode m_pstn_dtmf, a, Si
	Sdigit, ilength xin

	; Initialise basic variables
	a1 init 0
	a2 init 0
	ahp init 0
	aout init 0
	
	if (strcmp(Sdigit,"1") == 0) then
		if1 = 697
		if2 = 1209
	elseif (strcmp(Sdigit,"2") == 0) then
		if1 = 697
		if2 = 1336
	elseif (strcmp(Sdigit,"3") == 0) then
		if1 = 697
		if2 = 1477
	elseif (strcmp(Sdigit,"A") == 0) then
		if1 = 697
		if2 = 1633
	elseif (strcmp(Sdigit,"4") == 0) then
		if1 = 770
		if2 = 1209
	elseif (strcmp(Sdigit,"5") == 0) then
		if1 = 770
		if2 = 1336
	elseif (strcmp(Sdigit,"6") == 0) then
		if1 = 770
		if2 = 1477
	elseif (strcmp(Sdigit,"B") == 0) then
		if1 = 770
		if2 = 1633
	elseif (strcmp(Sdigit,"7") == 0) then
		if1 = 852
		if2 = 1209
	elseif (strcmp(Sdigit,"8") == 0) then
		if1 = 852
		if2 = 1336
	elseif (strcmp(Sdigit,"9") == 0) then
		if1 = 852
		if2 = 1477
	elseif (strcmp(Sdigit,"C") == 0) then
		if1 = 852
		if2 = 1633
	elseif (strcmp(Sdigit,"#") == 0) then
		if1 = 941
		if2 = 1209
	elseif (strcmp(Sdigit,"0") == 0) then
		if1 = 941
		if2 = 1366
	elseif (strcmp(Sdigit,"*") == 0) then
		if1 = 941
		if2 = 1477
	elseif (strcmp(Sdigit,"D") == 0) then
		if1 = 941
		if2 = 1633
	endif

	; Create the tone
	a1 = oscili:a(.5, if1, -1)
	a2 = oscili:a(.5, if2, -1)
	ahp = butterhp((a1 + a2), 120)
	aout = butterlp(ahp, 4000)

	if (p3 < ilength) then ; If the note isn't long enough, extend it
		xtratim (ilength - p3)
	endif

	; Create the .2 second envelope
	kenv = linseg:k(1, ilength, 1, 0, 0)

	; Apply the envelope and output the audio
	xout(aout*kenv)
endop
