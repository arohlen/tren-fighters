# Muscle Beach milestones

## Phase 6 · Rebound warning and equipment blocks

The cream suspension arrow predicts the next shove direction. The gold triangle marks active danger. At 120 Hz a normal strike warns on steps 30–43 and 83–118, then becomes dangerous at 44 and 119. Both directions and the quiet final swing passed tests/beach.gd. The four-seat lan_mixed --beach run saw the second warning on host and guest. Its lead on delayed networks remains unmeasured.

All six maps share the gold dumbbell case, lower strike chevron and five-part recharge meter. The hitbox remains 40 × 40. Weapon, route and cache checks passed. Run tests/beach_equipment.gd at 1280 × 720 for the six map and five bag captures under .godot. Check first-time understanding of the underside strike with human players.

## Phase 5C · Frame pacing and multiplayer

The native benchmark with --trace exposed duplicate fighter drawing on frames containing two physics steps. Muscle Beach collects pose redraws until the render update. Simulation and network ticks are unchanged. Two 48-second four-player samples ran at 105.4 and 104.5 FPS. Respectively 0/5060 and 6/5018 frames exceeded 16.67 ms, with worst frames of 16.66 and 17.95 ms. The two samples preceded the collinear hair vertex cleanup. Seeded --stress captures matched the --per-tick control in 33/33 comparisons. The rebuilt cache passed 927 blocks and 13 pose comparisons within 3/255.

The split Web export in headless Edge recorded 1396 browser frames with WebGL color clears in 12 seconds, P95 10.9 ms and worst 21 ms. This measures rendering activity, not monitor presentation. Windows was packaged. The shutdown tests exercise the menu and window signals in Godot and allow the audio mixer to drain. Run tests/beach_exit.gd with normal time, then repeat with -- --window.

Run node tests/lan_smoke.cjs <godot-console> lan_mixed --beach and repeat with lan --beach. Local loopback passed four seats, guest input, plate volley, replicated swing and danger, late spectating, round entry, scoring and disconnects. Real internet sessions and lower-end hardware remain open.

## Phase 5B · Exported animation cache and frame pacing

The runtime asset is now beach_frames.bin (55,117,846 bytes). Include it with source changes. Build it from the editable cast with the bake command below. An existing verified Phase 5 cache can instead be converted with -- --repack. Region data is grouped in ten-frame blocks. Native builds decode ahead on a worker and single-threaded Web spreads reads across three separate frames. Initial loads and arbitrary seeks decode their current group synchronously. Playback remains 60 Hz with the original 210-frame intro.

| Four-fighter desktop run, 48 seconds | Average FPS | P95 ms | P99 ms | Worst ms | Over 16.67 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Phase 5 | 96.6 | 15.01 | 18.48 | 52.84 | 92 / 4637 |
| 5B serial | 97.5 | 15.04 | 18.08 | 45.30 | 80 / 4681 |
| 5B native worker | 97.7 | 14.83 | 18.28 | 44.03 | 77 / 4688 |

These are single runs of the native project benchmark. Use -- --full --serial-cache for the serial profile. The difference between the two 5B runs is small. A 44 ms slow frame remains. Next collect repeated runs and correlate slow frames with physics ticks, render work and transitions. The 927-block source and decompression check passed. The locked-camera comparison still measured at most 3/255 channel error.

### Export checks

Use matching Godot 4.8 stable templates in .godot/windows_release_x86_64.exe and .godot/web_release.zip (Web no threads). Export with the Windows Desktop or Web preset after running the headless tests/beach_cache_check.gd. The Web build script validates a present cache and runs server/split-pack.mjs on the fresh export before compressing the engine. A pack over 16 MiB is divided into static files and reassembled before Godot starts. Avoid mixing chunks from different exports.

The local Windows release reached a two-player Muscle Beach round from the menu. The muted diagnostic run logged two audio objects at shutdown. A title-only dummy-driver check reproduced the warning with AudioStreamMP3 and AudioStreamPlaybackMP3. Investigate normal audio shutdown separately. The split Web release reached the same map in headless Edge. Run node tests/beach_web.cjs <raw-export-directory> after splitting, before engine gzip. A menu-launch redraw fix makes the first cached frame visible. The test checks the bench cast and sends movement input. Browser animation callbacks do not measure rendered game FPS. No online deployment or multiplayer test was performed.

## Phase 5 · Desktop frame time

Godot 4.8 Windows, OpenGL Compatibility, Ryzen 5 5600X, RTX 3070, 1280 × 720, VSync off, active WASAPI driver with muted master, 120 Hz physics. The benchmark inherits the four-fighter input sequence from beach_playtest.gd without recording sound or taking screenshots. It measures wall time after the countdown and a half-second warm-up. No GPU timer was collected.

