# m_kquantise - a control signal quantiser (UDO)
This control signal quantiser offers different modes of operation:
- 0 = off: no processing
- 1 = linear: break the signal range into linear steps (see step size)
- 2 = multiply: quantise to kparam * kstep
- 3 = scale: quantise to a given musical scale

Signal quantisers like these can be handy to snap a continuous signal to a
given scale or grid, make sure that values only fall within the musical
scale/key of your piece. These quantisers are widely used in the modular
world, i.e. in Eurorack.
