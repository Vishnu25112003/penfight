---
type: systems
stage: Online
---
# Backend

Accounts, ranking, rooms and tournaments. **Choice still open.**

**Stage:** Online · **Needs first:** nothing · **Back to:** [[Start Here]]

## Details

Needs: accounts, player data, ranking, matchmaking, and hosting for the Godot match server.

The site uses Supabase for data. Compare Supabase plus our own match server with Nakama, then record the choice in [[Decisions and Doubts]].

**Safety:** the server calculates points. Secret keys never go into the app. Ask for consent before any analytics.

## To-do

- [ ] Compare the two options, with monthly cost at 100 and 10,000 players
- [ ] Lead chooses and approves the cost
- [ ] Data tables and access rules
- [ ] Ranking calculated on the server
- [ ] Request limits
- [ ] Backups, and account deletion

## Done when

- [ ] A changed app cannot raise its own score
- [ ] One player cannot read another player's private data

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
