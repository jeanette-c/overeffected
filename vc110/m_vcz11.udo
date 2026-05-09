/*
m_vcz11 - An 11-band vocoder with formant shift and variable Q (ZDF version)

DESCRIPTION
The m_vcz11 is an 11-band channel vocoder, based on the classic implementation
with bandpass filters. It has variable Q or bandwidth, a format shift, optional
internal noise for the highest band and can be used as a filterbank for
either the carrier or the modulator. The band frequencies itself are fixed.
Frequencies are:
100Hz, 225Hz, 330Hz, 470Hz, 700Hz, 1030Hz, 1500Hz, 2280Hz, 3300Hz, 4700Hz and
9000Hz
This version of the vocoder is based on the ZDF (zero delay) 2-pole filter.

SYNTAX
aOut m_vcz11 aCarrier, aModulator, kQ, kFormantShift, kInternalNoise [, kMode]

INITIALIZATION

PERFORMANCE
aCarrier - The carrier signal, the audio that gives the timbre
aModulator - The modulator signal, usually a voice
aOut - The audio output from the vocoder, this depends on kMode
kQ - The Q of the bandpass filters, allowed values between 8 to 24.
kFormantShift - Formant shift in Hz, good values are -500 to +500, the formant
	shift works by linearly changing the centre frequencies of the modulator
	filterbank.
kInternalNoise - Whether or not to use the internal noise for the highest band
	or the filtered band from the original modulator input.
	0 = original modulator band
	1 = internal noise band
kMode (optional) - Mode of operations, the default is 0
	0 = classic vocoder
	1 = filtered output of the carrier
	2 = filtered output of the modulator

CREDITS
Author: Jeanette C.
*/

opcode m_vcz11, a, aakkkO
	aCarrier, aModulator, kQ, kShift, kIntNoise, kMode xin

	; Set the filter type/mode (3 = unity bandpass, 4 = normal bandpass, 6 = peak)
	kType init 3
	kQ = limit:k(kQ, 8, 24)
	
	; Set up arrays for the vocoder bands and frequencies
	aCarBands[] init 11 ; the carrier bands
	aModBands[] init 11 ; The modulator bands
	aVocBands[] init 11 ; The vocoded bands
	aOut init 0 ; the output signal
	iFreqs[] = fillarray(100, 225, 330, 470, 700, 1030, 1500, 2280, 3300, 4700, 9000)

	; Create an internal noise source for the highest band
	aNoise = noise(.1, 0)

	aCarBands[0] = zdf_2pole(aCarrier, iFreqs[0], kQ, kType)
	aCarBands[1] = zdf_2pole(aCarrier, iFreqs[1], kQ, kType)
	aCarBands[2] = zdf_2pole(aCarrier, iFreqs[2], kQ, kType)
	aCarBands[3] = zdf_2pole(aCarrier, iFreqs[3], kQ, kType)
	aCarBands[4] = zdf_2pole(aCarrier, iFreqs[4], kQ, kType)
	aCarBands[5] = zdf_2pole(aCarrier, iFreqs[5], kQ, kType)
	aCarBands[6] = zdf_2pole(aCarrier, iFreqs[6], kQ, kType)
	aCarBands[7] = zdf_2pole(aCarrier, iFreqs[7], kQ, kType)
	aCarBands[8] = zdf_2pole(aCarrier, iFreqs[8], kQ, kType)
	aCarBands[9] = zdf_2pole(aCarrier, iFreqs[9], kQ, kType)

	; Analyse the modulator
	aModBands[0] = zdf_2pole(aModulator, iFreqs[0], kQ, kType)
	aModBands[1] = zdf_2pole(aModulator, iFreqs[1], kQ, kType)
	aModBands[2] = zdf_2pole(aModulator, iFreqs[2], kQ, kType)
	aModBands[3] = zdf_2pole(aModulator, (iFreqs[3] + kShift), kQ, kType)
	aModBands[4] = zdf_2pole(aModulator, (iFreqs[4] + kShift), kQ, kType)
	aModBands[5] = zdf_2pole(aModulator, (iFreqs[5] + kShift), kQ, kType)
	aModBands[6] = zdf_2pole(aModulator, (iFreqs[6] + kShift), kQ, kType)
	aModBands[7] = zdf_2pole(aModulator, (iFreqs[7] + kShift), kQ, kType)
	aModBands[8] = zdf_2pole(aModulator, (iFreqs[8] + kShift), kQ, kType)
	aModBands[9] = zdf_2pole(aModulator, iFreqs[9], kQ, kType)
	aModBands[10] = zdf_2pole((aModulator * 1.2), iFreqs[10], kQ, kType)

	; Generate the output signal according the the mode
	if (kMode == 0) then ; Vocoder
		aVocBands[0] = balance(aCarBands[0], aModBands[0], 20)
		aVocBands[1] = balance(aCarBands[1], aModBands[1], 20)
		aVocBands[2] = balance(aCarBands[2], aModBands[2], 20)
		aVocBands[3] = balance(aCarBands[3], aModBands[3], 20)
		aVocBands[4] = balance(aCarBands[4], aModBands[4], 20)
		aVocBands[5] = balance(aCarBands[5], aModBands[5], 20)
		aVocBands[6] = balance(aCarBands[6], aModBands[6], 20)
		aVocBands[7] = balance(aCarBands[7], aModBands[7], 20)
		aVocBands[8] = balance(aCarBands[8], aModBands[8], 20)
		aVocBands[9] = balance(aCarBands[9], aModBands[9], 20)

		if (kIntNoise == 0) then
			aVocBands[10] = aModBands[10]
		else
			aCarBands[10] = zdf_2pole(aNoise, iFreqs[10], kQ, kType)
			aVocBands[10] = balance(aCarBands[10], aModBands[10], 20)
		endif

		; aOut = sum(aVocBands[0], aVocBands[1], aVocBands[2], aVocBands[3], aVocBands[4], aVocBands[5], aVocBands[6], aVocBands[7], aVocBands[8], aVocBands[9], aVocBands[10])
		aOut = sumarray(aVocBands)
	elseif (kMode == 1) then ; filter the carrier
		aCarBands[10] = zdf_2pole(aCarrier, iFreqs[10], kQ, kType)
		; aOut = sum(aCarBands[0], aCarBands[1], aCarBands[2], aCarBands[3], aCarBands[4], aCarBands[5], aCarBands[6], aCarBands[7], aCarBands[8], aCarBands[9], aCarBands[10])
		aOut = sumarray(aCarBands)
	else ; filter the modulator
		; aOut = sum(aModBands[0], aModBands[1], aModBands[2], aModBands[3], aModBands[4], aModBands[5], aModBands[6], aModBands[7], aModBands[8], aModBands[9], aModBands[10])
		aOut = sumarray(aModBands)
	endif

	; Fade in the volume to avoid a very high peak
	kVol = linseg(0, .02, 0, .01, 1, p3-.03, 1)
	aOut *= kVol

	xout(aOut)
endop
