# m_aerosound - An aeroacoustic semi-physical model (UDO)
This UDO, ported from code by Rod Selfridge, emulates the sound of wind blowing
across an obstacle. Think of an aeolian harp or wind humming passed a
stretched wire.

This model not only emulates the sound, but also places the sound in the stereo
field, actually a #D space, converted down to stereo. So if it hits too
heavy for your CPU, take it apart and remove the last spatial block of
code.
