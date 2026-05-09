/*
Demo of the m_spectrip additive oscillator
This demo requires a graphical user interface. It uses live controls.
To find points of interest, search for the word LOOK, all upper case.
*/
<CsoundSynthesizer>
<CsOptions>
-o dac -d --messagelevel=2
</CsOptions>
<CsInstruments>

; LOOK Set your samplerate on the line below
sr = 48000
ksmps = 1
nchnls = 2
0dbfs = 1

; LOOK Include the m_sepctrip oscillator opcode
#include "m_spectrip.udo"

instr Play
	;LOOK Set up the oscillator
	iamp = (p4==0) ? ampmidi(0.8) : p4  
	kamp madsr 0.1, 0.1, 0.6, 0.3
	kamp *=  iamp
	icps = (p5==0) ? cpsmidi() : p5
	kcps init  icps

	kSpread = 1 ; 0 is mono, 1 full stereo
	kMorph = chnget:k("morph")
	kSpacing = chnget:k("spacing")
	kBright init 0.8 ; (0..1)
	kResonanceVolume = chnget:k("resonanceVolume")
	kResonanceRatio = chnget:k("resonanceRatio")
	kResonanceFeedback = chnget:k("resonanceFeedback")

	; LOOK Run the oscillator
	aLeft, aRight m_spectrip kamp, kcps, kSpread, kMorph, kSpacing, kBright, \
		kResonanceVolume, kResonanceRatio, kResonanceFeedback
	
	; Output the audio
	outs(aLeft, aRight)
endin

;;channels
chn_k "resonanceFeedback",3
chn_k "resonanceRatio",3
chn_k "resonanceVolume",3
chn_k "spacing",3
chn_k "morph",3


</CsInstruments>
<CsScore>
i"Play" 0 60
</CsScore>
</CsoundSynthesizer>
<bsbPanel>
 <label>Widgets</label>
 <objectName/>
 <x>100</x>
 <y>100</y>
 <width>320</width>
 <height>240</height>
 <visible>true</visible>
 <uuid/>
 <bgcolor mode="nobackground">
  <r>255</r>
  <g>255</g>
  <b>255</b>
 </bgcolor>
 <bsbObject type="BSBDropdown" version="2">
  <objectName>morph</objectName>
  <x>121</x>
  <y>115</y>
  <width>136</width>
  <height>30</height>
  <uuid>{d19a4829-f479-4c45-9a5d-c3c9c488ff01}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>-3</midicc>
  <bsbDropdownItemList>
   <bsbDropdownItem>
    <name>triangle</name>
    <value>0</value>
    <stringvalue/>
   </bsbDropdownItem>
   <bsbDropdownItem>
    <name> sawtooth</name>
    <value>1</value>
    <stringvalue/>
   </bsbDropdownItem>
   <bsbDropdownItem>
    <name> cosine</name>
    <value>2</value>
    <stringvalue/>
   </bsbDropdownItem>
   <bsbDropdownItem>
    <name> cubic</name>
    <value>3</value>
    <stringvalue/>
   </bsbDropdownItem>
  </bsbDropdownItemList>
  <selectedIndex>0</selectedIndex>
  <randomizable group="0">false</randomizable>
 </bsbObject>
 <bsbObject type="BSBLabel" version="2">
  <objectName/>
  <x>27</x>
  <y>116</y>
  <width>80</width>
  <height>25</height>
  <uuid>{026f03c4-2875-4bf3-8d38-a085268f4083}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>-3</midicc>
  <label>Morph</label>
  <alignment>left</alignment>
  <font>Arial</font>
  <fontsize>10</fontsize>
  <precision>3</precision>
  <color>
   <r>0</r>
   <g>0</g>
   <b>0</b>
  </color>
  <bgcolor mode="nobackground">
   <r>255</r>
   <g>255</g>
   <b>255</b>
  </bgcolor>
  <bordermode>noborder</bordermode>
  <borderradius>1</borderradius>
  <borderwidth>1</borderwidth>
 </bsbObject>
 <bsbObject type="BSBVSlider" version="2">
  <objectName>spacing</objectName>
  <x>38</x>
  <y>194</y>
  <width>20</width>
  <height>100</height>
  <uuid>{dd8d0551-6362-4204-aa88-8343a17b9f65}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>0</midicc>
  <minimum>0.50000000</minimum>
  <maximum>5.00000000</maximum>
  <value>2.03000000</value>
  <mode>lin</mode>
  <mouseControl act="jump">continuous</mouseControl>
  <resolution>-1.00000000</resolution>
  <randomizable group="0">false</randomizable>
 </bsbObject>
 <bsbObject type="BSBLabel" version="2">
  <objectName/>
  <x>18</x>
  <y>299</y>
  <width>70</width>
  <height>31</height>
  <uuid>{002936c1-d331-409e-9ba5-90659002cd11}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>-3</midicc>
  <label>Spacing</label>
  <alignment>left</alignment>
  <font>Arial</font>
  <fontsize>10</fontsize>
  <precision>3</precision>
  <color>
   <r>0</r>
   <g>0</g>
   <b>0</b>
  </color>
  <bgcolor mode="nobackground">
   <r>255</r>
   <g>255</g>
   <b>255</b>
  </bgcolor>
  <bordermode>noborder</bordermode>
  <borderradius>1</borderradius>
  <borderwidth>1</borderwidth>
 </bsbObject>
 <bsbObject type="BSBButton" version="2">
  <objectName>button4</objectName>
  <x>41</x>
  <y>63</y>
  <width>100</width>
  <height>30</height>
  <uuid>{8f2a0d4d-a58b-405a-8a05-5765837f887d}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>0</midicc>
  <type>event</type>
  <pressedValue>1.00000000</pressedValue>
  <stringvalue/>
  <text>Play</text>
  <image>/</image>
  <eventLine>i1 0 -1 0.4 440</eventLine>
  <latch>false</latch>
  <latched>true</latched>
 </bsbObject>
 <bsbObject type="BSBVSlider" version="2">
  <objectName>resonanceVolume</objectName>
  <x>119</x>
  <y>192</y>
  <width>20</width>
  <height>100</height>
  <uuid>{7beaa276-68c3-48c7-90a3-4d721518f244}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>0</midicc>
  <minimum>0.00000000</minimum>
  <maximum>1.00000000</maximum>
  <value>0.00000000</value>
  <mode>lin</mode>
  <mouseControl act="jump">continuous</mouseControl>
  <resolution>-1.00000000</resolution>
  <randomizable group="0">false</randomizable>
 </bsbObject>
 <bsbObject type="BSBLabel" version="2">
  <objectName/>
  <x>104</x>
  <y>299</y>
  <width>69</width>
  <height>47</height>
  <uuid>{b710b29b-1880-4131-a1fd-d1b07dbd5b6f}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>-3</midicc>
  <label>Resonance
