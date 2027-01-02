-- A 3.9.0.163 save with managed guild rules (check_communities_shipped.lua):
-- OLYMPUS (shipped in 3.9.0.165) with three stored members (one plain, one
-- with a note, one shipped record with an exception and the guild spelled
-- "Olympus": 3.9.1.178) and a mark, DARK
-- OLYMPUS (no longer shipped) with a member, a guild of a group this version
-- does not know, and a guild the player added.
PourSocialScoreDB = {
	upgrade = { step = 11, version = "3.9.0.163", at = 1766000000 },
	guildData = {
		["olympus"] = { name = "OLYMPUS", enabled = true, managed = "olympus", ruleOrigin = "managed",
			members = { ["alpha-realm"] = { name = "Alpha-Realm", guild = "OLYMPUS" }, ["beta-realm"] = { name = "Beta-Realm", guild = "OLYMPUS", note = "mine" },
				["theta-realm"] = { name = "Theta-Realm", guild = "Olympus", whenBlocked = "Managed list", _managed = true, opts = { trades = true } } },
			managedGone = { ["gamma-realm"] = true } },
		["dark olympus"] = { name = "DARK OLYMPUS", enabled = true, managed = "olympus", ruleOrigin = "managed",
			members = { ["delta-realm"] = { name = "Delta-Realm", guild = "DARK OLYMPUS" } } },
		["later guild"] = { name = "Later Guild", enabled = true, managed = "futuregroup", ruleOrigin = "managed",
			members = { ["eps-realm"] = { name = "Eps-Realm", guild = "Later Guild" } } },
		["my guild"] = { name = "My Guild", enabled = true,
			members = { ["zeta-realm"] = { name = "Zeta-Realm", guild = "My Guild" } } },
	},
}
