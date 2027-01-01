-- A step 15 save (3.9.1.168), the rule on with the two PvE sub-rules, and
-- guild rules of the player's own holding members of the shipped lists
-- (check_olympus_upgrade.lua, PSS_OLY_CASE=clean, with PSS_MANAGED_DATA set
-- to tools/olympus/tests/expected-members.lua: anyRealm, rulesets PVE, PVP,
-- RPPVP). Step 16 leaves the PvP box clear.
--   my guild    Moonlight Shadows (PvE, plain) dropped; Cursed Infinity (note),
--               Savvy Dad (W I G P C choice), Smite Memaybe (counts),
--               Svolder Risto (exception), Atreya Arroway (PvP, box clear),
--               Ozzy Rebourne (left DARK OLYMPUS) and Zeta (not shipped) kept
--   empty me    Lizer Forever (RP-PvP, plain) dropped, the rule removed
--   keep me     Sticky Buddy (RP-PvP, plain) dropped, the rule kept (opts)
--   late rule   a field this version does not know: member dropped, rule kept
PourSocialScoreDB = {
	upgrade = { step = 15, version = "3.9.1.168", at = 1767200000 },
	filterList = {}, filterDesc = {}, filterActive = {}, filterID = {}, filterCount = {}, filterFormat = 2,
	builtinRules = { PSSG0001 = true, PSSG0002 = false, PSSG0003 = true, PSSG0004 = false, PSSG0005 = true },
	guildData = {
		["dark olympus"] = { name = "DARK OLYMPUS", enabled = true, managed = "olympus", ruleOrigin = "managed",
			managedGone = { ["ozzy rebourne-realmz"] = true } },
		["my guild"] = { name = "My Guild", enabled = true,
			members = {
				["moonlight shadows-realmx"] = { name = "Moonlight Shadows-Realmx", guild = "My Guild", class = "MAGE", whenBlocked = "2026/12/01 10:00:00" },
				["cursed infinity-realmx"] = { name = "Cursed Infinity-Realmx", guild = "My Guild", note = "mine" },
				["savvy dad-realmx"] = { name = "Savvy Dad-Realmx", guild = "My Guild", block = { whisper = false } },
				["smite memaybe-realmx"] = { name = "Smite Memaybe-Realmx", guild = "My Guild", blockCounts = { whisper = 2 } },
				["svolder risto-realmx"] = { name = "Svolder Risto-Realmx", guild = "My Guild", excludedChat = true },
				["atr\195\170ya arroway-realmx"] = { name = "Atr\195\170ya Arroway-Realmx", guild = "My Guild" },
				["ozzy rebourne-realmz"] = { name = "Ozzy Rebourne-Realmz", guild = "My Guild" },
				["zeta-realm"] = { name = "Zeta-Realm", guild = "My Guild" },
			} },
		["empty me"] = { name = "Empty Me", enabled = true,
			members = { ["lizer forever-realmx"] = { name = "Lizer Forever-Realmx", guild = "Empty Me" } } },
		["keep me"] = { name = "Keep Me", enabled = true, opts = { declineDuel = false },
			members = { ["sticky buddy-realmx"] = { name = "Sticky Buddy-Realmx", guild = "Keep Me" } } },
		["late rule"] = { name = "Late Rule", enabled = true, laterField = 1,
			members = { ["soard sol-realmx"] = { name = "Soard Sol-Realmx", guild = "Late Rule" } } },
	},
}
