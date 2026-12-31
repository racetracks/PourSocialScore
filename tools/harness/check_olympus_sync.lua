-- The Olympus sync (O3) output in game, as a run.lua script on a fresh save
-- with PSS_FLAVOUR=forever and PSS_MANAGED_DATA set to the member file that
-- tools/PSS_BuildManaged.lua --json built from the recorded API replies
-- (tools/olympus/test_olympus.sh). Each member "First Last" is blocked by its
-- guild's sub-rule under the realm of the guild's ruleset, as chat names it.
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

-- T1 NA-PVE-Alliance only: its members on the PvE realm, any case
set("PSSG0003", true)
check(C_AddOns.IsAddOnLoaded("PSS_Communities_Olympus"), 1, "PSS_Communities_Olympus not loaded")
check(blocked("Moonlight Shadows-Camwowau1realm1pve"), 1, "Moonlight Shadows (in two guilds) not blocked")
check(blocked("R\195\182ach K\195\175ng-Camwowau1realm1pve"), 1, "R\195\182ach K\195\175ng (non-ASCII) not blocked")
-- (the game also lowers non-ASCII capitals, the stub's string.lower does not:
-- the builder's second index key for that is an in-game check)
check(blocked("MOONLIGHT SHADOWS-CAMWOWAU1REALM1PVE"), 1, "MOONLIGHT SHADOWS (upper case) not blocked")
check(blocked("Cursed Infinity-Camwowau1realm1pve"), 1, "Cursed Infinity (OLYMPUS II) not blocked")
check(blocked("Smite Memaybe-Camwowau1realm1pve"), 1, "Smite Memaybe not blocked")
-- T2 not the other sub-rules, not another realm, not the name alone on another realm
check(not blocked("Atr\195\170ya Arroway-Camwowau1realm2pvp"), 2, "NA-PVP-Alliance member blocked with its sub-rule off")
check(not blocked("Ozzy Rebourne-Camwowau1realm1pve"), 2, "NA-PVE-Horde member blocked with its sub-rule off")
check(not blocked("Moonlight Shadows-Camwowau1realm2pvp"), 2, "PvE member blocked on the PvP realm")
check(not blocked("Moonlight-Shadows"), 2, "surname-as-realm form blocked")
-- T3 each other sub-rule blocks its own members
set("PSSG0002", true)
check(blocked("Atr\195\170ya Arroway-Camwowau1realm2pvp"), 3, "NA-PVP-Alliance member not blocked")
set("PSSG0005", true)
check(blocked("\195\144uckbank Forever-Camwowau1realm1pve"), 3, "NA-PVE-Horde member not blocked")
check(not blocked("Warr Bo-Camwowau1realm2pvp"), 3, "NA-PVP-Horde member blocked with its sub-rule off")
set("PSSG0004", true)
check(blocked("Warr Bo-Camwowau1realm2pvp"), 3, "NA-PVP-Horde member not blocked")
-- T4 the skipped guilds add nobody
check(not blocked("Not Optimal-Camwowau1realm1pve"), 4, "a renamed guild's name blocked")

if not fail then print("PASS olympus sync") end
