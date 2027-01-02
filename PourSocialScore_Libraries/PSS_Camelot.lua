------------------------------------------------------------------------
-- POUR SOCIAL SCORE - THE CAMELOT NAME REPAIR (core uplift S3, step 10)
--
-- On Camelot (WoW Forever) a character is "First Last". Before 3.4.1.33 the
-- names built from a unit (target, mouseover, group, the unit menus) joined
-- the surname to the first name with "-" as if it were a realm, so people
-- were stored as "first-last" and never matched what chat and /who give
-- ("first last-classicbetapvp"). Upgrade step 10 repairs the saved ones, on
-- a Camelot save only (the core checks the client and the realm before it
-- loads this file):
--   * a guild member found by a unit ("first-last", with a faction, with no
--     key from /who): merged into the shipped member of that rule, else into
--     its stored twin, else stored again as "first last-<own realm>"
--   * a Player Ignore List entry, its record and the recently removed names
--     (delList): the same name; an entry whose repaired name is already
--     listed is dropped, the listed one wins
--   * the block lines and recent counts owned by the old name move to the new
-- A name that lost its surname cannot be repaired; the entries that may be
-- one are named once in chat.
------------------------------------------------------------------------
local addon = PourSocialScore_NS
local M = addon.M
local History = M.PSS_History

-- "first-last" -> display, key, canon of "first last-<own realm>"; nil when
-- the part after the dash is a realm of this client (or the name is not
-- that shape)
local function surnameFix(key)
	if type(key) ~= "string" then return nil end
	local base, tail = key:match("^([^%-%s]+)%-([^%-%s]+)$")
	if not base then return nil end
	local realm = M.PSS_CanonRealm(tail)
	if not realm or realm:find("^classicbetapvp") then return nil end
	return M.PSS_NormName(base .. " " .. tail .. "-" .. M.PSS_OwnRealm())
end

-- block lines and recent counts of the old owner go to the new one
local function moveOwner(prefix, oldKey, newKey)
	local from, to = M.PSS_CanonPlayer(oldKey), M.PSS_CanonPlayer(newKey)
	if from and to and from ~= to then History.RenameOwner(prefix .. from, prefix .. to) end
end

