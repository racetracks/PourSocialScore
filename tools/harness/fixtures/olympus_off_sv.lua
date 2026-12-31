-- A step 14 save (3.9.1.167) with the Olympus community rule off
-- (check_olympus_upgrade.lua, PSS_OLY_CASE=off); else managed_retire_sv.lua.
PourSocialScoreDB = {
	upgrade = { step = 14, version = "3.9.1.167", at = 1766000000 },
	filterList = {}, filterDesc = {}, filterActive = {}, filterID = {}, filterCount = {},
	builtinRules = { PSSG0001 = false },
	guildData = {
		["olympus"] = { name = "OLYMPUS", enabled = true, managed = "olympus", ruleOrigin = "managed",
			members = { ["alpha-realm"] = { name = "Alpha-Realm", guild = "OLYMPUS" }, ["beta-realm"] = { name = "Beta-Realm", guild = "OLYMPUS", note = "mine" } },
			managedGone = { ["gamma-realm"] = true } },
		["dark olympus"] = { name = "DARK OLYMPUS", enabled = true, managed = "olympus", ruleOrigin = "managed",
			members = { ["delta-realm"] = { name = "Delta-Realm", guild = "DARK OLYMPUS" } } },
		["later guild"] = { name = "Later Guild", enabled = true, managed = "futuregroup", ruleOrigin = "managed",
			members = { ["eps-realm"] = { name = "Eps-Realm", guild = "Later Guild" } } },
		["my guild"] = { name = "My Guild", enabled = true,
			members = { ["zeta-realm"] = { name = "Zeta-Realm", guild = "My Guild" } } },
	},
}
