-- A step 15 save (3.9.1.168) with the rule on with only NA-PVE-Alliance
-- (check_olympus_upgrade.lua, PSS_OLY_CASE=s15one).
PourSocialScoreDB = {
	upgrade = { step = 15, version = "3.9.1.168", at = 1767200000 },
	filterList = {}, filterDesc = {}, filterActive = {}, filterID = {}, filterCount = {}, filterFormat = 2,
	builtinRules = { PSSG0001 = true, PSSG0002 = false, PSSG0003 = true, PSSG0004 = false, PSSG0005 = false },
	builtinStats = { PSSG0003 = { count = 0 } },
	guildData = {
		["olympus"] = { name = "OLYMPUS", enabled = true, managed = "olympus", ruleOrigin = "managed" },
		["my guild"] = { name = "My Guild", enabled = true,
			members = { ["zeta-realm"] = { name = "Zeta-Realm", guild = "My Guild" } } },
	},
}