volume</label>
  <alignment>left</alignment>
  <font>Arial</font>
  <fontsize>10</fontsize>
  <precision>3</precision>
  <color>
   <r>0</r>
   <g>0</g>
   <b>0</b>
  </color>
  <bgcolor mode="nobackground">
   <r>255</r>
   <g>255</g>
   <b>255</b>
  </bgcolor>
  <bordermode>noborder</bordermode>
  <borderradius>1</borderradius>
  <borderwidth>1</borderwidth>
 </bsbObject>
 <bsbObject type="BSBLabel" version="2">
  <objectName/>
  <x>249</x>
  <y>300</y>
  <width>64</width>
  <height>37</height>
  <uuid>{412777ad-3fb4-4724-9e3b-2c5b869840e3}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>-3</midicc>
  <label>Resonance 
feedback</label>
  <alignment>left</alignment>
  <font>Arial</font>
  <fontsize>10</fontsize>
  <precision>3</precision>
  <color>
   <r>0</r>
   <g>0</g>
   <b>0</b>
  </color>
  <bgcolor mode="nobackground">
   <r>255</r>
   <g>255</g>
   <b>255</b>
  </bgcolor>
  <bordermode>noborder</bordermode>
  <borderradius>1</borderradius>
  <borderwidth>1</borderwidth>
 </bsbObject>
 <bsbObject type="BSBVSlider" version="2">
  <objectName>resonanceFeedback</objectName>
  <x>265</x>
  <y>194</y>
  <width>20</width>
  <height>100</height>
  <uuid>{0784cf12-b9f9-41c1-bd69-b048ae26747e}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>0</midicc>
  <minimum>0.00000000</minimum>
  <maximum>1.00000000</maximum>
  <value>0.00000000</value>
  <mode>lin</mode>
  <mouseControl act="jump">continuous</mouseControl>
  <resolution>-1.00000000</resolution>
  <randomizable group="0">false</randomizable>
 </bsbObject>
 <bsbObject type="BSBLabel" version="2">
  <objectName/>
  <x>179</x>
  <y>297</y>
  <width>64</width>
  <height>37</height>
  <uuid>{7a8a8a48-960b-4cfa-a839-99dacaf720d2}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>-3</midicc>
  <label>Resonance 
ratio</label>
  <alignment>left</alignment>
  <font>Arial</font>
  <fontsize>10</fontsize>
  <precision>3</precision>
  <color>
   <r>0</r>
   <g>0</g>
   <b>0</b>
  </color>
  <bgcolor mode="nobackground">
   <r>255</r>
   <g>255</g>
   <b>255</b>
  </bgcolor>
  <bordermode>noborder</bordermode>
  <borderradius>1</borderradius>
  <borderwidth>1</borderwidth>
 </bsbObject>
 <bsbObject type="BSBVSlider" version="2">
  <objectName>resonanceRatio</objectName>
  <x>195</x>
  <y>191</y>
  <width>20</width>
  <height>100</height>
  <uuid>{ba897a17-3fdd-465d-92ec-f99ceabc5efb}</uuid>
  <visible>true</visible>
  <midichan>0</midichan>
  <midicc>0</midicc>
  <minimum>0.75000000</minimum>
  <maximum>5.00000000</maximum>
  <value>0.00000000</value>
  <mode>lin</mode>
  <mouseControl act="jump">continuous</mouseControl>
  <resolution>-1.00000000</resolution>
  <randomizable group="0">false</randomizable>
 </bsbObject>
</bsbPanel>
<bsbPresets>
</bsbPresets>
