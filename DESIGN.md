# TREN FIGHTERS

## Match rules

Two to four players compete in a local or LAN free-for-all. The last fighter standing wins the round. The host chooses the win target (default five), round duration (default 60 seconds), enabled maps and weapons (default all), and environmental hazards (default on). Aim for 20–60 seconds per round with quick transitions.

Randomly assign predefined spawns with comparable access to weapon blocks. Freeze fighters for “3, 2, 1, FIGHT!” and clear the announcement as play starts. Beep during the final five seconds. At expiry, sound a distinct cue and immediately declare a scoreless draw. No sudden death or shrinking boundary.

When one fighter remains, keep play running at normal speed for three full seconds, even if the elimination occurred on the last clock tick. Controls, attacks, projectiles and hazards stay active. Award the point only if the fighter survives the entire window. If nobody remains, immediately declare a scoreless draw. Announce the result and animate the scoreboard between rounds.

Lethal equipment hits eliminate in one hit, including your own rebounds. Tren Rage absorbs one such hit. Falling out of the arena also eliminates a fighter. If the last fighters die simultaneously, award no point and start the next round normally.

## Combat

Crates draw from common (60%), rare (30%) and legendary (10%) tiers. Skip disabled tiers and weight the remaining tiers proportionally. Every enabled pickup in a tier has the same chance. Cooldown is five seconds. Silver, purple and gold effects identify tiers.

Everyone starts unarmed. Jump into the underside of a crate, then collect the item with Pickup. Carry one at a time. Use activates an item. Pickup or Throw discards it for nonlethal knockdown, even near another pickup. Discards become collectible on landing. Abandoned items blink before expiring after 15 seconds on the ground. Held items never expire. Projectiles pass through each other.

Punch and kick have dedicated buttons and remain available while armed. Neither deals damage. Both interrupt actions. Prevent repeated stun locks during tuning.

| Action | Effect | Initial timing |
|---|---|---|
| Punch | Strong push, possible ring-out | 0.15 s stun |
| Kick | Slight push and disarm | 0.25 s stun |
| Discard | Nonlethal knockdown | 0.5 s recovery |

A kicked weapon flies free. Other fighters can grab it immediately. The disarmed fighter must wait 0.5 seconds before picking it back up.

### Gym pickups

| Key | Pickup | Uses | Behavior |
|---|---|---|---|
| 1 | Dumbbell | 1 | Heavy arc, one lethal bounce, breaks the Warehouse bridge. |
| 2 | Weight Plate | 1 | Piercing disc standing, rolling with two rebounds crouched, diagonal dive with one bounce in air. |
| 3 | Barbell | Unlimited | Wind up for 0.25 s, spin for 0.8 s, then 0.6 s dizzy. Active spins resist punches. |
| 4 | Kettlebell | Unlimited | Swing forward with momentum, even airborne. Cooldown 0.8 s. |
| 5 | Protein Shaker | 1 | Hold to shake, release to spray chocolate shake for 0.12–0.24 s. Droplets fall and splash against terrain. Full pressure at 1 s. Bursts at 1.55 s and knocks the user down. |
| 6 | Forbidden Pre-Workout | 1 | Drink for 0.4 s. Gain 80% speed, 50% attack speed and 30% jump height for 8 s, then crash for 2 s. |
| 7 | Smelling Salts | 1 | Instant 205 px nonlethal shockwave, disarm and upward hop. |
| 8 | Tren Rage | 1 | A 0.6 s syringe animation activates the buff. Absorb one lethal equipment hit. Random aim error up to 40 degrees and melee overswing persist for the full 12 s. |
| 9 | Chicken Nugget | Unlimited | Convert nearby rivals with two pulses. |

Common pickups occupy slots 1–4, rare 5–7 and legendary 8–9. Different supplements stack. Repeating one refreshes it. An interrupted supplement stays in hand unless disarmed. Shields cannot prevent falls, hazards or conversion. Each attack can strike a given fighter only once.

