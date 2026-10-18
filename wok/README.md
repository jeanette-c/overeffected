# Wok - A quadraphonic Csound piece by Jeanette C.
To get the full benefits of this piece quadraphonic playback is recommended,
but a stereo version can be rendered.

## Building the final piece
The piece is set up for 48kHz and in the different stages can be rendered
as stereo or quad (see below). To get the full benefits, render in 4-channel
up to the master.csd, where you can then decide.

### How to render Wok
It takes three steps:
* csound piece.csd
    This will create the raw audio tracks (recording session)
* csound mixer.csd
    This will mix and process the tracks (mixing stage)
* csound master.csd
    This will master the mixdown (mastering stage)

All files are well documented and separated into sections. The section names
are all capital letters and listed at the top of each file.

Also there are some global variables that control the behaviour of the CSD
files.

### Global variables
Here is a description of all the variables and their values.
piece.csd
* giRecord 0 or 1
    0 = play to soundcard
    1 = record tracks to disk

mixer.csd
* giRecord 0 or 1
    0 = play to soundcard
    1 = render mixdown to disk
giUseQuad 0 or 1
    0 = produce stereo output
    1 = produce 4-channel output
giRaw 0 or 1
    0 = just play unprocessed tracks
    1 = play processed tracks
    This was used for setting up the CSD
giSkip positive floating point value
    The time to skip at the beginning of the piece
    This was used during the mixing work to test specific points

master.csd
* giQuad 0 or 1
    0 = produce stereo output
    1 = produce 4-channel output
* giBin 0 or 1
    0 = produce simple stereo (if stereo is chosen)
    1 = use fake 3D sound using binaural HRTF processing
* giRecord 0 or 1
    0 = Play to soundcard
    1 = render to disk

## Technical info
This piece comes with many files and file extensions. Here is a short
overview of their meaning.
* talking.wav, organs01.wav - two wavetables from the free waveedit
    package. WaveEdit is a tool to create wavetables for certain Eurorack
    modules
* AKWF_bw_squrounded, AKWF_piano - two wavetable from the Adventure Kid
    WaveForm (AKWF) distribution
* .csd - Csound files to render the three stages
* .patch - stored ftables created with ftsave, to be loaded with ftload.
    These ftables hold parameter values for instruments. They describe a
    patch for specific instruments
* .seq - stored ftables containing sequencer data. These have been written by
    hand and can be loaded with GEN23. The work with a simple monophonic
    sequencer opcode
* .udo - User Defined Opcodes used in the process (almost all of these have
    been written before, a few more have been added to the underlying library.)
* Wok1.wav, Wok2.wav - voice recordings for the intro and breakdown section
* Pock.wav, Shock.wav - clucking sounds :)

### The process of creation
The creation of this piece is built like a classic studio workflow, where
piece.csd contains the synthesizer instruments, sequencers and the hard disk
recorder. mixer.csd contains the processing chains and mixer setup with a few
busses. master.csd contains a minimal mastering chain.

In the following sections the process will be explained in a little more
detail that is relevant to the code.

### piece.csd
After the header, which includes user defined opcodes, you will find
instruments to initialise the session:
* MakeTable - create and load the required wavetables and make them available
    through Csound channels
* MakeData - Create and load other data, this includes the musical scale
    for the first section and the loading of patches for the SimpleVoice,
    DubStep and the drum instruments. All of this is made available throughout
    the orchestra by more Csound channels.

In the TESTING section there are two test instruments used during the coding.
* TestTable - Test/play a wavetable
* TestScale - Play notes from an alternative scale

In the UTILITY section there are instruments for routing and general support
purposes, namely the following.
* OutputChannel - Output a dedicated pair of input channels. This is mostly
    a layer between one source instrument and an output, but sometimes several
    input instruments and one output layer (polyphonic playback)
* Seq1 - Play a sequencer with one parameter/lane
* Seq2, Seq3 - Play sequences that store two/three lanes of parameters
*MSeq2 - Play a sequence with two parameters, but each note on a different,
    predefined instrument. Like a wave sequencer

The INSTRUMENTS section defines the audio sources. Call them mini synthesizers,
drum voices, engines, machines or whatever you like. These instruments
have a fixed structure, but they can accept a table of parameters to sound
quite different.
* SimpleVoice - A two oscillator wavetable synth voice, with noise, two
    filters, two LFOs, 3 DADSR envelopes and a few modulation destinations
