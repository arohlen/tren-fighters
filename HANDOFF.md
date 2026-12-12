# TREN FIGHTERS handoff

Milestones 1–7 are playable. See [progress and remaining validation](PROGRESS.md). Next is milestone 8, practice bots.

## Main menu and effects

F5 opens main.tscn. Choose **Customize** to preview and save default names, colors and accessories for four seats. **Settings** includes controls, effects volume, camera shake, flash intensity and a toggle for cartoon blood and temporary stains. Presentation preferences and appearance defaults are stored on this computer in user://presentation.cfg. Set shake to zero to disable camera movement and zoom. At zero flash intensity, warning zones stay visible without pulsing.

Press **Esc** or controller **Start** during play to change settings or return to the main menu. Local melee hits pause the match simulation for 40 ms. LAN simulation continues without hit-stop. Local cosmetics run independently on each peer. Music remains deferred.

## Local setup and maps

Choose **Local Play** from the main menu or press **L** during a match, select two to four players, choose appearances and rules, then click **Local play**. Two players can share the keyboard. For three or four, connect a controller for each extra seat. Appearance choices last through rematches. The training roof stays fixed.

Factory's striped press warns with a red column. Sky High's cracked gold bridge turns red before collapsing. Blasts destroy Warehouse's cracked bridge. Volcano cycles every 18 seconds. Hazards off fixes machinery in place, preserves bridges and removes the press and lava. Gaps remain lethal. The host resolves contacts and sends terrain timing and collision state to guests.

Run `tests/content.gd` like the rounds suite. Run `tests/preview.gd -- --maps` with graphics enabled for a contact sheet in `user://maps.png`.

## LAN play

1. Run the same project revision on each computer. Choose **Host LAN Game** or **Join LAN Game** from the main menu. Choose a name, color and one of nine looks for each local seat. Connect one controller per extra seat. Color conflicts use the next available color.
2. One computer chooses the win target, round time, maps, hazards and weapon pool and clicks **Host LAN game**. Others choose the host from the list or enter the host's LAN IP and click **Join**. Use 127.0.0.1 for another process on the same machine.
3. Practice movement in the lobby. Click **Ready** once per computer, including the host. The host clicks **Start match** with two to four fighters. Late joiners spectate until the next round. The host presses Space for a rematch.
4. **Esc** or controller **Start** opens the menu. Choose Leave LAN to return to a fresh local match. Leaving as host ends everyone's match and returns guests to the title with an explanation.

The host listens on UDP 28760 for ENet and UDP 28761 for discovery. Use a trusted LAN. If discovery broadcasts are blocked, try direct IP. The lobby lists local IPv4 addresses. Choose the address on the same network as the guests.

lan.gd handles connections, discovery, per-computer ready state, seat ownership and roster changes. lan_screen.gd owns the setup and lobby controls. Only the host runs combat, randomness, scoring and the match clock. Client input changes use reliable delivery. Every fourth physics tick the host sends compressed snapshots in chunks of at most 1,100 bytes. replica.gd predicts local movement and corrects against authoritative positions, interpolates remote positions and renders replicated items. Sound and visual events use a separate channel. Ragdolls are cosmetic local simulations. No host migration or reconnect score recovery.

Opening match.tscn directly bypasses the title screen. The match controller in match.gd evaluates survivors after all contacts each tick. A lone fighter must survive three more seconds of normal gameplay to score. Zero survivors or multiple survivors at expiry draw. Each new round replaces the entire arena. scoreboard.gd draws only outside play. The five enabled maps shuffle without immediate repeats when possible.

Default play is two fighters. During the first countdown, press 3 with two connected controllers or 4 with three. Mint uses the keyboard and mouse. Controllers in order play Coral, Gold and Iris. Coral also has keyboard controls. At match end use Space, Enter, R or Start → Rematch. P switches to practice and discards current scores. Press P again to start a new match.

## Input settings

Open Esc or Start → Controls. Select a binding and press the new key, mouse button, pad button, stick direction or trigger. Reusing an input swaps the two assignments. Backspace or controller Back clears a binding. Esc or Start backs out. Choose Save controls to persist settings on this computer in user://controls.cfg. Restore defaults is staged until saved.

settings.gd runs as an autoload so it also works in standalone practice. bindings.gd samples two keyboard layouts, Player 1 mouse actions and one shared pad layout. Local play pauses while the menu is open. LAN play continues with neutral input for all seats on the computer showing the menu. Loopback smoke tests use separate UDP ports 38760 and 38761.

## Run and verify

M starts a match from practice, including when arena.tscn is run directly. It leaves an active match alone. P toggles modes from either launch path.

Open project.godot in Godot 4.8 and press F5. On macOS from the repository root, use these commands for play, automated checks and a rendered preview respectively.

