-- PourSocialScore_Communities on demand (3.0 Step 3.3; 3.9.0.165: the guild
-- list moved into it), as a run.lua script on a fresh save (the shipped
-- group's rule starts off) with PSS_MANAGED_DATA set to the 3.9.0.163 member
-- list (tools/harness/fixtures/managed-3.9.0.163.lua):
--   * the member lists are not loaded at login and no shipped guild rule
--     exists yet (the core keeps only the group descriptor)
--   * chat does not load them
--   * switching the rule on loads them: every shipped guild gets its rule
--     with the shipped count, and a shipped member is blocked from the next line
local fail = false
local function check(ok, msg) if not ok then print("FAIL communities: " .. msg) fail = true end end
local loaded = function() return C_AddOns.IsAddOnLoaded("PourSocialScore_Communities") end
local db = PourSocialScoreDB

check(not loaded(), "lists loaded at login with the rule off")
check(not M.PSS_ManagedDataLoaded(), "core thinks the lists are loaded")

-- no guild before the lists load
local grp = M.PSS_ManagedGroups().olympus
check(grp and grp.guilds == nil, "the core has a guild list before the lists load")
local managedRules = 0
for _, g in pairs(db.guildData) do if type(g) == "table" and g.managed then managedRules = managedRules + 1 end end
check(managedRules == 0, managedRules .. " managed rule(s) before the lists load")

-- chat with the rule off
local lineID = 90000
local function whisper(author)
	lineID = lineID + 1
	return M.PSS_CoreFilter(nil, "CHAT_MSG_WHISPER", "hello", author, "", "", "", "", 0, 0, "", 0, lineID, nil) == true
end
check(not whisper("Somebody-Realm"), "chat blocked a stranger")
check(not loaded(), "chat loaded the lists")

-- the rule on: loaded, the same counts, a shipped member blocked
M.PSS_SetManagedGroupActive("olympus", true)
check(loaded() and M.PSS_ManagedDataLoaded(), "switching the rule on did not load the lists")
check(grp and #(grp.guilds or {}) > 100, "guild list not added on load")
local before, total = {}, 0
for _, entry in ipairs(grp and grp.guilds or {}) do
	local gkey = entry.name:lower()
	local g = db.guildData[gkey]
	check(g and g.managed == "olympus", "shipped guild rule missing: " .. entry.name)
	if g then
		before[gkey] = M.PSS_GuildMemberCount(g, gkey)
		total = total + before[gkey]
		check(before[gkey] == entry.n, ("count of %s %d, shipped %d"):format(gkey, before[gkey], entry.n))
	end
end
check(before["olympus"] == 197, "OLYMPUS count: " .. tostring(before["olympus"]))
-- empty "left this guild" marks are not saved (3.0 Step 5.2)
local empty = 0
for _, g in pairs(db.guildData) do if type(g) == "table" and g.managedGone ~= nil then empty = empty + 1 end end
check(empty == 0, empty .. " guilds have an empty mark table")
-- a mark for someone the shipped list does not have in that guild goes
db.guildData["olympus"].managedGone = { ["nobody here-classicbetapvp"] = true }
M.PSS_PruneManagedMarks()
check(db.guildData["olympus"].managedGone == nil, "an unneeded mark was kept")
-- a mark for a shipped member stays
local first = M.PSS_ShippedNames("olympus")[1]
M.PSS_ManagedTombstone("olympus", M.PSS_CanonPlayer(first))
M.PSS_PruneManagedMarks()
check(db.guildData["olympus"].managedGone and db.guildData["olympus"].managedGone[M.PSS_CanonPlayer(first)] == true, "a needed mark was removed")
check(M.PSS_GuildMemberCount(db.guildData["olympus"], "olympus") == 196, "a marked member still counted")
db.guildData["olympus"].managedGone = nil
local after = 0
for gkey, n in pairs(before) do
	local c = M.PSS_GuildMemberCount(db.guildData[gkey], gkey)
	check(c == n, ("count changed for %s: %d -> %d"):format(gkey, n, c))
	after = after + c
end
check(after == total, "total count changed")
local shipped = M.PSS_ShippedNames(M.PSS_NormalizeGuild(PourSocialScore_NS.MANAGED_DATA.olympus.guilds[1].name))[1]
check(whisper(shipped), "shipped member not blocked with the rule on")

if not fail then print("PASS communities") end
