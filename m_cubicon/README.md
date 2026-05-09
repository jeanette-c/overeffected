# m_cubicon - A 3d morphing wavetable oscillator
m_cubicon, by default, holds 27 wavetables arranged in a cube. The user can
brose through these wavetables in x, y and z direction. There are four
wavetables in each direction, the last being the same as the first. Internally
the position is wrapped to never go past the edge of the cube.
Optionally wavetables can be morphed smoothly or stepped.

For documentation of the opcode see the file
m_cubicon.udo

This package already includes a few ready-made cubes and their source
wavetables.

## What are the cubes
You will find .ftable files, which you can source in your orchestras using
something like:
```
f1 0 3456 -23 "angel_cube1.ftable"
```
There is also a directory for each cube, in the above example:
angel_cube1
This holds all 27 waves/spectra in separate .ftable files.
Also supplied in each directory is a file called list, which gives the order
for the cubes. You can concatenate 27 ftables of your choice to make new cubes.

## Interpolation and blending
The ointernal mechanism would allow to morph between the harmonics/overtones
of the waves with different functions. One snippet for a standard Csound
score is supplied, but untested:
log.part
The lack of testing is due to technical issues (see below: Known issues).

## Additional utilities
In the directory
utility
an experimental Csound CSD file is supplied to make your own waves/spectra.
You can use an audiofile of the following format to extract waves:
mono (1 channel)
48kHz
To try the file, call Csound like this:
```
csound --strset1=myfile.wav wt_analysis.csd
```
Once you freeze (press z) the audio an ftable is saved to
harmonics.ftable
and a test wave file is created
test_wavetable.wav
If you are satisfied with the sound, you can move or copy the ftable file
and continue.

If your system has a different samplerate change the sr statement in the
head of the file.

If you have any issues or suggestions for improvement, please contact the
author at:
jeanette@freeshell.de

## Known issues
On my system with Csound 6.12.2 (Arch Linux package) Csound crashes, i.e.
segfaults, when the iconftab argument is any other than 0.
