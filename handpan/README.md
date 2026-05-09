# Handpan, version 3 - A full Csound orchestra with a MIDI-playable handpan sound
This is an instrument designed for live playing. It works with MIDI. It is
partially physically modelled, based on a Rav Vast by Russian manufacturer
Rav Drum, but will serve as a normal handpan model as well.
It is written by Jeanette C.

The instrument does not require too much CPU. It was tested on one core of a
3GHz Pentium i5 on Linux, which didn't stress the system.

There are five settings you can change. Four of them are input and output
related, the last is the scale. To change anything you edit handpan.csd in the
editor of your choice. All lines beginning with a semicolon ';' are comments.
From the list you select a value by removing a semicolon. You must put a
semicolon before the previously chosen value. There is a default setting for
everything.

1. audio output system: first you choose the audio output system, the default is alsa. You have a choice of PortAudio (multi platform), JACK and ALSA (Linux), CoreAudio (Mac OS), mme (Windows).
2. MIDI input system: the default is ALSA sequencer. You have a choice of PortyMIDI (multi platform), alsa (ALSA raw MIDI) and alsaseq (Linux), cmidi (Mac OS CoreMIDI), mme and winmm (Windows).
3. MIDI input port: the default is a (for all). The value here is different for different systems. On most it's a single number. On alsaseq you can find client numbers with aconnect -li or a graphical patchbay. alsa (raw MIDI) requires a value like hw:0 You can find those with amidi -l (or perhaps a GUI patchbay). For the other systems - I think - the numbers simply start at 0 and go up.
4. Samplerate: the default is 48kHz (48000). In the line sr =  you can choose your samplerate. Most system probably default to 44100. If you don't know what you have, start with 44100 and see if either that or 48000 works.
5. Scale: the scale of the instrument, the default is B Kurd. Search for the word "SCALE" (all upper case). I tried to include all scales listed for Rav Drum instruments, including the Rav Vast and Rav Pan scales. You can find a list of all scale names and notes at the end of this file.

## How to adapt a scale
If you want to transpose a scale you need to change the respective
giNotes = ftgen(...)
line. Here's an example, transposing B RUS to D RUS. You always begin by
changing values from the fifth onwards. Here's the original B RUS scale
defintion:
giNotes = ftgen(0, 0, -9, -2, 47, 50, 54, 57, 61, 62, 64, 66, 69)
It has nine notes (-9) and begin on B2 (MIDI note 47). To transpose it to D
all notes need to move three semitones upwards. Thus 47 + 3 = 50. The next note
in B RUS is D (MIDI note 50). 50 + 3 = 53. And so on. The new D RUS scale
will look like this:
giNotes = ftgen(0, 0, -9, -2, 50, 53, 57, 60, 64, 65, 67, 69, 72)

Of course you can also define your own scales. As the instrument is built
C2 is MIDI note 36, C3 is 48, C4 is 60 and so on. You might find a conversion
tool from note name to MIDI note values to help you.

## MIDI Controls
The handpan responds to velocity, adjusting the volume and strike sound, i.e.
the hand or finger playing the instrument.
Turning the modwheel (MIDI CC 1) beyond halfway will change the striking sound
to something like knocking on the drum.
New in version 3 is some probability control. Moving the pitchbend will
increase probability of hitting another note. Using the expression pedal
(CC 11) will change the probability of any note being hit. The default setting
is to play notes with 100% probability.

## List of scales
There are Rav Vast and Rav Pan scales. The Rav Vast are tongue drums, with
freely vibrating tongues or tines. The Rav Pans are traditional handpans,
where the whole surface is made from one piece of metal.

### Rav Vast scales:
- B Golden Arcadia - B2 D#3 F#3 A#3 B3 C#4 F4 F#4 G#4
- D Celtic Minor - D3 A3 C4 D4 E4 F4 G4 A4 C5
- B Celtic Minor - B2 F#3 A3 B3 C#4 D4 E4 F#4 A4
- B RUS (Vav Universal Scale) - B2 D3 F#3 A3 C#4 D4 E4 F#4 A4
- G Pygmy - G2 C3 D3 D#3 G3 A#3 C4 D4 F4
- E Low Pygmy - E2 A2 B2 C3 E3 G3 A3 B3 D4
- B Arabian Night - B2 F#3 G3 A#3 B3 C#4 D4 F4 F#4
- F Astronaut - F2 C3 F3 G3 G#3 C4 D#4 F4 G4
- G Humayun - G2 G#2 B2 C3 D3 E3 F3 G#3 A3
- F# In Sen - F#3 G3 B3 C#4 E4 F#4 G4 B4 C#5 E5
- B Kurd - B2 F#3 G3 A3 B3 C#4 D4 E4 F#4 A4
- B Celtic Double Ding - A2 B2 F#3 A3 B3 C#4 D4 E4 F#4 A4
- A Marmara - A2 C#3 E3 G#3 A3 C#4 D#4 E4 G#4
- A Integral - A2 C3 E3 F3 G3 A3 B3 C4 E4
- B Major - B2 E3 F#3 G#3 A#3 B3 C#4 D#4 F#4
- G Minor Pentatonic - G2 D3 F3 G3 A#3 C4 D4 F4 G4
- B Onoleo - B2 F#3 G3 B3 D#4 E4 F#4 G4 B4
- C Golden Gate - C3 E3 G3 B3 C4 D4 F#4 G4 B4
- D Blues - D3 F3 G3 G#3 A3 C4 D4 F4 G4 G#4

### Rav Pan scales:
- D Hijaz - D3 A3 C4 D4 D#4 F#4 G4 A4 C5
- F Romanian Hijaz - F#3 B3 C#4 D4 F4 F#4 G#4 A4 B4 C#5 D5 F#5 F5
- E La Sirena - E3 G3 B3 C#4 D4 E4 F#4 G4 B4 C#5 D5 E5
