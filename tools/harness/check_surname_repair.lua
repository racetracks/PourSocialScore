-- Upgrade step 17 (3.9.1.178): names saved "First Last-<own surname>" lose
-- the surname taken as a realm, as a run.lua script on
-- tools/harness/fixtures/surname_realm_sv.lua (see its header):
--   PSS_FLAVOUR=forever PSS_REALM_LATE=never PSS_SURNAME=News lua5.1 tools/harness/run.lua . tools/harness/fixtures/surname_realm_sv.lua <out> tools/harness/check_surname_repair.lua
-- PSS_SR_CASE=again: the save that run wrote, logged in again: the same
-- result (validate_all.sh also checks the report lines of both logins). PSS_SR_CASE=nosur (no PSS_SURNAME): a character
-- without a surname changes nothing. Counters are identical in every case.
local case = os.getenv("PSS_SR_CASE") or "repair"
local fail = false
local function check(ok, msg) if not ok then print(("FAIL surname repair %s: %s"):format(case, msg)) fail = true end end
local db = PourSocialScoreDB
local function names()
	local out = {}
	for _, e in ipairs(db.list or {}) do out[#out + 1] = e.name end
	table.sort(out)
	return table.concat(out, ",")
end
local function total(t) return M.PSS_History.CountTotal(t) end
local pcount, mcount = 0, 0
for _, r in pairs(db.playerData or {}) do pcount = pcount + total(r.blockCounts) end
for _, g in pairs(db.guildData or {}) do
	for _, m in pairs(type(g) == "table" and g.members or {}) do mcount = mcount + total(m.blockCounts) end
end
-- the first login's whisper from Big Wetsock (below) counts once more
local seen = case == "again" and 1 or 0
check(pcount == 6 + seen, "player counts " .. pcount .. ", expected " .. (6 + seen))
check(mcount == 7, "member counts " .. mcount .. ", expected 7")
local mem = db.guildData["bad guild"].members
if case == "nosur" then
	check(names() == "Big Wetsock-News,Dup Name,Dup Name-News,Iron Fist-Stark,Real Person-Classicbetapvp,Solo-News", "the list changed: " .. names())
	check(mem["mem ber-news"] ~= nil, "a member changed")
else
	check(names() == "Big Wetsock,Dup Name,Iron Fist,Real Person-Classicbetapvp,Solo-News", "the list: " .. names())
	local pd = db.playerData
	check(pd["big wetsock-"] and total(pd["big wetsock-"].blockCounts) == 3 + seen and pd["big wetsock-"].name == "Big Wetsock", "Big Wetsock's record")
	check(pd["dup name-"] and total(pd["dup name-"].blockCounts) == 3, "Dup Name's counts not merged")
	check(pd["big wetsock-news"] == nil and pd["dup name-news"] == nil, "a record under the old name is left")
	for _, e in ipairs(db.list) do
		if e.name == "Big Wetsock" then check(e.note == "spam" and e.faction == "Horde", "Big Wetsock's entry lost its fields") end
		if e.name == "Dup Name" then check(e.faction == "Alliance" and e.note == "again", "the merged entry's fields") end
	end
	check(table.concat(db.delList or {}, ",") == "Gone Guy", "removed names: " .. table.concat(db.delList or {}, ","))
	check(mem["mem ber-news"] == nil and mem["mem ber-"] and mem["mem ber-"].note == "m", "Mem Ber not repaired")
	check(mem["twin one-news"] == nil and mem["twin one-"] and total(mem["twin one-"].blockCounts) == 3, "Twin One not merged")
	check(M.PSS_CoreFilter(nil, "CHAT_MSG_WHISPER", "hi", "Big Wetsock", "", "", "", "", 0, 0, "", 0, 91002, nil) == true, "a whisper from Big Wetsock is not blocked")
end
if not fail then print("PASS surname repair " .. case) end
