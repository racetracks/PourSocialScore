-- PSS_BuildManaged.lua
-- Builds PourSocialScore's managed / default guild lists from OlympusMute
-- SavedVariables (Olympus.lua, variable OlympusDB). Two files:
--   PourSocialScore_Communities_Olympus/PSS_Olympus_Members.lua  the member lists and
--     their packed lookup buckets (the on-demand member addon)
--   PourSocialScore/PSS_Communities.lua  the group descriptor the core keeps:
--     each group's rule, member addon and ruleset boxes only (the guild names and
--     counts are read from the member lists when the member addon loads)
--
-- Usage (Lua 5.1, e.g. lua5.1 or luajit), from the repo root:
--   lua PSS_BuildManaged.lua <path to Olympus.lua> [data out] [descriptor out]
--   lua PSS_BuildManaged.lua --reindex <data file> [data out] [descriptor out]
--   lua PSS_BuildManaged.lua --fixture [data out] [descriptor out]
--   lua PSS_BuildManaged.lua --json <snapshot.json> [data out] [descriptor out]
-- The outputs default to the two files above; --fixture writes the constant
-- FIXTURE (several groups, rulesets) to
-- tools/harness/fixtures/managed-groups.lua and managed-groups-manifest.lua.
--
-- --json reads the Olympus sync snapshot that tools/olympus/fetch.py writes
-- from the Blizzard API (Forever US): each guild with its ruleset and its
-- members as "First Last" with no realm. The group is written anyRealm: the
-- members stay realmless and the buckets have no realm level, so the game
-- matches the name part of PSS_CanonPlayer's key whatever realm chat shows
-- (Forever names are unique per region; realm names are hidden in game).
--
-- Every name is checked against the group's realms (REALMS): a Camelot
-- surname stored as a realm ("First-Last") is dropped or converted
-- (fixSurnames, 3.4.1.37).
--
-- --reindex rewrites an existing data file (any format, e.g. one that was
-- merged by hand, or a 2.0 single file) in the current format with a fresh
-- lookup index, and writes the group descriptor to match. Run it after every hand
-- merge and whenever PSS_CanonPlayer's rules change.
--
-- The writer takes a list of group specs { key, name, rule, filter, id, addon,
-- opt, rulesets = { { key, label, none } }, realms = { realm }, guilds =
-- { { name, rs, members = { "Name-Realm" } } } }. Every group id (PSSG0001,
-- ...) is unique and never reused; PSSG0002 to PSSG0005 were the sub-rules of
-- 3.9.1.168 (retired, PSS_Upgrade.lua RETIRED_RULES). opt is the saved key of
-- the group's cleared ruleset boxes (3.9.1.171); a ruleset with none = true
-- has no API ruleset yet and is drawn greyed.
--
-- Members taken from each guild's census: leader, officers, top players,
-- the reporter and every name in the officer vouch lists. Characters listed
-- in OlympusDB.myCharacters (the account that produced the file) are left out.
-- A character found under several guilds goes to the guild with the newest
-- census (field t).
--
-- The file also carries the lookup index (canon key -> guild number and
-- position), so the game does not have to build it at login. Packed
-- (3.0.0-dev17): each guild's members are one string (the realm as a
-- number), and the index is a few hundred bucket strings (by realm, then
-- the first two bytes of the name) that the game searches with a plain
-- find, instead of one table entry and two strings per member.

local GROUP = {
	key		= "olympus",
	name = "Managed Communities - Asmongold",
	rule = "Managed Communities - Asmongold",
	filter = "ManagedCommunity=Asmongold",
	id		= "PSSG0001",
	addon = "PourSocialScore_Communities_Olympus",
	opt = "olyRulesetsOff",
	-- one box per ruleset, both factions (O2b). The keys are what
	-- tools/olympus/seeds.json maps the API's ruleset ids to (API ruleset
	-- index, dynamic-forever-us, 2027-01-01: 1 PvP, 2 Normal, 3 Roleplay,
	-- 15 Roleplay PvP). Forever has no Hardcore ruleset yet: drop its none
	-- once seeds.json maps one to HC.
	rulesets = {
		{ key = "PVP", label = "PvP" },
		{ key = "PVE", label = "PvE" },
		{ key = "RP", label = "RP" },
		{ key = "RPPVP", label = "RP-PvP" },
		{ key = "HC", label = "Hardcore", none = true },
	},
}

