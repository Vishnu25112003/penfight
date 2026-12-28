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

## Comparison (28 December 2026)

Prices are from web pages read on 28 Dec 2026; several of them disagree, so check the providers' own price pages before paying for anything. Nothing has been bought or signed up for.

**What our game needs from a server.** A match is decided by Godot's physics (Jolt at 240 steps a second). To stop a changed app from cheating, the shots must be played out on a server that runs the same Godot physics, not on the players' phones. Turns are slow (one flick, then a few seconds of sliding), so one server can run many matches at once.

| | A: Supabase + our own Godot match server | B: Nakama |
|---|---|---|
| Accounts, player data, ranking | Supabase: Postgres database, sign-in, row-level access rules, server functions for points | Nakama: accounts, storage, leaderboards, tournaments built in |
| Matches | Our Godot game exported as a headless server on a rented machine | Nakama's own match code (Go, Lua or TypeScript) **cannot run Godot physics**, so we would still need our own Godot server, or trust the phones |
| Running it | Supabase is hosted for us; we run only the match server | Self-hosted: we run Nakama and its database ourselves; or Heroic Cloud (hosted) |
| Monthly cost, about 100 players | $0 (free plan; a free project pauses after a week with no use) or $25 (Pro), plus a small server about €4 to €20: **about $5 to $45** | Self-hosted on one small server: about €5 to €20, plus the Godot server: **about $10 to $40** |
| Monthly cost, about 10,000 players | Pro $25 (100,000 monthly users included) plus a bigger database about $15 to $60, plus 2 to 4 match servers about €20 to €80: **about $70 to $170** | Self-hosted: Nakama and database servers about $60 to $150 plus the Godot servers: **about $100 to $250**, and more of our own work. Heroic Cloud: reported from about **$600** a month (not confirmed on their page) |
| Our work | Least: one match server to look after | More: Nakama, its database and backups are ours to run |
| The site uses | Supabase (so its ideas map across, though we copy nothing) | |

**Suggestion:** A. Supabase for accounts, data and ranking (points worked out in server functions, never in the app), plus our own headless Godot match server on a small rented machine; start on the free plan for testing and Pro at launch. Nakama's main strength (its match runtime) does not fit a game whose matches need Godot's own physics.

**Before choosing, the lead should also know:** players are school children. Accounts for children need care under India's data protection law (DPDP Act 2023: a parent's consent for under-18s) and Google Play's Families rules. The simplest safe start is play without accounts (a made-up name and a code), with sign-in added later. This affects [[Sign In]] whichever option is chosen.

Sources: [Supabase pricing breakdown (flexprice)](https://flexprice.io/blog/supabase-pricing-breakdown), [Supabase pricing (instapods)](https://instapods.com/blog/supabase-pricing/), [Heroic Cloud pricing (Heroic Labs)](https://heroiclabs.com/pricing/), [Nakama OSS vs Heroic Cloud (supercraft)](https://crux.supercraft.host/blog/nakama-open-source-vs-managed-backend/), [Hetzner price adjustment](https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/), [Hetzner Cloud review (Better Stack)](https://betterstack.com/community/guides/web-servers/hetzner-cloud-review/), [Godot: exporting for dedicated servers](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html), [Headless game server hosting cost (supercraft)](https://crux.supercraft.host/blog/headless-game-server-hosting-cost/)

## To-do

- [x] Compare the two options, with monthly cost at 100 and 10,000 players (above, 28 Dec 2026)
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
