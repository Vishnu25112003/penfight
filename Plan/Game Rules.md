---
type: rules
---
# Game Rules

The single source for rules. Back to [[Start Here]].

| Rule | Value |
|---|---|
| Goal | Knock the other pen off the desk while yours stays on |
| Turn | One flick, then wait until every pen stops |
| Out | The pen has left the desk and fallen. A pen hanging over the edge is still in |
| Own pen falls | You lose the round |
| Miss | Turn passes to the next player |
| Match with 2 or 3 players | First to 3 rounds |
| Match with 4 to 6 players | First to 2 rounds |
| 3 or more players | Last pen on the desk wins the round. Players who are out wait |
| First flick | Moves to another player each round |
| Starting positions | Rotate between rounds |

Sources: the match played on 25 December, and the site's articles on rules and ways to play.

## Our choices where the site was not clear

- **Both pens fall on one shot:** replay the round with the same first player.
- **A pen balances forever:** if nothing has moved for 2 seconds, it is in.
- **Nobody can finish:** no limit in the first version. The reference match had a 27-flick round, so long rounds are normal.

## Checked on the live site, 25 December 2026

Read the site's "How to play pen fight" page in the browser (look only):

- **Turns:** "Continue taking turns until one pen is out." With three or more players, "take turns in a fixed order" and "keep the shooting order fixed after each knockout". So **the turn passes after every shot, hit or miss**. Knocking a pen off does not give an extra flick.
- **Edge:** the site lists three edge rules. Ours is its "fall rule": a pen must leave the desk and fall. A hanging pen survives.
- **Self-out and double-out:** a self-out gives the round to the other player. For a double-out the site says "a replay is the cleanest option", which matches our choice.

## How the rules work with 3 to 6 players

One rule covers every case. After the pens stop, everyone whose pen fell is out. Then count the pens still in:

- **0 left:** everyone still in fell on one shot. **Replay** the round, with the same first player and the same starting spots. With 2 players this is "both pens fall".
- **1 left:** that player wins the round. This also covers "own pen falls" with 2 players, because the other pen is the last one left.
- **2 or more:** the next player still in flicks, in seat order. A shooter whose own pen fell is simply out and waits.

## Rules as code and tests

`game/match/game_rules.gd` has the rules as plain code. `game/tests/suites/test_game_rules.gd` tests them. Pen behaviour is tested in `game/tests/test_runner.gd`.

| Rule | Tests |
|---|---|
| Goal | `test_goal_knock_other_off_wins_round` |
| Turn: one flick, wait until every pen stops | `test_watch_stops_after_flick` (runner) |
| Out, hanging pen is in | `test_pen_off_desk_is_out`, `test_pen_over_edge_is_in` (runner) |
| Own pen falls | `test_own_pen_falls_loses_round`, `test_own_pen_falls_with_three_players_puts_you_out` |
| Miss | `test_miss_passes_turn` |
| 2 or 3 players: first to 3 | `test_two_or_three_players_first_to_three` |
| 4 to 6 players: first to 2 | `test_four_to_six_players_first_to_two`, `test_player_count_limits` |
| 3 or more: last pen wins, out players wait | `test_three_or_more_last_pen_wins`, `test_out_players_wait` |
| First flick moves each round | `test_first_flick_rotates` |
| Starting positions rotate | `test_starting_positions_rotate` |
| Choice: both pens fall, replay | `test_double_fall_replays`, `test_everyone_left_falls_replays` |
| Choice: balancing pen is in after 2 s | `test_balancing_pen_counts_as_stopped_after_two_seconds`, `test_moving_pen_never_counts_as_stopped` |
| Choice: no flick limit | `test_no_flick_limit` |

**Rotation details:** in round r (counted from 0, and a replay keeps its number), player 1 + r opens, and player p starts at spot (p + r) mod players. Where each spot is on the desk belongs to [[Match Desk]].

- [x] Lead confirms these three choices, and the 3-to-6-player reading above, in [[Decisions and Doubts]] (confirmed 30 Dec 2026)
- [x] Each rule in the table has a test. See [[Test Plan]]