Nugget pulses reach 165 pixels even in the air. Each hit stuns for 0.35 seconds. Progress expires after three seconds without a hit. Converted fighters wear a red, gold and green tam and show their captain's player number. Converting a captain brings their followers along. Each living opponent converted earns the converting player one point immediately. If all survivors belong to one team with a living convert, the captain earns the round point immediately, even if the captain is out. Teams and accessories reset next round.

## Maps and movement

Shuffle enabled maps and play each once per cycle. Avoid repeats across cycles when possible. Rooftops has neon buildings and gaps. Factory uses conveyors and moving platforms. Sky High has small floating islands. Warehouse has tight corridors and vertical passages. Volcano has rising lava and elevated platforms.

Mix solid terrain and visually distinct one-way platforms. Mark breakable and collapsing platforms clearly and preserve the main structure. Telegraph lethal hazards including lava and crushers. Map hazards are independent of the round deadline.

Fighters can run, jump, double jump, steer in the air, crouch, drop through platforms and wall jump. Keep the entire arena visible with subtle camera zoom.

Start with 0.1 s to full speed, 0.08 s to stop, a 2.5-fighter-height jump and an 80% double jump. Allow 0.1 s of coyote time and buffer jumps for 0.12 s. Fighters can body block and stand on heads. Ragdolls persist until round end and react to impacts without blocking fighters or attacks.

After a wall jump, touch the ground or jump from another wall before reusing that wall.

## Presentation

Keep active play HUD-free. Show no names, scores, ammo counters, timer or health bars. Use distinct player colors, thick rounded limbs, flexible spines, oversized circular heads, static white eyes, small rounded hands and feet, and subtle ground shadows. Show small circular timers above boosted fighters, with a shield while protected. Exaggerate faces during supplement effects.

Blend procedural poses without delaying input. Include breathing, weight shifts, leaning strides, jump crouch and extension, velocity-driven falling, landing compression, braced wall slides, torso rotation on punches, counterbalanced kicks and weapon grips. Accessories follow movement and fly off on death. Offer sunglasses, cowboy hat, Viking helmet, headband, top hat, crown, beanie and mohawk.

Use colorful layered vector-style backgrounds with gradients, lighting, parallax and clear foreground contrast. Add dust, sparks, cartoon explosions, shockwaves, impact lines, brief hit-stop and subtle screen shake. Let each player reduce flashes and shake and disable cartoon blood splashes and temporary stains (on by default).

Use comedic bonks, squeaks, pickup cues, dramatic impacts and victory jingles with adjustable effects volume. Defer music. The static main menu offers Local Play, Host LAN Game, Join LAN Game, Customize, Settings and Quit.

## Platform

Build in Godot 4 with GDScript. Support cross-platform LAN play between macOS and Windows, with configurable keyboard and mouse controls and gamepad controls.

## Multiplayer

Predict local movement, reconcile with host updates and interpolate remote fighters. Eliminate and remove disconnected guests. Return to the lobby if fewer than two players remain.

One player hosts from the main menu. The host resolves movement, combat, eliminations and weapon randomness. Discover LAN games automatically or enter an IP address. If the host leaves, explain why the match ended and return everyone to the main menu.

Allow any mix of local and network players up to four total, with one keyboard and mouse seat per computer and controllers for additional seats. In the lobby players choose names, colors and appearance, practice movement and mark themselves ready. The host controls settings and starts the match. Late arrivals with an available slot spectate until the next round and enter with zero points. Add practice bots after core multiplayer works.

## Playable milestones

Design the simulation for multiplayer from day one. Start automated tests alongside the first milestone and expand coverage as each feature lands.

1. Movement playground with procedural animation, collisions and platforming.
2. Local combat with punches, kicks, disarms and ragdolls.
3. Weapon blocks, pickups and all nine pickups. Test interactions and eliminations.
4. Round flow, scoring and map transitions. Test simultaneous deaths and timeouts.
5. LAN hosting, discovery, synchronization and lobby. Test prediction, synchronization and disconnects.
6. Five finished maps, hazards and customization.
7. Menus, effects, audio and visual polish.
8. Practice bots.
