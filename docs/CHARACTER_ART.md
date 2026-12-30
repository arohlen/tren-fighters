# Tren Fighters character art guide

Construction companion to the [Character Art Bible](characters/CHARACTER_ART_BIBLE.md). Keep the big upper bodies, tiny gym shorts, warm outlines and expressive faces. Each character can have absurd proportions. Those proportions should still belong to the same person from pose to pose.

## What looks off?

1. **Joint placement** is the first suspect when a frozen pose looks broken even without the props. Follow each limb from its socket to its tip.
2. **Occlusion** is the suspect when removing the phone, plate or near arm makes the drawing work again.
3. **View consistency** is the suspect when the nose, eyes and hat imply different head angles.

Start with joint placement on the bench. In the seated pose both arms converge beneath the chin. In the pinned pose the plates hide the connection between the knees and the kicking shoes. The timing already sells the joke.

## Choose detail by role

| Role | Required read at 1280 × 720 | Where to spend detail |
|---|---|---|
| Fighter | Identify the player, facing, attack and held item over any backdrop | Strongest contour, distinct hands and feet, readable face and weapon grip. Check both directions and the locker room. |
| Featured background actor | Recognize the action and the reaction in a silent hold | Clear joints, gaze and prop contact. Keep one or two distinctive features visible. Soften contrast behind fighters. |
| Passing extra | Identify the activity in silhouette | One distinguishing shape and a clean line of motion. Omit small details that flicker. |
| Distant crowd | Read the collective reaction | Group bodies into quiet shapes. Stagger gestures. Omit faces when the features merge. |

Use the featured standard for the bench pair, janitor, rivals and flamingo rower. The janitor stays the same person at the bucket, on the boardwalk and in the photograph. Preserve his moustache, red wraps and buckle. Keep the photograph subtle enough to discover on replay.

## Round 7 · Construction and validation in priority order

Each linked reference illustrates a technique. Apply it in the existing Godot drawing code. No new runtime is required.

1. [Character construction sheet](https://www.clipstudio.net/how-to-draw/archives/164740) records the shapes and proportions that must survive every pose. Draw the bench pair side by side and mark head size, shoulder width, hips, elbows, knees and resting reach before animation.
2. [Head turnaround](https://www.clipstudio.net/how-to-draw/archives/164740) shows how the same face changes with viewing angle. For the janitor show two eyes from the front, a narrower far eye in three-quarter view, one in true profile and none from behind. Move the nose, moustache, cap brim and gaze together.
3. [Bones](https://esotericsoftware.com/spine-bones) give connected parts a shared frame of reference. Attach each shoulder to its own side of the rib cage and each thigh to the pelvis. Rotate those landmarks with the torso when the lifter lies down.
4. [Two-bone inverse kinematics](https://esotericsoftware.com/spine-ik-constraints) bends a pair of limb segments to reach a target. Place the hands on the bar, choose a consistent elbow bend and keep the reach plausible. If a target is too far, move the shoulder or lean the torso. Allow deliberate foreshortening.
5. [Draw order](https://esotericsoftware.com/spine-slots) controls which parts cover others. Sketch the far arm, torso, near arm and prop as separate layers. Split the grip so fingers curl over the bar. Keep at least one knee-to-shoe path readable past the plates.
6. [Attachments](https://esotericsoftware.com/spine-attachments) make a detail follow its moving parent. Give the phone two grip points in its own coordinates. Rotate the phone and grips together when filming. Anchor wraps to wrists, never to the screen.
7. [Mesh deformation](https://esotericsoftware.com/spine-meshes) changes a shape by moving its vertices. Shape the sleeve around the deltoid and carry the cuff around the upper arm. Check the halfway pose for gaps and hard circles.
8. [Weights](https://esotericsoftware.com/spine-weights) distribute each point's motion across nearby bones. Blend the shirt between chest and arm at the shoulder seam. In procedural drawing, interpolating points between landmarks is enough.
9. [Reference screenshots](https://playwright.dev/docs/test-snapshots) let a team compare a later render to an accepted image. For Studio comparisons freeze the same pose, gaze, lighting and variant before judging a silhouette change. Use the existing Godot captures.
10. [Frame time](https://docs.godotengine.org/en/stable/tutorials/scripting/debug/the_profiler.html) measures how long the engine takes to deliver a frame. Compare the same four-player fight with and without the selected background detail before reducing update rates.

## What other disciplines contribute

**Animation design** gives us construction sheets and turnarounds. They preserve identity across artists and angles. A clean sheet cannot prove the pose survives a moving fight.

**Puppet rigging** gives us bones, attachments and joint targets. They keep hands on props. A mechanically reachable pose can still hide a face or flatten an elbow, so judge the silhouette in the final camera.

**Software testing** contributes reference screenshots and frame-time measurements. A changed pixel can come from the surf, an intentional repair or a disconnected shoulder. Isolate the pose first, then inspect the whole game. A stable comparison can preserve an old drawing mistake indefinitely if nobody reviews the first baseline.

## What the first Studio prototype must prove

The janitor uses separate boardwalk and bucket instances in `beach_weather.gd`. Share his appearance and pose definitions while preserving distinct placement and visibility. Compare both views. The trophy portrait can simplify him further.

In `bench_press.gd` the lifter's elbow follows a hand midpoint plus offsets and the spotter uses a separate elbow position. Pilot a shared two-segment reach on the phone and bar. Inspect silhouettes at game scale before replacing more routines. Preserve authored hand targets and the phone turn.

Start the fighter comparison with `fighter.gd` and `tests/gallery.gd`. Check an ordinary pose and a custom drawing path such as the King's victory. A single screenshot of a neutral fighter cannot demonstrate compatibility across the roster.

## Revised production brief

Create one connected character construction that can survive a turn, a deep bend and a loaded grip. Demonstrate it on the janitor's relaxed and championship poses alongside one playable fighter. Prove the reach and layering on the bench pair while retaining their timing. Use the [Studio triggers](characters/STUDIO.md) to add inspection tools as each test needs them. Preserve the existing game until the replacement passes both visual review and relevant simulation checks.

## Review before adding motion

- Approve neutral, maximum reach and most compressed poses first. Compare them at game size, then inspect enlarged frames to diagnose issues.
- Hide props once. Trace both shoulders through elbows to wrists and both hips through knees to shoes. Restore props and check grips, foot plants and contact shadows.
- For the bench, freeze seated, unrack, pinned, filming, rescue and recovery. Preserve the existing phone turn, kick timing, safety stops and rerack. Watch the frames between holds for sudden joint flips.
- For the janitor, compare sweeping, turning, scratching, flexing and pulling the towel. Check the far eye as his head turns and the sleeve seam as he relaxes.
- In the map preview compare with and without fighters using F2. Use B for bench, J for flex, H for history and 6 to pause. In a busy fight the player and incoming equipment should read first.
- Keep approved reference frames with the character. Record intentional exceptions. Never promote a frame with known mistakes into the reference set.

## Brief for the first pass

Preserve the bench routine's timing. Build a shared construction sheet for the pair and a head turnaround for the janitor. Correct shoulder and hip placement, constrain the grips, and separate overlapping limbs. Review the six bench poses and the janitor's turn at game scale with four fighters before carrying the approach to other maps.

See [fighter review](roster-polish.md), [map art](maps/ART_DIRECTION.md) and [recurring characters](maps/BACKGROUND_CHARACTERS.md).
