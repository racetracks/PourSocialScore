-- Realm name unknown after login (3.9.1.166, the Forever client patch): a
-- "First Last" name added without a realm keeps its space, and the realm is
-- added once the client gives it. Run on Forever:
--   PSS_FLAVOUR=forever PSS_REALM_LATE=never lua5.1 tools/harness/run.lua . - - tools/harness/check_realm_never.lua
local fails = 0
local function eq(what, got, want)
	if got ~= want then fails = fails + 1; print(("FAIL realm never: %s: %s, expected %s"):format(what, tostring(got), tostring(want))) end
end
local db = PourSocialScoreDB
local function listed(name)
	for _, e in ipairs(db.list or {}) do if e.name == name then return true end end
	return false
end

eq("realm unknown", PourSocialScore_NS.V.serverName, nil)
SlashCmdList["PSS"]("add Bob Smith")
H.RunTimers()
eq("added with its space", listed("Bob Smith"), true)
eq("not squashed", listed("Bobsmith"), false)
eq("shown with its space", M.PSS_DisplayPlayer("bob smith"), "Bob Smith")

-- the realm arrives: the next name gets it
H.realmLate = false
eq("shown with the realm", M.PSS_DisplayPlayer("Ann Lee"), "Ann Lee-" .. M.Proper(GetRealmName()))
SlashCmdList["PSS"]("add Ann Lee")
H.RunTimers()
eq("added with the realm", listed("Ann Lee-" .. M.Proper(GetRealmName())), true)

print(fails == 0 and "PASS realm never" or ("FAILED realm never: " .. fails))
if fails > 0 then os.exit(1) end
