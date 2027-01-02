-- What the managed guild rules are on a real save after this tree's logins
-- (validate_all.sh, wh_realsaves.sh). When the save had any rule of the
-- olympus group, the save after has one olympus rule per guild the shipped
-- list names (PourSocialScore_Communities/PSS_Olympus_Members.lua), none
-- other, each with no marks and no stored members but those that hold a
-- note or a choice of the player's own (upgrade step 12, 3.9.1.178), kept
-- without the fields the list gives back (the rule's guild, the shipped
-- mark, a listed member's date). Every rule of another group is unchanged.
--   lua5.1 tools/harness/check_managed_real.lua <save before, or - for a fresh one> <save after>
local here = arg[0]:match("^(.*)/[^/]*$") or "."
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
-- the shipped guilds: lower-case name -> { lower-case "first last" = true }
local function shippedGuilds()
	local env = { PourSocialScore_NS = {} }
	local chunk = assert(loadfile(here .. "/../../PourSocialScore_Communities/PSS_Olympus_Members.lua"))
	setfenv(chunk, env)
	chunk()
	local data = env.PourSocialScore_NS.MANAGED_DATA and env.PourSocialScore_NS.MANAGED_DATA.olympus
	local out, n = {}, 0
	for _, list in ipairs(data and data.guilds or {}) do
		local names = {}
		for name in (list.members or ""):gmatch("[^\n]+") do names[name:lower()] = true end
		out[list.name:lower()] = names
		n = n + 1
	end
	return out, n
end
local before, after = arg[1] == "-" and {} or load(arg[1]), load(arg[2])
local shipped, nShipped = shippedGuilds()
local function count(t) local n = 0 for _ in pairs(type(t) == "table" and t or {}) do n = n + 1 end return n end
local OWN_FLAGS = { "excludedGroup", "excludedGuildInvite", "excludedWhispers", "excludedChat" }
local function ownChoice(m)
	if type(m.note) == "string" and m.note ~= "" then return true end
	if type(m.block) == "table" and next(m.block) ~= nil then return true end
	if type(m.opts) == "table" and next(m.opts) ~= nil then return true end
	for _, f in ipairs(OWN_FLAGS) do if m[f] == true then return true end end
	return false
end
local had, other = 0, {}
for k, g in pairs(before) do
	if type(g) == "table" and g.managed == "olympus" then had = had + 1
	elseif type(g) == "table" and g.managed then other[k] = count(g.members) end
end
local fails = {}
local left, kept = {}, 0
for k, g in pairs(after) do
	if type(g) == "table" and g.managed == "olympus" then left[#left + 1] = k end
end
table.sort(left)
if had > 0 then
	local extra = {}
	for _, k in ipairs(left) do
		local names = shipped[k]
		local g = after[k]
		if not names then extra[#extra + 1] = k end
		if g.managedGone ~= nil then fails[#fails + 1] = k .. " keeps its marks" end
		for mk, m in pairs(type(g.members) == "table" and g.members or {}) do
			local listed = names and type(mk) == "string" and names[(mk:match("^([^%-]+)") or mk)] or false
			if type(m) ~= "table" or not ownChoice(m) then
				fails[#fails + 1] = k .. " stores member " .. tostring(mk) .. " with nothing of the player's own"
			elseif m._managed ~= nil or (type(m.guild) == "string" and m.guild:lower() == k) or (listed and m.whenBlocked ~= nil) then
				fails[#fails + 1] = k .. " stores member " .. tostring(mk) .. " with fields the list gives"
			else
				kept = kept + 1
			end
		end
	end
	if #left ~= nShipped or #extra > 0 then
		fails[#fails + 1] = ("%d olympus rule(s) for %d shipped guild(s)%s"):format(#left, nShipped, #extra > 0 and ("; not shipped: " .. table.concat(extra, ", ")) or "")
	end
elseif #left > 0 then
	fails[#fails + 1] = "olympus rule(s) created on a save that had none"
end
for k, n in pairs(other) do
	if type(after[k]) ~= "table" or count(after[k].members) ~= n then fails[#fails + 1] = "rule of another group changed: " .. k end
end
if #fails > 0 then print("FAIL " .. table.concat(fails, "; "))
else print(("PASS managed real (%d olympus rule(s) before, %d after, %d member(s) kept with the player's own)"):format(had, #left, kept)) end
