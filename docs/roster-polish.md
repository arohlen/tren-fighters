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
| Tren Goblin | Watches the arm grow in three pulses | He plugs the leak with one finger. The arm loses pressure again and hangs limp until he snaps back. |
| SARM Goblin | Freezes at one red bar, shakes the earbud, blows into it and taps his forehead twice | The battery fills. Nearby Gym Bro joins three beats. One time in five, the bud flies out and he checks for witnesses. |
| Ego Lifter | Checks for witnesses, inhales and tightens his belt | The buckle hits his forehead before he catches it. Sometimes he sets a belt PR and swoons. |

These are cosmetic poses. Movement, combat, victory or a pickup must immediately clear them. The duet borrows the listener's clock without changing either fighter's aim or playing global audio.

### Directing the failed repair

The original idle in `fighter.gd` raised an arm while `goblin.gd` drew three escaping wisps. If the finger appears to miss, check **staging**. If the finger connects but the repair seems useless, check **timing**. If the arm looks rigid as it loses air, check **follow through**. Timing matters most here because the pause tells us he thinks he fixed it.

These are ranked applications of [Adobe's illustrated animation principles](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html).

| Rank | Principle and plain meaning | Direction for this shot |
| --- | --- | --- |
| 1 | Timing controls how long an action takes. | Stop the air during contact and hold the size steady for half a second. |
| 2 | Staging makes the main action easy to see. | Draw the finger in front of the torso and put the vent under the bicep. |
| 3 | Anticipation cues what happens next. | Shift the eyes toward the fist before the first pump. |
| 4 | Exaggeration pushes a defining contrast. | Make the third pump biggest and the deflated arm absurdly thin. |
| 5 | Pose to pose establishes the key drawings first. | Compare the proud peak, the seal and the limp wrist in both directions. |
| 6 | Arcs give a gesture a curved path. | Swing the hand under the chin to reach the vent. |
| 7 | Follow through lets a loose part keep moving. | Let the wrist wobble as pressure drops, then settle for the stare. |
| 8 | Secondary action supports the main gesture. | Grow the vein with the muscle and save the steam for the angry recovery. |

Silent comedy lends the false victory and the reaction hold. A player can interrupt either beat, so never lock movement for the payoff. Puppetry lends a shared contact point for the fingertip and vent. Unlike a physical puppet, the rig mirrors instantly, so calculate both in the same local coordinates. The visual arm must never extend the hitbox.

**Brief.** After three quiet seconds, stage a 5.2-second routine. Three pumps lead to a proud hold. Air escapes, one finger seals the hole, then a larger puff sends the wrist wobbling. Let him stare at the tiny arm before his angry recovery. Leave every gesture interruptible.

### Directing the earbud repair

If a viewer misses the blow, check **staging** at match size. If the battery looks full before the repair, check **timing**. If Gym Bro reacts too early, check **secondary action** against the shared clock. Staging comes first because hair, earbud and sweat all occupy the same small area in the original pose.

The ranked directions below use [Adobe's illustrated animation principles](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html).

| Rank | Principle and plain meaning | Direction for this shot |
| --- | --- | --- |
| 1 | Staging directs attention. | Expose the gap between pursed lips and the speaker so the breath reads. |
| 2 | Timing assigns a duration to each beat. | Delay the three green bars until the second forehead tap. |
| 3 | Anticipation prepares an action. | Freeze the nod and open the eyes before reaching for the bud. |
| 4 | Pose to pose establishes key positions. | Check the grip at the ear, mouth, temple and catch. |
| 5 | Arcs give movement a curved path. | Throw the bud clear of the curls and return it to the palm. |
| 6 | Follow through lets loose parts settle later. | Let the curls rebound just after the head dips. |
| 7 | Secondary action supports the main idea. | Sync Gym Bro to the same beats while leaving the catch to SARM Goblin. |
| 8 | Exaggeration pushes a reaction. | Let panic shrink the pupils and let the triumphant grin linger. |

Interface design lends a familiar battery shape and bar count. A floating prop must disappear before it resembles a permanent HUD. Silent comedy lends the double take. Keep it short enough that a player can leave mid-gag without losing control.

**Brief.** Stage a six-second silent repair with one shared hand and earbud path. Keep one blinking red bar through the shake and blow. The forehead taps earn two orange bars and three yellow bars. Four green bars, a bounce and a gold bolt mark recovery. Keep the terminal on the right in both directions. Use the final beat to launch the bud occasionally, then catch it and glance sideways before putting it back. Roll once per idle on a cosmetic random stream. Keep the two outcomes available in gallery renders with the default and `--launch` options.

### One more notch

If the buckle vanishes behind the face, check **staging**. If it looks as if he threw it on purpose, check **anticipation**. If the PR looks like a knockout, check **timing**. Start with staging. The old `pop_offset` in `ego.gd` measured everything from a moving waist. Keeping the buckle in its own arc makes the forehead impact and catch legible.

These eight directions apply [Adobe's illustrated animation principles](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) to the two endings.

| Rank | Principle and plain meaning | Direction for the shot |
| --- | --- | --- |
| 1 | Staging keeps the main action visible. | Keep the buckle clear of the face on ascent and the burger below The Bulk's eyes. |
| 2 | Anticipation prepares a surprise. | Scan for witnesses, inhale, grip both ends and tremble before either outcome. |
| 3 | Arcs give a flying object a believable path. | Join the spinning buckle's ascent, forehead impact and rebound into the palm. |
| 4 | Squash and stretch show force through changes in shape. | Narrow the waist, then let the stomach spring out as the stitched strap opens. |
| 5 | Timing gives a pause meaning. | Let him enjoy the golden PR and confetti before a half-second slump. |
| 6 | Follow through lets loose parts keep moving. | Flutter the ribbons and the loose belt after his hands release. |
| 7 | Exaggeration pushes a telling feature. | Build redness, a twitch and a vein as he strains. End with a smug flex. |
| 8 | Secondary action supports the main joke. | The Bulk checks his stomach and takes another bite. Powerlifter shakes his head before checking his watch. |

Stage magic lends misdirection through eye movement. Here the audience should follow the buckle through the whole trick. Sports broadcasts lend the brief record graphic, but a cosmetic joke must never change the scoreboard. Keep PR lettering and the numeral on the buckle readable when mirrored.

**Brief.** After three quiet seconds, play one six-second attempt. Give the usual failed cinch a starry impact, an embarrassed look and a looser fit. Roll the 15 percent success once per attempt on the cosmetic random stream. The faint never stuns the fighter. Allow pickup, movement and combat to interrupt either outcome. Use `--animate --record` for the rare gallery ending.

## Repeatable checks

Run from the project root using Godot 4.8.

```sh
godot --headless --path . --fixed-fps 120 --script tests/roster.gd
godot --path . --audio-driver Dummy --fixed-fps 20 --script tests/gallery.gd -- --animate
```

The first command exercises live inputs, both directions, pickups, movement, throws, weapon use, deaths and serialized replica state. Run the existing LAN tests separately for actual transport. The second writes a lineup, six weapon sheets and numbered animation frames to `.godot/roster/`. Omit `-- --animate` for just the still sheets. Rows follow `Arena.LOOKS` and columns follow weapon order. Attack frames sample one instant, so use the live checks for phase changes and timing. Keep generated media out of the game export.
