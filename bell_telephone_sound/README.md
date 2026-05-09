# The Bell telephone sound - a collection of Csound User Defined Opcodes
This collection of Csound UDOs imitates parts of the 60s-70s telephone
network, especially in North America. It is based partially on technical
specifications, partially on simple sound comparison and descriptions from
the material by former phone phreak, now historian and archivist of the phone
network, [Evan Doorbell](https://evan-doorbell.com) .

This collection is also provided under the terms of the GNU General Public
Licence (GPL) version 3.

To get an impression of the sound, you can run the supplied example:
```
csound bell.csd
```

## contents
Here are the opcodes from the collection:
- m_bell_mf.udo - multifrequency tones, used internally by the network. These would bleed through quietly, especially on long distance calls. These are based on technical specifications
- m_bell_noise.udo - The background noise, this is a pure sound-alike, only based on the recordings by Evan Doorbell
- m_bell_pd.udo - The pulse dialing, this is the sound you would get by dialing a number yourself
- m_bell_phone.udo - This is again a pure sound-alike of old phone speakers, based once more on the recordings made available by Evan Doorbell
- m_bell_tone.udo - This opcode provides a few progress tones. A few styles are provided. Most are based on a mix of specifications and listening. Progress tones could vary back then, depending on the local network provider or technology still at work
