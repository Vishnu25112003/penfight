---
type: systems
stage: Foundation
---
# Turn and Round Flow

The order of a match, written as plain code.

**Stage:** Foundation · **Needs first:** [[Game Rules]], [[Project Structure]] · **Back to:** [[Start Here]]

## Details

```text
Setup > Round start > Aim > Pens moving > Check
Check > next player's Aim      nobody fell
Check > Round won              one pen left
Round won > Round start        nobody has enough rounds
Round won > Match won
```

It keeps flicks, times and the reason for each round, for the result pages.

## How it was built

`game/match/match_rules.gd` (class `MatchRules`) uses [[Game Rules]] (`game_rules.gd`) for every decision. It has no 3D nodes. The match desk drives it:

| Desk does | Call | Then |
|---|---|---|
| New match | `setup(players, opener)` | ROUND_START |
| Pens are placed | `start_round(at)`; spots come from `start_position(player)` | AIM; `turn_changed` |
| A pen is released | `flick()` (false if not allowed) | PENS_MOVING |
| PenWatch says stopped | `pens_stopped(fell, at)` | AIM, ROUND_WON, MATCH_WON, or ROUND_START for a replay |
| "Next round" | `next_round()` | ROUND_START |

- **Signals:** `state_changed`, `turn_changed`, `round_won(entry)`, `round_replayed(entry)`, `match_won(player)`.
- **Kept for the result pages:** per player, `flicks`, `knocked_off` (other pens this player knocked off) and `went_off` (own pen sent off by own shot). Per round, `history` holds the winner, flicks, flicks by player, start and end time, the shooter, who fell, and whether it was a replay. `MatchRules.describe(entry, names)` gives the line for the round list, for example "player 1 knocked player 2 off".
- **Times:** seconds since the match began, passed in by the caller. The rules never read a clock, so tests can replay a match exactly.
- **Saving:** `to_dict()` and `MatchRules.from_dict()` work through JSON text. A match can be saved at the start of any turn, between rounds, or when it is over. It cannot be saved while pens move, because the shot is not finished. Where the pens lie is saved by the desk; see [[Save]].
- **Who opens round 1** is a setting (`opener`). In the recorded match it was **player 2**: openers went P2, P1, P2, P1, P2, which is the only order that gives the shown totals of 38 and 39 flicks.

**Tests:** `game/tests/suites/test_match_rules.gd`. The recorded 3-2 match (20, 13, 7, 10 and 27 flicks; 6:34, 1:02, 0:21, 0:31, 1:15) is replayed with a save and restore through JSON before every one of its 77 flicks. It ends with the same facts as the Match Review reference image: won 3-2, flicks 38 and 39, knocked off 2 and 3, went off 0 and 0.

## To-do

- [x] Write the states in match_rules.gd with no 3D nodes
- [x] Turn order that skips players who are out
- [x] First player changes each round
- [x] All cases from Game Rules, including both pens falling
- [x] Save and restore at any turn

## Done when

- [x] Tests cover 2, 3 and 6 players, own falls and double falls
- [x] The recorded 3-2 match can be replayed as a test

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone (Galaxy F17: 7 whole matches in the heat run, 29 Dec 2026)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done** (30 Dec 2026)
