-- The Olympus sync output in game (3.9.1.170), as a run.lua script on a fresh
-- save with PSS_FLAVOUR=forever, PSS_MANAGED_DATA set to the member file that
-- tools/PSS_BuildManaged.lua --json built from the recorded API replies plus
-- the realm-matched "fixture" group of tools/harness/fixtures/managed-groups.lua,
-- and PSS_MANAGED_MANIFEST set to that fixture's manifest
-- (tools/olympus/test_olympus.sh). The Olympus group is anyRealm: a member
-- listed "First Last" is blocked, whatever realm chat shows, while the one
-- Asmongold rule is on and its guild's ruleset box is ticked (3.9.1.171, one
-- box per ruleset, both factions); the fixture group still needs its realm.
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

local function tick(rs, on) M.PSS_SetManagedRuleset("olympus", rs, on) end

-- T0 rule off: nobody blocked, nothing loaded
check(not blocked("Moonlight Shadows-AnyRealm"), 0, "Moonlight Shadows blocked with every rule off")
check(not C_AddOns.IsAddOnLoaded("PourSocialScore_Communities_Olympus"), 0, "PourSocialScore_Communities_Olympus loaded with every rule off")
-- T1 the rule on with only the PvE box: its members whatever realm chat shows, any case
for _, rs in ipairs({ "PVP", "RP", "RPPVP", "HC" }) do tick(rs, false) end
check(PourSocialScoreDB.olyRulesetsOff == "HC,PVP,RP,RPPVP", 1, "saved boxes " .. tostring(PourSocialScoreDB.olyRulesetsOff))
check(not C_AddOns.IsAddOnLoaded("PourSocialScore_Communities_Olympus"), 1, "a box loaded the lists with the rule off")
set("PSSG0001", true)
check(C_AddOns.IsAddOnLoaded("PourSocialScore_Communities_Olympus"), 1, "PourSocialScore_Communities_Olympus not loaded")
for _, realm in ipairs({ "AnyRealm", "Camwowau1realm2pvp", "Camwowau1realm1pve" }) do
	check(blocked("Moonlight Shadows-" .. realm), 1, "Moonlight Shadows-" .. realm .. " (in two guilds) not blocked")
end
check(blocked("Moonlight Shadows"), 1, "Moonlight Shadows (no realm) not blocked")
check(blocked("R\195\182ach K\195\175ng-Somewhere"), 1, "R\195\182ach K\195\175ng (non-ASCII) not blocked")
-- (the game also lowers non-ASCII capitals, the stub's string.lower does not:
-- the builder's second index key for that is an in-game check)
check(blocked("MOONLIGHT SHADOWS-ANYREALM"), 1, "MOONLIGHT SHADOWS (upper case) not blocked")
check(blocked("Cursed Infinity-AnyRealm"), 1, "Cursed Infinity (OLYMPUS II) not blocked")
check(blocked("\195\144uckbank Forever-AnyRealm"), 1, "a Horde PvE member not blocked (one box, both factions)")
-- T2 not the other boxes, not a name that is not listed
check(not blocked("Atr\195\170ya Arroway-AnyRealm"), 2, "PvP member blocked with its box clear")
check(not blocked("Warr Bo-AnyRealm"), 2, "Horde PvP member blocked with its box clear")
check(not blocked("Lizer Forever-AnyRealm"), 2, "RP-PvP member blocked with its box clear")
check(not blocked("Moonlight-Shadows"), 2, "surname-as-realm form blocked")
check(not blocked("Moonlight Shadowz-AnyRealm"), 2, "an unlisted name blocked")
-- T3 each box alone blocks its own members: PvP (both factions), RP-PvP (ruleset 15)
tick("PVE", false)
check(not blocked("Moonlight Shadows-AnyRealm"), 3, "PvE member blocked with its box cleared")
tick("PVP", true)
check(blocked("Atr\195\170ya Arroway-Camwowau1realm2pvp"), 3, "Alliance PvP member not blocked")
check(blocked("Warr Bo-AnyRealm"), 3, "Horde PvP member not blocked")
check(not blocked("Lizer Forever-AnyRealm"), 3, "RP-PvP member blocked under the PvP box")
tick("PVP", false)
tick("RPPVP", true)
check(blocked("Lizer Forever-AnyRealm"), 3, "RP-PvP member not blocked")
check(not blocked("Warr Bo-AnyRealm"), 3, "PvP member blocked under the RP-PvP box")
-- every box ticked again: nothing saved
for _, rs in ipairs({ "PVP", "PVE", "RP", "RPPVP", "HC" }) do tick(rs, true) end
check(PourSocialScoreDB.olyRulesetsOff == nil, 3, "all boxes ticked still saved " .. tostring(PourSocialScoreDB.olyRulesetsOff))
check(blocked("Moonlight Shadows-AnyRealm") and blocked("Warr Bo-AnyRealm") and blocked("Lizer Forever-AnyRealm"), 3, "a member not blocked with every box ticked")
-- T4 the renamed guild adds nobody
check(not blocked("Not Optimal-AnyRealm"), 4, "a renamed guild's name blocked")
-- T5 a realm-matched group still needs its realm
set("PSSG9001", true)
check(blocked("Ggg-Realmone"), 5, "fixture member Ggg-Realmone not blocked")
check(not blocked("Ggg-Realmtwo"), 5, "fixture member blocked on another realm")
-- T6 the rule off: nobody blocked, whatever the boxes say
for _, id in ipairs({ "PSSG0001", "PSSG9001" }) do set(id, false) end
check(not blocked("Moonlight Shadows-AnyRealm"), 6, "Moonlight Shadows blocked with the rule off")
check(not blocked("Ggg-Realmone"), 6, "Ggg-Realmone blocked with the rule off")
-- T7 empty inputs on the setter (PSS 02 1.12)
for _, v in ipairs({ { nil }, { false }, { {} }, { "" }, { "A,B" } }) do
	check(M.PSS_SetManagedRuleset("olympus", v[1], false) == false, 7, "setter took " .. tostring(v[1]))
end
check(M.PSS_SetManagedRuleset(nil, "PVP", false) == false and M.PSS_SetManagedRuleset({}, "PVP", false) == false, 7, "setter took a bad group")
check(PourSocialScoreDB.olyRulesetsOff == nil, 7, "a refused call saved " .. tostring(PourSocialScoreDB.olyRulesetsOff))

if not fail then print("PASS olympus sync") end