* DubStep - the wavetable synth voice used for the dubstep section. One
    wavetable oscillator, a suboscillator, filters, envelopes, LFOs and a
    slightly different set of modulation options
* Kick - The kick drum voice, based on m_drum_kick
* Snare - The snare drum voice based on m_drum_snare
* Mhat - the metallic hihat voice based on m_drum_mhat, this can sound almost
    like an acoustic hihat or 909ish
* Hihat - The analogue hihat voice based on m_drum_hihat this sounds like old
    analogue drum machines and can also be used for a cymbal
* Clap - The clap drum voice based on m_drum_clap
* Tom - The tom drum voice based on m_drum_tom
* Bomb - The noise based bomb or boom sound, used in the intro and at the end
* CrystalHarm - The glassy pad used in the intro (that was before the
    development of SimpleVoice)
* BassSaw - The saw-like bass used in the intro, that too was before
    SimpleVoice

In the SEQUENCER section the instruments play .seq file sequences. They are
call SeqParName. The PlayPart instruments launch all the sequencers for
one section.
The instrument Run plays the whole piece. It launches all instruments and
sets up a few further details. It basically replaces a classic score section.

### mixer.csd
This CSD also has multiple sections. The INIT section here remained empty.

In the UTILITY section you again find general helper instruments.
* FakeSideChain - This produces a very low output so the sidechain
    compression always works as expected

The effects section has effects bus instruments.
* FxPingPong - a ping-pong delay based on the m_sg_tennis_s opcode
* FxDelay - A stereo delay based on m_sg_delay_s2s
* FxReverb - a quadraphonic reverb based on m_sg_reverb_q a 4-channel
    adaptation of the original Csound code for reverbsc by Sean Costello
* FxBussy - A bus compressor based on m_sg_bussy_s
* FxComp - A simple stereo compressor based on m_sg_iron_si
* FxCompSC - A stereo sidechain compressor based on m_sg_iron_side_si
* FxPanCart - A Cartesian coordinate 4-channel panner using Csound's pan
* FxPanCirc - A 4-channel circle panner based on Csound's pan, using only
    an angle (always at maximum distance)

The TRACKS section contains the input audio tracks with the processing. All
instruments begin with Track followed by the name of the audio file they load.
These instruments load the file, process it, perform automation, where needed,
and send it to any global busses where required.

The MASTER section contains major effects busses and the likes.
* RunDelays - This instrument starts a few global delay instruments, i.e.
    busses
* Master - This instrument collects all audio and performs the conversions
    between stereo, 4-channel and binaural
* Run - Runs the complete score, just like the Run instrument in piece.csd

### master.csd
This CSD has no sections. It contains the following instruments:
* Master - This runs the mastering chain of the mixed file from mixer.csd
* OutQuad - This outputs a four channel version to disk
* OutStereo - Live stereo output to the soundcard or file. This can be
    simple stereo or binaural stereo
* Out - The instrument that will decide which output instrument to run and
    in which way
* Run - The instrument that runs the whole score, all instruments and basic
    setup

## Details on the synthesis and audio generation
The complete piece is based on the Ondes library, still in development. The
Ondes is a library of UDOs based around wavetable synthesis, but includes many
additional opcodes relevant for the use of wavetables in a classic subtractive
context, as can be found in hard- and software synthesizers. This includes
algorithmic wavetable creation, wavetable loading, shuffling, morphing,
wave oscillators, filters, modulators, such as envelopes and LFOs, audio
effects - including compression, reverb, EQ, modulation effects and more -,
some input helpers (MIDI), and a few convenient drum voices, modelled mostly
on analogue drum voices. With very
few exceptions, all UDOs  used in this piece come from that collection. There
is minimal use of pure Csound opcodes to also demonstrate the power of this
library, even though it seamlessly interacts with pure Csound opcodes.

The SimpleVoice and DubStep instruments demonstrate the pure synthesizer
application of the Ondes, by creating two simple software synthesizers within
the orchestra. These can even load patches.

The drum voice instruments, basically just load patches and play the drum
voice opcodes.

In short: even the unfinished version of the Ondes is capable of creating
a complete production process from synthesizer engines, to sequencers, mixing
and mastering. This piece has also been a real world example, which has
shown where the collection is still lacking. It will be extended to fill
most, if not all, of these wholes.

While it was possible to produce a complete piece with only Csound and an
editor the process, in this consequence, is not recommended. Used with a
pragmatic attitude though, all the tools have been proven to be very useful
and powerful drop-in replacements for commercial plugins and applications.
