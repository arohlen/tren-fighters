# Leg Day Skipper · design brief

## Three readings of high resolution

**Resolution** is the issue when a close-up looks pixelated. **Anatomical definition** is the issue when a flex looks like a plain circle. **Staging** is the issue when a large arm hides the expression or a held object.

Prioritise staging. The existing head in `fighter.gd` measures 23 game units across. Keep that scale, use curved muscle contours and reserve the strongest contrast for the eyes, cap and branching veins. Judge the design at arena scale before approving the portrait in `scoreboard.gd`.

## Animation direction in order of impact

The terms below follow the Disney animation principles system illustrated in [Adobe’s guide](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html).

| Rank | Principle | Direction for this model |
| --- | --- | --- |
| 1 | [Staging](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Arrange the action so its purpose is obvious. Keep both elbows outside the face during the calf inspection. |
| 2 | [Exaggeration](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Amplify a feature to clarify character. Pair an inverted triangle torso with legs only three game units wide. |
| 3 | [Pose to pose](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Build from readable key positions. Check the flex, buckle, hand catch and inverted stride separately. |
| 4 | [Anticipation](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Prepare the next action with a small cue. Shake the knees before the upper body drops. |
| 5 | [Timing](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | The duration of a pause changes the joke. Leave the detached legs standing for a beat before they walk. |
| 6 | [Follow through](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Moving parts settle at different times. Let the biceps bounce after the feet land. |
| 7 | [Secondary action](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | A smaller gesture supports the main one. Add a nervous glance on barbell pickup without redirecting the weapon. |
| 8 | [Ease in and ease out](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Vary speed around transitions. Ease into each curl and let the pose release before normal movement resumes. |

## Other disciplines

**Stage comedy** uses the double take and a reaction shot. Place the wince beside Ego Lifter’s deadlift on the results screen. Unlike a theatre audience, players can interrupt an idle at any time.

**Sports illustration** uses contour and negative space to separate overlapping limbs. Preserve a clear gap between the jaw and forearm. A static illustration can pick one angle, so also test both directions and moving grips.

## Revised brief

Give Leg Day Skipper a matte black backwards cap, raised brows, shaped biceps and spindly legs. Stage two interruptible idles, one checking for calf gains and one curling weights. Land the 1.8-second victory on his hands and let the legs take a few independent steps after elimination. Preserve the fighter collider, weapon aim and movement speed. Keep the death props out of combat collisions.
