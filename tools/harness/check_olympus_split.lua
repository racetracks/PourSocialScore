-- The one Asmongold rule and its ruleset boxes (3.9.1.171, O2b), as a run.lua
-- script on a fresh save with PSS_MANAGED_DATA / PSS_MANAGED_MANIFEST set to
-- tools/harness/fixtures/managed-groups*.lua (guild rulesets: Olympus PVP,
-- Hoelympus PVE, Olympus Pve RP, Olympus Horde RPPVP, Olympus Old none).
-- T5 and T6 need a fresh login, so the script runs itself again for each
-- (PSS_OLY_PHASE).
local phase = os.getenv("PSS_OLY_PHASE")
local fail = false
local function check(ok, t, msg) if not ok then print(("FAIL olympus split: T%d %s"):format(t, msg)) fail = true end end
local loaded = C_AddOns.IsAddOnLoaded
local RULE, OLD = "PSSG0001", { "PSSG0002", "PSSG0003", "PSSG0004", "PSSG0005" }

local function index(id)
	local db = PourSocialScoreDB
	for i = 1, #db.filterID do if db.filterID[i] == id then return i end end
end
local function on(id) local i = index(id) return i ~= nil and PourSocialScoreDB.filterActive[i] == true end
local function set(id, v)
	local i = index(id)
	if i then M.PSS_SetFilterActive(i, v) end
end
local function tick(rs, v) M.PSS_SetManagedRuleset("olympus", rs, v) end
local lineID = 92000
local function blocked(author)
	lineID = lineID + 1
	return M.PSS_CoreFilter(nil, "CHAT_MSG_WHISPER", "hello", author, "", "", "", "", 0, 0, "", 0, lineID, nil) == true
end
local function bothLoaded(t)
	check(loaded("PourSocialScore_Communities"), t, "PourSocialScore_Communities not loaded")
	-- the lists are in PourSocialScore_Communities since 3.9.1.174 (PourSocialScore_Communities_Olympus retired)
	check(PourSocialScore_NS.MANAGED_DATA and PourSocialScore_NS.MANAGED_DATA.olympus, t, "the Olympus lists did not load with PourSocialScore_Communities")
end
local function noneLoaded(t)
	check(not loaded("PourSocialScore_Communities"), t, "PourSocialScore_Communities loaded with all rules off")
	check(not (PourSocialScore_NS.MANAGED_DATA and PourSocialScore_NS.MANAGED_DATA.olympus), t, "the Olympus lists loaded with all rules off")
end

if phase == "5" then
	-- a box changed with the rule off loads nothing and blocks nobody
	noneLoaded(5)
	tick("PVE", false)
	noneLoaded(5)
	check(not blocked("Aaa-Realmone"), 5, "Aaa-Realmone blocked with the rule off")
	set(RULE, true)
	bothLoaded(5)
	check(not blocked("Ddd-Realmtwo"), 5, "Ddd-Realmtwo (PvE box clear) blocked")
	check(blocked("Aaa-Realmone"), 5, "Aaa-Realmone not blocked")
elseif phase == "6" then
	noneLoaded(6)
	set("PSSG9001", true)
	check(M.PSS_ManagedGroupActive("fixture"), 6, "group fixture not on")
	check(M.PSS_ManagedRulesets("fixture") == nil, 6, "a group without rulesets has boxes")
	check(blocked("Ggg-Realmone"), 6, "Ggg-Realmone not blocked")
	check(not on(RULE), 6, "olympus rule on")
else
	-- T1 one Chat Filters row, no sub-rule rows, five boxes, Hardcore greyed
	noneLoaded(1)
	check(index(RULE) ~= nil, 1, "no Asmongold rule row")
	for _, id in ipairs(OLD) do check(index(id) == nil, 1, "sub-rule row " .. id .. " still listed") end
	local boxes = M.PSS_ManagedRulesets("olympus") or {}
	local keys = {}
	for i, b in ipairs(boxes) do keys[i] = b.key .. (b.ticked and "+" or "-") .. (b.none and "n" or "") end
	check(table.concat(keys, " ") == "PVP+ PVE+ RP+ RPPVP+ HC+n", 1, "boxes " .. table.concat(keys, " "))
	check(boxes[5] and boxes[5].label == "Hardcore", 1, "fifth box not Hardcore")
	-- T2 the rule on: every ruleset's members, and a guild with no ruleset
	set(RULE, true)
	bothLoaded(2)
	for _, n in ipairs({ "Aaa-Realmone", "Ddd-Realmtwo", "Ccc-Realmone", "Eee-Realmtwo", "Fff-Realmone" }) do
		check(blocked(n), 2, n .. " not blocked")
	end
	-- T3 a cleared box stops only its guilds
	tick("RPPVP", false)
	check(on(RULE), 3, "rule not on")
	check(not blocked("Ccc-Realmone"), 3, "Ccc-Realmone (RP-PvP box clear) blocked")
	check(blocked("Aaa-Realmone"), 3, "Aaa-Realmone not blocked")
	check(blocked("Fff-Realmone"), 3, "Fff-Realmone (no ruleset) not blocked")
	tick("RP", false)
	check(not blocked("Eee-Realmtwo"), 3, "Eee-Realmtwo (RP box clear) blocked")
	check(PourSocialScoreDB.olyRulesetsOff == "RP,RPPVP", 3, "saved " .. tostring(PourSocialScoreDB.olyRulesetsOff))
	-- T4 the rule off: nobody, the boxes kept
	set(RULE, false)
	check(not blocked("Aaa-Realmone"), 4, "Aaa-Realmone blocked with the rule off")
	check(PourSocialScoreDB.olyRulesetsOff == "RP,RPPVP", 4, "boxes lost with the rule off")

	local here = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$") or "."
	for _, p in ipairs({ "5", "6" }) do
		local pipe = io.popen(('PSS_OLY_PHASE=%s lua5.1 "%s/run.lua" . - - "%s/check_olympus_split.lua" 2>&1'):format(p, here, here))
		local done = false
		for line in pipe:lines() do
			if line:find("^FAIL olympus split") then print(line) fail = true end
			if line == "DONE olympus split " .. p then done = true end
		end
		pipe:close()
		check(done, tonumber(p), "fresh login run did not finish")
	end
end

if phase then print("DONE olympus split " .. phase)
elseif not fail then print("PASS olympus split") end
