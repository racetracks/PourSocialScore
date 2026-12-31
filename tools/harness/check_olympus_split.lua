-- The Asmongold rule and its four sub-rules (3.9.1), as a run.lua script on a
-- fresh save with PSS_MANAGED_DATA / PSS_MANAGED_MANIFEST set to
-- tools/harness/fixtures/managed-groups*.lua. T5 and T6 need a fresh login,
-- so the script runs itself again for each (PSS_OLY_PHASE).
local phase = os.getenv("PSS_OLY_PHASE")
local fail = false
local function check(ok, t, msg) if not ok then print(("FAIL olympus split: T%d %s"):format(t, msg)) fail = true end end
local loaded = C_AddOns.IsAddOnLoaded
local PARENT, SUBS = "PSSG0001", { "PSSG0002", "PSSG0003", "PSSG0004", "PSSG0005" }

local function index(id)
	local db = PourSocialScoreDB
	for i = 1, #db.filterID do if db.filterID[i] == id then return i end end
end
local function on(id) local i = index(id) return i ~= nil and PourSocialScoreDB.filterActive[i] == true end
local function set(id, v)
	local i = index(id)
	if i then M.PSS_SetFilterActive(i, v) end
end
local lineID = 92000
local function blocked(author)
	lineID = lineID + 1
	return M.PSS_CoreFilter(nil, "CHAT_MSG_WHISPER", "hello", author, "", "", "", "", 0, 0, "", 0, lineID, nil) == true
end
local function bothLoaded(t)
	check(loaded("PourSocialScore_Communities"), t, "PourSocialScore_Communities not loaded")
	check(loaded("PSS_Communities_Olympus"), t, "PSS_Communities_Olympus not loaded")
end
local function noneLoaded(t)
	check(not loaded("PourSocialScore_Communities"), t, "PourSocialScore_Communities loaded with all rules off")
	check(not loaded("PSS_Communities_Olympus"), t, "PSS_Communities_Olympus loaded with all rules off")
end

if phase == "5" then
	noneLoaded(5)
	set("PSSG0003", true)
	check(on(PARENT), 5, "parent not on")
	bothLoaded(5)
	check(blocked("Ddd-Realmtwo"), 5, "Ddd-Realmtwo not blocked")
	check(blocked("Fff-Realmone"), 5, "Fff-Realmone (no sub) not blocked")
elseif phase == "6" then
	noneLoaded(6)
	set("PSSG9001", true)
	check(M.PSS_ManagedGroupActive("fixture"), 6, "group fixture not on")
	check(blocked("Ggg-Realmone"), 6, "Ggg-Realmone not blocked")
	check(not on(PARENT), 6, "olympus parent on")
else
	noneLoaded(1)
	set(PARENT, true)
	for _, id in ipairs(SUBS) do check(on(id), 2, id .. " not on") end
	bothLoaded(2)
	set("PSSG0004", false)
	check(on(PARENT), 3, "parent not on")
	check(not blocked("Ccc-Realmone"), 3, "Ccc-Realmone blocked")
	check(blocked("Aaa-Realmone"), 3, "Aaa-Realmone not blocked")
	for _, id in ipairs(SUBS) do set(id, false) end
	check(not on(PARENT), 4, "parent still on")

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
