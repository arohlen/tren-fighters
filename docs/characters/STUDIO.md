# Character Studio roadmap · Q72–93

**Next open milestone** · Pilot one playable fighter's anatomy against the same-look and equipment cases. Phase 3 checked the left landing at peak flex, during a surfboard crossing and after the fighters left. After play feedback, the steady 10% tint replaced the moving effect. The peak flex comparison and Phase 4 trolley audio capture passed. Preserve the shared D2 janitor rig for the future fighter. The boardwalk material belongs to the map. Phase 2 used four copies of The Natural in both directions for grip rendering and matching symbols. The mixed clash covered the bag, barbell and overlapping faces. The separate visual pass left playable anatomy unchanged. The [Muscle Beach review](../maps/muscle-beach/READABILITY.md) covers the full scenery loop, four identical looks, both crowded lanes, held gear and bag motion. Recheck the left landing before promoting any captures to baselines. The Golden Era photo pass checked both shutter windows, pose holds and camera sightlines across 1,200 samples. Reviewed grip overlap, pose transitions and the four-fighter view visually. The [Chihuahua chase](../maps/muscle-beach/PROGRESS.md) passed 840 samples of leash length, anchors, clearance and tension. Reviewed the paws, brace, launch and airborne poses in the map renderer. The Flex-Off pass covered both rival silhouettes, staggered pec beats, squeeze, fatigue and shock at close range and a four-fighter view. The bench profile revision passed the 120 Hz weather check and Equipment Lab bookmarks. The janitor and bench pair now use their live map performances for inspection.

**Rower study** · In Equipment Lab press R to switch between the bench and the rower. The local ten-second slider and six bookmarks cover the stroke, parked paddle, flex, sink, regrip and escape. The blue line marks the water surface. The Lab follows horizontal travel and shows submerged parts for inspection. The map clips them. The equipment check samples 1,200 poses for paddle length, both grip positions, release timing and hand jumps. The seated silhouette and leg overlap were checked visually.

**Equipment Lab** · Open from Character Studio. Pick one of six bookmarks, drag the 48-second slider, press Space to play or pause and step with the arrows. O toggles onion skins at ±100 ms. J toggles arm chains and hand markers. Run tests/equipment_check.gd with graphics at 1280 × 720 for six captures under .godot/. The weather check samples 5,760 poses for crossed elbows under load, joint jumps, phone and bar contacts, rescue and catch height. Checks use projected landmarks. Review overlap and finger silhouettes visually. [Map review](../maps/muscle-beach/PROGRESS.md).

Select **Janitor • Rig → Full routine** for the looping performance or append `-- --routine` to the Studio command. The timeline caption names the active beat. Export sheet samples eight beats of the routine. The seven independent studies remain available.

The Studio check samples 721 time points at each of three builds for grip contact, motion continuity, shaft length and the end-to-start pose. Append `-- --performance` to the graphics check for the eight-beat sheet and 360 RGB frames (624 × 480 at 30 fps) in .godot/studio/routine.rgb. Allow at least 440 frames. Review the release, profile turn, scratch-to-flex arc, button and regrip in motion. Studio plays the full 12 seconds. The map retimes the same rig to match the crowd.

The D2 Studio pass uses [NPC-001 sheets](references/janitor/README.md) for the face, cuff, workwear, grip and silhouette. The editable illustration lives in janitor_illustration.gd. Run the graphics check below with `-- --janitor` appended and allow at least 850 frames. It exercises 525 combinations of clip, time and build, checks both wrist targets against the mop and writes d2-poses.png, d2-scale.png and 140 RGB frames (560 × 480 at 20 fps) in .godot/studio/. Check the render log for drawing errors as well as assertions. The visual pass covered the sweep, flex and button tracks, profile and game-scale lineup. These remain development studies.

## Studio 1.0 · Quick start

Double-click [Tren Tools.cmd](../../Tren%20Tools.cmd) and choose 1 for Studio or 2 for Map Preview. The launcher checks GODOT_EXE, the local Downloads installation and PATH. Alternatively run `godot --path . tests/character_studio.tscn`. The top bar switches to Map Preview. Relaunch to return.

Select Janitor • Rig for the editable study, Janitor • Live for the existing bucket sweep, or The Natural for the production victory routine. Edits last for the session. Overlays use projected lengths in gameplay pixels. Natural landmarks mirror the win routine for inspection only. The live NPC has no exposed joint controls. Targets mark mop grips, the button or egg where applicable.

Drag the canvas to pan, scroll to zoom, F to fit, 1× for game scale. Space toggles playback, arrows step at 60 visual samples per second, R resets edits. Reference offers a front detail and six full sheets. Export PNG saves the current actor viewport including overlays. Export sheet captures eight labeled poses or samples, then restores the view. Folder opens `.godot/studio/`.

