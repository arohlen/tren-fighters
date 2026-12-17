# Fighter art and animation guide

Start with the unarmed stance in `fighter.gd`, the face in `cutting.gd` and the hand and prop overlap in `protein_king.gd`. Review the same character in motion, in the locker room and at arena size.

## Diagnose the difference first

- **Silhouette** matters when the pose becomes unreadable at arena size. Look for a disappearing forearm or an accessory that looks like an extra body part.
- **Staging** matters when the individual drawings look good but the prop hides the joke. Check the near hand, the far hand, the face and the object separately.
- **Timing** matters when a strong still frame vanishes too quickly to read. Watch at normal speed and interrupt the idle halfway through.

Prioritize staging. The first weapon sheets showed shaker lids crossing mouths and hands switching to the far edge when facing left. Extra facial detail alone could not solve either problem.

## Ranked directions

These eight principles use [Adobe’s illustrated animation examples](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html). Each row translates one principle into a review instruction for this game.

| Rank | Principle and meaning | Ask for this in a pass |
| --- | --- | --- |
| 1 | Staging directs attention to the action that matters. | Keep eyes and the gripping hand readable with a plate, tub or shaker. |
| 2 | Exaggeration pushes a defining shape or expression. | Keep Classic’s plain eyes, the Skipper’s tapered legs and the King's three distinct points. |
| 3 | Pose to pose establishes key drawings before in-between motion. | Compare the first, peak and last poses of an idle and the 1.8-second win. |
| 4 | Timing gives gestures meaning through duration. | Hold one strong punchline. Add another idle only when it says something different. |
| 5 | Anticipation prepares a viewer for the main action. | Direct the eyes toward the watch or scoop before the hand moves. |
| 6 | Follow through lets loose parts settle after movement. | Test the chain, beard and crown against stops and landings. |
| 7 | Arcs make a hand or loose prop follow a believable path. | Carry the object with the hand through the entire lift, including the return. |
| 8 | Secondary action supports a main gesture. | Use an ear twitch, blink or delayed moustache fall only when it keeps the main action clear. |

## Lessons from nearby fields

**Icon design** uses negative space and silhouette to separate shapes at small sizes. Keep air between a face and the weapon. A moving arm can cross that gap during a strike, so check the surrounding poses too.

**Stage comedy** uses anticipation and timing to set up a payoff. Give a prop time to register, then return control immediately on input. A game cannot assume the audience will wait for a scene to end.

## Production brief

Build an unmistakable stick fighter with the same body scale and collision rules as Classic. Use matte player colour, clear values, deliberate edges and small highlights that hold up in the locker room. Give the fighter a readable stance, one characteristic idle or more if justified, an interruptible reaction, a victory and a clean knockout. Preserve grip origins, projectile paths, damage and pickup rules. Check remote animation as well as local play.

## Idle personality

Distinguish a repeating gesture such as breathing from a routine with a payoff and a reaction triggered by a nearby fighter. Keep Classic's stretch simple. The three early fighters who relied on gestures now use the same three-second lead-in as the later roster.

| Fighter | Anticipation | Payoff and follow through |
| --- | --- | --- |
| Tren Goblin | Raises one fist and pumps up that arm | Air escapes in three wisps and the fist sags before the arm recovers. |
| SARM Goblin | Notices a red battery and inspects his earbud | A vigorous shake restores three bars. Nearby Gym Bro nods to the same three beats. |
| Ego Lifter | Cinches his belt too hard | The gold buckle flies up. He catches it and presses it back onto the strap. |

These are cosmetic poses. Movement, combat, victory or a pickup must immediately clear them. The duet borrows the listener's clock without changing either fighter's aim or playing global audio.

## Repeatable checks

Run from the project root using Godot 4.8.

```sh
godot --headless --path . --fixed-fps 120 --script tests/roster.gd
godot --path . --audio-driver Dummy --fixed-fps 20 --script tests/gallery.gd -- --animate
```

The first command exercises live inputs, both directions, pickups, movement, throws, weapon use, deaths and serialized replica state. Run the existing LAN tests separately for actual transport. The second writes a lineup, six weapon sheets and numbered animation frames to `.godot/roster/`. Omit `-- --animate` for just the still sheets. Rows follow `Arena.LOOKS` and columns follow weapon order. Attack frames sample one instant, so use the live checks for phase changes and timing. Keep generated media out of the game export.
