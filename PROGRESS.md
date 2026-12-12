# TREN FIGHTERS milestone tracker

Update the status and evidence after each playable build. See [DESIGN.md](DESIGN.md) for the agreed scope and [HANDOFF.md](HANDOFF.md) for reproduction steps.

| # | Milestone | Status | Exit criteria |
|---|---|---|---|
| 1 | Movement playground | Playable · validation pending | Responsive platforming, procedural animation, collisions and tests |
| 2 | Local combat | Playable · validation pending | Punch, kick, disarm and ragdoll interactions |
| 3 | Weapons | Playable · validation pending | Blocks, pickups, ammo and eight weapons |
| 4 | Round system | Playable · validation pending | Scoring, draws, timeout and map transitions |
| 5 | LAN | Playable · cross-device validation pending | Lobby, discovery, mixed seats and synchronization |
| 6 | Content | Playable · playtesting pending | Five maps, hazards and customization |
| 7 | Polish | Playable · playtesting pending | Menus, effects, accessibility and sound |
| 8 | Bots | Pending | Playable practice opponents |

## Milestone 1 evidence

- [x] Two local fighters, solid walls, one-way platforms and a shared rooftop arena.
- [x] Procedural locomotion, airborne poses, crouch, landing compression and dash trails.
- [x] 20 automated checks passed on Godot 4.8 macOS, including coyote time, jump buffering, wall reuse, player stacking and separation.
- [x] Rendered and inspected a running and jumping preview on macOS.
- [ ] Playtest live controls and animation transitions at normal speed and in slow motion. Check rapid reversals, foot sliding and wall poses.
- [ ] Verify physical gamepad input and Windows behavior.

## Milestone 2 evidence

- [x] Ground and aerial strikes, hit reactions, simultaneous contacts, disarm and pickup restriction.
- [x] Training baton, rooftop ring-outs, nonblocking jointed ragdolls and manual reset.
- [x] 17 combat and 20 movement checks passed on Godot 4.8 macOS. Inspected a rendered kick and disarm.
- [x] Held items follow the animated grip. Regression checks cover running, punching and kicking over 60 physics ticks each.
- [ ] Playtest spacing, timing and ragdoll motion with two humans and verify gamepad bindings.

## Milestone 3 evidence

- [x] Three rechargeable blocks, random drops, manual swaps, pickup locks, blinking and expiry.
- [x] Eight weapon types, eight-direction aim, ammo limits, empty feedback and nonlethal throws.
- [x] 66 weapon checks plus all 37 movement and combat checks passed on Godot 4.8 macOS. Coverage includes solid blocks, grenade consumption, sprite tip alignment, sniper travel, close-range contacts, airborne recoil, lethal sword throws, launcher bracing, rocket acceleration and practice summons. Inspected the redesigned pickups and shoulder pose in rendered previews.
- [x] Added 17 weapon effects. All 118 automated gameplay and audio checks passed. Verified all eight attack sounds through the muted Godot mixer on macOS.
- [ ] Playtest weapon balance, gamepad aiming, keyboard sharing and sound levels during simultaneous attacks. Verify Windows separately.

## Milestone 4 evidence

- [x] Local two-to-four-player match flow, frozen countdown, HUD-free play, five warning beeps, 60-second timeout and scoreless draws.
- [x] Three seconds of normal-speed play before the last survivor scores, animated results, first-to-five victory and rematch. Practice remains separate.
- [x] Three prototype rooftop layouts in shuffled cycles with randomized spawns and fresh arena state each round.
- [x] 137 checks passed on Godot 4.8 macOS including a full idle round through the main scene into the next countdown. Rendered and inspected countdown and result screens.
- [ ] Playtest match pacing and controller assignments with multiple people. Windows and physical gamepad validation remain open.

## Milestone 5 evidence

- [x] LAN setup, automatic discovery, manual IP, host settings, ready lobby with movement, colors, names and headbands.
- [x] Host authority, local prediction and reconciliation, remote interpolation, weapon and projectile snapshots, late entry and disconnect handling.
- [x] Three macOS Godot processes over loopback verified discovery replies, ready state, guest movement, shots, scoring, late spectating, zero-point entry and return to lobby.
- [x] Two processes over direct IP verified four simulated seats, guest jumping, a simultaneous projectile volley and host departure. Inspected setup and lobby previews. All 154 local regression checks passed.
- [ ] Test discovery broadcasts between physical computers, macOS/Windows interoperability, physical controllers and gameplay under real network delay and packet loss.

## Controls menu

- [x] Esc / Start menu with keyboard, mouse, stick, trigger and button bindings. Saved locally across launches. Local pause and neutral LAN input.
- [x] 171 headless checks passed, including 17 controls tests with simulated input. Inspected menu and controls previews.
- [ ] Confirm navigation, remapping and dead zones with physical controllers.

## Milestone 6 evidence

- Godot 4.8 content tests covered all four spawns on every map, local setup, accessory separation, crusher timing, machinery movement, both bridge types, replicated collision and lava cycling. Round tests covered four complete map cycles.
- Movement, combat, weapons, controls, audio mix, mode switching, idle timeout and both LAN loopback suites passed. Inspected a rendered contact sheet of all five maps and match setup.
- Playtest map balance, moving platform prediction and hazard readability on separate Mac and Windows machines. All peers need protocol TREN/3.

## Milestone 7 evidence

- The static title opens local setup, LAN hosting and joining, appearance previews, settings and quit. Godot 4.8 rendered all screens, explosion particles and temporary stains on macOS.
- The presentation tests verify saved preferences, appearance selection, reduced effects, stain removal and return to the title. The idle timeout test disables hazards so Volcano cannot eliminate idle players. Content tests separately verify lava and Warehouse bottom pickups.
- Muted audio capture verified the eight existing firing sounds and three new contact cues. Both LAN loopback suites entered through the new setup flows and covered discovery, late joins, multiple seats, disconnects and returning to the title.
- Remaining validation includes physical controllers, Mac/Windows LAN play, visual comfort and audio balance. Shared-screen players use the same presentation settings.