Run `godot --path . --windowed --resolution 1280x720 --fixed-fps 60 --script tests/studio_check.gd` with graphics for capture and restore tests. Headless checks cover reference loading, seek, grip, step and reset. Visual testing covered five views and both export layouts. No output is a regression baseline yet.

[Original D](references/janitor/concepts/D-Sleeping-Giant.png) combines [A · Veteran](references/janitor/concepts/A-Veteran.png) personality, [B · Legend](references/janitor/concepts/B-Legend.png) physique and [C · Press](references/janitor/concepts/C-Press.png) washer gag.

At the start of character work, find the relevant row below. Within scope, implement the smallest missing capability when its trigger arrives. Record proof, remaining limitations and the next trigger here. A checked box requires working evidence. Keep development tools under tests/ and reuse production drawing code. Preserve the current version through comparison.

## Q92 · When to build

| State | Trigger | Deliverable and exit test |
|---|---|---|
| [x] Reference | Phase 2 | D2 selected. Six model sheets drawn and reviewed. Await production sign-off before setting regression baselines. |
| [x] 1.0 A | First in-engine construction pass | Launcher, live NPC and fighter renderers, prototype, viewport controls and PNG exports. |
| [x] 1.0 B | First connected pose | Front, profile, back, build controls, five expressions and projected landmarks. Compare the first rig with the live actor and reference. |
| [x] 1.0 C | First animated study | Seek, step, loop, speed, labeled sheets and two mop grip targets. Production animation migration remains separate. |
| [ ] 2.0 A | Repeated manual edits to face, pecs or garments | Add individual facial and muscle controls, clothing isolation, preset editing and comparison. Reproduce asymmetric pec activation and a stable cuff through the flex. |
| [x] 2.0 B | Bench pair and reusable grips | Add Equipment Lab, onion skins and constraint checks. Test the bar, phone and safety catches through pin, filming and rescue. Keep weapon redesign deferred. |
| [ ] 2.0 C | Second lighting profile or measured slowdown | Add matched lighting comparisons and frame statistics. Capture repeatable costs before changing detail or cadence. |
| [ ] 3.0 A | Multiple rigs, lighting profiles or recurring performance comparisons | Add Visual Playground and scripted benchmark scenarios. Repeat the same four-player sequence across profiles. |
| [ ] 3.0 B | Batch review becomes repetitive during roster migration | Batch snapshots, baseline reports, pose authoring, presets, generated documentation, quality and accessibility profiles. Demonstrate a known defect can be found and a deliberate change can be approved. |

## Q72–80 · Design notes

One Godot development scene with tabs. Dark charcoal, orange and gold, readable labels, collapsible panels and shortcuts. Character list left, large viewport center, inspector right, timeline and diagnostics below. Use numerical entry, sliders, symmetry toggle, undo/redo, resets, save/copy presets and bounded randomization. Preview on a disposable working copy. Explicit save should not change live player appearance defaults.

Inspect the [art bible](CHARACTER_ART_BIBLE.md) controls for proportions, face, asymmetry, gaze, muscle activation and clothing. Test confidence → focus → concern → panic → betrayal → anger → embarrassment → fake confidence on the lifter. Overlay skeleton, joints, muscle groups, silhouette, clothing, attachments, grips, contacts, draw order, collision and approximate balance. Include labels with green pass, yellow review, red violation and blue intended exception.

Timeline targets are 0.05, 0.1, 0.25, 0.5, 1, 2 and 4×. Add named beats, bookmarks, snapshots, range loops, translucent adjacent poses and reverse where replay supports it. Seek cosmetic routines directly. For physics use recorded frames or deterministic replay. Never rewind the live match. Tune anticipation, delay, expression, exaggeration, secondary travel, gaze, punchline and recovery. Compare sweeping immediately, adjusting the button and checking behind him.

Pose library covers front/back double biceps and lat spreads, side chest and triceps, abs and thighs, most muscular, vacuum, archer, hands on hips and competition rest. Add mirror selfie, pump check, measuring, belt adjustment, covert flex, window reflection, fake stretch, emergency vacuum, hidden calves, failed flex, pec conversation and button adjustment.

Equipment targets include bar grips, hooks and plates, dumbbell handle, bench supports, pull-up grips, phone palm and thumb, mop grips and floor, trolley handle and wheels, plate edge and hole, shaker, towel and trophy. Exercise existing gear across physiques before expanding the arsenal.

## Q81–91 · Plan and review a pass

