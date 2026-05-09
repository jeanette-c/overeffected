/*
ScenePan - Perform stereo panning based on 2d coordinates

DESCRIPTION
This opcode performs stereo panning based on the 2d coordinates of the listener
and the audio source. It optionally applies volume decrease and high
frequency loss based on distance, as well as the Doppler effect for the k-rate
version.
This opcode requires the UDO SceneDist and SceneGetListener .

SYNTAX
aOutL, aOutR ScenePan aIn, iSourceX, iSourceY[, iRealism]
aOutL, aOutR ScenePan aIn, kSourceX, kSourceY[, iRealism]

INITIALIZATION
iSourceX, iSourceY - x and y coordinates of the audio source in meters
iRealism (optional) - If this is set then certain realistic effects will be
	applied: a decrease in volume, loss of high frequencies and delay based
	on the distance
	0 = Don't use realism
	1 = Use realism
	(default: 0)

PERFORMANCE
aOutL, aOutR - The audio outputs
aIn - The monaural audio input
kSourceX, kSourceY - x and y coordinates of the audio source in meters

CREDITS
Author: Jeanette C.
*/

opcode ScenePan, aa, aiio
	aIn, iSourceX, iSourceY, iRealism xin
	
	; Initialisation and setup
	iRealism = round:i(limit:i(iRealism, 0, 1))
	aPostIn init 0 ; input after realism processing
	aOutL init 0 ; left audio output
	aOutR init 0 ; right audio output

	; Get the listener coordinates
	iListenerX, iListenerY SceneGetListener

	; Calculate the distances
	iDistX = iSourceX - iListenerX
	iDistY = abs:i(iSourceY - iListenerY)
	iDist = sqrt(iDistX^2 + iDistY^2)
	
	; Now calculate the pan
	if ((iDistX == 0) && (iDistY == 0)) then ; special case
		iPan = .5
	else
		iSine = iDistX / sqrt(iDistX^2 + iDistY^2)
		iPan = linlin:i(iSine, 0, 1, -1, 1)
	endif

	; Apply realism if desired
	if (iRealism >0) then
		; Get the speed of sound
		if (chnget:i("Config.SoundSpeed") == 0) then
			iSpeedOfSound = 343
		else
			iSpeedOfSound = chnget:i("Config.SoundSpeed")
		endif

		; Calculate the delay time and volume and frequency loss
		iDelTime = iDist / iSpeedOfSound
		iVolFac, iLpf SceneDist iDist
		
		; Now apply it
		aPostIn = butterlp(delay((aIn * iVolFac), iDelTime), iLpf)
	else
		aPostIn = aIn
	endif

	; Finally pan the audio
	aOutL, aOutR pan2 aPostIn, iPan

	; Output the audio
	xout(aOutL, aOutR)
endop

opcode ScenePan, aa, akko
	aIn, kSourceX, kSourceY, iRealism xin
	
	; Initialisation and setup
	iRealism = round:i(limit:i(iRealism, 0, 1))
	aPostIn init 0 ; input after realism processing
	aOutL init 0 ; left audio output
	aOutR init 0 ; right audio output

	; Get the listener coordinates
	kListenerX, kListenerY SceneGetListener

	; Calculate the distances
	kDistX = kSourceX - kListenerX
	kDistY = abs:k(kSourceY - kListenerY)
	kDist = sqrt(kDistX^2 + kDistY^2)
	
	; Now calculate the pan
	if ((kDistX == 0) && (kDistY == 0)) then ; special case
		kPan = .5
	else
		kSine = kDistX / kDist
		kPan = linlin:k(kSine, 0, 1, -1, 1)
	endif

	; Apply realism if desired
	if (iRealism >0) then
		; Get the speed of sound
		if (chnget:i("Config.SoundSpeed") == 0) then
			iSpeedOfSound = 343
		else
			iSpeedOfSound = chnget:i("Config.SoundSpeed")
		endif

		; Calculate the delay time and volume and frequency loss
		kDelTime = kDist / iSpeedOfSound * 1000
		kVolFac, kLpf SceneDist kDist

		; Doppler effect
		aDoppler = doppler(aIn, kDist, 0, iSpeedOfSound)
		
		; Now apply it
		aPostIn = butterlp(vdelay((aDoppler * kVolFac), kDelTime, 5000), kLpf)
	else
		aPostIn = aIn
	endif

	; Finally pan the audio
	aOutL, aOutR pan2 aPostIn, kPan

	; Output the audio
	xout(aOutL, aOutR)
endop