```sh
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
"$GODOT" --path .
"$GODOT" --headless --path . --fixed-fps 120 --script res://tests/movement.gd
"$GODOT" --headless --path . --fixed-fps 120 --script res://tests/content.gd
"$GODOT" --headless --path . --fixed-fps 120 --script res://tests/polish.gd
"$GODOT" --path . --script res://tests/preview.gd -- --polish
"$GODOT" --path . --script res://tests/preview.gd -- --effects
"$GODOT" --headless --path . --fixed-fps 120 --script res://tests/controls.gd
"$GODOT" --headless --path . --fixed-fps 120 --script res://tests/combat.gd
"$GODOT" --headless --path . --fixed-fps 120 --script res://tests/weapons.gd
"$GODOT" --headless --path . --fixed-fps 120 --script res://tests/rounds.gd
"$GODOT" --headless --path . --fixed-fps 120 --script res://tests/mode_switch.gd
"$GODOT" --headless --path . --fixed-fps 120 --script res://tests/match_smoke.gd
zsh tests/run_lan_smoke.sh
zsh tests/run_lan_smoke.sh lan_mixed
"$GODOT" --path . --script res://tests/preview.gd -- --lan
"$GODOT" --path . --script res://tests/preview.gd -- --lobby
"$GODOT" --path . --script res://tests/audio_mix.gd
"$GODOT" --path . --script res://tests/preview.gd
"$GODOT" --path . --script res://tests/preview.gd -- --combat
"$GODOT" --path . --script res://tests/preview.gd -- --weapons
"$GODOT" --path . --script res://tests/preview.gd -- --round
```

The preview writes user://preview.png and exits. The test runner exits nonzero on failed checks.

weapon_audio.gd caches synthesized weapon, round, melee and elimination cues and plays them through a pool of 12 voices. The headless tests verify audio data and event timing. The audio mixer test requires a real audio driver and mutes its output while capturing each weapon sound.

| Action | Mint | Coral (temporary keyboard alternative) | Gamepad |
|---|---|---|---|
| Move | A / D | Left / Right | Left stick |
| Crouch | S | Down | Stick down |
| Jump | Space | Up | South button |
| Dash | Shift | Enter | West button |
| Punch | F | J | Right bumper |
| Kick | G | K | East button |
| Pick up | E | U | North button |
| Aim | Mouse when clicking | Arrow keys | Right stick |
| Use weapon | Left click or Q | I | Right trigger |
| Throw item | Right click or T | O | Left bumper |

Hit the underside of a solid gold diamond block, then jump around it to reach the pickup. Pick up another to swap. Both use and throw consume a grenade immediately. Hold fire for the machine gun. Click to aim at the cursor or use Q/T for facing direction. Crouch on the ground to shoulder and fire the launcher. Coral's Down arrow braces it without aiming down.

Playground shortcuts equip a fresh weapon directly. Use 1 pistol, 2 shotgun, 3 machine gun, 4 sniper, 5 launcher, 6 grenade, 7 sword or 8 laser. Hold Y with the number for Coral. Keys 9 and 0 eliminate Mint and Coral respectively. R resets the scene. Keep these testing shortcuts out of competitive matches.

Hold crouch and press jump to drop through a ledge. Jump again in the air or against a wall. The first pad controls Coral and the second controls Mint. The extra keyboard layout allows testing without a controller.

arena.gd gathers inputs and draws the training arena. fighter.gd advances each fighter at 120 Hz and draws the pose. The tests drive the same step function directly.

## Read first

- [Game specification and milestone order](DESIGN.md)
- [Game terminology](GLOSSARY.md)
- [Host authority and movement prediction](docs/adr/0001-host-authority.md)
- [Multiple players on one computer](docs/adr/0002-local-and-lan-players.md)

The intended feel is a fast, comedic 2D platform fighter with expressive body movement and responsive controls. Duck Game inspired the scramble for random weapons. Use original characters, levels and assets. The key visual test is whether even an unarmed stick figure feels fluid and alive while moving, with a completely static face.

## Suggested milestone 1 acceptance checks

1. Launch a Godot 4 GDScript project directly into a playable test arena. Include a solid floor, one-way platforms, opposing walls and space to dash. Keep the whole arena visible.
2. Verify keyboard and gamepad movement against every ability and tuning target in DESIGN.md. Check edge jumps, buffered landings, double jumps, wall reuse, platform drops and dash cooldowns.
3. Use a second fighter to check body blocking, standing on heads and separating without getting stuck.
4. Inspect the movement poses at normal speed and in slow playback. Check foot placement, joint bends, landing compression and transitions during abrupt reversals. Animation must never delay input. Keep active play HUD-free.
5. Add automated movement tests. Record the Godot version, controls, launch and test commands, results and any untested platforms for the next handoff.

Keep movement independent of device polling for future prediction. Networking comes in milestone 5. Movement numbers are starting values for playtesting.
