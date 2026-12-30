# Muscle Beach · Art direction and gameplay readability

**Keep the art direction.** The wide sunset, giant arch and strength equipment make the location recognizable before anyone moves. At 1280 × 720 the four elevated surfaces read as a connected gym.

## Phase 6 follow-up

A barbell can briefly cover the warning triangle in the four-seat swing sequence. Keep the two side chevrons. The advance warning on the chain now has a 20-pixel span and a 12-pixel dark stroke, checked at 853 × 480. Optional player marks spread sideways when crowded, keeping their original height above the chain or below the fighters. Guest contact shadows use the same interpolated position and grounded state as the visible fighter. Ask four first-time players to call out the return direction and identify their own gear in the pile-up before closing human review.

[Open the local match viewer](../../../tests/beach_review.html) after capturing the frames below. Switch tabs to compare cases. Use the arrow keys to step. The viewer reads local PNGs under .godot/beach-review. These are review frames, not approved baselines.

## Phase 3 follow-up

The moving contrast change attracted attention during play. Replaced it with a fixed 10% warm tint on the left boardwalk characters. Reviewed the original and tinted peak flex in the desktop renderer. The deck draws separately. The shader no longer reads fighter positions.

## Phase 2 follow-up

The [grip and contour pass](PROGRESS.md) adds individual silhouettes and optional shape pairs. Use **Equipment** in the [viewer](../../../tests/beach_review.html#gear) to compare the matching marks in color and grayscale. A complete occlusion can still hide a hand. First-time player testing and the local crowd contrast experiment remain open.

## Phase 1 follow-up

The [bag states](PROGRESS.md) are implemented. The viewer now shows the updated captures after a stress run. The observations below describe the original review. The return sign remains visible above standing fighters in the crowded test. A jump with a barbell can briefly cover it, so the gold edge and forward chevrons provide a second cue. The physical threshold and both directions passed. Serialized host and guest state were tested locally. Live latency testing remains open.

## Decisions in priority order

### 1 · Show what the bag can do

**Bag states** compares the same camera and equipment with hazards off and on. At rest the 48 × 162 area starting at (713, 441) was pixel-identical. At the same 0.41 radian angle, the outward and returning frames also share the same bag design. Players can follow the direction in motion, but someone entering mid-swing has little information. In **Clash**, the chain, rim and logo are partly covered by fighters and gear.

[Bag physics and drawing](../../../muscle_beach.gd) give a shove only after a reversal with absolute speed at least 1.9, subject to player protection and prior contact. A stationary bag and the initial outward swing are safe. Keep that timing. Test a visible fastening on the disabled bag, a normal active bag and a short directional accent on the exposed upper strap during dangerous motion. Use shape and position so the cue works with flashes disabled. A red glow on the lower bag alone would disappear behind the melee.

[Guest state](../../../replica.gd) carries the hazard toggle and angle. It does not carry the return flag or speed. The fastening can use the existing toggle. Validate any precise danger cue against host state before shipping it on guests. Never change the hit window to fit the art.

**Retest** with a fighter hiding the lower half, both directions, a weak late swing, protected players, no flashes and a host/guest pair. A player joining the action should be able to tell when to dodge without first watching the whole arc.

### 2 · Keep ownership readable in a pile-up

**Equipment** shows four copies of The Natural in two pairs. The mint and coral fighters merge at the red plate. Gold's barbell crosses Iris's body on the bench side. **Clash**, around 0.40–0.80 seconds, puts the plate, bell, bar and returning bag in one narrow space. Color and the dark outer contour work for separated bodies. The [outline](../../../beach_outline.gdshader) is applied to a group, so it cannot separate every interior contact. In **Rower**, removing the cameo leaves the crowded hands and faces in the same place.

First test a short distinguishing edge at the gripping hand and clearer separation between overlapping heads. If identical looks still depend on color, trial optional player shapes during overlap. Preserve ordinary HUD-free play and existing weapon geometry. Compare with the same four looks, mirrored sides and a grayscale screenshot. Ask fresh players to identify their fighter and the holder of each item after a crossover.

### 3 · Give the left platform a little breathing room

**Crowd** pairs identical looks at 26.4 seconds with and without the contest. The janitor's raised arms frame the fighters' heads like another pair of player limbs. Teal clothing also echoes Mint. The contest is easy to follow when the landing is empty. Pilot a gentle reduction of crowd and rival contrast only while fighters overlap that strip. Start with the spectators. Keep the janitor's pose and timing, feather transitions, and restore contrast when the lane clears. Test against the current art before committing to a change.

At 11.2 seconds the surfer's board can also make a horizontal stripe across the same pair. On the right, the bench plates and the phone sign sit near fighter head height. These are weaker conflicts. Keep them unless players lose track there. Avoid darkening the whole map.

## Walkthrough of the 48-second scenery loop

| Time | What reads | Decision |
| --- | --- | --- |
| 0–5 s | The upper-left arch, warm palms, bright sky and yellow landing edges establish the arena. The janitor lifts the cart while the boardwalk starts moving. | Keep the framing and small trolley lift. The sun can reduce contrast around Gold on the right, but the exterior ink holds in the opening. |
| 5–12 s | The bar drop, kicking and phone rotation tell the bench joke. A player can cover the lifter's face, while the bar and spotter stay visible. | Accept occasional occlusion. Treat the tiny REC text as a bonus. The action must still work without reading it. |
| 12–16 s | The rower is framed by the central rig. Pink is distinct against the sea. | Keep the water, sail and glint levels. The bodybuilder's pose carries the joke even when small details disappear. |
| 16–23 s | The rower sinks as rivals enter on the left. The strongest motion is in separate lanes. | Keep both. The bag warning belongs on the equipment itself. |
| 23–31 s | The janitor's back pose and spectators create the busiest silhouette behind the left landing. At 29.625 s the crowd disperses and a staged fighter idle fills much of the lane. | Check 26.4 and 29.625 when testing local contrast. The fighter idle clock runs separately. |
| 31–38 s | The stare-down, straightening lead and airborne walker are legible in sequence. A fighter sometimes hides the small dog. | Keep the hand-to-collar line and existing speed. Do not lift the dog into the fight to keep it constantly visible. |
| 38–48 s | The two poses on the left and trophy reveal on the right reward looking around. A fighter may obscure the front photographer. The boardwalk clears before restart. | Keep the brief local flashes and the existing preference. Keep the photo and washer optional discoveries. Defer the recognition gag until after the crowd check. |

## Surfaces, items and presentation

- The bright yellow top edges correspond to the four one-way ledges. The lower bleacher slats lack that stripe. Keep that convention on future maps. The rig reads more clearly than the decorative weights at the right rack. No collision adjustment is indicated by the routes tested.
- Lime supply blocks are easy to find against sky, water and storefronts. Their square plus motif suggests health, while bumping them actually releases gym gear. Test a small weight symbol in the same frame and preserve the cooldown strip if first-time players misread them.
- Player colors, ink and contact shadows separate the fighters from the painterly backdrop in open space. The left arch is the strongest landmark. The high-contrast sky leaves room for the outlined countdown. The dimmed result panel remains readable. Keep the existing level of character detail. More seams or facial marks will not solve the overlap cases.
- The reduced-flash comparison covers a tourist exposure and the existing sparkle preference. It does not establish photosensitivity safety. No full reduced-motion or color-vision user study was performed.

## Evidence and limits

Godot 4.8 desktop, Compatibility renderer, 1280 × 720. [Capture script](../../../tests/beach_review.gd) uses the match scene. The 384-frame study seeks scenery at 0.125-second intervals with four staged positions. Fighter idles run independently. It is not a continuous 48-second competitive match. A separate 160-tick scripted clash advances arena physics at 120 Hz, sampling every eight ticks. The result screen is staged. The matched bag comparisons freeze camera updates. The capture rate is not a performance benchmark.

All 384 frames were included in a frame-difference scan. Counting pixels with any RGB channel changing by more than 40 between adjacent samples highlighted 29.625 s on the left, 7.875 s on the right and 13.875 s in the ocean window. These regions include fighters, and the counts locate motion, not perceptual difficulty. Inspected selected frames, transitions and paired comparisons visually.

Run the following from the project root. Add -- --stress to the first command for only the short comparisons. The full run is needed for loop playback.

```sh
godot --path . --windowed --resolution 1280x720 --fixed-fps 60 --script tests/beach_review.gd
godot --path . --headless --fixed-fps 120 --script tests/beach_routes.gd
godot --path . --headless --fixed-fps 120 --script tests/beach.gd
godot --path . --headless --fixed-fps 120 --script tests/weather.gd -- --cycle
```

- Two and four player openings reached their blocks on tick 36 and collected equipment in the scripted runs. Traversal, full-width sprints and two high-ledge punch approaches passed. This checks access under those inputs, not competitive balance.
- Upper route, drop-through, hazard toggle, guest bag angle and return shove passed. The beach test exited with code 0 but Godot reported retained MP3 playback resources at shutdown. A verbose rerun identified the gameplay track. The visual-only viewer harness skips music playback. The original test's cleanup issue remains open.
- Weather, cameo replay, equipment grips, leash and camera checks passed. The viewer's eight modes, arrow stepping, playback and file references were checked in desktop Edge.
- Still open for release review are human four-player sessions, browser performance, lower-resolution screens and live network play. The visual review does not certify these.