-- the general test data (--fixture)
local FIXTURE = {
	{
		key = GROUP.key, name = GROUP.name, rule = GROUP.rule, filter = GROUP.filter, id = GROUP.id,
		addon = GROUP.addon, opt = GROUP.opt, rulesets = GROUP.rulesets, realms = { "Realmone", "Realmtwo" },
		guilds = {
			{ name = "Olympus", rs = "PVP", members = { "Aaa-Realmone", "Bbb-Realmone" } },
			{ name = "Hoelympus", rs = "PVE", members = { "Ddd-Realmtwo" } },
			{ name = "Olympus Horde", rs = "RPPVP", members = { "Ccc-Realmone" } },
			{ name = "Olympus Pve", rs = "RP", members = { "Eee-Realmtwo" } },
			{ name = "Olympus Old", members = { "Fff-Realmone" } },
		},
	},
	{
		key = "fixture", name = "Managed Communities - Fixture", rule = "Managed Communities - Fixture",
		filter = "ManagedCommunity=Fixture", id = "PSSG9001", addon = "PourSocialScore_Communities_Olympus",
		realms = { "Realmone" },
		guilds = { { name = "Fixture Guild", members = { "Ggg-Realmone" } } },
	},
}

-- The realms each group's names really come from, in display spelling; the
-- first is the one a unit-discovered name belongs to (3.4.1.37, N3). Any
-- other "realm" in a name is a Camelot surname read as a realm.
local REALMS = {
	olympus = { "ClassicBetaPvP", "ClassicBetaPvP2" },
}

------------------------------------------------------------------------
-- Lookup key. MUST match M.PSS_CanonPlayer in PSS_ChatBlock.lua exactly
-- (every shipped name has a realm, so the own-realm case never applies).
------------------------------------------------------------------------
local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

local function canonPlayer(name)
	name = trim(name)
	local base, realm = name:match("^([^%-]+)%-(.+)$")
	assert(base, "shipped name without a realm: " .. name)
	base = trim(base):gsub("%s+", " ")
	realm = realm:gsub("[%s%-']", "")
	return (base .. "-" .. realm):lower()
end

