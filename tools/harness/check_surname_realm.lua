-- Your own surname is not a realm (3.9.1.177): on Forever the realm APIs give
-- "" and UnitFullName("player") gives the character's surname ("Woke News":
-- "Woke", "News"). A name added or a shipped member shown must not take
-- "-News". Run on Forever:
--   PSS_FLAVOUR=forever PSS_REALM_LATE=never PSS_SURNAME=News lua5.1 tools/harness/run.lua . - - tools/harness/check_surname_realm.lua
local fails = 0
local function eq(what, got, want)
	if got ~= want then fails = fails + 1; print(("FAIL surname realm: %s: %s, expected %s"):format(what, tostring(got), tostring(want))) end
end
local db = PourSocialScoreDB
local function listed(name)
	for _, e in ipairs(db.list or {}) do if e.name == name then return true end end
	return false
end

eq("no realm from the surname", PourSocialScore_NS.V.serverName, nil)
SlashCmdList["PSS"]("add Big Wetsock")
H.RunTimers()
eq("added without the surname", listed("Big Wetsock"), true)
eq("not added with the surname", listed("Big Wetsock-News"), false)
eq("shown without the surname", M.PSS_DisplayPlayer("big wetsock"), "Big Wetsock")
eq("realm still unknown", PourSocialScore_NS.V.serverName, nil)

print(fails == 0 and "PASS surname realm" or ("FAILED surname realm: " .. fails))
if fails > 0 then os.exit(1) end
