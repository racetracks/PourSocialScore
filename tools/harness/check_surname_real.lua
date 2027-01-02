-- The surname realm repair (upgrade step 17, 3.9.1.178) on a real save, as a
-- run.lua script (validate_all.sh, every real save): after login every
-- two-word player and guild member name ("First Last-Realm") is planted as
-- "First Last-News", the repair runs for the surname News, and then no
-- two-word name ends in "-News", every list name is its planted name
-- without the tail, and the block counts of players and members and the
-- account's counters are identical to before.
--   lua5.1 tools/harness/run.lua . <save> - tools/harness/check_surname_real.lua
local fail = false
local function check(ok, msg) if not ok then print("FAIL surname real: " .. msg) fail = true end end
local db = PourSocialScoreDB
local CountTotal = M.PSS_History.CountTotal
local function counts()
	local p, m, nm = 0, 0, 0
	for _, r in pairs(db.playerData or {}) do if type(r) == "table" then p = p + CountTotal(r.blockCounts) end end
	for _, g in pairs(db.guildData or {}) do
		for _, r in pairs(type(g) == "table" and type(g.members) == "table" and g.members or {}) do
			if type(r) == "table" then m = m + CountTotal(r.blockCounts) end
			nm = nm + 1
		end
	end
	return p, m, nm
end
local function counters()
	local out = {}
	for _, k in ipairs({ "filterTotal", "filterWhisperTotal", "filterPrivateTotal", "hiddenTotal" }) do out[#out + 1] = k .. "=" .. tostring(db[k]) end
	local n = 0
	for _, v in pairs(type(db.filterCount) == "table" and db.filterCount or {}) do if type(v) == "number" then n = n + v end end
	out[#out + 1] = "filterCount=" .. n
	return table.concat(out, ",")
end
local function plant(name)
	local base = type(name) == "string" and name:match("^(%S+ %S+)%-[^%-%s]+$")
	return base and (base .. "-News") or nil
end
-- plant
local want, planted = {}, 0
for _, e in ipairs(db.list or {}) do
	local p = type(e) == "table" and (e.kind or "player") == "player" and plant(e.name)
	if p then
		local pd = db.playerData
		local oldKey, newKey = M.PSS_NormalizePlayer(e.name), M.PSS_NormalizePlayer(p)
		if pd and oldKey and pd[oldKey] and not pd[newKey] then pd[newKey], pd[oldKey] = pd[oldKey], nil end
		e.name = p
		planted = planted + 1
		want[#want + 1] = p:match("^(.*)%-News$")
	elseif type(e) == "table" and type(e.name) == "string" then
		want[#want + 1] = e.name
	end
end
for _, g in pairs(db.guildData or {}) do
	if type(g) == "table" and type(g.members) == "table" then
		local moves = {}
		for k in pairs(g.members) do
			local p = plant(k)
			if p and not g.members[p:lower()] then moves[#moves + 1] = k end
		end
		for _, k in ipairs(moves) do
			local r = g.members[k]
			local p = plant(k):lower()
			if type(r) == "table" and r.name then r.name = plant(r.name) or r.name end
			g.members[p], g.members[k] = r, nil
			planted = planted + 1
		end
	end
end
local p0, m0, n0 = counts()
local c0 = counters()
check(M.PSS_Need("Libraries") and M.PSS_RepairSurnameRealms, "the repair did not load")
local members, players = M.PSS_RepairSurnameRealms("News")
local p1, m1, n1 = counts()
check(p1 == p0, ("player counts %d, before %d"):format(p1, p0))
check(m1 == m0, ("member counts %d, before %d"):format(m1, m0))
check(counters() == c0, "the account's counters changed")
local left = 0
for _, e in ipairs(db.list or {}) do
	if type(e) == "table" and type(e.name) == "string" and e.name:find("^%S+ %S+%-News$") then left = left + 1 end
end
for _, g in pairs(db.guildData or {}) do
	for k in pairs(type(g) == "table" and type(g.members) == "table" and g.members or {}) do
		if type(k) == "string" and k:find("^%S+ %S+%-news$") then left = left + 1 end
	end
end
check(left == 0, left .. " name(s) still end in -News")
-- every list name is its planted name without the tail (names that met a twin merged into it)
local have = {}
for _, e in ipairs(db.list or {}) do if type(e) == "table" and type(e.name) == "string" then have[e.name:lower()] = true end end
local missing = 0
for _, n in ipairs(want) do if not have[n:lower()] then missing = missing + 1 end end
check(missing == 0, missing .. " list name(s) missing after the repair")
print(fail and "FAIL surname real" or ("PASS surname real (%d planted, %d player(s) and %d member(s) repaired, %d member(s) now %d, counts %d + %d identical)"):format(planted, players, members, n0, n1, p1, m1))
