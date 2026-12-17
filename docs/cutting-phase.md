# Cutting Phase · character brief

## Three ways to interpret “high resolution”

- **Resolution** matters if a close-up reveals blocky pixels. The game already draws its fighters with vector shapes.
- **Proportion** matters if a detailed face makes the head look bigger than its neighbours. Keep the 11.5-unit radius used by the roster.
- **Staging** matters when the face looks good alone but the expression gets lost during play. This is the priority. At 23 units across, the brows, eye bags and mouth have to carry the emotion.

In `cutting.gd`, the face uses the same geometry at both sizes. Tiny red veins appear only when enlarged. In `fighter.gd`, a separate direction controls the head so a glance never steers a weapon.

## Eight directions for animators, in order of impact

These terms come from the Disney animation principles system, illustrated in [Adobe’s animation guide](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html).

| Rank | Principle | What it means and what to ask for |
| --- | --- | --- |
| 1 | [Staging](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Arrange the action so the eye goes to the joke. Leave daylight between the hand and the imaginary burger. |
| 2 | [Timing](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Duration determines how a gesture reads. Hold the ghost’s smile after the bite before fading it out. |
| 3 | [Exaggeration](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Enlarge a telling detail. Grow the watery eyes within the same skull when The Bulk starts eating. |
| 4 | [Anticipation](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Cue an action before it happens. Reach for the grain and pause over the kitchen scale before splitting it. |
| 5 | [Secondary action](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | A smaller action reinforces the main one. Let a single tear fall after the missed grab. |
| 6 | [Follow through](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Loose parts continue moving after the body stops. Let the measuring tape swing past neutral on a reversal. |
| 7 | [Pose to pose](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Design readable key positions first. Check the waist measurement, eight-pack flex and collapse as separate frames. |
| 8 | [Ease in and ease out](https://www.adobe.com/creativecloud/animation/discover/principles-of-animation.html) | Vary the rate of change at the ends of a motion. Ease the ghost upward and slow it for the bite. |

## Other useful disciplines

**Comics** use a reaction shot to make the observer part of a gag. Turn the head towards the nearest visible meal within 320 game units. A match cannot pause for a panel change, so the reaction leaves movement and aim alone.

**Icon design** uses optical sizing to tune fine details for different display sizes. Preserve the dark eye sockets in the arena and reserve the fine veins for close-ups. The fighter moves, so test the design while he runs as well as when he stands still.

## Revised brief

Keep the standard stick-figure proportions and collision box. Use a tired face, a swinging tape and a hunched pose to identify Cutting Phase. Stage the rice and mirage as interruptible idles. Show the real burger in The Bulk’s hand, let the imaginary one vanish, then let the ghost finally eat. Save the first smile for that last beat.

Check the interaction from either side. Keep the ghost, scale and loose tape cosmetic. Verify that a distant burger leaves him alone and that a nugget pickup attracts his gaze.
