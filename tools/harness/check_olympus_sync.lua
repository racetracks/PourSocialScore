-- The Olympus sync output in game (3.9.1.170), as a run.lua script on a fresh
-- save with PSS_FLAVOUR=forever, PSS_MANAGED_DATA set to the member file that
-- tools/PSS_BuildManaged.lua --json built from the recorded API replies plus
-- the realm-matched "fixture" group of tools/harness/fixtures/managed-groups.lua,
-- and PSS_MANAGED_MANIFEST set to that fixture's manifest
-- (tools/olympus/test_olympus.sh). The Olympus group is anyRealm: a member
-- listed "First Last" is blocked by its guild's sub-rule whatever realm chat
-- shows; the fixture group still needs its realm.
local fail = false
local function check(ok, t, msg) if not ok then print(("FAIL olympus sync: T%d %s"):format(t, msg)) fail = true end end

local function index(id)
	local db = PourSocialScoreDB
	for i = 1, #db.filterID do if db.filterID[i] == id then return i end end
end
local function set(id, v)
	local i = index(id)
	if i then M.PSS_SetFilterActive(i, v) end
end
local lineID = 93000
local function blocked(author)
	lineID = lineID + 1
	return M.PSS_CoreFilter(nil, "CHAT_MSG_WHISPER", "hello", author, "", "", "", "", 0, 0, "", 0, lineID, nil) == true
end

-- T0 rule off: nobody blocked, nothing loaded
check(not blocked("Moonlight Shadows-AnyRealm"), 0, "Moonlight Shadows blocked with every rule off")
check(not C_AddOns.IsAddOnLoaded("PSS_Communities_Olympus"), 0, "PSS_Communities_Olympus loaded with every rule off")
-- T1 NA-PVE-Alliance only: its members whatever realm chat shows, any case
set("PSSG0003", true)
check(C_AddOns.IsAddOnLoaded("PSS_Communities_Olympus"), 1, "PSS_Communities_Olympus not loaded")
for _, realm in ipairs({ "AnyRealm", "Camwowau1realm2pvp", "Camwowau1realm1pve" }) do
	check(blocked("Moonlight Shadows-" .. realm), 1, "Moonlight Shadows-" .. realm .. " (in two guilds) not blocked")
end
check(blocked("Moonlight Shadows"), 1, "Moonlight Shadows (no realm) not blocked")
check(blocked("R\195\182ach K\195\175ng-Somewhere"), 1, "R\195\182ach K\195\175ng (non-ASCII) not blocked")
-- (the game also lowers non-ASCII capitals, the stub's string.lower does not:
-- the builder's second index key for that is an in-game check)
check(blocked("MOONLIGHT SHADOWS-ANYREALM"), 1, "MOONLIGHT SHADOWS (upper case) not blocked")
check(blocked("Cursed Infinity-AnyRealm"), 1, "Cursed Infinity (OLYMPUS II) not blocked")
-- T2 not the other sub-rules, not a name that is not listed
check(not blocked("Atr\195\170ya Arroway-AnyRealm"), 2, "NA-PVP-Alliance member blocked with its sub-rule off")
check(not blocked("Ozzy Rebourne-AnyRealm"), 2, "NA-PVE-Horde member blocked with its sub-rule off")
check(not blocked("Moonlight-Shadows"), 2, "surname-as-realm form blocked")
check(not blocked("Moonlight Shadowz-AnyRealm"), 2, "an unlisted name blocked")
-- T3 each other sub-rule blocks its own members; Roleplay PvP (ruleset 15) is PvP
set("PSSG0002", true)
check(blocked("Atr\195\170ya Arroway-Camwowau1realm2pvp"), 3, "NA-PVP-Alliance member not blocked")
check(blocked("Lizer Forever-AnyRealm"), 3, "Roleplay PvP guild member not blocked under NA-PVP-Alliance")
set("PSSG0005", true)
check(blocked("\195\144uckbank Forever-AnyRealm"), 3, "NA-PVE-Horde member not blocked")
check(not blocked("Warr Bo-AnyRealm"), 3, "NA-PVP-Horde member blocked with its sub-rule off")
set("PSSG0004", true)
check(blocked("Warr Bo-AnyRealm"), 3, "NA-PVP-Horde member not blocked")
-- T4 the renamed guild adds nobody
check(not blocked("Not Optimal-AnyRealm"), 4, "a renamed guild's name blocked")
-- T5 a realm-matched group still needs its realm
set("PSSG9001", true)
check(blocked("Ggg-Realmone"), 5, "fixture member Ggg-Realmone not blocked")
check(not blocked("Ggg-Realmtwo"), 5, "fixture member blocked on another realm")
-- T6 all off again: nobody blocked
for _, id in ipairs({ "PSSG0002", "PSSG0003", "PSSG0004", "PSSG0005", "PSSG9001" }) do set(id, false) end
check(not blocked("Moonlight Shadows-AnyRealm"), 6, "Moonlight Shadows blocked with the rule off")
check(not blocked("Ggg-Realmone"), 6, "Ggg-Realmone blocked with the rule off")

if not fail then print("PASS olympus sync") end
