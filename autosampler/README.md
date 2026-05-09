# AutoSampler version 3.0 and DrumSampler version 1.0 - two full Csound orchestras to auto-sample MIDI instruments
This is a simple AutoSampler written in Csound.

An autosampler is a program that will send MIDI notes to an external synthesizer, either hard- or software, and record the corresponding sound for that note from the synthesizer. Thus, you can quickly "convert" a patch from a synthesizer into a handy sample library on your computer.

The autosampler consists of Csound instruments. To use it you should:
1. Choose your preferred audio and MIDI I/O in the CsOptions block
2. Set the required samplerate at the beginning of the CsInstruments section
3. Choose the sampler options down in the CsScore section.

## Contents of the AutoSampler package
As of version 3.0 there are three samplers:
- The classic autosampler, which is fully automatic. You just set it up and let it run.
- autosample_retune, which allows for a break at the specified intervals to retune your synthesizer. This is especially useful for sampling analogue synthesizer with bad or unstable keytracking. This instrument is also found in the autosampler.csd file. Just choose it in the score section at the bottom.
- drumsampler, which does not play notes. It listens to MID and starts recording once you play a sound. This is useful for drum machines. The drum sampler has no velocities, but allows for round robin. Just play a sound as many times as you like.

## Requirements
This has been tested with Csound version 6.15, but should also run on version 6.14.

## Features
- Mono or stereo sampling
- Adjustable note interval between recorded notes
- Support for multiple velocity layers
- Support for round robin (several version of the same key played at the same velocity)
- Automatically produces SFZ files to be loaded into many free and commercial samplers

## Instrument descriptions
### AutoSampler
This is the classic, fully automatic sampler, good for sampling hard- and software synthesizers with stable tuning.

### Usage
i"AutoSampler" 0 z Sname iNoteLength iFirstNote iLastNote iNoteInterval iVelocityLayers iRoundRobins iLeftAudioChannel iRightAudioChannel iMidiChannel

### Parameters
- Sname - The name of your instrument or library, i.e. "Guitar" or "MyCoolSound"
- iNoteLength - Time of the note length in seconds, i.e. how long the key should be held
- iFirstNote - The lowest MIDI note to play, e.g 36 a low C
- iLastNote - The last or highest MIDI note to be sampled, e.g 96 a high C
- iNoteInterval - The interval, in semitones, between sampled notes, e.g 3 means, record every third note
- iVelocityLayers - The number of velocity layers, so how much detail there is from the softest pianissimo to the loudest fortissimo. This depends a lot on the dynamics of your instrument. 3-5 is fine for a smaller library, 16-32 for bigger more elaborate libraries of acoustic sounds
- iRoundRobins - The number of round robins, i.e. the number the same note should be played at the same strength. This is especially useful for acoustic instruments, even more so when the playing style requires playing the same note over and over again like a percussion instrument or a mandolin-like sound
- iLeftAudioChannel - The number of the left audio input channel, channels are counted from 1
- iRightAudioChannel - The number right audio input channel, channels are counted from 1
- iMidiChannel - The MIDI channel to play notes on, between 1 and 16

### AutoSamplerRetune
This is the autosampler that allows your to retune your synthesizer after a specified number of notes. You may, of course, also adjust other parameters. The sampler is especially useful to record analogue synthesizers with bad keytracking or other instabilities.

### Usage
i"AutoSamplerRetune" 0 z Sname iNoteLength iFirstNote iLastNote iNoteInterval iVelocityLayers iRoundRobins iLeftAudioChannel iRightAudioChannel iMidiChannel iRetuneInterval

### Parameters
- Sname - The name of your instrument or library, i.e. "Guitar" or "MyCoolSound"
- iNoteLength - Time of the note length in seconds, i.e. how long the key should be held
- iFirstNote - The lowest MIDI note to play, e.g 36 a low C
- iLastNote - The last or highest MIDI note to be sampled, e.g 96 a high C
- iNoteInterval - The interval, in semitones, between sampled notes, e.g 3 means, record every third note
- iVelocityLayers - The number of velocity layers, so how much detail there is from the softest pianissimo to the loudest fortissimo. This depends a lot on the dynamics of your instrument. 3-5 is fine for a smaller library, 16-32 for bigger more elaborate libraries of acoustic sounds
- iRoundRobins - The number of round robins, i.e. the number the same note should be played at the same strength. This is especially useful for acoustic instruments, even more so when the playing style requires playing the same note over and over again like a percussion instrument or a mandolin-like sound
- iLeftAudioChannel - The number of the left audio input channel, channels are counted from 1
- iRightAudioChannel - The number right audio input channel, channels are counted from 1
- iMidiChannel - The MIDI channel to play notes on, between 1 and 16
- iRetuneInterval - The interval for retuning or adjusting your synthesizer in semitones, i.e. a value of 12 means that the sampler will pause every octave for you to adjust your synthesizer

### DrumSampler
This is the sampler to record drum machines. It does not play notes automatically, but it will record the moment you play a sound on your drum machine or synthesizer.
This sampler gives you the option of specifying MIDI notes of hihat sounds. This will be used when creating the SFZ sample library. The hihats will be put into one mute group, i.e. when one hihat sound is played, all other hihat sounds are stopped.

### Usage
i"DrumSampler" 0 z Sname iLeftChannel iRightChannel iMidiChannel iHihat1 iHihat2 iHihat3

### Parameters
- Sname - The name of the sound you want to sample, i.e. the name of the library you want to create
- iLeftChannel - The left audio input channel, channels are counted from 1
- iRightChannel - The number of the right audio input channel or -1, if you want to sample a mono instrument. Audio channels are counted from 1
- iMidiChannel - The MIDI channel of your drum machine or synthesizer, in the range of 1 to 16
- iHihat1 - The MIDI note of the first hihat sound
- iHihat2 - The MIDI note of the second hihat sound, or -1, if there is none
- iHihat3 - The MIDI note of the third hihat sound or -1, if there is none
