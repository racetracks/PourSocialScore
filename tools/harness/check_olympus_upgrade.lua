-- Upgrade step 16 (3.9.1.171, O2b: one Asmongold rule, ruleset boxes, the
-- own-rule cleanup), as a run.lua script on
-- tools/harness/fixtures/olympus_<case>_sv.lua with PSS_OLY_CASE=<case>:
--   on       a step 14 save with the rule on: the rule on, every box ticked
--   off      the same with the rule off: nothing turned on
--   fmt1     a format-1 save with the rule on: no "(custom)" copy, the rule on
--   s15all   a 3.9.1.168 save, the rule and all four sub-rules on: every box
--   s15one   only NA-PVE-Alliance on: the PvP box cleared
--   s15none  the rule and every sub-rule off: off, nothing saved
--   s15sub   no parent state, NA-PVP-Alliance on: the rule on, PvE cleared;
--            a newer version's id (PSSG0009) kept
--   clean    guild rules of the player's own (PSS_MANAGED_DATA: the Olympus
--            sync's test members file): see the fixture's header
-- Every case: no sub-rule id saved, upgrade step 16, and safe twice:
-- validate_all.sh logs the save this login wrote in again with
-- PSS_OLY_AGAIN=1 and the same checks hold, with nothing reported.
local case = os.getenv("PSS_OLY_CASE") or "on"
local again = os.getenv("PSS_OLY_AGAIN") == "1"
local fail = false
local function check(ok, msg) if not ok then print(("FAIL olympus upgrade %s%s: %s"):format(case, again and " (again)" or "", msg)) fail = true end end
local db = PourSocialScoreDB
local OLD = { "PSSG0002", "PSSG0003", "PSSG0004", "PSSG0005" }

local function index(id)
	for i = 1, #db.filterID do if db.filterID[i] == id then return i end end
end
local function active(id)
	local i = index(id)
	return i ~= nil and db.filterActive[i] == true
end
local report = table.concat(M.PSS_MSGS or {}, "\n")
local WANT = {	-- rule on, saved boxes, report phrase (first login)
	on = { true, nil }, off = { false, nil }, fmt1 = { true, nil },
	s15all = { true, nil, "4 Asmongold sub-rule(s) merged" }, s15one = { true, "PVP", "1 Asmongold sub-rule(s) merged" },
	s15none = { false, nil }, s15sub = { true, "PVE", "1 Asmongold sub-rule(s) merged" },
	clean = { true, "PVP", "2 Asmongold sub-rule(s) merged into the one rule and its ruleset boxes, 4 saved entries now come from the Asmongold list, 1 empty guild rule(s) removed" },
}
local want = WANT[case]

check(tonumber(db.upgrade and db.upgrade.step) == M.PSS_UPGRADE_STEPS and M.PSS_UPGRADE_STEPS >= 16, "upgrade step " .. tostring(db.upgrade and db.upgrade.step))
check(active("PSSG0001") == want[1], "rule is " .. tostring(active("PSSG0001")))
check(db.olyRulesetsOff == want[2], "saved boxes " .. tostring(db.olyRulesetsOff))
for _, id in ipairs(OLD) do
	check(index(id) == nil, id .. " still a Chat Filters row")
	check(not (db.builtinRules and db.builtinRules[id] ~= nil), id .. " still in builtinRules")
	check(not (db.builtinStats and db.builtinStats[id] ~= nil), id .. " still in builtinStats")
end
if not again then
	if want[3] then check(report:find("Managed Communities: " .. want[3], 1, true), "no report line: " .. want[3])
	else check(not report:find("merged into the one rule", 1, true), "sub-rules reported") end
else
	check(not report:find("merged into the one rule", 1, true) and not report:find("now come from the Asmongold list", 1, true), "reported again")
end
if case == "s15sub" then check(db.builtinRules and db.builtinRules.PSSG0009 == true, "a newer version's id PSSG0009 dropped") end
if case == "fmt1" then
	for i = 1, #db.filterDesc do
		check(not tostring(db.filterDesc[i]):find("(custom)", 1, true), "custom copy: " .. tostring(db.filterDesc[i]))
	end
end
if case == "clean" then
	local gd = db.guildData
	local mine = gd["my guild"] and gd["my guild"].members or {}
	check(mine["moonlight shadows-realmx"] == nil, "plain PvE member kept")
	for _, k in ipairs({ "cursed infinity-realmx", "savvy dad-realmx", "smite memaybe-realmx", "svolder risto-realmx",
		"atr\195\170ya arroway-realmx", "ozzy rebourne-realmz", "zeta-realm" }) do
		check(mine[k] ~= nil, k .. " dropped")
	end
	check(gd["empty me"] == nil, "emptied plain rule kept")
	check(gd["keep me"] and gd["keep me"].opts and next(gd["keep me"].members or {}) == nil, "rule with opts removed or its member kept")
	check(gd["late rule"] and gd["late rule"].newerField == 1 and next(gd["late rule"].members or {}) == nil, "rule with an unknown field removed or its member kept")
	check(mine["smite memaybe-realmx"] and M.PSS_History.CountTotal(mine["smite memaybe-realmx"].blockCounts) == 2, "counts changed")
	-- the dropped names are still blocked, now by the shipped list
	local lineID = 94000
	local function blocked(author)
		lineID = lineID + 1
		return M.PSS_CoreFilter(nil, "CHAT_MSG_WHISPER", "hello", author, "", "", "", "", 0, 0, "", 0, lineID, nil) == true
	end
	for _, n in ipairs({ "Moonlight Shadows-Realmx", "Lizer Forever-Realmx", "Sticky Buddy-Realmx", "Soard Sol-Realmx" }) do
		check(blocked(n), n .. " not blocked after the cleanup")
	end
end

if not fail then print("PASS olympus upgrade " .. case .. (again and " again" or "")) end
