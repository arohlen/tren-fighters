# The Natural

The joke is that he looks equally pleased with himself on The Frog and while a duck hatches in his hand.

## What to preserve

- **Caricature** matters when a still frame loses the resemblance. Keep the swept brown hair, wide shoulders, raised brow and square chin from the supplied photo.
- **Staging** matters when the face reads but the gag disappears. A prop overlapping the smile or a duckling hidden by the score panel gives this away.
- **Timing** matters when the still looks right and the gag passes too fast. Give players time to recognise the egg before the shell breaks.

Staging is the priority. In `fighter.gd` the head is only 23 game units across. The 1.8-second victory in `scoreboard.gd` has room for one reveal. Split the references across separate routines in `natural.gd`.

## Reference notes

[The 2016 Frog Fitness event announcement](https://www.woodlandsonline.com/npps/story.cfm?nppage=58593) connects O'Hearn with the machine. It does not establish a sponsorship contract. [Generation Iron's meme coverage](https://generationiron.com/mike-ohearn-is-breaking-the-internet/) connects him with duck eggs and the slowed-down Haddaway edits. The duckling and flying hair are original sight gags. The green stamp is a joke about the fictional fighter.

## Animation vocabulary in production order

Each term comes from the Disney animation principles system as documented in [Adobe's illustrated guide](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html).

| Rank | Principle | Meaning and direction for the next pass |
| --- | --- | --- |
| 1 | [Staging](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Arrange the shot to direct attention. Keep the egg beyond the jaw and the duckling clear of the stamp. |
| 2 | [Timing](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Duration changes how an action reads. Show the intact egg through 0.85 s and hold the final stamp from 1.27 s. |
| 3 | [Pose to pose](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Build around readable key positions. Check the crouch and full extension of The Frog separately. |
| 4 | [Anticipation](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | A small cue prepares the next action. Crack the shell just before the duckling emerges. |
| 5 | [Exaggeration](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Push one feature to clarify a joke. Make the egg almost head-sized so the reveal survives the arena camera. |
| 6 | [Follow through](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Loose parts keep moving after the body stops. Let the swept hair settle after a run. |
| 7 | [Secondary action](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | A smaller motion supports the main idea. Time one tooth glint during the second Frog extension. |
| 8 | [Ease in and ease out](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Vary speed at the ends of a movement. Smooth the head tilt without slowing the simulation. |

## Borrowed techniques

**Portrait photography** uses a three-quarter view and a catchlight to draw attention to the eyes. Borrow the brow and tilted chin. Studio lighting would obscure the player colours, so keep the surfaces flat.

**Stage magic** uses a reveal and a hold. Show the whole egg, open it and pause on the duck. A stage performer controls the audience's gaze, while a player may be watching a different fighter. Repeat the reveal on the scoreboard.

## Revised brief

Adapt the supplied portrait into a flat, player-coloured caricature. Use two Frog extensions as the sole interruptible idle. Time one duck-egg reveal to the existing win window. Let the hair ascend with wings after elimination. Preserve movement, collision geometry, accessory IDs for existing selectable looks and the conversion hat's separate identity. Test both directions, the saved selection and network conversion.