------------------------------------------------------------------------
-- The game's string.lower also lowers non-ASCII letters ("\195\141nsane" ->
-- "\195\173nsane"), plain Lua only lowers A-Z. Names with such letters get a
-- second index key in the game's spelling. UPPER_RANGES: { first, last,
-- delta, step } code point runs (Latin, Greek, Cyrillic, Armenian, Latin
-- Extended Additional, Greek Extended), from Unicode simple lowercase.
------------------------------------------------------------------------
local UPPER_RANGES = {
	{ 0xC0, 0xD6, 32, 1 }, { 0xD8, 0xDE, 32, 1 }, { 0x100, 0x12E, 1, 2 }, { 0x132, 0x136, 1, 2 },
	{ 0x139, 0x147, 1, 2 }, { 0x14A, 0x176, 1, 2 }, { 0x178, 0x178, -121, 1 }, { 0x179, 0x17D, 1, 2 },
	{ 0x181, 0x181, 210, 1 }, { 0x182, 0x184, 1, 2 }, { 0x186, 0x186, 206, 1 },
	{ 0x187, 0x187, 1, 1 }, { 0x189, 0x18A, 205, 1 }, { 0x18B, 0x18B, 1, 1 }, { 0x18E, 0x18E, 79, 1 },
	{ 0x18F, 0x18F, 202, 1 }, { 0x190, 0x190, 203, 1 }, { 0x191, 0x191, 1, 1 },
	{ 0x193, 0x193, 205, 1 }, { 0x194, 0x194, 207, 1 }, { 0x196, 0x196, 211, 1 },
	{ 0x197, 0x197, 209, 1 }, { 0x198, 0x198, 1, 1 }, { 0x19C, 0x19C, 211, 1 },
	{ 0x19D, 0x19D, 213, 1 }, { 0x19F, 0x19F, 214, 1 }, { 0x1A0, 0x1A4, 1, 2 },
	{ 0x1A6, 0x1A6, 218, 1 }, { 0x1A7, 0x1A7, 1, 1 }, { 0x1A9, 0x1A9, 218, 1 },
	{ 0x1AC, 0x1AC, 1, 1 }, { 0x1AE, 0x1AE, 218, 1 }, { 0x1AF, 0x1AF, 1, 1 },
	{ 0x1B1, 0x1B2, 217, 1 }, { 0x1B3, 0x1B5, 1, 2 }, { 0x1B7, 0x1B7, 219, 1 },
	{ 0x1B8, 0x1B8, 1, 1 }, { 0x1BC, 0x1BC, 1, 1 }, { 0x1C4, 0x1C4, 2, 1 }, { 0x1C5, 0x1C5, 1, 1 },
	{ 0x1C7, 0x1C7, 2, 1 }, { 0x1C8, 0x1C8, 1, 1 }, { 0x1CA, 0x1CA, 2, 1 }, { 0x1CB, 0x1DB, 1, 2 },
	{ 0x1DE, 0x1EE, 1, 2 }, { 0x1F1, 0x1F1, 2, 1 }, { 0x1F2, 0x1F4, 1, 2 }, { 0x1F6, 0x1F6, -97, 1 },
	{ 0x1F7, 0x1F7, -56, 1 }, { 0x1F8, 0x21E, 1, 2 }, { 0x220, 0x220, -130, 1 },
	{ 0x222, 0x232, 1, 2 }, { 0x23A, 0x23A, 10795, 1 }, { 0x23B, 0x23B, 1, 1 },
	{ 0x23D, 0x23D, -163, 1 }, { 0x23E, 0x23E, 10792, 1 }, { 0x241, 0x241, 1, 1 },
	{ 0x243, 0x243, -195, 1 }, { 0x244, 0x244, 69, 1 }, { 0x245, 0x245, 71, 1 },
	{ 0x246, 0x24E, 1, 2 }, { 0x370, 0x372, 1, 2 }, { 0x376, 0x376, 1, 1 }, { 0x37F, 0x37F, 116, 1 },
	{ 0x386, 0x386, 38, 1 }, { 0x388, 0x38A, 37, 1 }, { 0x38C, 0x38C, 64, 1 },
	{ 0x38E, 0x38F, 63, 1 }, { 0x391, 0x3A1, 32, 1 }, { 0x3A3, 0x3AB, 32, 1 }, { 0x3CF, 0x3CF, 8, 1 },
	{ 0x3D8, 0x3EE, 1, 2 }, { 0x3F4, 0x3F4, -60, 1 }, { 0x3F7, 0x3F7, 1, 1 }, { 0x3F9, 0x3F9, -7, 1 },
	{ 0x3FA, 0x3FA, 1, 1 }, { 0x3FD, 0x3FF, -130, 1 }, { 0x400, 0x40F, 80, 1 },
	{ 0x410, 0x42F, 32, 1 }, { 0x460, 0x480, 1, 2 }, { 0x48A, 0x4BE, 1, 2 }, { 0x4C0, 0x4C0, 15, 1 },
	{ 0x4C1, 0x4CD, 1, 2 }, { 0x4D0, 0x52E, 1, 2 }, { 0x531, 0x556, 48, 1 }, { 0x1E00, 0x1E94, 1, 2 },
	{ 0x1E9E, 0x1E9E, -7615, 1 }, { 0x1EA0, 0x1EFE, 1, 2 }, { 0x1F08, 0x1F0F, -8, 1 },
	{ 0x1F18, 0x1F1D, -8, 1 }, { 0x1F28, 0x1F2F, -8, 1 }, { 0x1F38, 0x1F3F, -8, 1 },
	{ 0x1F48, 0x1F4D, -8, 1 }, { 0x1F59, 0x1F5F, -8, 2 }, { 0x1F68, 0x1F6F, -8, 1 },
	{ 0x1F88, 0x1F8F, -8, 1 }, { 0x1F98, 0x1F9F, -8, 1 }, { 0x1FA8, 0x1FAF, -8, 1 },
	{ 0x1FB8, 0x1FB9, -8, 1 }, { 0x1FBA, 0x1FBB, -74, 1 }, { 0x1FBC, 0x1FBC, -9, 1 },
	{ 0x1FC8, 0x1FCB, -86, 1 }, { 0x1FCC, 0x1FCC, -9, 1 }, { 0x1FD8, 0x1FD9, -8, 1 },
	{ 0x1FDA, 0x1FDB, -100, 1 }, { 0x1FE8, 0x1FE9, -8, 1 }, { 0x1FEA, 0x1FEB, -112, 1 },
	{ 0x1FEC, 0x1FEC, -7, 1 }, { 0x1FF8, 0x1FF9, -128, 1 }, { 0x1FFA, 0x1FFB, -126, 1 },
	{ 0x1FFC, 0x1FFC, -9, 1 }
}

local function lowerCode(cp)
	for _, r in ipairs(UPPER_RANGES) do
		if cp >= r[1] and cp <= r[2] and (cp - r[1]) % r[4] == 0 then return cp + r[3] end
	end
	return cp
end

local function utf8Char(cp)
	if cp < 0x80 then return string.char(cp) end
	if cp < 0x800 then return string.char(0xC0 + math.floor(cp / 64), 0x80 + cp % 64) end
	return string.char(0xE0 + math.floor(cp / 4096), 0x80 + math.floor(cp / 64) % 64, 0x80 + cp % 64)
end

-- s:lower() plus non-ASCII letters (2 and 3 byte UTF-8 sequences)
local function gameLower(s)
	s = s:lower()
	if not s:find("[\192-\239]") then return s end
	return (s:gsub("[\192-\223][\128-\191]", function(c)
		local a, b = c:byte(1, 2)
		return utf8Char(lowerCode((a - 0xC0) * 64 + (b - 0x80)))
	end):gsub("[\224-\239][\128-\191][\128-\191]", function(c)
		local a, b, d = c:byte(1, 3)
		return utf8Char(lowerCode((a - 0xE0) * 4096 + (b - 0x80) * 64 + (d - 0x80)))
	end))
