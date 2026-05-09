<CsoundSynthesizer>
<CsOptions>
-o dac -+rtaudio=jack -B1024 -b256 -m2
</CsOptions>
; ==============================================
<CsInstruments>

sr	=	48000
ksmps	=	1
nchnls	=	2
0dbfs	=	1

; Some global settings for the FFT and wavetable size
gifftsize init 2048
giwinsize init gifftsize

instr 1	
	kfreeze init 0
	kblur init 0
	ktrace init 0
	iovr init gifftsize / 16
	iwintype init 1
	iblurtime init .04
	Sinputfile strget 1
	kplayback init 1
	know times
	kfdone init 0
	iwrite_mode init 1
	prints "\nf=forwards r=backwards p=pause b=blur l=limit bins z=freeze q=quit"
	ain1 diskin2 Sinputfile, kplayback, 0, 1
	fsigin pvsanal ain1, gifftsize, iovr, giwinsize, iwintype

	; tracing
	kbins[] init gifftsize / 2 + 1
	kres, kpress sensekey
	if kpress == 1 then
		if (kres == 66) || (kres == 98) then
			if kblur == 0 then
				printks "\nBlurring audio, press b to unblur...", 1/kr
				kblur = 1
			else
				printks "\nUnblurring audio...", 1/kr
				kblur = 0
			endif
		elseif (kres == 90) || (kres == 122) then
			if kfreeze == 1 then
				kfreeze = 0
			else
				kfreeze = 1
			endif
		elseif (kres == 81) || (kres == 113) then
			printks "\nExiting...", 1/kr
			event "i", 2, .2, .1
		elseif (kres == 82) || (kres == 114) then
			printks "\nReversing playback...", 1/kr
			kplayback = -1
		elseif (kres == 70) || (kres == 102) then
			printks "\nForwards playback...", 1/kr
			kplayback = 1
		elseif (kres == 76) || (kres == 108) then
			if ktrace == 0 then
				ktrace = 1
				printks "\nLimiting analysis to 192 strongest bands", 1/kr
			else
				ktrace = 0
				printks "\nUnlimited analysis...", 1/kr
			endif
		elseif (kres == 80) || (kres == 112) then
			if kplayback != 0 then
				kplaystate = kplayback
				printks "\nPausing, press p to resume...", 1/kr
				kplayback = 0
			else
				printks "\nResuming playback...", 1/kr
				kplayback = kplaystate
			endif
		endif
	endif

	if ktrace == 1 then
		fsigtrace, kbins pvstrace fsigin, 192
	else
		fsigtrace = fsigin
	endif

	if kblur == 1 then
		fsigblur pvsblur fsigtrace, iblurtime, iblurtime*1.25
	else
		if ktrace == 1 then ; without that there was silence
			fsigblur = fsigtrace
		else
			fsigblur = fsigin
		endif
	endif
	fsigout pvsfreeze fsigblur, kfreeze, kfreeze
	kfisready pvsftw fsigout, 3, 2
	if kfreeze == 0 then
		kfr, kamp pvspitch fsigout, .01
	else	
		if kfdone == 0 then
			if kfisready == 1 then
				tablew kfr, 0, 4, 0
				tablew kamp, 1, 4, 0
				tablew gifftsize, 2, 4, 0
				event "i", 3, 0, .1 ; create cleaned-up output
				kfdone = 1
			endif
		endif
	endif
	kchanged changed kfreeze
	kfisready init 0
	if kchanged == 1 then
		printks "\ntime: %f, amp: %f freq: %f", 1/kr, know, kamp, kfr
		printks "\nf=forwards r=backwards p=pause b=blur l=limit bins z=freeze q=quit", 1/kr
		if kfreeze == 0 then
			kfdone = 0
		endif
	endif

	aout pvsynth fsigout
	outs aout, aout
endin

instr 2
	exitnow
endin

instr 3
	ipitch table 0, 4, 0
	kharm init 1
	klastfreq init 0
	klastamp init 0
	kfreq init 0
	kamp init 0
	ilow init i(kharm)*ipitch
	ihigh init sr/2
	kndx init 0
	kfdone init 1
	Cloop:
		kfreq table kndx, 2, 0
		kamp table kndx, 3, 0
		if kharm <= 128 then
			if (kfreq >= (kharm * ipitch -5)) && (kfreq <= (kharm * ipitch + 5)) then
				if kamp > klastamp then
					klastamp = kamp
					tablew kamp, (kharm-1), 5, 0
				endif
			else ; Frequency out of karmonic range
				if kfreq > (kharm * ipitch + 5) then
					kharm = kharm + 1
					klastamp = 0
				endif
			endif ; frequency check
		endif ; all harmonics found
	loop_lt kndx, 1, k(gifftsize), Cloop
	if kfdone != 0 then
		ftsavek "harmonics.ftable", kfdone, 1, 5
		kfdone = 0
		event "i", 4, 0, 2
	endif
endin

instr 4
	ktrig init 1
	if ktrig == 1 then
		;kres system ktrig, "rm test_wavetable.wav"
		ktrig = 0
		printks "\nRemoved old file...", 1/kr
	else
		printks "\nCreating new file...", 1
		ipitch table 0, 4, 0
		aout adsynt2 0.5, ipitch, 1, 6, 5, 128
		fout "test_wavetable.wav", -1, aout
	endif
	ktrig = 0
endin

</CsInstruments>
; ==============================================
<CsScore>
f1 0 32768 10 1
f2 0 2048 -2 0
f3 0 2048 -2 0
f4 0 6 -2 0
f5 0 128 -2 0
f6 0 128 -7 1 128 129

i1 0 3600
e
</CsScore>
</CsoundSynthesizer>
