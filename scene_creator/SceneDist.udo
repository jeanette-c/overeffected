/*
SceneDist - Calculate distance-based factors

DESCRIPTION
This opcode will calculate high frequency damping and volume decrease based
on a distance in meters and a few basic constants.

SYNTAX
iVolFac, iLpf SceneDist iDistance[, iSpeedOfSound, iHumidity, iRefDist]
kVolFac, kLpf SceneDist kDistance[, iSpeedOfSound, iHumidity, iRefDist]

INITIALIZATION
iVolFac - Linear volume factor, between 0 and 1
iLpf - Lowpass filter cutoff frequency in Hz
iDistance - Distance between listener and source in meters
iSpeedOfSound (optional) - Speed of sound. If this value is left at its
	default of -1, then the opcode will check the Csound channel
	Config.SoundSpeed. If this too is 0, 343 will be chosen
	(default: -1)
iHumidity (optional) - The relative humidity, between 0 and 1. If this value
	is left its default of -1, the opcode will first check the Csound channel
	Config.Humidity. If this is not set, the default humidity is 0.
	(default: -1)
iRefDist (optional) - The reference distance at which all sound source
	parameters, volume and brightness, are at nominal values. If this is left
	at its default of -1, the opcode will check the Csound channel
	Config.RefDist. If this is 0, it will set the reference distance to 1
	(default: -1)

PERFORMANCE
kVolFac - Linear volume factor, between 0 and 1
kLpf - Lowpass filter cutoff frequency in Hz
kDistance - Distance between listener and source in meters

CREDITS
Author: Jeanette C.
*/

opcode SceneDist, ii, ijjj
	iDistance, iSpeedOfSound, iHumidity, iRefDist xin

	; Check the inputs
	if (iSpeedOfSound <0) then
		if (chnget:i("Config.SoundSpeed") == 0) then
			iSpeedOfSound = 343
		else
			iSpeedOfSound = chnget:i("Config.SoundSpeed")
		endif
	endif

	if (iHumidity <0) then
		iHumidity = chnget:i("Config.Humidity")
	endif

	if (iRefDist <0) then
		if (chnget:i("Config.RefDist") == 0) then
			iRefDist = 1
		else
			iRefDist = chnget:i("Config.RefDist")
		endif
	endif

	iDistance = limit:i(abs:i(iDistance), iRefDist, (iRefDist * 2^12))

	; Calculate the outputs
	iVolFac init iRefDist / (iDistance * (1 + 0.01 * iHumidity))
	iLpf init 20000 / ((iDistance + iRefDist)^(.75) * (1 + 0.00005 * iHumidity))

	; Output the values
	xout(iVolFac, iLpf)
endop

opcode SceneDist, kk, kjjj
	kDistance, iSpeedOfSound, iHumidity, iRefDist xin

	; Check the inputs
	if (iSpeedOfSound <0) then
		if (chnget:i("Config.SoundSpeed") == 0) then
			iSpeedOfSound = 343
		else
			iSpeedOfSound = chnget:i("Config.SoundSpeed")
		endif
	endif

	if (iHumidity <0) then
		iHumidity = chnget:i("Config.Humidity")
	endif

	if (iRefDist <0) then
		if (chnget:i("Config.RefDist") == 0) then
			iRefDist = 1
		else
			iRefDist = chnget:i("Config.RefDist")
		endif
	endif

	kDistance = limit:k(abs:k(kDistance), iRefDist, (iRefDist * 2^12))

	; Set up the output values
	kVolFac init 0
	kLpf init 0

	; Calculate the outputs
	kVolFac = iRefDist / (kDistance * (1 + 0.01 * iHumidity))
	kLpf = 20000 / ((kDistance + iRefDist)^(.75) * (1 + 0.00005 * iHumidity))

	; Output the values
	xout(kVolFac, kLpf)
endop