-- the guild members; returns how many records were repaired
local function repairMembers()
	local n = 0
	local guilds = (PourSocialScoreDB and PourSocialScoreDB.guildData) or {}
	for gkey, g in pairs(guilds) do
		if type(g) == "table" and type(g.members) == "table" then
			local todo = {}
			for k, m in pairs(g.members) do
				if type(m) == "table" and m.faction ~= nil and not M.PSS_MemberHasPlayerKey(m) and surnameFix(k) then
					todo[#todo + 1] = k
				end
			end
			table.sort(todo)
			for _, k in ipairs(todo) do
				local m = g.members[k]
				local display, key, canon = surnameFix(k)
				if m and key and canon then
					if History.CountTotal(m.blockCounts) > 0 and not History.Loaded() then M.PSS_LoadLogging() end
					local twin = g.members[key]
					if g.managed and M.PSS_MergeIntoShipped(gkey, canon, m) then
						g.members[k] = nil
						n = n + 1
					elseif twin and twin ~= m then
						M.PSS_MergeMember(twin, m)
						g.members[k] = nil
						n = n + 1
					elseif not twin then
						m.name = display
						g.members[key] = m
						g.members[k] = nil
						n = n + 1
					else
						key = nil
					end
					if key then moveOwner("g:", k, key) end
				end
			end
		end
	end
	if n > 0 and M.PSS_MarkGuildIndexDirty then M.PSS_MarkGuildIndexDirty() end
	return n
end

-- the Player Ignore List and the recently removed names; how many entries
local function repairPlayers()
	local db = PourSocialScoreDB
	if type(db) ~= "table" then return 0 end
	local n = 0
	local list = type(db.list) == "table" and db.list or {}
	local have = {}
	for _, e in ipairs(list) do
		if type(e) == "table" and type(e.name) == "string" then have[(e.kind or "player") .. ":" .. e.name:lower()] = true end
	end
	local i = 1
	while i <= #list do
		local e = list[i]
		local fix = type(e) == "table" and (e.kind or "player") == "player" and type(e.name) == "string"
			and select(1, surnameFix(M.PSS_NormalizePlayer(e.name)))
		if fix then
			local oldKey, newKey = M.PSS_NormalizePlayer(e.name), M.PSS_NormalizePlayer(fix)
			local pd = db.playerData
			if have["player:" .. fix:lower()] then
				-- already listed under the repaired name: that entry stays
				table.remove(list, i)
				if pd and oldKey then pd[oldKey] = nil end
			else
				have["player:" .. e.name:lower()] = nil
				have["player:" .. fix:lower()] = true
				e.name = fix
				if pd and oldKey and pd[oldKey] and newKey and not pd[newKey] then
					pd[newKey] = pd[oldKey]
					pd[newKey].name = fix
				end
				if pd and oldKey and oldKey ~= newKey then pd[oldKey] = nil end
				i = i + 1
			end
			moveOwner("p:", oldKey, newKey)
			n = n + 1
		else
			i = i + 1
		end
	end
	local del = type(db.delList) == "table" and db.delList or {}
	local out, seen = {}, {}
	for _, name in ipairs(del) do
		local fix = type(name) == "string" and select(1, surnameFix(M.PSS_NormalizePlayer(name)))
		if fix then n = n + 1 end
		local use = fix or name
		if type(use) == "string" and not seen[use:lower()] then
			seen[use:lower()] = true
			out[#out + 1] = use
		end
	end
	for j = 1, #del do del[j] = out[j] end
	if n > 0 and M.PSS_MarkIgnoreIndexDirty then M.PSS_MarkIgnoreIndexDirty() end
	return n
end

-- listed names that may have lost their surname: "First-Classicbetapvp"
-- with a faction (found by a unit), in the spelling the broken path gave
local function maybeFirstNameOnly()
	local out = {}
	for _, e in ipairs((PourSocialScoreDB and PourSocialScoreDB.list) or {}) do
		if type(e) == "table" and (e.kind or "player") == "player" and e.faction ~= nil and type(e.name) == "string"
			and e.name:find("^[^%-%s]+%-Classicbetapvp$") then
			out[#out + 1] = e.name
		end
	end
	return out
end

-- Upgrade step 10 (Camelot saves). Returns members, players, the names that
-- may be first name only.
function M.PSS_RepairCamelotNames()
	local members = repairMembers()
	local players = repairPlayers()
	return members, players, maybeFirstNameOnly()
end

------------------------------------------------------------------------
-- THE SURNAME REALM REPAIR (3.9.1.178, upgrade step 17; the author,
-- 2027-01-01, "Repair entries"). Before 3.9.1.177 a Forever client that
-- gave no realm let PSS take the character's own surname as the realm, so
-- a name added was saved as "First Last-<your surname>" and never matched
-- the sender. A saved player (list entry, record, recently removed name)
-- or guild member stored that way, the tail being one of the account's own
-- characters' surnames, loses the tail: "First Last" (as a name added on
-- Forever now is). A repaired name already listed or stored merges into
-- that one (its counts are added, nothing is counted twice); the block
-- lines and recent counts of the old name move to the new one.
------------------------------------------------------------------------

-- the account's own surnames (lower case): this character's and every
-- character entity's ("First Last" rows)
local function ownSurnames(cur)
	local sur = {}
	if type(cur) == "string" and cur ~= "" then sur[cur:lower()] = true end
	for _, id in ipairs(M.PSS_EntityList and M.PSS_EntityList("c") or {}) do
		local e = M.PSS_Entity(id)
		local name = e and e[1] and e[1][M.PSS_SetCol(e, "name")]
		local last = type(name) == "string" and name:match("%S %s*(%S+)$")
		if last then sur[last:lower()] = true end
	end
	return sur
end

-- "First Last-<own surname>" -> "First Last"; nil for any other shape
local function realmFix(name, sur)
	if type(name) ~= "string" then return nil end
	local base, tail = name:match("^(%S+ %S+)%-([^%-%s]+)$")
	if base and sur[tail:lower()] then return base end
	return nil
end
M.PSS_SurnameRealmFix = realmFix

local function surnameMembers(sur)
	local n = 0
	for gkey, g in pairs((PourSocialScoreDB and PourSocialScoreDB.guildData) or {}) do
		if type(g) == "table" and type(g.members) == "table" then
			local todo = {}
			for k, m in pairs(g.members) do
				if type(m) == "table" and realmFix(k, sur) then todo[#todo + 1] = k end
			end
			table.sort(todo)
			for _, k in ipairs(todo) do
				local m = g.members[k]
				local base = realmFix(k, sur)
				local display = realmFix(m.name, sur) or M.PSS_DisplayPlayer(base) or base
				local key, canon = M.PSS_NormalizePlayer(display), M.PSS_CanonPlayer(display)
				if key and canon then
					if History.CountTotal(m.blockCounts) > 0 and not History.Loaded() then M.PSS_LoadLogging() end
					local twin = g.members[key]
					if g.managed and M.PSS_MergeIntoShipped(gkey, canon, m) then
						g.members[k] = nil
					elseif twin and twin ~= m then
						M.PSS_MergeMember(twin, m)
						g.members[k] = nil
					else
						if m.name ~= nil then m.name = display end
						M.PSS_RenameMemberPlayerKey(m, key)
						g.members[key] = m
						g.members[k] = nil
					end
					moveOwner("g:", k, key)
					n = n + 1
				end
			end
		end
	end
	if n > 0 and M.PSS_MarkGuildIndexDirty then M.PSS_MarkGuildIndexDirty() end
	return n
end

local function surnamePlayers(sur)
	local db = PourSocialScoreDB
	if type(db) ~= "table" then return 0 end
	local n = 0
	local list = type(db.list) == "table" and db.list or {}
	local pd = type(db.playerData) == "table" and db.playerData or nil
	local at = {}
	for i, e in ipairs(list) do
		if type(e) == "table" and type(e.name) == "string" then at[(e.kind or "player") .. ":" .. e.name:lower()] = i end
	end
	local i = 1
	while i <= #list do
		local e = list[i]
		local fix = type(e) == "table" and (e.kind or "player") == "player" and realmFix(e.name, sur)
		if fix then
			local oldKey, newKey = M.PSS_NormalizePlayer(e.name), M.PSS_NormalizePlayer(fix)
			local j = at["player:" .. fix:lower()]
			if j and j ~= i then
				-- already listed under the repaired name: that entry stays, its empty fields filled
				local keep = list[j]
				for f, v in pairs(e) do if keep[f] == nil or keep[f] == "" then keep[f] = v end end
				keep.name = fix
				table.remove(list, i)
				for key, idx in pairs(at) do if idx > i then at[key] = idx - 1 end end
			else
				at["player:" .. e.name:lower()] = nil
				at["player:" .. fix:lower()] = i
				e.name = fix
				i = i + 1
			end
			if pd and oldKey and pd[oldKey] and History.CountTotal(pd[oldKey].blockCounts) > 0 and not History.Loaded() then M.PSS_LoadLogging() end
			if pd and oldKey and newKey and oldKey ~= newKey and pd[oldKey] then
				local old = pd[oldKey]
				if pd[newKey] then
					M.PSS_MergeMemberBlockData(pd[newKey], old)
					for f, v in pairs(old) do if pd[newKey][f] == nil then pd[newKey][f] = v end end
				else
					pd[newKey] = old
				end
				if pd[newKey].name ~= nil then pd[newKey].name = fix end
				pd[oldKey] = nil
			end
			moveOwner("p:", oldKey, newKey)
			n = n + 1
		else
			i = i + 1
		end
	end
	local del = type(db.delList) == "table" and db.delList or {}
	local out, seen = {}, {}
	for _, name in ipairs(del) do
		local fix = realmFix(name, sur)
		if fix then n = n + 1 end
		local use = fix or name
		if type(use) == "string" and not seen[use:lower()] then
			seen[use:lower()] = true
			out[#out + 1] = use
		end
	end
	for j = 1, #del do del[j] = out[j] end
	if n > 0 and M.PSS_MarkIgnoreIndexDirty then M.PSS_MarkIgnoreIndexDirty() end
	return n
end

-- Upgrade step 17 (Forever saves). cur: this character's surname. Returns
-- members, players repaired.
function M.PSS_RepairSurnameRealms(cur)
	local sur = ownSurnames(cur)
	if next(sur) == nil then return 0, 0 end
	return surnameMembers(sur), surnamePlayers(sur)
end
