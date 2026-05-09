# samplebank - a collection of opcodes to use groups of samples (UDO)
This collection of User Defined Opcodes allows you to load a group of
samples and play them back in different modes. This includes a kind of
wave sequencing mode, inspired by the Korg Wave Station synthesizers.

Samples can also be grouped, so each time one sample will be chosen from a
particular group. This can be used for round robin playback.

A samplebank, once created, is available anywhere in a Csound orchestra by
its name. A samplebank remains active either until the end of the performance
or explicit deletion.

There are also opcodes to query information from a given samplebank.
