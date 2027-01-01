-- A step 15 save (3.9.1.168) with no parent state saved but NA-PVP-Alliance on, and a newer version's id PSSG0009
-- (check_olympus_upgrade.lua, PSS_OLY_CASE=s15sub).
PourSocialScoreDB = {
	upgrade = { step = 15, version = "3.9.1.168", at = 1767200000 },
	filterList = {}, filterDesc = {}, filterActive = {}, filterID = {}, filterCount = {}, filterFormat = 2,
	builtinRules = { PSSG0002 = true, PSSG0009 = true },
	builtinStats = { PSSG0003 = { count = 0 } },
	guildData = {
		["olympus"] = { name = "OLYMPUS", enabled = true, managed = "olympus", ruleOrigin = "managed" },
		["my guild"] = { name = "My Guild", enabled = true,
			members = { ["zeta-realm"] = { name = "Zeta-Realm", guild = "My Guild" } } },
	},
}
