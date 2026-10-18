/*
m_sg_hardy_s - Stereo distortion

DESCRIPTION
This is a stereo distortion, well suited to drums and percussion, but also
other sound sources. This distortion needs m_sg_hardy_m to work. You can
include the mono version separately with something like:
#include "fx/m_sg_hardy_m.udo"
or you can include the whole effects collection:
#include "fx/fx.inc"

SYNTAX
aOutL, aOutR m_sg_hardy_s aInL, aInR, kDist[, kCross, iLowcut]

INITIALIZATION
iLowcut (optional) - lowcut filter on the output, If this is 0, it will default
	to 30Hz. If it is between 0 and 20, it will be limited to 20Hz. The upper
	limit is samplerate / 4
	(default: 0)

PERFORMANCE
aOutL, aOutR - The distorted output signals. Even at no distortion the signals
	are slightly coloured
aInL, aInR - The audio input signals
kDist - The amount of distortion, this is limited to the range of 0 to 1
kCross (optional) - The crossover frequency. Below that frequency the raw
	signal is heard, above it the distorted signal is heard. At 0 this will
	default to 90Hz. Between 0 and 40, it will be limited to 40. the upper
	limit is the samplerate / 4
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_hardy_s, aa, aakOo
	aInL, aInR, kDist, kCross, iLowcut xin

	; Initialisation and setup
	aOutL init 0 ; left audio output
	aOutR init 0 ; Right audio output

	; Now run the mono distortion on both inputs
	aOutL = m_sg_hardy_m(aInL, kDist, kCross, iLowcut)
	aOutR = m_sg_hardy_m(aInR, kDist, kCross, iLowcut)

	; Output the audio signals
	xout(aOutL, aOutR)
endop
