# IR creator - create usable stereo IRs from recording live reverb
These three opcodes can help you create an impulse response from a real room.
This process takes a few simple steps, as shown in the 4 supplied CSD files.
* Create the required sine sweep to play to the room
* Play the sine sweep and use mics to record it
* Optional use m_ir_trim to trim your recording
* Run the recorded reverb through m_ir_dconv and once that is done through
  m_ir_finalise
* Use your created IR reverb in Csound or any other convolution/IR reverb
  effect that can load IRs as audio files
