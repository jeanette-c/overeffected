/*
m_formant - A formant filter

DESCRIPTION
m_formant is a formant filter, imprinting vowel type characteristics on an
audio input. It allows to create all unique three vowel "words" (see the
kvowel parameter).

SYNTAX
aout m_formant knote, kkeytrack, ain, kresonance, kregister, kvowel

INITIALIZATION

PERFORMANCE
knote - MIDI notenumber (0-127), this is a k-rate parameter to allow for
		portamento
kkeytrack - Keytracking of the formant/vowel of the filter. 0 is no keytracking
		1 is normal (100%) keytracking and -1 is -100%, i.e. reverted keyboard
ain - Audio input signal
kresonance - Resonance/mixing of the vocal filter 0-1
kregister - Vocal register or type (bass, tenor, countertenor, alto and
		soprano) between 0-4
kvowel - Formant/vowel of the filter 0-31
		a e i o u a e o u e i a o u i e o a i u e o i a u e a o i u a o

CREDITS
Author: Jeanette C., thanks to the Csound developers and contributors to
make this possible!
*/

opcode m_formant, a, kkakkk
	knote, kkeytrack, ain, kresonance, kregister, kvowel xin

	; Setup and innitialisation - limit and safeguard the parameters
	knote = limit:k(knote, 0, 127)
	kkeytrack = limit:k(kkeytrack, -1, 1)
	kresonance = limit:k(kresonance, 0, 1)
	kregister = limit:k(kregister, 0, 4)
	kvowel = limit:k(kvowel, 0, 31)

	; Create the function table
	ifnfreq = ftgenonce(0, 0, -125, -2, 600, 1040, 2250, 2450, 2750, 650, \
		1080, 2650, 2900, 3250, 660, 1120, 2750, 3000, 3350, 800, 1150, 2800, \
		3500, 4950, 800, 1150, 2900, 3900, 4950, 400, 1620, 2400, 2800, 3100, \
		400, 1700, 2600, 3200, 3580, 440, 1800, 2700, 3000, 3300, 400, 1600, \
		2700, 3300, 4950, 350, 2000, 2800, 3600, 4950, 250, 1750, 2600, 3050, \
		3340, 290, 1870, 2800, 3250, 3540, 270, 1850, 2900, 3350, 3590, 350, \
		1700, 2700, 3700, 4950, 270, 2140, 2950, 3900, 4950, 400, 750, 2400, \
		2600, 2900, 400, 800, 2600, 2800, 3000, 430, 820, 2700, 3000, 3300, \
		450, 800, 2830, 3500, 4950, 450, 800, 2830, 3800, 4950, 350, 600, \
		2400, 2675, 2950, 350, 600, 2700, 2900, 3300, 370, 630, 2750, 3000, \
		3400, 325, 700, 2530, 3500, 4950, 325, 700, 2700, 3800, 4950)
	ifnamp = ftgenonce(0, 0, -125, -2, 0, -7, -9, -9, -20, 0, -6, -7, -8, -22, \
		0, -6, -23, -24, -38, 0, -4, -20, -36, -60, 0, -6, -32, -20, -50, 0, \
		-12, -9, -12, -18, 0, -14, -12, -14, -20, 0, -14, -18, -20, -20, 0, \
		-24, -30, -35, -60, 0, -20, -15, -40, -56, 0, -30, -16, -22, -28, 0, \
		-15, -18, -20, -30, 0, -24, -24, -36, -36, 0, -20, -30, -36, -60, 0, \
		-12, -26, -26, -44, 0, -11, -21, -20, -40, 0, -10, -12, -12, -26, 0, \
		-10, -26, -22, -34, 0, -9, -16, -28, -550, -11, -22, -22, -50, 0, \
		-20, -32, -28, -36, 0, -20, -17, -14, -26, 0, -20, -23, -30, -34, 0, \
		-12, -30, -40, -64, 0, -16, -35, -40, -60)
	ifnbw = ftgenonce(0, 0, -125, -2, 60, 70, 110, 120, 130, 80, 90, 120, \
		130, 140, 80, 90, 120, 130, 140, 80, 90, 120, 130, 140, 80, 90, 120, \
		130, 140, 40, 80, 100, 120, 120, 70, 80, 100, 120, 120, 70, 80, 100, \
		120, 120, 60, 80, 120, 150, 200, 60, 100, 120, 150, 200, 60, 90, 100, \
		120, 120, 40, 90, 100, 120, 120, 40, 90, 100, 120, 120, 50, 100, 120, \
		150, 200, 60, 90, 100, 120, 120, 40, 80, 100, 120, 120, 70, 80, 100, \
		130, 135, 40, 80, 100, 120, 120, 70, 80, 100, 130, 135, 40, 80, 100, \
		120, 120, 40, 80, 100, 120, 120, 40, 60, 100, 120, 120, 40, 60, 100, \
		120, 120, 50, 60, 170, 180, 200, 50, 60, 170, 180, 200)
	ifntrack = ftgenonce(0, 0, 128, -2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, \
		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, \
		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.25, 0.5, \
		0.75, 1, 1, 1, 1, 1, 1, 1, 1, 1.25, 1.5, 1.75, 2, 2, 2, 2, 2, 2, 2, \
		2.2, 2.4, 2.6, 2.8, 3, 3, 3, 3, 3, 3, 3, 3, 3.166667, 3.333333, 3.5, \
		3.666667, 3.833333, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, \
		4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4)
	ifnvowel = ftgenonce(0, 0, 32, -2, 0, 1, 2, 3, 4, 0, 1, 3, 4, 1, 2, 0, 3, \
		4, 2, 1, 3, 0, 2, 4, 1, 3, 2, 0, 4, 1, 0, 3, 2, 4, 0, 3)

	; Only process the audio if resonance not 0
	if (kresonance != 0) then
		; Find register index
		ktmpreg = kregister + (knote * kkeytrack)
		krealreg limit ktmpreg, 1, 128
		
		; Find vowel indices
		ktmpvowel = kvowel
		klovowel = floor(ktmpvowel)
		khivowel = klovowel + 1
		kfracvowel = frac(ktmpvowel)
		
		; Retrieve register and vowel lookup values
		ktruereg table krealreg, ifntrack, 0, 0, 0
		klotruereg = floor(ktruereg)
		khitruereg = klotruereg + 1
		kfractruereg = frac(ktruereg)

		klotruevowel table klovowel, ifnvowel, 0, 0, 0
		khitruevowel table khivowel, ifnvowel, 0, 0, 0
		
		; Retrieve low vowel from low register
		kllvowel1 table (klotruevowel * 25 + klotruereg * 5)+1, ifnfreq, 0, 0, 0
		kllvowel2 table (klotruevowel * 25 + klotruereg * 5)+2, ifnfreq, 0, 0, 0
		kllvowel3 table (klotruevowel * 25 + klotruereg * 5)+3, ifnfreq, 0, 0, 0
		kllvowel4 table (klotruevowel * 25 + klotruereg * 5)+4, ifnfreq, 0, 0, 0
		kllvowel5 table (klotruevowel * 25 + klotruereg * 5)+5, ifnfreq, 0, 0, 0
		kllamp1 table (klotruevowel * 25 + klotruereg * 5)+1, ifnamp, 0, 0, 0
		kllamp2 table (klotruevowel * 25 + klotruereg * 5)+2, ifnamp, 0, 0, 0
		kllamp3 table (klotruevowel * 25 + klotruereg * 5)+3, ifnamp, 0, 0, 0
		kllamp4 table (klotruevowel * 25 + klotruereg * 5)+4, ifnamp, 0, 0, 0
		kllamp5 table (klotruevowel * 25 + klotruereg * 5)+5, ifnamp, 0, 0, 0
		kllbw1 table (klotruevowel * 25 + klotruereg * 5)+1, ifnbw, 0, 0, 0
		kllbw2 table (klotruevowel * 25 + klotruereg * 5)+2, ifnbw, 0, 0, 0
		kllbw3 table (klotruevowel * 25 + klotruereg * 5)+3, ifnbw, 0, 0, 0
		kllbw4 table (klotruevowel * 25 + klotruereg * 5)+4, ifnbw, 0, 0, 0
		kllbw5 table (klotruevowel * 25 + klotruereg * 5)+5, ifnbw, 0, 0, 0

		; Retrieve low register, high vowel
		klhvowel1 table (khitruevowel * 25 + klotruereg * 5)+1, ifnfreq, 0, 0, 0
		klhvowel2 table (khitruevowel * 25 + klotruereg * 5)+2, ifnfreq, 0, 0, 0
		klhvowel3 table (khitruevowel * 25 + klotruereg * 5)+3, ifnfreq, 0, 0, 0
		klhvowel4 table (khitruevowel * 25 + klotruereg * 5)+4, ifnfreq, 0, 0, 0
		klhvowel5 table (khitruevowel * 25 + klotruereg * 5)+5, ifnfreq, 0, 0, 0
		klhamp1 table (khitruevowel * 25 + klotruereg * 5)+1, ifnamp, 0, 0, 0
		klhamp2 table (khitruevowel * 25 + klotruereg * 5)+2, ifnamp, 0, 0, 0
		klhamp3 table (khitruevowel * 25 + klotruereg * 5)+3, ifnamp, 0, 0, 0
		klhamp4 table (khitruevowel * 25 + klotruereg * 5)+4, ifnamp, 0, 0, 0
		klhamp5 table (khitruevowel * 25 + klotruereg * 5)+5, ifnamp, 0, 0, 0
		klhbw1 table (khitruevowel * 25 + klotruereg * 5)+1, ifnbw, 0, 0, 0
		klhbw2 table (khitruevowel * 25 + klotruereg * 5)+2, ifnbw, 0, 0, 0
		klhbw3 table (khitruevowel * 25 + klotruereg * 5)+3, ifnbw, 0, 0, 0
		klhbw4 table (khitruevowel * 25 + klotruereg * 5)+4, ifnbw, 0, 0, 0
		klhbw5 table (khitruevowel * 25 + klotruereg * 5)+5, ifnbw, 0, 0, 0

		; Retrieve high register, low vowel
		khlvowel1 table (klotruevowel * 25 + khitruereg * 5)+1, ifnfreq, 0, 0, 0
		khlvowel2 table (klotruevowel * 25 + khitruereg * 5)+2, ifnfreq, 0, 0, 0
		khlvowel3 table (klotruevowel * 25 + khitruereg * 5)+3, ifnfreq, 0, 0, 0
		khlvowel4 table (klotruevowel * 25 + khitruereg * 5)+4, ifnfreq, 0, 0, 0
		khlvowel5 table (klotruevowel * 25 + khitruereg * 5)+5, ifnfreq, 0, 0, 0
		khlamp1 table (klotruevowel * 25 + khitruereg * 5)+1, ifnamp, 0, 0, 0
		khlamp2 table (klotruevowel * 25 + khitruereg * 5)+2, ifnamp, 0, 0, 0
		khlamp3 table (klotruevowel * 25 + khitruereg * 5)+3, ifnamp, 0, 0, 0
		khlamp4 table (klotruevowel * 25 + khitruereg * 5)+4, ifnamp, 0, 0, 0
		khlamp5 table (klotruevowel * 25 + khitruereg * 5)+5, ifnamp, 0, 0, 0
		khlbw1 table (klotruevowel * 25 + khitruereg * 5)+1, ifnbw, 0, 0, 0
		khlbw2 table (klotruevowel * 25 + khitruereg * 5)+2, ifnbw, 0, 0, 0
		khlbw3 table (klotruevowel * 25 + khitruereg * 5)+3, ifnbw, 0, 0, 0
		khlbw4 table (klotruevowel * 25 + khitruereg * 5)+4, ifnbw, 0, 0, 0
		khlbw5 table (klotruevowel * 25 + khitruereg * 5)+5, ifnbw, 0, 0, 0

		; Retrieve high register, high vowel
		khhvowel1 table (khitruevowel * 25 + khitruereg * 5)+1, ifnfreq, 0, 0, 0
		khhvowel2 table (khitruevowel * 25 + khitruereg * 5)+2, ifnfreq, 0, 0, 0
		khhvowel3 table (khitruevowel * 25 + khitruereg * 5)+3, ifnfreq, 0, 0, 0
		khhvowel4 table (khitruevowel * 25 + khitruereg * 5)+4, ifnfreq, 0, 0, 0
		khhvowel5 table (khitruevowel * 25 + khitruereg * 5)+5, ifnfreq, 0, 0, 0
		khhamp1 table (khitruevowel * 25 + khitruereg * 5)+1, ifnamp, 0, 0, 0
		khhamp2 table (khitruevowel * 25 + khitruereg * 5)+2, ifnamp, 0, 0, 0
		khhamp3 table (khitruevowel * 25 + khitruereg * 5)+3, ifnamp, 0, 0, 0
		khhamp4 table (khitruevowel * 25 + khitruereg * 5)+4, ifnamp, 0, 0, 0
		khhamp5 table (khitruevowel * 25 + khitruereg * 5)+5, ifnamp, 0, 0, 0
		khhbw1 table (khitruevowel * 25 + khitruereg * 5)+1, ifnamp, 0, 0, 0
		khhbw2 table (khitruevowel * 25 + khitruereg * 5)+2, ifnamp, 0, 0, 0
		khhbw3 table (khitruevowel * 25 + khitruereg * 5)+3, ifnamp, 0, 0, 0
		khhbw4 table (khitruevowel * 25 + khitruereg * 5)+4, ifnamp, 0, 0, 0
		khhbw5 table (khitruevowel * 25 + khitruereg * 5)+5, ifnamp, 0, 0, 0

		; Add the retrieved values with proper weight (use the fractional
		; register and vowel numbers for that)
		; final_value = (start_value + fractional_weight * (end_value - start_value)
		; first weight values in the low register, then in the high register
		; and then between the low and high register.
		klvowel1 = (kllvowel1 + kfracvowel * (klhvowel1 - kllvowel1))
		khvowel1 = (khlvowel1 + kfracvowel * (khhvowel1 - khlvowel1))
		kvowel1 = (klvowel1 + kfractruereg * (khvowel1 - klvowel1))
		klvowel2 = (kllvowel2 + kfracvowel * (klhvowel2 - kllvowel2))
		khvowel2 = (khlvowel2 + kfracvowel * (khhvowel2 - khlvowel2))
		kvowel2 = (klvowel2 + kfractruereg * (khvowel2 - klvowel2))
		klvowel3 = (kllvowel3 + kfracvowel * (klhvowel3 - kllvowel3))
		khvowel3 = (khlvowel3 + kfracvowel * (khhvowel3 - khlvowel3))
		kvowel3 = (klvowel3 + kfractruereg * (khvowel3 - klvowel3))
		klvowel4 = (kllvowel4 + kfracvowel * (klhvowel4 - kllvowel4))
		khvowel4 = (khlvowel4 + kfracvowel * (khhvowel4 - khlvowel4))
		kvowel4 = (klvowel4 + kfractruereg * (khvowel4 - klvowel4))
		klvowel5 = (kllvowel5 + kfracvowel * (klhvowel5 - kllvowel5))
		khvowel5 = (khlvowel5 + kfracvowel * (khhvowel5 - khlvowel5))
		kvowel5 = (klvowel5 + kfractruereg * (khvowel5 - klvowel5))

		klamp1 = (kllamp1 + kfracvowel * (klhamp1 - kllamp1))
		khamp1 = (khlamp1 + kfracvowel * (khhamp1 - khlamp1))
		kamp1 = (klamp1 + kfractruereg * (khamp1 - klamp1))
		klamp2 = (kllamp2 + kfracvowel * (klhamp2 - kllamp2))
		khamp2 = (khlamp2 + kfracvowel * (khhamp2 - khlamp2))
		kamp2 = (klamp2 + kfractruereg * (khamp2 - klamp2))
		klamp3 = (kllamp3 + kfracvowel * (klhamp3 - kllamp3))
		khamp3 = (khlamp3 + kfracvowel * (khhamp3 - khlamp3))
		kamp3 = (klamp3 + kfractruereg * (khamp3 - klamp3))
		klamp4 = (kllamp4 + kfracvowel * (klhamp4 - kllamp4))
		khamp4 = (khlamp4 + kfracvowel * (khhamp4 - khlamp4))
		kamp4 = (klamp4 + kfractruereg * (khamp4 - klamp4))
		klamp5 = (kllamp5 + kfracvowel * (klhamp5 - kllamp5))
		khamp5 = (khlamp5 + kfracvowel * (khhamp5 - khlamp5))
		kamp5 = (klamp5 + kfractruereg * (khamp5 - klamp5))

		klbw1 = (kllbw1 + kfracvowel * (klhbw1 - kllbw1))
		khbw1 = (khlbw1 + kfracvowel * (khhbw1 - khlbw1))
		kbw1 = (klbw1 + kfractruereg * (khbw1 - klbw1))
		klbw2 = (kllbw2 + kfracvowel * (klhbw2 - kllbw2))
		khbw2 = (khlbw2 + kfracvowel * (khhbw2 - khlbw2))
		kbw2 = (klbw2 + kfractruereg * (khbw2 - klbw2))
		klbw3 = (kllbw3 + kfracvowel * (klhbw3 - kllbw3))
		khbw3 = (khlbw3 + kfracvowel * (khhbw3 - khlbw3))
		kbw3 = (klbw3 + kfractruereg * (khbw3 - klbw3))
		klbw4 = (kllbw4 + kfracvowel * (klhbw4 - kllbw4))
		khbw4 = (khlbw4 + kfracvowel * (khhbw4 - khlbw4))
		kbw4 = (klbw4 + kfractruereg * (khbw4 - klbw4))
		klbw5 = (kllbw5 + kfracvowel * (klhbw5 - kllbw5))
		khbw5 = (khlbw5 + kfracvowel * (khhbw5 - khlbw5))
		kbw5 = (klbw5 + kfractruereg * (khbw5 - klbw5))

		; Apply the filters
		a1 butbp ain*db(kamp1), kvowel1, kbw1
		a2 butbp ain*db(kamp2), kvowel2, kbw2
		a3 butbp ain*db(kamp3), kvowel3, kbw3
		a4 butbp ain*db(kamp4), kvowel4, kbw4
		a5 butbp ain*db(kamp5), kvowel5, kbw5

		; Create the audio output of the filter
		aout = dcblock((ain * (1-kresonance) + kresonance * (a1 + a2 + a3 + a4 + a5)))
		goto Output
	else
		aout = ain
		goto Output
	endif

Output:
	xout aout
endop
