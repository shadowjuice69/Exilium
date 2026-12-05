# Classic Buildings

**Ruleset:** Exiled Reign — Classic  
**Status:** Names and in-game summary descriptions captured from the user's game UI. Detailed per-acre formulas, efficiency interactions, caps, and full construction/raze mechanics have not yet been supplied. Do not infer or invent them.

## Building types

| Building | In-game description |
|---|---|
| Homes | Houses peasants and raises birth rate. |
| Farmlands | Produces 60 bushels of food per acre each tick. |
| Workshops | Reduces gold construction costs and exploration costs; enough coverage can make construction free. |
| Banks | Generates gold each tick and increases income, up to a 37.5% income bonus. |
| Forges | Improves troop offence and reduces military training time. |
| Training Yards | Reduces training gold, military wages and draft gold; wages and draft can fall by roughly half. |
| Barracks | Shortens attack travel time and reduces mercenary hiring costs. |
| Forts | Raises defensive military efficiency, up to a 37.5% bonus. |
| Castles | Cuts what a successful attack takes from you, and the honour you lose to it, by up to 50%. It does not guard against thieves. |
| Infirmaries | Raises birth rate, helps cure plague and reduces military casualties in battle. |
| Mage Guilds | Trains wizards each tick for spellcasting, and makes the spells you cast last longer. |
| Rune Towers | Produces runes each tick to pay for spells. |
| Hideouts | Improves thievery effectiveness, reduces thief losses and helps resist enemy operations. |
| Watchtowers | Catches enemy thieves and reduces the damage of successful heists and dirty work. |
| Academies | Produces scientists. |
| Schools | Produces science books for your province. |
| Libraries | Increases the effects of your science, up to a 37.5% bonus. |
| Dungeons | Holds prisoners captured in battle for use in future attacks. |

**Count:** 18 building types.

## Construction and razing summary (province snapshot)

These values are a point-in-time province UI snapshot, not universal Classic rules.

| Field | Displayed value |
|---|---:|
| Total land | 933 acres |
| Construction cost | 477 gc/acre |
| Unbuilt land | 209 acres |
| Maximum buildable now | 65 |
| Construction time | 14 days |
| Raze cost | 346 gc/acre |
| Free building credits | 65 |
| Maximum razeable now | 65 |

The UI also indicates that crews can be recalled from unfinished construction.

## Province building snapshot

Counts and percentages below are copied as displayed. “In progress” is separate from completed “Built” counts. The final Build column displayed 0 for every row in the supplied snapshot.

| Building | Built | Displayed % | In progress | Build |
|---|---:|---:|---:|---:|
| Homes | 76 | 10.0% | 17 | 0 |
| Farmlands | 55 | 7.1% | 11 | 0 |
| Workshops | 0 | 0.0% | 0 | 0 |
| Banks | 81 | 10.3% | 15 | 0 |
| Forges | 33 | 3.5% | 0 | 0 |
| Training Yards | 113 | 14.0% | 18 | 0 |
| Barracks | 0 | 0.0% | 0 | 0 |
| Forts | 79 | 10.2% | 16 | 0 |
| Castles | 0 | 0.0% | 0 | 0 |
| Infirmaries | 49 | 5.2% | 0 | 0 |
| Mage Guilds | 81 | 10.3% | 15 | 0 |
| Rune Towers | 56 | 7.0% | 9 | 0 |
| Hideouts | 0 | 0.0% | 0 | 0 |
| Watchtowers | 0 | 0.0% | 0 | 0 |
| Academies | 0 | 0.0% | 0 | 0 |
| Schools | 0 | 0.0% | 0 | 0 |
| Libraries | 0 | 0.0% | 0 | 0 |
| Dungeons | 0 | 0.0% | 0 | 0 |

## Outstanding data

Not yet documented:
- Exact effects per acre for each building, except the Farmlands output stated above.
- How effects scale with Building Efficiency.
- Building-specific maximums and diminishing returns.
- Exact construction and razing formulas.
- How Workshops, race modifiers, building credits, and other modifiers combine.
- Recall/cancellation rules for unfinished construction.

Do not treat missing values as zero. Do not treat this province snapshot as a rules reference.
