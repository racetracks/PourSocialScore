-- POUR SOCIAL SCORE - MANAGED COMMUNITIES: LOGIC (DEC-00443). Loaded on demand, after the member lists.
local addon = PourSocialScore_NS
local M = addon.M
local G = M.PSS_GuildCore
local P = {}
-- canon -> record for shipped members looked at this session. Weak: a record
-- nobody uses any more is freed by the garbage collector. Records you
-- changed are also held in vkeep until they are saved at logout.
local vcache = setmetatable({}, { __mode = "v" })
local vkeep = {}

-- The guild list (3.9.0.165): each group's guilds and their shipped member
-- counts live with the members (the group's member addon); the core
-- keeps only the group descriptors (PourSocialScore/PSS_Communities.lua).
-- They are added to those descriptors by P.Attach, so core's
-- guild-level table (G.guildLevel) knows the guilds from then on.
-- Attach runs again once a group's member addon has loaded.
local gsub = string.gsub
function P.Attach()
	for _, grp in ipairs((addon.MANAGED or {}).groups or {}) do
		local gdata = addon.MANAGED_DATA and addon.MANAGED_DATA[grp.key]
		local guilds = {}
		for gi, list in ipairs(gdata and gdata.guilds or {}) do
			local packed, n = list.members or "", 0
			if packed ~= "" then
				local _, lines = gsub(packed, "\n", "\n")
				n = lines + 1
			end
			guilds[gi] = { name = list.name, n = n, rs = list.rs }
		end
		grp.guilds = guilds
	end
end

-- The member lists and the index of the guild-level table G.guildLevel()
-- (rebuilt when core drops that table, as the data file loads). The index
-- (canon key -> guild number * 65536 + position) ships prebuilt in the data
-- file (tools/PSS_BuildManaged.lua). It is packed (3.0.0-dev17):
-- buckets[realm key][first two bytes of the name key] is one string
-- "\n<name key>=<number>..." searched with a plain find, and each guild's
-- members are one string ("Name-<realm number>\n..."), split only while a
-- list is looked at. A group written anyRealm (the Olympus sync, 3.9.1.170)
-- lists "First Last" with no realm and its buckets have no realm level:
-- buckets[first two bytes] is matched on the name part of the canon key
-- alone, whatever realm chat shows (Forever names are unique per region).
local pm, pmFor
local function state()
	local m = G.guildLevel()
	if pmFor ~= m then
		pmFor = m
		local data = m.data
		pm = { lists = {}, names = {}, dataLoaded = data ~= nil }
		for _, grp in ipairs((addon.MANAGED or {}).groups or {}) do
			local gdata = data and data[grp.key]
			local gkeys = m.gkeys[grp.key]
			for gi, entry in ipairs(grp.guilds or {}) do
				local gkey = gkeys[gi]
				if gkey then
					local list = gdata and gdata.guilds and gdata.guilds[gi]
					if list and list.name == entry.name then pm.names[gkey] = { packed = list.members, realms = gdata.realms } end
				end
			end
			if gdata then pm.lists[#pm.lists + 1] = { buckets = gdata.buckets or {}, gkeys = gkeys, anyRealm = gdata.anyRealm == true } end
		end
	end
	return pm
end
function P.Build() return state().dataLoaded end
function P.Loaded() return state().dataLoaded end

-- canon key -> shipped guild key, position in its list (nil if not shipped).
-- A character listed by two groups belongs to the first.
local find, byte, sub = string.find, string.byte, string.sub

-- the number after "\n<base>=" in a bucket string, or nil
local function bucketValue(bucket, base)
	local init, len = 1, #base
	while true do
		local s, e = find(bucket, base, init, true)
		if not s then return nil end
		if byte(bucket, s - 1) == 10 and byte(bucket, e + 1) == 61 then
			local v, i = 0, e + 2
			local c = byte(bucket, i)
			while c and c >= 48 and c <= 57 do
				v = v * 10 + c - 48
				i = i + 1
				c = byte(bucket, i)
			end
			return v
		end
		init = s + len
	end
end

function P.ShippedOf(ck)
	if not ck then return nil end
	local lists = state().lists
	if #lists == 0 then return nil end
	local dash = find(ck, "-", 1, true)
	if not dash or dash < 2 then return nil end
	local realm, base = sub(ck, dash + 1), sub(ck, 1, dash - 1)
	local first = sub(base, 1, 2)
	for i = 1, #lists do
		local l = lists[i]
		local rb = l.anyRealm and l.buckets or l.buckets[realm]
		local bucket = rb and rb[first]
		local v = bucket and bucketValue(bucket, base)
		if v then
			local gi = math.floor(v / 65536)
			local gkey = l.gkeys[gi]
			if gkey then return gkey, v - gi * 65536 end
		end
	end
	return nil
end

-- A shipped guild's members as a list of names (split from its packed
-- string while someone holds it; weak, so the garbage collector frees it).
local splitCache = setmetatable({}, { __mode = "v" })
function P.ShippedNames(gkey)
	local entry = state().names[gkey]
	if not entry then return nil end
	local list = splitCache[gkey]
	if list then return list end
	list = {}
	local realms = entry.realms or {}
	for n in (entry.packed or ""):gmatch("[^\n]+") do
		local b, r = n:match("^(.+)%-(%d+)$")
		list[#list + 1] = b and realms[tonumber(r)] and (b .. "-" .. realms[tonumber(r)]) or n
	end
	splitCache[gkey] = list
	return list
end

function P.Stats()
	local m = G.guildLevel()
	local st = state()
	local shipped, indexed = 0, 0
	for _, n in pairs(m.count) do shipped = shipped + n end
	local function count(bucket) for _ in bucket:gmatch("\n") do indexed = indexed + 1 end end
	for _, l in ipairs(st.lists) do
		for _, rb in pairs(l.buckets) do
			if l.anyRealm then count(rb) else for _, bucket in pairs(rb) do count(bucket) end end
		end
	end
	local kept, cached = 0, 0
	for _ in pairs(vkeep) do kept = kept + 1 end
	for _ in pairs(vcache) do cached = cached + 1 end
	return { shipped = shipped, indexed = indexed, kept = kept, cached = cached, loaded = st.dataLoaded }
end

-- The record for a shipped member (one per character while in use).
function P.Record(ck, gkey)
	local r = vkeep[ck] or vcache[ck]
	if r and G.shippedRule(r) == gkey then return r end
	local m = G.guildLevel()
	local gk, pos = P.ShippedOf(ck)
	local names = gk == gkey and P.ShippedNames(gkey)
	local name = names and names[pos]
	if not name then return nil end
	-- flags, counts and block choices are created when first set
	r = G.newShippedRecord(name, m.guildName[gkey] or gkey, ck, gkey)
	vcache[ck] = r
	return r
end

-- The record kept or cached for a character (nil if none).
function P.Held(ck) return vkeep[ck] or vcache[ck] end

-- A shipped member's record was changed: hold it until it is saved.
function P.Keep(r)
	if G.shippedOnly(r) and G.shippedCanon(r) then vkeep[G.shippedCanon(r)] = r end
end

-- A shipped member is no longer in that guild (seen elsewhere, or removed).
function P.Tombstone(gkey, ck)
	local g = PourSocialScoreDB.guildData[gkey]
	if not g then return end
	g.managedGone = type(g.managedGone) == "table" and g.managedGone or {}
	g.managedGone[ck] = true
	if vcache[ck] and G.shippedRule(vcache[ck]) == gkey then vcache[ck] = nil end
	if vkeep[ck] and G.shippedRule(vkeep[ck]) == gkey then vkeep[ck] = nil end
	local key
	for k, mm in pairs(g.members or {}) do
		if type(mm) == "table" and (G.memberCanon(mm, k)) == ck then key = k break end
	end
	if key then g.members[key] = nil end
end

-- every shipped member of a guild not in seen: fn(record, nil, true)
function P.EachShipped(g, gkey, fn, seen, includeUntouched)
	if includeUntouched then
		for _, name in ipairs(P.ShippedNames(gkey) or {}) do
			local ck = G.canonPlayer(name)
			if ck and P.ShippedOf(ck) == gkey and not seen[ck] and not G.isGone(g, ck) then
				seen[ck] = true
				local r = P.Record(ck, gkey)
				if r then fn(r, nil, true) end
			end
		end
	else
		local done = {}
		for _, t in ipairs({ vkeep, vcache }) do
			for ck, r in pairs(t) do
				if G.shippedRule(r) == gkey and not seen[ck] and not done[ck] and not G.isGone(g, ck) then
					done[ck] = true
					fn(r, nil, true)
				end
			end
		end
	end
end

-- "Left this guild" marks the shipped list no longer needs (3.0): a mark
-- only matters while the shipped list still has that character in that
-- guild. Runs once per session (force resets that), when the lists are
-- loaded; empty mark tables are not saved.
local marksPruned = false
function P.PruneMarks(force)
	if force then marksPruned = false end
	if marksPruned or not P.Loaded() then return 0 end
	local gd = PourSocialScoreDB and PourSocialScoreDB.guildData
	if type(gd) ~= "table" then return 0 end
	marksPruned = true
	local n = 0
	for gkey, g in pairs(gd) do
		if type(g) == "table" and type(g.managedGone) == "table" then
			for ck in pairs(g.managedGone) do
				if P.ShippedOf(ck) ~= gkey then
					g.managedGone[ck] = nil
					n = n + 1
				end
			end
			if next(g.managedGone) == nil then g.managedGone = nil end
		end
	end
	if n > 0 then G.bumpMemberCount() end
	return n
end

-- The player's own guild rules (not shipped) checked against the shipped
-- lists (3.9.1.171, O2b): a saved member whose name is on a shipped list
-- (realm ignored for an anyRealm group) is dropped when the shipped list
-- blocks them now (that guild's rule and ruleset box are on and they have
-- not left it) and they hold nothing of the player's own (no note, no
-- W I G P C choice or exception, no opts, no counts or history:
-- G.memberPlain). An own rule this leaves with no member and nothing of the
-- player's own (G.guildPlain) is removed. Counts are never touched. Runs
-- once per session, when the lists load; returns that run's members dropped
-- and rules removed.
local cleaned, cleanedRules
function P.CleanOwn()
	if cleaned then return cleaned, cleanedRules end
	local gd = PourSocialScoreDB and PourSocialScoreDB.guildData
	if not P.Loaded() or type(gd) ~= "table" then return 0, 0 end
	cleaned, cleanedRules = 0, 0
	local emptied = {}
	for key, g in pairs(gd) do
		if type(g) == "table" and not g.managed and type(g.members) == "table" then
			local drop = {}
			for k, mm in pairs(g.members) do
				local ck = G.memberPlain(mm) and G.memberCanon(mm, k)
				local gkey = ck and P.ShippedOf(ck)
				local sg = gkey and gkey ~= key and gd[gkey]
				if sg and M.PSS_GuildRuleActive(sg) and not G.isGone(sg, ck) then drop[#drop + 1] = k end
			end
			for _, k in ipairs(drop) do g.members[k] = nil end
			cleaned = cleaned + #drop
			if #drop > 0 and next(g.members) == nil then emptied[#emptied + 1] = key end
		end
	end
	table.sort(emptied)
	for _, key in ipairs(emptied) do
		if G.guildPlain(gd[key]) then
			gd[key] = nil
			cleanedRules = cleanedRules + 1
		end
	end
	if cleaned > 0 then
		G.bumpMemberCount()
		if M.PSS_MarkGuildIndexDirty then M.PSS_MarkGuildIndexDirty() end
	end
	return cleaned, cleanedRules
end

-- member count of a managed guild whose lists are loaded
function P.Count(g, gkey)
	local m = G.guildLevel()
	local n = state().names[gkey] and (m.count[gkey] or 0) or 0
	for k, mm in pairs(g.members or {}) do
		local ck = G.memberCanon(mm, k)
		if not (ck and P.ShippedOf(ck) == gkey) then n = n + 1 end
	end
	for ck in pairs(g.managedGone or {}) do
		if P.ShippedOf(ck) == gkey then n = n - 1 end
	end
	return math.max(0, n)
end

-- Create / tag the shipped guild rules (core's ensureManagedRules, 3.9.0.165).
-- Returns the number of rules created (the upgrade report).
function P.EnsureRules()
	local m = G.guildLevel()
	local data = PourSocialScoreDB and PourSocialScoreDB.guildData
	if type(data) ~= "table" then return 0 end
	local made = 0
	for gkey, groupKey in pairs(m.groupOf) do
		local key = G.normalizeGuild(m.guildName[gkey])
		if key and data[key] == nil then made = made + 1 end
		local g = G.ensureGuild(m.guildName[gkey])
		if g then
			g.managed = groupKey
			G.setRuleset(g, m.rsOf[gkey])
			g.ruleOrigin = g.ruleOrigin or "managed"
			-- marks are created when needed (tombstone); empty ones are not saved
			if type(g.managedGone) ~= "table" or next(g.managedGone) == nil then g.managedGone = nil end
		end
	end
	return made
end

-- Upgrade step 12 (3.9.0.165): a saved managed guild rule whose guild is no
-- longer shipped is removed with all its saved data (M.PSS_RemoveGuild); the
-- shipped ones keep their rule and settings and lose their "left the guild"
-- marks. Their stored members (3.9.1.178, the author, 2027-01-01): one that
-- holds a note or a choice of the player's own (W I G P C, an exception)
-- stays, without the fields the list gives back (its guild when it is the
-- rule's, the shipped mark, and for a listed member its date); the rest go
-- (the list gives them). A rule of a group this version does not know is
-- kept untouched. Returns rules removed, members removed, members kept that
-- lost such a field (a second run finds none). Safe to run twice.
local OWN_FLAGS = { "excludedGroup", "excludedGuildInvite", "excludedWhispers", "excludedChat" }
local function ownChoice(mm)
	if type(mm) ~= "table" then return false end
	if type(mm.note) == "string" and mm.note ~= "" then return true end
	if type(mm.block) == "table" and next(mm.block) ~= nil then return true end
	if type(mm.opts) == "table" and next(mm.opts) ~= nil then return true end
	for _, f in ipairs(OWN_FLAGS) do
		if mm[f] == true then return true end
	end
	return false
end
function P.Retire()
	local data = PourSocialScoreDB and PourSocialScoreDB.guildData
	if type(data) ~= "table" then return 0, 0, 0 end
	local m = G.guildLevel()
	local gone, members, kept, changed = {}, 0, 0, false
	for key, g in pairs(data) do
		if type(g) == "table" and g.managed and m.groups[g.managed] then
			if m.groupOf[key] == nil then
				for _ in pairs(type(g.members) == "table" and g.members or {}) do members = members + 1 end
				gone[#gone + 1] = key
			else
				local keep = {}
				for k, mm in pairs(type(g.members) == "table" and g.members or {}) do
					if ownChoice(mm) then
						local ck, did = G.memberCanon(mm, k), false
						local gk = mm.guild ~= nil and G.normalizeGuild(mm.guild)
						if gk and (gk == key or gk == G.normalizeGuild(g.name)) then
							mm.guild = nil
							did = true
						end
						if mm.whenBlocked ~= nil and (mm.whenBlocked == "Managed list" or (ck and P.ShippedOf(ck) == key)) then
							mm.whenBlocked = nil
							did = true
						end
						if G.dropShippedMarks(mm) then did = true end
						keep[k] = mm
						if did then
							kept = kept + 1
							changed = true
						end
					else
						members = members + 1
					end
				end
				g.members = keep
				g.managedGone = nil
			end
		end
	end
	table.sort(gone)
	for i = 1, #gone do M.PSS_RemoveGuild(gone[i]) end
	if #gone > 0 or members > 0 or changed then
		for ck in pairs(vkeep) do vkeep[ck] = nil end
		G.bumpMemberCount()
		if M.PSS_MarkGuildIndexDirty then M.PSS_MarkGuildIndexDirty() end
	end
	return #gone, members, kept
end

-- Logout: changed shipped members are written into the guild record;
-- unchanged shipped members are dropped from it.
function P.Flush()
	for _, t in ipairs({ vkeep, vcache }) do
		for ck, r in pairs(t) do
			local g = PourSocialScoreDB.guildData[G.shippedRule(r)]
			if g and not G.isGone(g, ck) and G.managedDirty(r) then
				g.members = g.members or {}
				local key = G.memberPlayerKey(r)
				if key and not g.members[key] then
					-- saved sparse: the runtime fields and what the key and the rule
					-- give back are rebuilt when the lists load (S3)
					g.members[key] = r
					G.sparseMember(r, key, g)
				end
			end
		end
	end
	for gkey, g in pairs(PourSocialScoreDB.guildData) do
		if type(g) == "table" and g.managed and type(g.members) == "table" then
			local drop = {}
			for k, mm in pairs(g.members) do
				local ck = G.memberCanon(mm, k)
				if ck and P.ShippedOf(ck) == gkey and not G.managedDirty(mm) then drop[#drop + 1] = k end
			end
			for _, k in ipairs(drop) do g.members[k] = nil end
		end
	end
end
P.Attach()
M.PSS_Community = P
