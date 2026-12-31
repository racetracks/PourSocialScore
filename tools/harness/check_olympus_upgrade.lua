-- Upgrade step 15 (the Asmongold sub-rules), as a run.lua script on
-- tools/harness/fixtures/olympus_<case>_sv.lua with PSS_OLY_CASE=<case>:
--   on    a step 14 save with the rule on: the four sub-rules on, reported
--   off   the same with the rule off: nothing turned on
--   fmt1  a format-1 save with the rule on: no "(custom)" copy, all five on
local case = os.getenv("PSS_OLY_CASE") or "on"
local fail = false
local function check(ok, msg) if not ok then print(("FAIL olympus upgrade %s: %s"):format(case, msg)) fail = true end end
local db = PourSocialScoreDB
local SUBS = { "PSSG0002", "PSSG0003", "PSSG0004", "PSSG0005" }

local function active(id)
	for i = 1, #db.filterID do if db.filterID[i] == id then return db.filterActive[i] == true end end
end
local report = table.concat(M.PSS_MSGS or {}, "\n")

check(tonumber(db.upgrade and db.upgrade.step) == 15, "upgrade step " .. tostring(db.upgrade and db.upgrade.step))
local want = case ~= "off"
check(active("PSSG0001") == want, "parent is " .. tostring(active("PSSG0001")))
for _, id in ipairs(SUBS) do
	check(active(id) == want, id .. " is " .. tostring(active(id)))
	local saved = db.builtinRules and db.builtinRules[id]
	if want then check(saved == true, id .. " saved as " .. tostring(saved))
	else check(not saved, id .. " saved as on") end
end
if want then
	check(report:find("4 sub-rule(s) turned on with their community rule", 1, true), "no report line for 4 sub-rules")
else
	check(not report:find("sub-rule(s) turned on", 1, true), "sub-rules reported")
end
if case == "fmt1" then
	for i = 1, #db.filterDesc do
		check(not tostring(db.filterDesc[i]):find("(custom)", 1, true), "custom copy: " .. tostring(db.filterDesc[i]))
	end
end

if not fail then print("PASS olympus upgrade " .. case) end
