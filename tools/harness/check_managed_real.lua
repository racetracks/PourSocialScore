-- What 3.9.1.165 leaves of the managed guild rules on a real save
-- (wh_realsaves.sh): when the save had any rule of the olympus group, the
-- save after this tree's logins has exactly one, OLYMPUS, with no stored
-- members and no marks, and every rule of another group is unchanged.
--   lua5.1 tools/harness/check_managed_real.lua <save before, or - for a fresh one> <save after>
local function load(path)
	local env = {}
	local chunk = assert(loadfile(path))
	setfenv(chunk, env)
	chunk()
	for _, holder in ipairs({ "PSS_GuildsDB", "PourSocialScoreDB" }) do
		local gd = type(env[holder]) == "table" and env[holder].guildData
		if type(gd) == "table" and next(gd) then return gd end
	end
	return {}
end
local before, after = arg[1] == "-" and {} or load(arg[1]), load(arg[2])
local function count(t) local n = 0 for _ in pairs(type(t) == "table" and t or {}) do n = n + 1 end return n end
local had, other = 0, {}
for k, g in pairs(before) do
	if type(g) == "table" and g.managed == "olympus" then had = had + 1
	elseif type(g) == "table" and g.managed then other[k] = count(g.members) end
end
local fails = {}
local left = {}
for k, g in pairs(after) do
	if type(g) == "table" and g.managed == "olympus" then left[#left + 1] = k end
end
if had > 0 then
	if #left ~= 1 or left[1] ~= "olympus" then fails[#fails + 1] = #left .. " olympus rule(s) left: " .. table.concat(left, ", ") end
	local g = after.olympus
	if g and count(g.members) > 0 then fails[#fails + 1] = "OLYMPUS keeps " .. count(g.members) .. " member(s)" end
	if g and g.managedGone ~= nil then fails[#fails + 1] = "OLYMPUS keeps its marks" end
elseif #left > 0 then
	fails[#fails + 1] = "olympus rule(s) created on a save that had none"
end
for k, n in pairs(other) do
	if type(after[k]) ~= "table" or count(after[k].members) ~= n then fails[#fails + 1] = "rule of another group changed: " .. k end
end
if #fails > 0 then print("FAIL " .. table.concat(fails, "; ")) else print(("PASS managed real (%d olympus rule(s) before)"):format(had)) end