end

-- the name part of a canon key, for a group matched by name alone (anyRealm)
local function canonName(name)
	assert(not name:find("-", 1, true), "name-only member with a realm: " .. name)
	return (trim(name):gsub("%s+", " "):lower())
end

-- every index key for a name: plain Lua's and, when different, the game's
local function indexKeys(name, anyRealm)
	local ck = anyRealm and canonName(name) or canonPlayer(name)
	local gk = gameLower(ck)
	if gk ~= ck then return ck, gk end
	return ck
end

-- Quoted Lua string, ASCII only: bytes 128-255 become decimal escapes
-- ("\195\169"), which Lua 5.1 reads back as the same bytes.
local function q(s)
	return (string.format("%q", s):gsub("\\\n", "\\n"):gsub("[\128-\255]", function(c) return "\\" .. c:byte() end))
end
local function byLower(a, b) return a:lower() < b:lower() end

local DATA_OUT, MANIFEST_OUT = "PourSocialScore_Communities_Olympus/PSS_Olympus_Members.lua", "PourSocialScore/PSS_Communities.lua"
local FIXTURE_DATA, FIXTURE_MANIFEST = "tools/harness/fixtures/managed-groups.lua", "tools/harness/fixtures/managed-groups-manifest.lua"
local function save(path, lines)
	local fh = assert(io.open(path, "wb"))
	fh:write(table.concat(lines, "\n"), "\n")
	fh:close()
end

