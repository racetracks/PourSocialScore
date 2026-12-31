-- Normalises a saved file for same_saves.sh (3.4.1.51, core uplift S2b):
-- the Player Ignore List's old layout (seven parallel arrays) and the new
-- one (`list`, one sparse record per entry) are written in the new shape,
-- with a legacy duplicate of one kind and name dropped (the first stays),
-- and the upgrade record's step, undo slot and failure are left out (a stage that adds an upgrade
-- step moves it on purpose), and so is the Spyglass self log (pssHot, PSS_LoggingDB.pss, 3.8.0.116: timed
-- lines an upgrade writes). Everything else is written as it is, so the
-- other stores are still compared byte for byte.
--   lua5.1 tools/harness/same_norm.lua <in.lua> <out.lua>
local here = arg[0]:match("^(.*)/[^/]*$") or "."
local H = dofile(here .. "/wow_stub.lua")
local env = {}
local chunk = assert(loadfile(arg[1]))
setfenv(chunk, env)
chunk()

local ARRAYS = { "ignoreList", "typeList", "factionList", "dateList", "notes", "expList", "syncInfo" }
local function text(s) return type(s) == "string" and s ~= "" and s or nil end

local function record(names, i, t)
	local e = { name = names[i], date = text(t.dateList[i]), faction = text(t.factionList[i]), note = text(t.notes[i]) }
	if t.typeList[i] ~= nil and t.typeList[i] ~= "player" then e.kind = t.typeList[i] end
	if type(t.expList[i]) == "number" and t.expList[i] > 0 then e.exp = t.expList[i] end
	if type(t.syncInfo[i]) == "table" and #t.syncInfo[i] > 0 then e.sync = t.syncInfo[i] end
	return e
end

for _, holder in ipairs({ "PourSocialScoreDB", "PSS_PlayersDB" }) do
	local t = env[holder]
	if type(t) == "table" and type(t.ignoreList) == "table" then
		for _, k in ipairs(ARRAYS) do if type(t[k]) ~= "table" then t[k] = {} end end
		local list, seen = type(t.list) == "table" and t.list or {}, {}
		for i = 1, #list do seen[(list[i].kind or "player") .. ":" .. tostring(list[i].name):lower()] = true end
		for i = 1, #t.ignoreList do
			local e = record(t.ignoreList, i, t)
			local key = (e.kind or "player") .. ":" .. tostring(e.name):lower()
			if not seen[key] then seen[key] = true; list[#list + 1] = e end
		end
		t.list = list
		for _, k in ipairs(ARRAYS) do t[k] = nil end
	end
	if type(t) == "table" and type(t.list) == "table" then
		-- (a list with duplicates written by the old layout's code path)
		local out, seen = {}, {}
		for _, e in ipairs(t.list) do
			local key = (e.kind or "player") .. ":" .. tostring(e.name):lower()
			if not seen[key] then seen[key] = true; out[#out + 1] = e end
		end
		t.list = out
	end
	if type(t) == "table" and type(t.upgrade) == "table" then t.upgrade.step = nil t.upgrade.at = nil t.upgrade.undo = nil t.upgrade.fail = nil end
end
if type(env.PourSocialScoreDB) == "table" then env.PourSocialScoreDB.pssHot = nil end
-- PSS_NORM_NO_MANAGED=1 (wh_realsaves.sh, 3.9.1.165): the managed guild rules
-- are left out (upgrade step 12 retires them on purpose; check_managed_real.lua
-- checks what is left of them), so every other guild rule is still compared
if os.getenv("PSS_NORM_NO_MANAGED") == "1" then
	-- the Addon Manager is on by default from 3.9.1.167, so a build before it
	-- saves useAddons = true where this one saves nothing: the same setting
	if type(env.PSS_OptionsDB) == "table" and env.PSS_OptionsDB.useAddons == true then env.PSS_OptionsDB.useAddons = nil end
	local gone = {}
	for _, holder in ipairs({ "PourSocialScoreDB", "PSS_GuildsDB" }) do
		local gd = type(env[holder]) == "table" and env[holder].guildData
		for k, g in pairs(type(gd) == "table" and gd or {}) do
			if type(g) == "table" and g.managed then gd[k] = nil; gone[k] = true end
		end
	end
	-- and what M.PSS_RemoveGuild forgets with the rule: counts under
	-- "G:<key>" anywhere (recent buckets, day totals) and the kept lines of
	-- members (gk = <key>; the gk alone for a member of another rule, as
	-- History keeps those lines). Whatever names no rule left is dropped on both
	-- sides, as the branch may have removed it (or left it to the Logging
	-- addon) while the other build still has the rule
	local present, member = {}, {}
	for _, holder in ipairs({ "PourSocialScoreDB", "PSS_GuildsDB" }) do
		local gd = type(env[holder]) == "table" and env[holder].guildData
		for k, g in pairs(type(gd) == "table" and gd or {}) do
			present[k] = true
			for mk in pairs(type(g) == "table" and type(g.members) == "table" and g.members or {}) do member["g:" .. mk] = true end
		end
	end
	local seen = {}
	local function strip(t)
		if seen[t] then return end
		seen[t] = true
		for k, v in pairs(t) do
			if type(k) == "string" and k:sub(1, 2) == "G:" and not present[k:sub(3)] then t[k] = nil
			elseif type(v) == "table" then
				-- (lines of a member still on another rule stay, without the gk)
				if type(v.gk) == "string" and not present[v.gk] then
					if member[k] then v.gk = nil else t[k] = nil end
				else strip(v) end
			end
		end
	end
	for _, t in pairs(env) do if type(t) == "table" then strip(t) end end
end
if type(env.PSS_LoggingDB) == "table" then env.PSS_LoggingDB.pss = nil end

local names = {}
for k in pairs(env) do names[#names + 1] = k end
table.sort(names)
local fh = assert(io.open(arg[2], "w"))
for _, k in ipairs(names) do fh:write(k, " = ", H.serialize(env[k]), "\n") end
fh:close()
