# Olympus sync tools

Purpose: how the Asmongold lists are built from the Blizzard API · owner coordinator · status live from 3.9.1.169 (O3; the weekly workflow is O4) · related [plan](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/README.md#5-build-plan), [PSS_BuildManaged.lua](../PSS_BuildManaged.lua), [07_HARNESS](../../docs/pss/07_HARNESS.md)

## Contents
- [Pipeline](#pipeline)
- [Files](#files)
- [Member key](#member-key)
- [Tests](#tests)

## Pipeline
| Step | Command | Writes | Stops on |
| --- | --- | --- | --- |
| 1 fetch | `python3 tools/olympus/fetch.py` (needs `BLIZZARD_CLIENT_ID`, `BLIZZARD_CLIENT_SECRET`) | `tools/olympus/snapshot.json` | API failure: exit 2, nothing written |
| 2 guard | `python3 tools/olympus/guard.py tools/olympus/snapshot.json [last]` | nothing | total down over 30%, or a sub-rule that had members at 0: exit 3 (plan decision 8) |
| 3 build | `lua5.1 tools/PSS_BuildManaged.lua --json tools/olympus/snapshot.json` | `PSS_Communities_Olympus/PSS_Olympus_Members.lua`, `PourSocialScore/PSS_Communities.lua` (O2 layout, unchanged) | a member with a realm, an unknown sub-rule |

API (namespace `profile-forever-us`, host `us.api.blizzard.com`): `GET /data/wow/guild/{slug}` (name, faction, ruleset, member_count) and `.../roster` (members). Forever has no realms and no guild search: every seed name is tried as a slug. Pacing: 50 calls a second, at most 30,000 an hour, 5 tries with backoff on 429, 5xx and network errors ([fetch.py:44-104](fetch.py#L44)).

## Files
| File | Holds |
| --- | --- |
| [fetch.py](fetch.py) | live, `--record DIR` (trimmed replies, [trim](fetch.py#L119)) and `--replay DIR` sources; guild filter ([wanted](fetch.py#L153)); sub-rule ([ruleset_of](fetch.py#L147), [fetch](fetch.py#L158)) |
| [guard.py](guard.py) | the safety stop ([check](guard.py#L33)); last snapshot from git `HEAD` by default |
| [seeds.json](seeds.json) | `names` (119 known names plus OLYMPUS I to C), `match` and `aliases` (plan decision 3), `rulesets` (id: sub-rule class and in-game realm) |
| [tests/](tests) | recorded replies, test seeds, expected snapshot and members file |
| [PSS_BuildManaged.lua:434-566](../PSS_BuildManaged.lua#L434) | `--json`: JSON reader and snapshot to writer guilds |

Rulesets: id 1 PvP to PVP, realm `Camwowau1realm2pvp`; id 2 Normal to PVE, realm `Camwowau1realm1pve`. This table in `seeds.json` is the source of the realms (the author, 2027-01-01; the game hides realm names). Any other id is skipped with a NOTE (2026-12-31: `olympus-royal-guard`, id 15 "Roleplay PvP", 114 members; its realm is not known).

## Member key
- Roster member `name` "Demon", key `/profile/wow/character/demon-speeding`: stored "Demon Speeding" (the surname from the slug, first letter upper case), [in_game_name](fetch.py#L132).
- The builder adds the guild's realm: "Demon Speeding-Camwowau1realm1pve"; its index key is `PSS_CanonPlayer`'s, "demon speeding-camwowau1realm1pve" (plus the game's lower case for non-ASCII capitals).
- Evidence (live run of 2026-12-31, 21,688 members): 176 roster names are in the author's Forever saves, every one as `first last-camwowau1realm1pve` and every one in a Normal (PvE) guild. No PvP roster name is in the saves; the PvP realm `Camwowau1realm2pvp` is confirmed in game (the author, 2027-01-01: `/dump GetNormalizedRealmName()` on the Forever PvP character).
- A surname's inner capitals are lost (the slug is lower case): only the displayed name differs, never the match.

## Tests
`sh tools/olympus/test_olympus.sh` (in `validate_all.sh`; no network). Expected files are regenerated with:
```
python3 tools/olympus/fetch.py --seeds tools/olympus/tests/seeds.json --replay tools/olympus/tests/replies --out tools/olympus/tests/expected-snapshot.json
lua5.1 tools/PSS_BuildManaged.lua --json tools/olympus/tests/expected-snapshot.json tools/olympus/tests/expected-members.lua /dev/null
```
The replies are the live run's, trimmed to a few members each; two are made up and say so in `tests/seeds.json`: `olympus-renamed` (a guild without "olympus" in its name) and one OLYMPUS I member added to OLYMPUS II (a player in two guilds).