| Run | FPS | Median ms | P95 ms | P99 ms | Worst ms | Mean draws |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Initial short probe | 13.9 | 72.84 | 79.94 | 82.70 | 82.70 | 3393 |
| Batched palms, live actors, 6 s | 15.4 | 65.12 | 71.05 | 83.34 | 83.34 | 3125 |
| Batched palms, cached actors, 6 s | 84.3 | 10.26 | 17.03 | 24.78 | 27.81 | 907 |
| Batched palms, cached actors, 48 s | 96.6 | 9.23 | 15.01 | 18.48 | 52.84 | 915 |

92 of 4,637 frames exceeded 16.67 ms over the full run. Godot static memory grew 0.05 MB during measurement. Final process and physics monitor samples were 6.17 and 5.54 ms. Look into long frames and loading before claiming a locked 60. Browser, exports and real multiplayer remain unverified.

### Repeat from the project root

Use the Godot console executable for the commands below. The first command builds 3,090 lossless RGBA frames from the live actors. The initial Phase 5 cache was local to .godot and 142.4 MB. Phase 5B supersedes that format. Rebuild the runtime asset after changing a listed art source. The live path remains available automatically when the cache is absent or stale, when the preview clock is held, or when cast toggles require separate layers.

```sh
godot --path . --windowed --resolution 320x180 --disable-vsync --script tests/beach_bake.gd
godot --path . --windowed --resolution 1280x720 --script tests/beach_compare.gd
godot --path . --windowed --resolution 1280x720 --disable-vsync --script tests/beach_benchmark.gd -- --live-art
godot --path . --windowed --resolution 1280x720 --disable-vsync --script tests/beach_benchmark.gd
godot --path . --windowed --resolution 1280x720 --disable-vsync --script tests/beach_benchmark.gd -- --full
```

The cache covers only the boardwalk, rower and right gym cast. The bench lead-in is 210 frames and the loop is 2,880 frames. The locked-camera comparison checked 13 timestamps, including the wrap, with a maximum channel difference of 3/255. Check moving cameras separately because subpixel filtering can differ. Next evaluate packaging, storage and browser performance before shipping this path.

## Phase 4 · Beach audio

Local procedural surf, trolley strain and bench plates have separate playback from combat and bag warnings. The outward chain and return rush read the existing visual cue. Combat lowers the ambience. Run tests/beach_mix.gd with an active driver and -- --demo for a muted master capture under .godot. Desktop capture passed including zero output on mute. The countdown previously suppressed the first lift. Count beeps now leave scenery alone. Combat attenuates scheduled scenery instead of skipping it. The chain follows the punch by 19 ms, the return adds a brighter air layer, and the surf uses a 100 ms crossfade.

Run tests/beach_playtest.gd at 1280 × 720 with an active driver and -- --full. A scripted desktop match covered 51 scenery seconds including the loop boundary, four fighters, the soundtrack and 63 bonk events. The first lift, swing, danger and bench catch registered at 1.07, 3.45, 3.85 and 7.85 scenery seconds. Master peak was 0.477 with no clipped samples or discarded capture frames. The effects-only clip lives under .godot/beach-review/match-fx.wav. Capture runs mute the master output. Human listening and browser playback remain open.

The Phase 5 benchmark above supersedes this initial profiling note. The short --no-images check still measured audio and averaged 214 frames over 14.76 wall seconds for 13.04 scenery seconds. This is an instrumented result.

## Phase 3 · Steady background contrast

The boardwalk characters keep 90% of their color and full existing opacity throughout play. The deck, platform trim and trolley performance keep their original art. The shared D2 janitor assets remain available for the unlockable fighter.

Run tests/beach_review.gd with --fixed-fps 60 --resolution 1280x720 and -- --focus, then open tests/beach_review.html#focus.

## Phase 2 · Fighter and equipment separation