1. Establish identity, tier, posture and story. For major new designs explore three directions and refine a fourth. Reuse approved work for small edits.
2. Combine sheets as appropriate. A covers turnaround and height. B covers joints, relaxation and extremes. C covers expressions. D covers fabric, material, color and wear. E covers idle, walk, action and gag. F covers silhouette, lighting, reduced detail and four fighters at game size.
3. Capture stills before motion. Inspect anticipation, quarter, half and three-quarter transitions, peak, recovery and loop seam. Check the [bench and janitor cases](../CHARACTER_ART.md). Preserve timing, inputs, collisions and replica behavior.
4. Record approved, refine, correct or inapplicable for anatomy, silhouette, facial perspective, gaze, hands, muscles, cloth, accessories, gear, motion, shading, grounding, gameplay, performance and personality. Fix specific defects and recapture. A broken grip cannot be offset by excellent lighting.
5. Keep generated candidates in .godot/. For each approved reference record actor, pose, time, variant, facing, equipment, camera, scale, light, renderer, engine version and revision. Compare side by side, overlay and difference. Mask irrelevant moving surf or isolate the actor, then verify the full composition too. Never silently replace approved references.
6. Use independent specialist review when useful and authorized. Keep one integration lead. Document evidence and exceptions. Resume with the next unmet trigger.

Migration order after the janitor and early fighter comparison runs through lifter, spotter, rivals, rower, dog duo, full playable pilot and remaining roster. Preserve each old path until the replacement passes review.

## Profiling and the Visual Playground

Phase 5C verified 33 identical fighter and equipment frames after coalescing redraws. Removing a redundant collinear point in the back hair cleared three triangulation failures among 4,102 sampled head poses. The rebuilt cast stayed within 3/255 at 13 checkpoints. Next character milestone remains the playable anatomy pilot.

Muscle Beach now exercises the measured-slowdown part of 2.0 C and scripted profiles in 3.0 A. See [desktop benchmark and rebuild steps](../maps/muscle-beach/PROGRESS.md). The same four-player opening measured 15.4 FPS live and 84.3 FPS cached at native size. The 13-frame comparison includes the janitor lift, bench catch, Flex-Off and loop boundary. The runtime samples the cast at 60 Hz. Keep editing and inspecting the live rigs. Matched lighting profiles and the broader Playground are still open. Phase 5B verified the 55.1 MB runtime cache with 927 regional blocks and 13 matched frames. Windows and Web menu launches both displayed the cast. Rebuild beach_frames.bin after editing its source art. The next character milestone remains the single playable anatomy pilot.

Keep the procedural pose model. Evaluate meshes, cached detail, textures, shaders or sprites only where a prototype improves quality or measured costs. Keep role, rendering profile and visibility independent. LOD 0 showcase, 1 gameplay, 2 featured, 3 supporting and 4 distant are presets. Keep grips and timing intact. Trial visual updates each frame for fighters, 30–60 Hz featured, 15–30 supporting, 8–15 crowd and on-change for static art. Retain the game's 120 Hz physics clock. A fixed simulation rate does not certify rendering speed.

Use the same sequence, hardware, renderer, viewport and build. Record frame-time distribution, CPU, GPU when available, memory trend, draw workload and transition stalls. Target stable 60 FPS desktop and supported browsers (16.7 ms), aspirational 120 desktop (8.3 ms). Identify actual test machines before setting gates. Profile native and browser separately.

Stage four distinct fighters, a second same-fighter test, bench duo, janitor, posing, pedestrians, crowd and equipment with skin, metal, rubber, fabric and glass. Compare neutral, beach, old gym, commercial and stage lighting as available. Repeat with combat chaos, maximum activity, reduced effects and long sessions.

## Current checks

Use the project Godot executable in place of godot. Run visual captures with graphics enabled. For preview controls see [Muscle Beach progress](../maps/muscle-beach/PROGRESS.md). B replays bench, J the pose, H the photograph, F2 toggles the lineup and 6 pauses.

```sh
godot --path . tests/map_preview.tscn
godot --path . --headless --fixed-fps 120 --script tests/weather.gd -- --cycle
godot --path . --headless --fixed-fps 120 --script tests/roster.gd
godot --path . --audio-driver Dummy --fixed-fps 20 --script tests/gallery.gd -- --animate
```

## Q93 · Optional developer humor

After core controls work, let JANITOR push the meter past its drawn limit. Warn about historical accuracy when hiding his moustache. Also consider skipped leg day, legendary mop and structural pec warnings. Keep jokes dismissible, outside diagnostic severity and absent from exported gameplay.

Case flex is a prop effect. Reviewed the forced pose at 1280 × 720 in tests/beach_equipment.gd. The next Studio milestone remains one playable anatomy pilot with identical looks and equipment.
