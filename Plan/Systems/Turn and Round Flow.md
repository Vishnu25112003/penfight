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

## To-do

- [ ] Write the states in match_rules.gd with no 3D nodes
- [ ] Turn order that skips players who are out
- [ ] First player changes each round
- [ ] All cases from Game Rules, including both pens falling
- [ ] Save and restore at any turn

## Done when

- [ ] Tests cover 2, 3 and 6 players, own falls and double falls
- [ ] The recorded 3-2 match can be replayed as a test

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
