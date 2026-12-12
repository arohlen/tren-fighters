# TREN FIGHTERS

## Match rules

Two to four players compete in a local or LAN free-for-all. The last fighter standing wins the round. The host chooses the win target (default five), round duration (default 60 seconds), enabled maps and weapons (default all), and environmental hazards (default on). Aim for 20–60 seconds per round with quick transitions.

Randomly assign predefined spawns with comparable access to weapon blocks. Freeze fighters for “3, 2, 1, FIGHT!” and clear the announcement as play starts. Beep during the final five seconds. At expiry, sound a distinct cue and immediately declare a scoreless draw. No sudden death or shrinking boundary.

When one fighter remains, keep play running at normal speed for three full seconds, even if the elimination occurred on the last clock tick. Controls, attacks, projectiles and hazards stay active. Award the point only if the fighter survives the entire window. If nobody remains, immediately declare a scoreless draw. Announce the result and animate the scoreboard between rounds.

One hit from a weapon attack kills, including your own explosions and ricochets. Thrown swords kill on contact, grenades activate on throw and other thrown items cause knockdown. Falling out of the arena also eliminates a fighter. If the last fighters die simultaneously, award no point and start the next round normally.

## Combat

Draw uniformly from enabled weapons. Abandoned weapons blink briefly before disappearing after 15 seconds on the ground. Held weapons never expire. Trying to fire an empty weapon produces a click and a puff of smoke. Projectiles pass through each other. Punches, kicks, shooting and throws work in midair.

Everyone starts unarmed. Jump into a block from below to release a random weapon. It pops out, bounces and lands on the platform. Press pickup with empty hands to take a nearby weapon. Press it again to throw the held weapon, even near another one. Show the block's five-second cooldown. Carry one weapon at a time. No reserve ammo. Empty weapons can still be thrown.

Punch and kick have dedicated buttons and remain available while armed. Neither deals damage. Both interrupt actions. Prevent repeated stun locks during tuning.

| Action | Effect | Initial timing |
|---|---|---|
| Punch | Strong push, possible ring-out | 0.15 s stun |
| Kick | Slight push and disarm | 0.25 s stun |
| Throw gun | Nonlethal knockdown | 0.5 s recovery |

A kicked weapon flies free. Other fighters can grab it immediately. The disarmed fighter must wait 0.5 seconds before picking it back up.

Fire and throw horizontally in the direction the fighter faces.

| Weapon | Ammo | Behavior |
|---|---:|---|
| Pistol | 6 | Semi-automatic, 350 px range |
| Shotgun | 2 | Wide spread, short range, strong recoil opposite aim |
| Machine gun | 20 | Rapid, inaccurate fire, 420 px range |
| Sniper | 1 | Fast visible projectile, aiming line and recoil opposite aim |
| Rocket launcher | 1 | Requires a grounded crouch to shoulder and fire. Strongest recoil, accelerates from 450 to 1,950 px/s in 0.4 seconds, 155 px blast radius. |
| Grenade | Single use | Use or throw consumes the item immediately. It bounces before exploding. |
| Sword | Unlimited | Close-range sweep or lethal throw |
| Laser gun | 3 | Shots bounce off walls |
| Chicken Nugget | Unlimited | Press use three times near grounded rivals to convert them. Practice shortcut 9. |

Both fighters must be grounded and within 108 pixels. Each pulse briefly stuns opponents. Progress expires after 1.35 seconds without a hit. Converted fighters wear a red, gold and green tam and show their captain's player number. Converting a captain brings their followers along. Each living opponent converted earns the converting player one point immediately. If all survivors belong to one team with a living convert, the captain earns the round point immediately, even if the captain is out. Teams and accessories reset next round.

## Maps and movement

Shuffle enabled maps and play each once per cycle. Avoid repeats across cycles when possible. Rooftops has neon buildings and gaps. Factory uses conveyors and moving platforms. Sky High has small floating islands. Warehouse has tight corridors and vertical passages. Volcano has rising lava and elevated platforms.

Mix solid terrain and visually distinct one-way platforms. Mark breakable and collapsing platforms clearly and preserve the main structure. Telegraph lethal hazards including lava and crushers. Map hazards are independent of the round deadline.

Fighters can run, jump, double jump, steer in the air, crouch, drop through platforms and wall jump. Keep the entire arena visible with subtle camera zoom.

Start with 0.1 s to full speed, 0.08 s to stop, a 2.5-fighter-height jump and an 80% double jump. Allow 0.1 s of coyote time and buffer jumps for 0.12 s. Fighters can body block and stand on heads. Ragdolls persist until round end and react to impacts without blocking fighters or attacks.

After a wall jump, touch the ground or jump from another wall before reusing that wall.

## Presentation

Keep active play HUD-free. Show no names, scores, ammo counters, timer or health bars. Use distinct player colors, thick rounded limbs, flexible spines, oversized circular heads, static white eyes, small rounded hands and feet, and subtle ground shadows. No facial expressions.

Blend procedural poses without delaying input. Include breathing, weight shifts, leaning strides, jump crouch and extension, velocity-driven falling, landing compression, braced wall slides, torso rotation on punches, counterbalanced kicks and weapon grips. Keep bodies flat-colored with bare rounded hands and feet. Loose props tumble independently on death, while beards, ears and other attached features follow the ragdoll. Offer Classic and 15 gym personalities in the Locker Room. Keep movement, collision shapes and grips identical. Reserve the striped tam for converted fighters.

Use colorful layered vector-style backgrounds with gradients, lighting, parallax and clear foreground contrast. Add dust, sparks, cartoon explosions, shockwaves, impact lines, brief hit-stop and subtle screen shake. Let each player reduce flashes and shake and disable cartoon blood splashes and temporary stains (on by default).

Use comedic bonks, squeaks, pickup cues, dramatic impacts and victory jingles with adjustable effects volume. Defer music. The static main menu offers Local Play, Host LAN Game, Join LAN Game, Locker Room, Settings and Quit.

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
3. Weapon blocks, pickups and all eight weapons. Test interactions and eliminations.
4. Round flow, scoring and map transitions. Test simultaneous deaths and timeouts.
5. LAN hosting, discovery, synchronization and lobby. Test prediction, synchronization and disconnects.
6. Five finished maps, hazards and customization.
7. Menus, effects, audio and visual polish.
8. Practice bots.