[Grip comparison](concepts/Equipment-Phase2.png) · [Local viewer](../../../tests/beach_review.html#gear)

At close range, each fighter keeps a separate ink contour and gains a narrow warm edge. The grip on the four standard weights carries the holder's color. Barbell grips simplify during the edge-on turn. No changes to pickup reach, collision, throw origin, player movement or snapshots.

**Muscle Beach · Overlap symbols** is a local Sound & effects option, off by default. From first to fourth seat, the marks are a circle, triangle, square and plus. They pair a fighter with the grip on a held dumbbell, plate, barbell or kettlebell. They clear as the players separate. On the floor they sit below the fighters to keep the warning triangle and chevrons visible. A completely covered grip can still be hidden by foreground equipment.

Run tests/beach_review.gd at 1280 × 720 with --fixed-fps 60 and -- --stress for the comparison frames. Use -- --ownership for release, active holds and separation. The viewer's Equipment tab supports G to compare in grayscale. Desktop captures and tests do not establish browser frame times, live network performance or player identification accuracy in human matches.

## Phase 1 · Punching bag

[Both directions with flashes off](concepts/Bag-States.gif) · [Crowded comparison](concepts/Bag-Crowd.png)

In Map Preview study mode, F5 toggles hazards and resets the swing. Press 5 for a rightward hit, Shift+5 for a leftward hit and 6 for pause. F2 adds fighters. These shortcuts do not change match options.

| Cue | Meaning |
| --- | --- |
| Crossed straps and padlock | Hazards disabled |
| Plain leather | Ready or settling below the shove threshold |
| Short trailing lines | Initial outward motion |
| Upright triangle, gold edge and chevrons | Fast return. Chevrons point along the swing. |

The danger mark uses the same reversal and absolute speed threshold (1.9) as the existing shove. It warns everyone even if one fighter is protected or already contacted. No strobe, camera shake or new collision. The host appends a signed visual cue to Beach snapshots only. New guests receiving older angle-only snapshots show a plain or locked bag. They cannot reconstruct a precise warning from the angle alone.

Run tests/beach_review.gd with graphics at 1280 × 720, --fixed-fps 60 and -- --bag for the five-second 30 fps crop in .godot/beach-review/swing.rgb. Use -- --stress for the crowded clips in the local viewer. Headless tests/beach.gd covers both physical swings, speed boundary, protected and repeated contacts, serialized guest cues and fallback. The visual-only tests skip music playback. Verify on two live machines before network sign-off.

## Gameplay readability review

The [full review](READABILITY.md) and [local comparison viewer](../../../tests/beach_review.html) cover the 48-second scenery loop, identical fighters, gear, match overlays, crowd overlap, flash settings and bag states. Preserve the environment and timing. The bag and overlap passes are implemented. Next compare local crowd contrast at the left landing against the current art. Native route and weather checks passed. The beach simulation test reported an audio resource cleanup issue on exit. Human and browser playtesting remain open.

## Golden Era photo review

Press **P** for the [ten-second photo sequence](concepts/Golden-Era-D2.gif). Compare the [four-fighter view](concepts/Golden-Era-Game.png). The first tourist catches the double biceps and peeks over the camera. The second catches the pointing pose above the other tourist’s hat. The flashes follow the existing setting and timing. The champion nods before leaving.

Run tests/weather.gd with --photo at 1280 × 720 and 60 fixed fps for 240 close frames at 24 fps in .godot/photo.rgb and the gameplay view at 43.31 seconds. The weather check samples camera direction, stance and pose holds during both exposures. Review captures only.

## Chihuahua chase review

Press **0** for the [updated chase](concepts/Chihuahua-D2.gif). Compare the [four-fighter view](concepts/Chihuahua-D2-Game.png) and [earlier pass](concepts/Chihuahua.gif). The walker braces while the dogs face off. The lead straightens as the Chihuahua lunges and stays taut as the walker goes airborne. The 31–38 second window is unchanged.

Run tests/weather.gd with --dog at 1280 × 720 and 60 fixed fps for 168 close frames at 24 fps in .godot/dog.rgb and the 36.44 second gameplay view. The test samples the leash at 120 Hz. Paw and shoe contacts were inspected visually. These are review captures.

## Flamingo rower review

Press **4** for the [updated ten-second cameo](concepts/Flamingo-D2.gif). Compare the [four-fighter view](concepts/Flamingo-D2-Game.png) and the [earlier rower](concepts/Flamingo.gif). The paddle rests across the float during the pose and stays there through regrip. The rider's knees sit behind the front rim. The water masks the hands during recovery. Use Character Studio → Equipment Lab → R for the underwater view. Captured in Godot 4.8 at 1280 × 720 via tests/weather.gd -- --rider, with 200 close frames at 20 fps and a full view at 15.65 seconds. Review only.

## Rival and bench profile review

Press **F** for the [rivals](concepts/Flex-D2.gif), **J** for the janitor interruption and **B** for the [bench profile](concepts/Bench-Profile.gif). Compare the [four-fighter view](concepts/Flex-D2-Game.png) with the earlier captures below. Godot 4.8, 1280 × 720, tests/weather.gd with --flex or --bench. Review captures only.

Red has a wider torso, gold wraps and a clenched grin. Teal answers with a narrower build and swept hair. Independent chest beats precede the arch. The original crowd timing and janitor cue remain. The bench far arm passes behind the chest during the recline. Checked the descent, press, pin, rerack and rise along with the 48-second scenery loop.

## D2 janitor in the 48-second loop

In Map Preview press **T** for the [one-handed lift](concepts/Trolley-Lift.gif), **J** for the [accidental flex](concepts/Flex-Off.gif) or **H** for the [trophy photo](concepts/History.gif). The cart clears the mop for two passes and settles before the bench gag. The flex peaks at 26 seconds and the button check follows before the chase.

Review the [lift](concepts/Trolley-In-Game.png) and [contest](concepts/Flex-In-Game.png) with four fighters. Run tests/weather.gd with --cycle for timing assertions. Capture with --lift, --flex, --history or --walk individually using a 1280 × 720 window at 60 fixed fps. Raw frames stay in .godot/.

D2 is the visual baseline. The first playable prototype uses a single illustrated plate with a raised left ledge. Select Muscle Beach alone under Local Play → Maps. Enable hazards and punch or kick the bag under the red rig. Step away before it swings back.

The four striped decks allow jumping through from below and dropping with down + jump. Try a double jump from the right edge of the bleachers to the shower ledge. Check the center versus the upper-right perch with two to four players. Multiplayer peers need the same TREN/7 build.

Run Godot with `--path . --script tests/beach.gd -- --capture` at 1280 × 720 for the [in-engine preview](concepts/Playable.png). The test also supports headless runs without the capture flag. The first ocean and atmosphere pass is live. Gym routines, destruction, dedicated audio, browser profiling and live network playtests remain open.

- [x] Gather Venice Beach references and compare three compositions with the same gameplay overlay.
- [ ] Playtest the blockout with two and four fighters. Compare spawn access and high-ground counters.
- [ ] Finish illustrated layers, equipment silhouettes, lighting and contact shadows.
- [ ] Review the spotter, flex-off and janitor at gameplay scale.
- [ ] Test the bag, damage reset, repeat visits and multiplayer consistency.
- [ ] Review isolated audio, full mix and muted play.
- [ ] Capture desktop and browser performance, reduced effects, short intros and rematches.

Record the chosen version, evidence, remaining issues and next decision after each review. Defer weapon changes and visual variants.

## Scripted playtest

Run Godot with `--headless --fixed-fps 120 --script tests/beach_routes.gd`. In two- and four-player runs, all starts trigger their assigned block at tick 36 with the same steering thresholds. Ground fighters chase inward and upper fighters chase outward. All can collect equipment. Equal block timing does not guarantee equal time to use an item.

The high deck can be contested from the rig with one jump or from the bleachers with a delayed sideways double jump. Both routes landed punches against a stationary defender. Test moving defenders and actual win rates with human players before treating the layout as balanced.

## Map preview

Open [tests/map_preview.tscn](../../../tests/map_preview.tscn) in Godot and press F6. This development scene starts on Muscle Beach and runs separately from matches. F1 cycles the six arenas. F4 switches between the stationary study and a fresh four-seat local sandbox. There is no scoring, automatic respawn or network session. Press F4 twice to restart play.

| Key | Action |
| --- | --- |
| F2 | Show or hide the fighter lineup and pickups in study mode |
| F3 | Draw terrain rectangles over the artwork |
| F8 / F9 | Hide controls / save a PNG without the controls to user:// |
| 1 / 2 / 3 | Toggle water and sails, sky and wind, or the flamingo in Beach study mode |
| 9 / 0 | Toggle pedestrians / replay the dog chase |
| P / R | Replay the champion photo / restart the boardwalk |
| 4 / 5 | Replay the rower / strike the punching bag |
| 6 | Hold or resume the scenery clock |
| 7 / 8 | Seek scenery back or forward one second and hold |

Seeking affects the weather and cameo only. Bag physics runs forward and pauses with the clock. The painted base is always visible. The boardwalk and ocean use the same local scenery clock. The cameo starts 12 seconds into each 48-second scenery cycle and lasts ten seconds. These effects have no collision or network state.

[Full arena animation](concepts/Ocean.webp) · [Rower close-up](concepts/Flamingo.gif)

Run `godot --headless --fixed-fps 120 --script tests/weather.gd` to check preview controls and mode changes. For a graphics capture run with `--resolution 1280x720 --script tests/weather.gd -- --frames`. This produces 150 raw RGB8 frames at 12.5 fps in .godot/coast.rgb and two review stills.

## Boardwalk review

[48-second cycle](concepts/Boardwalk.webp) · [Dog chase](concepts/Chihuahua.gif) · [Rider detail](concepts/Flamingo.gif)

The skater and cyclist open the loop. The surfer clears the walkway before the rower flexes. The Flex-Off starts at 16 seconds, the dog walker enters at 31 and the tourist photo starts at 38. The white-haired champion with a medal and red wrist wraps is an original character. The boardwalk is cosmetic and has no collision.

### The Flex-Off

Run `tests/map_preview.tscn` and press F for the routine, J for the janitor's entrance or X to toggle the contest. Use `tests/weather.gd -- --flex` at 1280×720 to capture the [15-second routine](concepts/Flex-Off.gif) and [four-fighter view](concepts/Flex-In-Game.png).

Use the weather test with --study for individual poses, --walk for the 688 × 234 promenade capture at 16 fps, and --rider for the 1080 × 330 cameo at 20 fps. These are zoomed Godot renders. Use --frames at normal scale for combat readability checks.

## Bench press and distracted spotter

[D2 bench close-up](concepts/Bench-D2.gif) · [Four fighters](concepts/Bench-D2-Game.png)

The two featured actors share a projected arm solver. The seated pose clears the chin, kicks extend left of the plates and the lifter reacts to the recording indicator. Reviewed seated, unrack, pin, filming, rescue and recovery in Godot 4.8, including transitions. The near stack still overlaps part of the thigh. See Character Studio → Equipment Lab for the isolated poses. Current raw capture is 864 × 464. These are review captures, pending art approval.

Previous version · [14-second close-up](concepts/Bench-Press.gif) · [Gameplay scale](concepts/Bench-In-Game.png)

In study mode, press **B** for the opening chest slaps or **V** to toggle the bench group. Use 6 to pause and 7 or 8 to seek. The first routine starts 3.5 seconds after the arena loads. The phone turns at about 10.5 seconds on the scenery clock. The lifter leaves the tiny plate on the bench and replaces it before the next 48-second cycle. The routine is decorative and has no collision.

Use the weather test with --bench at 1280 × 720 to render 280 frames at 20 fps into .godot/bench.rgb and capture .godot/bench-game.png. The --cycle test also checks the safety catches, recording beat and rerack.

## Equipment feedback

Reviewed all three spark tiers, flex and recharge in tests/beach_equipment.gd at 1280 × 720. Weapon and active-driver audio checks passed. [Sound review](EQUIPMENT_AUDIO.md). Remote playback and simultaneous resets still need a live match.

### Phase 6 follow-up · Nugget signature
Nugget always flexes. Rage keeps a 20% roll. In live map preview, F6 cycles normal, Nugget and Rage drops. The active-driver test checks that three immediate requests share one click and a later click still plays. The local four-seat lan_mixed --beach run injected a flex ring and simultaneous cooldowns. Both peers saw the flex, reset and rebound warning. The separate weapons test exercised a real Nugget bump. Reviewed burst3 and bag96 at 853 × 480. The arrow remains visible, though small. Remote latency and human four-player feedback remain open.

### Phase 6 final visual review

The four-seat stress capture still shows a brief barbell crossing the red fighter. The exposed side chevrons preserve direction. Increased the suspension arrow span from 16 to 20 px and its outline from 10 to 12 px. Checked the warning at 853 × 480. Badge bounds, physical swings, traversal, two and four-seat opening pickups, weapons and 927 cache blocks passed. Reviewed guest feet on loopback. The first graphical guest missed the volley. Moving PNG encoding to shutdown let the repeat pass the volley, warning, synchronized reset and flex on both peers. To repeat, add --capture on the graphical guest after join --beach. Capture stays under .godot.

Godot 4.8 Windows, RTX 3070, 1280 × 720, VSync off, muted WASAPI, cached actors, 48 seconds each. The --cases option injects eight waves of four simultaneous legendary rings, sounds and cooldowns without spawning extra weapons. Meter fill now redraws independently of the case on host and guest.

| Four seats | FPS | P95 ms | Worst ms | Frames above 16.67 ms |
| --- | ---: | ---: | ---: | ---: |
| Forced waves before meter change | 49.9 | 27.38 | 53.82 | 1966/2394 |
| Forced waves after meter change | 57.3 | 22.59 | 28.72 | 1566/2752 |
| Ordinary fight after meter change | 58.8 | 19.94 | 26.07 | 1637/2823 |

Single runs cannot isolate the effect of the meter change. The earlier Phase 5C result was substantially faster. Keep performance open. Compare the current exported build and the Phase 5C build under matched conditions before trading away any art. Browser frame pacing, human four-seat review and delayed networks remain open. Use the [arena template](../MAP_TEMPLATE.md) for the next layout.