------------------------------------------------------------------------
-- Writer: a list of group specs (see the header)
------------------------------------------------------------------------
-- On Camelot the unit APIs give "First", "Last", so names found from a unit
-- were stored as "First-Last" (the surname as the realm). Such a name never
-- matches chat. It is dropped when "First Last" is listed on one of the
-- group's realms, and otherwise converted to "First Last-<first realm>".
-- Returns the fixed lists and a header note when anything changed.
local function fixSurnames(group, members)
	local realms = group.realms
	if not realms or #realms == 0 then return members end
	local known, listed = {}, {}
	for _, r in ipairs(realms) do known[r:lower()] = true end
	local function baseOf(n) return (canonPlayer(n):match("^(.+)%-")) end
	for _, list in pairs(members) do
		for _, n in ipairs(list) do
			local realm = n:match("^[^%-]+%-(.+)$")
			if realm and known[realm:lower()] then listed[baseOf(n)] = true end
		end
	end
	local out, drops, converts = {}, 0, 0
	for g, list in pairs(members) do
		local fixed = {}
		for _, n in ipairs(list) do
			local first, last = n:match("^([^%-]+)%-(.+)$")
			if first and not known[last:lower()] then
				n = trim(first) .. " " .. trim(last) .. "-" .. realms[1]
				if listed[baseOf(n)] then
					drops, n = drops + 1, nil
				else
					converts = converts + 1
					listed[baseOf(n)] = true
				end
			end
			if n then fixed[#fixed + 1] = n end
		end
		out[g] = fixed
	end
	if drops + converts == 0 then return out end
	io.stderr:write(("%d surname-as-realm names: %d dropped (listed as First Last), %d converted\n"):format(drops + converts, drops, converts))
	return out, ("-- Fixed %s: %d surname-as-realm names (First-Last), %d dropped as listed, %d converted to First Last-%s."):format(os.date("%Y-%m-%d"), drops + converts, drops, converts, realms[1])
end

local function headLine(group)
	local head = ("\tkey = %s, name = %s, rule = %s, filter = %s, id = %s,"):format(q(group.key), q(group.name), q(group.rule), q(group.filter), q(group.id))
	if group.addon then head = head .. (" addon = %s,"):format(q(group.addon)) end
	return head
end

-- one group's addon.MANAGED_DATA block, appended to body
local function writeGroup(group, notes, body)
	local members, rsOf = {}, {}
	for _, g in ipairs(group.guilds) do
		members[g.name] = g.members
		rsOf[trim(g.name):lower()] = g.rs
	end
	local note
	members, note = fixSurnames(group, members)
	if note then notes[#notes + 1] = note end
	-- guilds whose names differ only in case / outer spaces are one guild
	-- in game (normalizeGuild), so they are merged here
	local merged, byKey = {}, {}
	for g, list in pairs(members) do
		local key = trim(g):lower()
		local into = byKey[key]
		if not into then
			byKey[key] = g
			merged[g] = {}
			into = g
		end
		for _, n in ipairs(list) do table.insert(merged[into], n) end
	end
	members = merged
	local gl = {}
	for g in pairs(members) do gl[#gl + 1] = g end
	table.sort(gl, byLower)
	assert(#gl < 65536, "too many guilds")

	-- each character once per group: the first guild (sorted) keeps them
	local taken, total, dropped = {}, 0, 0
	local lists = {}
	for gi, g in ipairs(gl) do
		local src = members[g]
		table.sort(src, byLower)
		local list = {}
		for _, n in ipairs(src) do
			local ck, gk = indexKeys(n, group.anyRealm)
			if taken[ck] or (gk and taken[gk]) then
				dropped = dropped + 1
			else
				list[#list + 1] = n
				taken[ck] = gi * 65536 + #list
				if gk then taken[gk] = taken[ck] end
			end
		end
		assert(#list < 65536, "too many members in " .. g)
		lists[gi] = list
		total = total + #list
	end

	local out = body
	out[#out + 1] = ("addon.MANAGED_DATA[%s] = {"):format(q(group.key))
	out[#out + 1] = headLine(group)
	local free = group.anyRealm
	if free then
		out[#out + 1] = "\t-- anyRealm: members are \"First Last\" with no realm; chat matches on the name alone"
		out[#out + 1] = "\tanyRealm = true,"
	end
	-- realms: display spelling, numbered in order of first use
	local realms, realmNo = {}, {}
	local function realmOf(n)
		local r = n:match("^[^%-]+%-(.+)$")
		if not realmNo[r] then realms[#realms + 1] = r realmNo[r] = #realms end
		return realmNo[r]
	end
	if not free then out[#out + 1] = "\t-- realms[n] = realm as displayed; a member \"Name-n\" is Name-realms[n]" end
	local rl = {}
	if not free then for _, list in ipairs(lists) do for _, n in ipairs(list) do realmOf(n) end end end
	for _, r in ipairs(realms) do rl[#rl + 1] = q(r) end
	out[#out + 1] = #rl == 0 and "\trealms = {}," or ("\trealms = { %s },"):format(table.concat(rl, ", "))
	out[#out + 1] = free and "\t-- guilds[n] = { name = guild, members = \"First Last\\n...\" } (the guild list)"
		or "\t-- guilds[n] = { name = guild, members = \"Name-realm number\\n...\" } (the guild list)"
	out[#out + 1] = "\tguilds = {"
	for gi, g in ipairs(gl) do
		local packed = {}
		for pos, n in ipairs(lists[gi]) do packed[pos] = free and n or n:match("^([^%-]+)%-") .. "-" .. realmOf(n) end
		local rk = rsOf[trim(g):lower()]
		out[#out + 1] = ("\t\t{ name = %s,%s members = %s },"):format(q(g), rk and (" rs = %s,"):format(q(rk)) or "", q(table.concat(packed, "\n")))
	end
	out[#out + 1] = "\t},"
	-- buckets: every index key, by realm key and then the first two bytes of
	-- the name, in one string per bucket ("\n<name>=<guild number * 65536 +
	-- position>" per key)
	local buckets, rkeys = {}, {}
	local function put(k, v)
		local base, realm = k, ""
		if not free then base, realm = k:match("^([^%-]+)%-(.+)$") end
		if not buckets[realm] then buckets[realm] = { keys = {} } rkeys[#rkeys + 1] = realm end
		local rb, b = buckets[realm], base:sub(1, 2)
		if not rb[b] then rb[b] = {} rb.keys[#rb.keys + 1] = b end
		local t = rb[b]
		t[#t + 1] = "\n" .. base .. "=" .. v
	end
	for gi, list in ipairs(lists) do
		for pos, n in ipairs(list) do
			local ck, gk = indexKeys(n, free)
			put(ck, gi * 65536 + pos)
			if gk then put(gk, gi * 65536 + pos) end
		end
	end
	table.sort(rkeys)
	if free then
		out[#out + 1] = "\t-- buckets[first two bytes of the name key] ="
		out[#out + 1] = "\t--   \"\\n<name key>=<guild number * 65536 + position>...\" (key = PSS_CanonPlayer's name part)"
		out[#out + 1] = "\tbuckets = {"
		local rb = buckets[""] or { keys = {} }
		table.sort(rb.keys)
		for _, b in ipairs(rb.keys) do out[#out + 1] = ("\t\t[%s] = %s,"):format(q(b), q(table.concat(rb[b]))) end
		rkeys = {}
	else
		out[#out + 1] = "\t-- buckets[realm key][first two bytes of the name key] ="
		out[#out + 1] = "\t--   \"\\n<name key>=<guild number * 65536 + position>...\" (key = PSS_CanonPlayer)"
		out[#out + 1] = "\tbuckets = {"
	end
	for _, realm in ipairs(rkeys) do
		local rb = buckets[realm]
		table.sort(rb.keys)
		local parts = {}
		for _, b in ipairs(rb.keys) do parts[#parts + 1] = ("[%s] = %s"):format(q(b), q(table.concat(rb[b]))) end
		if #parts == 1 then
			out[#out + 1] = ("\t\t[%s] = { %s },"):format(q(realm), parts[1])
		else
			out[#out + 1] = ("\t\t[%s] = {"):format(q(realm))
			for _, p in ipairs(parts) do out[#out + 1] = "\t\t\t" .. p .. "," end
			out[#out + 1] = "\t\t},"
		end
	end
	out[#out + 1] = "\t},"
	out[#out + 1] = "}"
	return #gl, total, dropped
end

local function write(groups, notes, dataOut, manifestOut)
	notes = notes or {}
	local body, guilds, total, dropped = {}, 0, 0, 0
	for _, group in ipairs(groups) do
		local g, t, d = writeGroup(group, notes, body)
		guilds, total, dropped = guilds + g, total + t, dropped + d
	end

	-- the member lists and the index (the member addon)
	local out = {}
	out[#out + 1] = "------------------------------------------------------------------------"
	out[#out + 1] = "-- POUR SOCIAL SCORE - MANAGED (DEFAULT) GUILD LISTS: MEMBERS"
	out[#out + 1] = "-- Generated by tools/PSS_BuildManaged.lua - do not edit by hand."
	out[#out + 1] = "-- Read only in game: your changes are stored as a delta in SavedVariables."
	out[#out + 1] = "-- Loaded on demand; the core keeps only the group descriptor (PourSocialScore/PSS_Communities.lua)."
	for _, line in ipairs(notes) do out[#out + 1] = line end
	out[#out + 1] = ("-- %d guilds, %d entries."):format(guilds, total)
	out[#out + 1] = "------------------------------------------------------------------------"
	out[#out + 1] = "local addon = PourSocialScore_NS"
	out[#out + 1] = "addon.MANAGED_DATA = addon.MANAGED_DATA or {}"
	for _, line in ipairs(body) do out[#out + 1] = line end
	save(dataOut or DATA_OUT, out)

	-- the group descriptor (core): only what the core needs before the member
	-- addon loads (the rules on the Chat Filters tab). The guild names and
	-- counts come from the member lists as that addon loads.
	local man = {}
	man[#man + 1] = "------------------------------------------------------------------------"
	man[#man + 1] = "-- POUR SOCIAL SCORE - MANAGED (DEFAULT) GUILD LISTS: GROUP DESCRIPTORS"
	man[#man + 1] = "-- Generated by tools/PSS_BuildManaged.lua - do not edit by hand."
	man[#man + 1] = "-- Each group's rule and ruleset boxes only. The guilds and their members are in"
	man[#man + 1] = "-- the group's member addon, loaded when a rule of the group is on or its"
	man[#man + 1] = "-- guilds are needed (PSS_GuildIgnoreList.lua)."
	man[#man + 1] = "------------------------------------------------------------------------"
	man[#man + 1] = "local addonName, addon = ..."
	man[#man + 1] = "addon.MANAGED = addon.MANAGED or { groups = {} }"
	for _, group in ipairs(groups) do
		man[#man + 1] = "addon.MANAGED.groups[#addon.MANAGED.groups + 1] = {"
		man[#man + 1] = headLine(group)
		if group.rulesets then
			man[#man + 1] = ("\t-- ruleset boxes; %s saves the keys of the cleared ones (none: drawn greyed)"):format(group.opt)
			man[#man + 1] = ("\topt = %s,"):format(q(group.opt))
			man[#man + 1] = "\trulesets = {"
			for _, r in ipairs(group.rulesets) do
				man[#man + 1] = ("\t\t{ key = %s, label = %s%s },"):format(q(r.key), q(r.label), r.none and ", none = true" or "")
			end
			man[#man + 1] = "\t},"
		end
		man[#man + 1] = "}"
	end
	save(manifestOut or MANIFEST_OUT, man)
	io.stderr:write(("%d guilds, %d members (%d duplicates dropped)\n"):format(guilds, total, dropped))
end

local function loadInto(path, env, ...)
	local chunk = assert(loadfile(path))
	setfenv(chunk, env)
	chunk(...)
end

if arg and arg[1] == "--fixture" then
	write(FIXTURE, nil, arg[2] or FIXTURE_DATA, arg[3] or FIXTURE_MANIFEST)
	return
end

------------------------------------------------------------------------
-- --json: an Olympus sync snapshot (tools/olympus/fetch.py) -> managed file
------------------------------------------------------------------------
-- A small JSON reader (objects, arrays, strings with \u escapes as UTF-8,
-- numbers, true, false, null) for the snapshot only.
local function decodeJSON(s)
	local pos = 1
	local function fail(what) error(("json: %s at byte %d"):format(what, pos)) end
	local function ws() pos = s:find("[^ \t\r\n]", pos) or #s + 1 end
	local value
	local function str()
		local out, i = {}, pos + 1
		while true do
			local c = s:sub(i, i)
			if c == "" then fail("unterminated string") end
			if c == '"' then pos = i + 1 return table.concat(out) end
			if c == "\\" then
				local e = s:sub(i + 1, i + 1)
				local simple = { ['"'] = '"', ["\\"] = "\\", ["/"] = "/", b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }
				if simple[e] then
					out[#out + 1], i = simple[e], i + 2
				elseif e == "u" then
					local cp = tonumber(s:sub(i + 2, i + 5), 16) or fail("bad \\u")
					i = i + 6
					if cp >= 0xD800 and cp <= 0xDBFF and s:sub(i, i + 1) == "\\u" then
						local lo = tonumber(s:sub(i + 2, i + 5), 16) or fail("bad \\u")
						cp, i = 0x10000 + (cp - 0xD800) * 1024 + (lo - 0xDC00), i + 6
					end
					if cp < 0x10000 then
						out[#out + 1] = utf8Char(cp)
					else
						out[#out + 1] = string.char(0xF0 + math.floor(cp / 262144), 0x80 + math.floor(cp / 4096) % 64, 0x80 + math.floor(cp / 64) % 64, 0x80 + cp % 64)
					end
				else
					fail("bad escape")
				end
			else
				local j = s:find('["\\]', i) or fail("unterminated string")
				out[#out + 1], i = s:sub(i, j - 1), j
			end
		end
	end
	function value()
		ws()
		local c = s:sub(pos, pos)
		if c == "{" then
			local t = {}
			pos = pos + 1
			ws()
			if s:sub(pos, pos) == "}" then pos = pos + 1 return t end
			while true do
				ws()
				if s:sub(pos, pos) ~= '"' then fail("key expected") end
				local k = str()
				ws()
				if s:sub(pos, pos) ~= ":" then fail("':' expected") end
				pos = pos + 1
				t[k] = value()
				ws()
				c = s:sub(pos, pos)
				pos = pos + 1
				if c == "}" then return t end
				if c ~= "," then fail("',' expected") end
			end
		elseif c == "[" then
			local t = {}
			pos = pos + 1
			ws()
			if s:sub(pos, pos) == "]" then pos = pos + 1 return t end
			while true do
				t[#t + 1] = value()
				ws()
				c = s:sub(pos, pos)
				pos = pos + 1
				if c == "]" then return t end
				if c ~= "," then fail("',' expected") end
			end
		elseif c == '"' then
			return str()
		end
		for word, v in pairs({ ["true"] = true, ["false"] = false, ["null"] = "\0null" }) do
			if s:sub(pos, pos + #word - 1) == word then
				pos = pos + #word
				if v == "\0null" then return nil end
				return v
			end
		end
		local num = s:match("^-?%d+%.?%d*[eE]?[-+]?%d*", pos)
		if num and num ~= "" then pos = pos + #num return tonumber(num) end
		fail("value expected")
	end
	local v = value()
	ws()
	if pos <= #s then fail("trailing data") end
	return v
end

-- snapshot guild -> writer guild: members stay "First Last" with no realm
-- (Forever names are unique per region; the game does not show the realm),
-- so the group is written anyRealm and matched on the name alone in game
local function fromSnapshot(snap)
	assert(snap.v == 2, "snapshot v " .. tostring(snap.v) .. " not known")
	local rsKeys = {}
	for _, r in ipairs(GROUP.rulesets) do rsKeys[r.key] = not r.none end
	local guilds = {}
	for _, g in ipairs(snap.guilds or {}) do
		assert(rsKeys[g.rs], "unknown ruleset " .. tostring(g.rs) .. " for " .. tostring(g.name))
		local list = {}
		for _, n in ipairs(g.members or {}) do
			assert(not n:find("-", 1, true), "member with a realm: " .. n)
			list[#list + 1] = n
		end
		guilds[#guilds + 1] = { name = g.name, rs = g.rs, members = list }
	end
	table.sort(guilds, function(x, y) return x.name < y.name end)
	return guilds
end

if arg and arg[1] == "--json" then
	local path = assert(arg[2], "usage: lua PSS_BuildManaged.lua --json <snapshot.json> [data out] [descriptor out]")
	local fh = assert(io.open(path, "rb"))
	local snap = decodeJSON(fh:read("*a"))
	fh:close()
	GROUP.guilds, GROUP.realms, GROUP.anyRealm = fromSnapshot(snap), nil, true
	local notes = { ("-- From the Olympus sync snapshot (tools/olympus/snapshot.json, Blizzard API %s %s)."):format(tostring(snap.region), tostring(snap.namespace)) }
	write({ GROUP }, notes, arg[3], arg[4])
	return
end

------------------------------------------------------------------------
-- --reindex: an existing managed file (old map format or current format)
------------------------------------------------------------------------
if arg and arg[1] == "--reindex" then
	local path = assert(arg[2], "usage: lua PSS_BuildManaged.lua --reindex <data file> [data out] [descriptor out]")
	local addon = {}
	loadInto(path, { PourSocialScore_NS = addon }, "PourSocialScore", addon)
	-- 2.0 single file (addon.MANAGED.groups) or 3.0 data file (addon.MANAGED_DATA)
	local groups = addon.MANAGED and addon.MANAGED.groups or {}
	for _, d in pairs(addon.MANAGED_DATA or {}) do groups[#groups + 1] = d end
	assert(#groups == 1, "expected one group per file")
	local grp = groups[1]
	local guilds = {}
	for k, v in pairs(grp.guilds or {}) do
		if type(k) == "string" then
			guilds[#guilds + 1] = { name = k, members = v }		-- old format: [guild] = { names }
		else
			local list = {}
			if type(v.members) == "string" then	-- packed format (3.0.0-dev17)
				for n in v.members:gmatch("[^\n]+") do
					local base, r = n:match("^(.+)%-(%d+)$")
					list[#list + 1] = base .. "-" .. assert(grp.realms[tonumber(r)], "realm " .. r)
				end
			else
				for _, n in ipairs(v) do list[#list + 1] = n end	-- 3.0.0-dev11 to dev16
			end
			guilds[#guilds + 1] = { name = v.name, rs = v.rs, members = list }
		end
	end
	table.sort(guilds, function(x, y) return x.name < y.name end)
	grp.guilds = guilds
	grp.realms = REALMS[grp.key]
	if grp.key == GROUP.key then
		for _, f in ipairs({ "name", "rule", "filter", "id", "addon", "opt", "rulesets" }) do grp[f] = GROUP[f] end
	end
	-- keep the merge notes from the old header
	local notes = {}
	for line in io.lines(path) do
		if line:match("^%-%- Merged") or line:match("^%-%- Fixed") then notes[#notes + 1] = line end
	end
	write({ grp }, notes, arg[3], arg[4])
	return
end

------------------------------------------------------------------------
-- OlympusDB -> managed file
------------------------------------------------------------------------
local path = arg and arg[1]
assert(path, "usage: lua PSS_BuildManaged.lua <Olympus.lua>")
local env = {}
loadInto(path, env)
local DB = assert(env.OlympusDB, "no OlympusDB in " .. path)

local mine = {}
for k in pairs(DB.myCharacters or {}) do mine[k:lower()] = true end

local function full(name, realm)
	if type(name) ~= "string" or name == "" then return nil end
	name = name:gsub("^%s+", ""):gsub("%s+$", "")
	if not name:find("-", 1, true) then
		if not realm or realm == "" then return nil end
		name = name .. "-" .. realm
	end
	if mine[name:lower()] then return nil end
	return name
end

local guildOf, guildT, guildNames = {}, {}, {}
local function add(guild, t, name)
	if not name then return end
	local key = name:lower()
	if not guildOf[key] or (t or 0) > (guildT[key] or 0) then
		guildOf[key], guildT[key] = { guild = guild, name = name }, t or 0
	end
end

for _, realmData in pairs(DB.realms or {}) do
	for gname, g in pairs(realmData.guilds or {}) do
		guildNames[gname] = true
		local realm = g.home or g.realm
		local t = tonumber(g.t) or 0
		add(gname, t, full(g.leader, realm))
		add(gname, t, full(g.reporterFull or g.reporter, realm))
		for _, o in ipairs(g.officers or {}) do add(gname, t, full(o.name, realm)) end
		for _, o in ipairs(g.top or {}) do add(gname, t, full(o.name, realm)) end
		for reporter, v in pairs(g.vouch or {}) do
			add(gname, t, full(reporter, realm))
			for n in pairs(type(v) == "table" and v.ranks or {}) do add(gname, t, full(n, realm)) end
		end
	end
	for gname in pairs(realmData.seen or {}) do guildNames[gname] = true end
end

local members = {}
for g in pairs(guildNames) do members[g] = {} end
for _, rec in pairs(guildOf) do table.insert(members[rec.guild], rec.name) end

local guilds = {}
for g, list in pairs(members) do guilds[#guilds + 1] = { name = g, members = list } end
table.sort(guilds, function(x, y) return x.name < y.name end)
GROUP.guilds, GROUP.realms = guilds, REALMS[GROUP.key]
write({ GROUP }, nil, arg[2], arg[3])
