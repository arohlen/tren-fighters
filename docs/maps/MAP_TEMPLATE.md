# Arena production template

Start a folder under `docs/maps/` with a short `DESIGN.md` and an evidence log in `PROGRESS.md`. Keep the [map philosophy](MAP_PHILOSOPHY.md), [art](ART_DIRECTION.md), [systems](ENVIRONMENT_SYSTEMS.md) and [sound](AUDIO_DIRECTION.md) as shared references.

## First playable brief

| Decision | Fill in for this arena |
|---|---|
| Tactical question | What choice changes when we hide the art and play with rectangles? |
| Routes | Sketch two approaches to the strongest position, the unarmed counter and a retreat. Mark four spawns, drop points and landing space. |
| Visual identity | Name one silhouette recognizable without lettering. Reserve a quiet area behind each contested landing. |
| Signature moment | Describe the setup, payoff and visible aftermath. Specify whether it can hit anyone. |
| Sound | Pick a continuous bed and one sparse accent. Identify which combat cue has priority. |
| First decision | Compare two layouts with identical movement, gear and camera. Name the observation that would make you reject each. |

## Review checklist

- [ ] **Blockout.** Run the actual controller at 120 physics ticks per second. Check two and four spawns, pursuit both ways, a thrown plate and an unarmed challenge from each approach. Reject unavoidable spawn pressure or a perch that controls both routes. Play with hazards off. Record round lengths against the 20–60 second target.
- [ ] **Staging.** Compare three compositions over the same geometry. Check clean and crowded frames at 1280 × 720 and about 854 × 480. Match the top edge of each platform to collision. Keep one-way undersides open. Inspect contact shadows and any decorative bars players mistake for ledges.
- [ ] **Combat.** Stage four identical looks, crossed grips, a loose pickup and an incoming plate. Ask a fresh player to identify their fighter, the gear owner and the next safe landing. Repeat in grayscale, muted and with flashes off. Keep the highest contrast on playable objects.
- [ ] **Events and audio.** For hazards, log warning, first contact and recovery ticks on host and guest. Check both directions. Keep decorative motion outside collision. Try four attacks during a crowd response and simultaneous block resets. Confirm each critical warning still reads with sound off.
- [ ] **Performance.** Repeat a seeded four-player sequence twice for 48 seconds each without capture or fixed rendering speed. Target 60 FPS. Record hardware, build, viewport, average FPS, worst frame and frames over 16.67 ms. Investigate recurring spikes. Compare exported and browser results separately.
- [ ] **Decision.** Log the build, scenario, result, evidence path, unresolved risks and next decision. Track local network simulation, delayed connections and human feedback separately. Store inspection media under `.godot/` and development tools under `tests/`.

### Muscle Beach reference runs

From the project root with Godot 4.8 available as `godot`. These scripts target Muscle Beach. Adapt the stage selection, coordinates and assertions for each new layout.

```powershell
godot --headless --script tests/beach_routes.gd
godot --headless --script tests/beach.gd
godot --headless --script tests/weapons.gd
godot --windowed --resolution 1280x720 --fixed-fps 60 --script tests/beach_review.gd -- --stress
godot --windowed --resolution 854x480 --script tests/beach_equipment.gd
godot --windowed --resolution 1280x720 --disable-vsync --script tests/beach_benchmark.gd -- --full
godot --windowed --resolution 1280x720 --disable-vsync --script tests/beach_benchmark.gd -- --full --cases --trace
godot tests/map_preview.tscn -- --combat
```

In the preview, F1 changes arenas, F4 switches between study and play, F6 cycles normal, Nugget and Rage drops during play, and F8 hides the overlay. For multiplayer, run `tests/lan_mixed.gd` in two processes with `-- host --beach` first and `-- join --beach` second.

## Proposed first pass · Old School Gym (Iron Temple)

**Can an unarmed fighter slip past someone controlling a cramped throwing lane?** Compare two short opposing rack decks with a staggered pair that leaves a gap over center. Keep the floor continuous and use existing equipment behavior. Check which throws actually rebound before designing around ricochets. Reject a layout if one deck covers both exits or the center gap lets a fighter stall above pursuit.

Frame high amber windows with charcoal beams and rusty chains. Keep the fighter band quiet. Use a fan and room tone under occasional chain movement. At the edge of the room, a record deadlift shakes chalk from the rafters, leaving a clean outline where the old record plaque used to hang. Keep the dust behind the fight and the gag cosmetic. Test the rectangles before commissioning the room.
