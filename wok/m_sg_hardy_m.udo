/*
m_sg_hardy_m - Mono distortion

DESCRIPTION
This is a mono distortion, well suited to drums and percussion, but also other
sound sources.

SYNTAX
aOut m_sg_hardy_m aIn, kDist[, kCross, iLowcut]

INITIALIZATION
iLowcut (optional) - lowcut filter on the output, If this is 0, it will default
	to 30Hz. If it is between 0 and 20, it will be limited to 20Hz. The upper
	limit is samplerate / 4
	(default: 0)

PERFORMANCE
aOut - The distorted output signal. Even at no distortion the signal is
	slightly coloured
aIn - The audio input signal
kDist - The amount of distortion, this is limited to the range of 0 to 1
kCross (optional) - The crossover frequency. Below that frequency the raw
	signal is heard, above it the distorted signal is heard. At 0 this will
	default to 90Hz. Between 0 and 40, it will be limited to 40. the upper
	limit is the samplerate / 4
	(default: 0)

CREDITS
Author: Jeanette C.
*/

opcode m_sg_hardy_m, a, akOo
	aIn, kDist, kCross, iLowcut xin

	; Initialisation and setup
	aOut init 0 ; the output signal
	kDist = limit:k(kDist, 0, 1)
	
	; Set the crossover frequency
	if (kCross <= 0) then
		kCross = 90
	elseif (kCross <= 40) then
		kCross = 40
	else
		kCross = limit:k(kCross, 40, (sr / 4))
	endif

	; Set the lowcut frequency
	if (iLowcut <= 0) then
		iLowcut = 30
	elseif (iLowcut <= 20) then
		iLowcut = 20
	else
		iLowcut = limit:i(iLowcut, 20, (sr / 4))
	endif

	; Set the power parameter for powershape
	kPower = linlin:k(kDist, 1, (1/1024))

	; Volume adjustment
	kAmp = bpf:k(kPower, (1/1024), .532, (1/128), .535, (1/64), .545, \
		(1/32), .559, (1/16), .604, (1/8), .715, (1/4), .756, (1/2), .881, \
		(3/4), 1.027, 1, 1.156)
	
	; Now distort the audio
	aDistort = powershape(aIn, kPower)

	; Clip and highpass the distorted signal
	aClip = clip(atonex(aDistort, (kCross / 3), 4), 1, 1, 1)

	; Lowpass filter the raw input
	aLowpass = tonex(aIn, (kCross * 3), 4)

	; Mix the filtered signals and adjust the amplitude/volume
	aMix = (aClip + aLowpass) * kAmp

	; finally apply the lowcut filter
	aOut = atonex(aMix, iLowcut, 4)

	; Output the distorted audio signal
	xout(aOut)
endop
