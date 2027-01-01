-- The Asmongold rule's ruleset boxes on the Chat Filters tab (3.9.1.171, O2b),
-- as a run.lua script on a fresh save with PSS_MANAGED_DATA set to
-- tools/olympus/tests/expected-members.lua, in each look (Modern 2, Classic 0,
-- Dark 1): View / Edit Rule shows five boxes for the rule and none for any
-- other filter; Hardcore is greyed and empty; a click saves through the
-- core setter and the page redraws from FILTERS_CHANGED.
local fail = false
local function check(ok, msg) if not ok then print("FAIL olympus window: " .. msg) fail = true end end
local db = PourSocialScoreDB

SlashCmdList["PSS"]("gui")
local win = _G.PSS_Window
win.tabs[3]._scripts.OnClick(win.tabs[3])
local page = win.pages[3]
local list, pane, V = page.list, page.pane, page.state
list.scroll:SetHeight(2000)
list:Layout()
local function selectFilter(fi)
	if page.selected() == fi then return true end
	for i = 1, V.count do
		if V.index[i] == fi then
			list.scroll:SetVerticalScroll((i - 1) * list.rowH)
			for _, r in ipairs(list.rows) do
				if r.index == i then
					r._scripts.OnClick(r, "LeftButton")
					H.Advance(1)
					return true
				end
			end
		end
	end
	check(false, "filter " .. tostring(fi) .. " not listed")
end
local rule, other
for i = 1, #db.filterID do
	if db.filterID[i] == "PSSG0001" then rule = i elseif not other and M.PSS_IsBuiltinFilter(i) then other = i end
end
check(rule ~= nil, "no Asmongold row")
local rs = pane.rulesets
local function shown(c) return c:IsVisible() and c:GetAlpha() > 0 end

for _, look in ipairs({ 2, 0, 1 }) do
	M.PSS_SetOpt("uiSkin", "global", look)
	M.Events.Fire("OPTION_CHANGED", "uiSkin")
	H.RunTimers()
	selectFilter(other)
	check(not rs:IsShown(), look .. ": boxes shown for a text filter")
	selectFilter(rule)
	check(shown(rs), look .. ": boxes not shown for the Asmongold rule")
	local labels = {}
	for n = 1, 5 do
		local c = rs.boxes[n]
		check(c and shown(c) and shown(c.label), look .. ": box " .. n .. " not shown")
		labels[n] = c and c.label:GetText() or "?"
	end
	check(table.concat(labels, " ") == "PvP PvE RP RP-PvP Hardcore", look .. ": labels " .. table.concat(labels, " "))
	local hc = rs.boxes[5]
	check(not hc:IsEnabled() and not hc:GetChecked() and hc.label:GetAlpha() == 0.5, look .. ": Hardcore not greyed and empty")
	for n = 1, 4 do check(rs.boxes[n]:IsEnabled() and rs.boxes[n]:GetChecked(), look .. ": box " .. n .. " not ticked and enabled") end
	check((rs.note:GetText() or ""):find("Greyed: Hardcore", 1, true) ~= nil and shown(rs.note), look .. ": note " .. tostring(rs.note:GetText()))
	-- the boxes stay inside the pane
	local last = rs.boxes[5]
	check(select(4, last:GetPoint(1)) + 32 + #"Hardcore" * 7 <= 380 - 16, look .. ": boxes wider than the pane")
	-- a click on PvE clears it (saved), the redraw shows it cleared; again ticks it
	local pve = rs.boxes[2]
	pve:SetChecked(false)
	pve._scripts.OnClick(pve)
	H.RunTimers()
	check(db.olyRulesetsOff == "PVE", look .. ": saved " .. tostring(db.olyRulesetsOff))
	check(not rs.boxes[2]:GetChecked(), look .. ": PvE still ticked after the redraw")
	pve:SetChecked(true)
	pve._scripts.OnClick(pve)
	H.RunTimers()
	check(db.olyRulesetsOff == nil and rs.boxes[2]:GetChecked(), look .. ": PvE not ticked again")
end
M.PSS_SetOpt("uiSkin", "global", 2)

if not fail then print("PASS olympus window") end
