-- Upgrade step 16 (3.9.1.171) on a real save: the counters check_managed_real.lua
-- compares hold, and the save after this tree's logins has had step 16 (3.9.1.178: or a later one).
--   lua5.1 tools/harness/check_olympus_real.lua <save before, or - for a fresh one> <save after>
local here = arg[0]:match("^(.*)/[^/]*$") or "."
local save = arg[1]
local fails, result = {}, nil
local env = setmetatable({ arg = { [0] = here .. "/check_managed_real.lua", arg[1], arg[2] }, print = function(s) result = s end }, { __index = _G })
local counters = assert(loadfile(here .. "/check_managed_real.lua"))
setfenv(counters, env)
counters()
if not (result and result:find("^PASS")) then fails[#fails + 1] = tostring(result) end
local after = {}
local chunk = assert(loadfile(arg[2]))
setfenv(chunk, after)
chunk()
local rec = type(after.PourSocialScoreDB) == "table" and after.PourSocialScoreDB.upgrade
local step = type(rec) == "table" and rec.step
if (tonumber(step) or 0) < 16 then fails[#fails + 1] = "upgrade step " .. tostring(step) end
if #fails > 0 then print(("FAIL olympus real %s: %s"):format(save, table.concat(fails, "; ")))
else print("PASS olympus real " .. save) end
