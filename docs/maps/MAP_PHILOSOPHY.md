# Tren Fighters map philosophy

## The brief

Build four arenas in one absurd bodybuilding world. Each should be recognizable with the fighters hidden and tactically distinct with the art hidden. A player should see an escape route, a spectator should see a joke, and a returning player should notice what changed.

Start with [Muscle Beach](muscle-beach/DESIGN.md). Finish one arena to release quality before multiplying the work. The five current layouts are prototypes. Keep them available for comparison during development. Weapons come later. Design around the existing gym gear, consumables and pickups.

## What are we solving?

- **Level design** needs work if everyone races for the same perch even with plain rectangles.
- **Staging** needs work if the route plays well until the crowd, sunlight and equipment appear.
- **Environmental storytelling** needs work if swapping the signs makes two locations interchangeable.

Start with level design. A beautiful roof that lets one fighter stall until the draw timer expires needs a second approach before it needs better shadows.

## Reframe vocabulary, ranked by impact

Each entry pairs a production term with a reference and a direction we can give during review.

1. **Blockout** means a playable draft made of simple shapes. [Neon White’s Smackdown](https://book.leveldesignbook.com/process/blockout) went through repeated drafts. Build the racks and stands at real jump distances before painting them.
2. **Counters** are answers to an opponent’s strategy. [The Level Design Book’s balance model](https://book.leveldesignbook.com/process/combat/balance) uses rock-paper-scissors. Show how a fighter without equipment can dislodge someone holding the high rack.
3. **Staging** directs attention to the most important action. [Disney animation principles](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation) apply here. Freeze four fighters mid-brawl and check which moving shape you notice first.
4. **Flow** describes how it feels to travel between areas. [Spa’s Eau Rouge in The Level Design Book](https://book.leveldesignbook.com/process/layout/flow) illustrates how successive turns connect. Run both directions through the arena without stopping and flag awkward landings.
5. **Anticipation** prepares the audience for the next action. [Disney’s windup example](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation) applies to a loaded bar. Show the shaft bending before a drop and give players time to act.
6. **Secondary action** supports the main performance without stealing attention. [Disney animation principles](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation) suggest a small follow-through. Let a spectator lower their sunglasses after a near miss while the next attack remains clear.
7. **Environmental storytelling** lets objects imply past events. [Gone Home](https://book.leveldesignbook.com/process/env-art/storytelling) offers a model. Match the janitor’s distinctive wrist wraps to the portrait on his trolley.
8. **Massing** groups forms by their perceived volume and weight. [The Level Design Book’s lighting study](https://book.leveldesignbook.com/process/lighting) uses light to separate groups. Make the rack read as one broad structure before adding bolts and plates.
9. **Parallax** creates depth by moving layers at different rates. [Godot Parallax2D](https://docs.godotengine.org/en/stable/tutorials/2d/2d_parallax.html) supports this. Let the pier drift less than the fence while keeping landings locked to collision.
10. **Audio buses** group sounds for independent mixing. [Godot’s bus system](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html) lets us lower surf and chatter together without losing the kettlebell cue.

## Lessons from neighboring fields

| Field | What transfers | Where it breaks |
|---|---|---|
| Cartoon animation | Stage the setup, hold and payoff in a clear silhouette. | The audience can look away. Leave a readable aftermath and allow the joke to recur. |
| Motorsport | Test flow through a sequence of turns and landings. | Fighters reverse direction and interrupt each other. Walk each route backward under pressure. |
| Sound mixing | Group voices, effects and ambience on buses. | Nobody knows when four attacks will overlap. Test the busiest mix and provide visible warnings. |

## Production order

| Arena | Tactical proposal | Signature moment |
|---|---|---|
| Muscle Beach | Open lower lane, exposed high crossings | Flex-off attracts a growing crowd |
| Iron Temple | Close quarters and ricochets | A record deadlift shakes chalk from the rafters |
| Commercial Gym | Treadmills redirect pursuit | The Lunk Alarm catches a dropped dumbbell |
| Mr. Trenlympia | Stage control with exposed flanks | Judges score eliminations and upgrade their protection |

Aim across the eventual pool for roughly 40% combat-focused, 40% interactive and 20% chaotic. These are guides, not quotas for four maps. Keep the 20–60 second round target and quick rematches. Prioritize fun, readability, identity, comedy and secrets in that order.

See [art direction](ART_DIRECTION.md), [systems](ENVIRONMENT_SYSTEMS.md), [cast](BACKGROUND_CHARACTERS.md) and [audio](AUDIO_DIRECTION.md).
