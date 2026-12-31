-- A format-1 save (no filterFormat, no builtinRules) with the Olympus rule on
-- (check_olympus_upgrade.lua, PSS_OLY_CASE=fmt1); else managed_retire_sv.lua.
PourSocialScoreDB = {
	upgrade = { step = 14, version = "3.9.1.167", at = 1766000000 },
	filterList = { "InfluencerGuild=Olympus" },
	filterDesc = { "Managed Communities - Asmongold" },
	filterActive = { true },
	filterID = { "PSSG0001" },
	filterCount = { 0 },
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
