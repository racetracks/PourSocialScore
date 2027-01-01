# Olympus sync tools

Purpose: how the Asmongold lists are built from the Blizzard API · owner coordinator · status live from 3.9.1.170 (O3), weekly workflow from 3.9.1.173 (O4) · related [plan](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/README.md#5-build-plan), [PSS_BuildManaged.lua](../PSS_BuildManaged.lua), [07_HARNESS](../../docs/pss/07_HARNESS.md)

## Contents
- [Pipeline](#pipeline)
- [Workflow](#workflow)
- [Files](#files)
- [Member key](#member-key)
- [Tests](#tests)

## Pipeline
| Step | Command | Writes | Stops on |
| --- | --- | --- | --- |
| 1 fetch | `python3 tools/olympus/fetch.py` (needs `BLIZZARD_CLIENT_ID`, `BLIZZARD_CLIENT_SECRET`) | `tools/olympus/snapshot.json` | API failure: exit 2, nothing written |
| 2 guard | `python3 tools/olympus/guard.py tools/olympus/snapshot.json [last]` | nothing | total down over 30%, or a ruleset that had members at 0: exit 3 (plan decision 8) |
| 3 build | `lua5.1 tools/PSS_BuildManaged.lua --json tools/olympus/snapshot.json` | `PourSocialScore_Communities/PSS_Olympus_Members.lua` (in the Communities addon since 3.9.1.174), `PourSocialScore/PSS_Communities.lua` (one rule, ruleset boxes; unchanged by a sync) | a member with a realm, a snapshot `v` other than 2, a ruleset not in the builder's `rulesets` or marked `none` (HC) |

API (namespace `profile-forever-us`, host `us.api.blizzard.com`): `GET /data/wow/guild/{slug}` (name, faction, ruleset, member_count) and `.../roster` (members). Forever has no realms and no guild search: every seed name is tried as a slug. Pacing: 50 calls a second, at most 30,000 an hour, 5 tries with backoff on 429, 5xx and network errors ([fetch.py:44-104](fetch.py#L44)).

## Workflow
[olympus-sync.yml](../../.github/workflows/olympus-sync.yml): Mondays 07:23 UTC and by hand (Actions, Olympus sync, Run workflow; needs the file on `main`); It checks out `main`; a push of the build branch `claude/olympus-o4-sync` is a dry run on that branch (every step, no PR).

| Step | Does | Stops on |
| --- | --- | --- |
| 1 to 3 | the [pipeline](#pipeline), secrets `BLIZZARD_CLIENT_ID`, `BLIZZARD_CLIENT_SECRET`; the guard's last snapshot is `tools/olympus/snapshot.json` on `main` | fetch, guard or builder failure |
| change | `git diff` of `PourSocialScore_Communities/PSS_Olympus_Members.lua` and `PourSocialScore/PSS_Communities.lua` | no change: no build, no PR |
| sizes | members file bytes (`wc -c`) and resident KB (`loadfile` plus `collectgarbage("count")`) | - |
| 5 build | next build after every open PR's build (`PSS_AFTER_BUILD`, [versions.py](../versions.py)), `bump_version.sh build "Managed Communities: Asmongold lists updated, N players"` (N unique names), [record_build.py](record_build.py) fills the history, 06 and 14 stubs, `build_history.py archive` keeps 14 under its cap | - |
| 4 checks | `check_rules.sh`, `check_secrets.lua`, `validate_all.sh` (packed lists, Olympus checks; scratch gate with `SCRATCH_TOKEN`), no client secret in any changed file | any failure: no PR |
| PR | commit, force-push `olympus-sync/<date>`, open (or update) the PR against `main` with the guild, player and size table, record its number, start `rules.yml` on the branch (a PR opened with the workflow token starts no CI; an optional `PSS_SYNC_TOKEN` secret makes the PR start it), close older open `olympus-sync/*` PRs as superseded | - |

Merge order: a data PR opened while another build's PR is open takes the build after it; merge that PR first, then run the sync by hand once: the new data PR, on the new `main`, supersedes the old one.

## Files
| File | Holds |
| --- | --- |
| [fetch.py](fetch.py) | live, `--record DIR` (trimmed replies, [trim](fetch.py#L120)) and `--replay DIR` sources; guild filter ([wanted](fetch.py#L154)); ruleset box ([ruleset_of](fetch.py#L148), [fetch](fetch.py#L159)) |
| [record_build.py](record_build.py) | the sync build's history, 06 and 14 text from the snapshot and the sizes |
| [guard.py](guard.py) | the safety stop ([check](guard.py#L33)); last snapshot from git `HEAD` by default |
| [seeds.json](seeds.json) | `names` (119 known names plus OLYMPUS I to C), `match` and `aliases` (plan decision 3), `rulesets` (id: ruleset box key `rs`) |
| [tests/](tests) | recorded replies, test seeds, expected snapshot and members file |
| [PSS_BuildManaged.lua:467-594](../PSS_BuildManaged.lua#L467) | `--json`: JSON reader and snapshot to writer guilds |

Rulesets (3.9.1.171, one box each, both factions; snapshot `v` 2, each guild's `rs`): id 1 PvP to PVP, id 2 Normal to PVE, id 3 Roleplay to RP, id 15 Roleplay PvP to RPPVP. Forever lists no Hardcore ruleset (API ruleset index, `dynamic-forever-us`, 2027-01-01, [run 53081992716](https://github.com/racetracks/PourSocialScore/actions/runs/53081992716)): the builder's HC box is `none` (greyed in game) until `seeds.json` maps an id to HC. Any other id is skipped with a NOTE. No realms anywhere: the author, 2027-01-01, "we can't determine the realm. there are several dozen realms. don't build any logic around realm names".

## Member key
- Roster member `name` "Demon", key `/profile/wow/character/demon-speeding`: stored "Demon Speeding" (the surname from the slug, first letter upper case), [in_game_name](fetch.py#L132). No realm is stored.
- The builder writes the Olympus group `anyRealm = true`: members "First Last" and one bucket set keyed by the name part of `PSS_CanonPlayer`'s key ("demon speeding"), plus the game's lower case for non-ASCII capitals.
- In game, [P.ShippedOf](../../PourSocialScore_Communities/PSS_CommunityLogic.lua#L95) ignores the realm part of the incoming canon key for an `anyRealm` group: "Demon Speeding-AnyRealm" matches. Other groups keep name and realm. Forever names are unique per region, so name alone is correct there.
- A surname's inner capitals are lost (the slug is lower case): only the displayed name differs, never the match.

## Tests
`sh tools/olympus/test_olympus.sh` (in `validate_all.sh`; no network). Expected files are regenerated with:
```
python3 tools/olympus/fetch.py --seeds tools/olympus/tests/seeds.json --replay tools/olympus/tests/replies --out tools/olympus/tests/expected-snapshot.json
lua5.1 tools/PSS_BuildManaged.lua --json tools/olympus/tests/expected-snapshot.json tools/olympus/tests/expected-members.lua /dev/null
```
The replies are the live run's, trimmed to a few members each; two are made up and say so in `tests/seeds.json`: `olympus-renamed` (a guild without "olympus" in its name) and one OLYMPUS I member added to OLYMPUS II (a player in two guilds).
