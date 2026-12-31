-- Seeing members of a managed guild in the world (3.0 Step 3.3; 3.9.0.164:
-- managed guilds store no members), as a run.lua script on a fresh save with
-- PSS_MANAGED_DATA set to the 3.9.0.163 member list
-- (tools/harness/fixtures/managed-3.9.0.163.lua): with the rule off nothing is
-- loaded or stored; with it on neither someone new nor a shipped member is
-- stored under the managed rule.
local fail = false
local function check(ok, msg) if not ok then print("FAIL communities seen: " .. msg) fail = true end end
local loaded = function() return C_AddOns.IsAddOnLoaded("PourSocialScore_Communities") end
local db = PourSocialScoreDB

check(not loaded(), "lists loaded at login with the rule off")
local function stored()
	local n = 0
	for _ in pairs(db.guildData.olympus and db.guildData.olympus.members or {}) do n = n + 1 end
	return n
end
M.PSS_UpdatePlayerUnit("Newface-Realm", nil, "OLYMPUS")
check(not loaded(), "seeing someone in a guild with no rule loaded the lists")
check(db.guildData.olympus == nil, "seeing someone in a shipped guild made a rule")
M.PSS_SetManagedGroupActive("olympus", true)
check(loaded() and db.guildData.olympus ~= nil, "switching the rule on did not load the lists")
M.PSS_UpdatePlayerUnit("Newface-Realm", nil, "OLYMPUS")
check(stored() == 0, "someone new seen in a managed guild was stored")
local shipped
for _, entry in ipairs(PourSocialScore_NS.MANAGED_DATA.olympus.guilds) do
	if entry.name == "OLYMPUS" then shipped = M.PSS_ShippedNames(M.PSS_NormalizeGuild(entry.name))[1] end
end
check(type(shipped) == "string", "no shipped OLYMPUS member in the fixture")
M.PSS_UpdatePlayerUnit(shipped, nil, "OLYMPUS")
check(stored() == 0, "a shipped member seen in the world was stored")

if not fail then print("PASS communities seen") end
