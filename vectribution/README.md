# Vectribution version 1.0 - vector utilities (UDO)
Vectribution contains a few Csound User Defined Opcodes (UDOs) to deal with
vectors (arrays) of audio and control signals.

There are the vector mixers, which sequentially distribute one input among
a number of output channels, with two different indexing modes (addressing
the output channel number), wrap around and blending or discrete switching.

The mix vector UDOs perform the opposite function: mixing one or two sequential
inputs from a vector into one output signal. Again with two different indexing
modes, wrap around and blending/switching options.

Then there are summing mixer, where a vector of signals can be mixed into one
output, with a secondary vector determining the volume/balance of each input
to be mixed into the output.

The Vector Shifters take an input vector of signals and outputs them to a
vector of output signals, with the ability to shift the input signals so they
get output to different output positions. Imagine two rings with markers and
then one ring being turned. Again with two indexing modes and an option to
seamlessly blend the transitions or switch signals discretely.
