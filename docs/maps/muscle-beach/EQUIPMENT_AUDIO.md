# Nugget and RAGE sound review

In weapon_block.gd the old reveal layered a short voice with the legendary hit. In weapon.gd the pickup happened separately. Three clues help distinguish complaints.

- Masking makes the words hard to hear as the case opens. This is the strongest candidate because both items stacked a voice and impact even before collection.
- Pitch scaling makes the isolated voice sound slowed down. Both used 0.81 playback speed.
- Timbre explains a shrill chirp heard only on contact. Compare a common pickup with the softer legendary grip.

## Controls ranked by usefulness

|Control and meaning|Request for this game|
|---|---|
|[Polyphony](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer.html) counts simultaneous sounds on a player.|Trigger one reveal per case across the voice pool. Keep simultaneous hits audible.|
|[Pitch scale](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer.html) changes speed and pitch together.|Audition the archived calls at normal speed before considering reuse.|
|[Volume in dB](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer.html) sets playback level.|Keep recharge below pickup in a busy match.|
|[Audio bus](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer.html) routes sounds through a shared mix.|Measure each cue through the test bus with master muted.|
|[Equalization](https://docs.godotengine.org/en/stable/classes/class_audioeffecteq.html) changes level by frequency band.|If the grip still bites, tame its highs locally.|
|[Attack](https://docs.godotengine.org/en/stable/classes/class_audioeffectcompressor.html) sets how quickly compression responds.|If adding compression, check that the latch keeps its initial snap.|
|[Release](https://docs.godotengine.org/en/stable/classes/class_audioeffectcompressor.html) sets how quickly compression relaxes.|Check that a fast pickup after reveal stays audible.|
|[Sidechain](https://docs.godotengine.org/en/stable/classes/class_audioeffectcompressor.html) uses another bus to control compression.|If dialogue returns, test ducking decoration under speech while preserving danger cues.|

Film dialogue mixing suggests leaving space around speech through level and sidechain control. Players can collect instantly, so a scripted pause would fail. Industrial feedback suggests a short latch sound tied to a state change. Several cases can reset together, so check polyphony and volume under repeated resets.

## Brief

Give each legendary dispense one mechanical impact, confirm ownership with a softer grip and signal availability once with a quiet click. Preserve use sounds. Check mute, rapid collection, simultaneous recharges and remote playback. Individual peaks alone cannot rule out masking in a fight.
