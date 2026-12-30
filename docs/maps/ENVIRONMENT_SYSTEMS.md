# Environment systems

These are design targets. The current arena.gd defines layouts and spawns, terrain.gd advances hazards, backdrop.gd draws scenery and tests/preview.gd captures previews. Extend the smallest useful part for Muscle Beach first.

## Match rules

- Preserve two to four players, randomized comparable starts, shared camera, shuffle without immediate repeats when possible and a fixed training roof. Test each spawn against each other spawn for first pickup access and escape.
- Preserve the three-second survival window. Hazards and projectiles stay live. Queue large celebrations until the match controller confirms the point or draw.
- Keep gameplay on the host. Replicate changes to collisions, timing and interactive objects for network guests. Never let a local cosmetic animation determine a hit. Test a late visual update against the actual collision state.
- Reset gameplay destruction every round. Keep bounded cosmetic visit state per arena within a match, clear it for a fresh match and make it independent of the order maps appear.
- Separate cosmetic damage, interactive damage and structural changes. Preserve essential routes. For player-triggered objects define the initiator, warning, contact, recovery and reset. Test simultaneous hits and self-hits.

## Proposed presets

| Preset | Equipment and destruction | Danger |
|---|---|---|
| Competitive | Limited interactions, cosmetic damage | No lethal machinery or extreme events |
| Classic, default | Interactive props and selective structural changes | Selected hazards, rare major events |
| Mayhem | Full interactions and destruction | Frequent major events with readable warnings |

Keep existing hazards settings compatible while prototyping. A fall out of bounds remains lethal. Distinguish movement effects, disruption and lethal contact. Give lethal events visible and audible advance cues and a reachable escape. Some arenas should have no lethal machinery. Background actors can enter play only through a clearly announced, synchronized event.

## Review tools and budgets

Extend the map preview to hide HUD and fighters, isolate layers, trigger jokes, scrub event phases, cycle visits, reset damage and record frame times. Test normal and reduced effects with four fighters on desktop and web, locally and over multiplayer. Target 60 FPS, about 16.7 ms per frame. Record hardware, loading time and worst recurring spikes before expanding. Scale decorative work first.
