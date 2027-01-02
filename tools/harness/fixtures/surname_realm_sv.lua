-- A 3.9.1.177 Forever save for check_surname_repair.lua (upgrade step 17,
-- 3.9.1.178): the character is "Tester News"; an older row names another
-- character of the account, "Bold Stark". Names added before 3.9.1.177 took
-- the surname as the realm: "Big Wetsock-News" (a record with counts),
-- "Dup Name-News" beside "Dup Name" (both with counts), "Iron Fist-Stark",
-- a removed name twice, guild members "Mem Ber-News" and "Twin One-News"
-- beside "Twin One". Left alone: a real realm, and a one-word name.
PourSocialScoreDB = {
	revision = 1,
	upgrade = { step = 16, version = "3.9.1.176", at = 1790000000 },
}
PSS_OptionsDB = {
	ent = { v = 1, n = 1, rec = { [1] = "c;Bold Stark;Classicbetapvp" } },
}
PSS_PlayersDB = {
	list = {
		{ name = "Big Wetsock-News", date = "01 Jan 2027", faction = "Horde", note = "spam" },
		{ name = "Dup Name-News", date = "01 Jan 2027", note = "again" },
		{ name = "Dup Name", date = "31 Dec 2026", faction = "Alliance" },
		{ name = "Iron Fist-Stark", date = "01 Jan 2027" },
		{ name = "Real Person-Classicbetapvp", date = "01 Oct 2026" },
		{ name = "Solo-News", date = "01 Jan 2027" },
	},
	delList = { "Gone Guy-News", "Gone Guy" },
	playerData = {
		["big wetsock-news"] = { name = "Big Wetsock-News", whenBlocked = "01 Jan 2027 10:00:00", blockCounts = { whisper = 3, total = 3 } },
		["dup name-news"] = { name = "Dup Name-News", whenBlocked = "01 Jan 2027 10:00:00", blockCounts = { whisper = 2, total = 2 } },
		["dup name-"] = { name = "Dup Name", whenBlocked = "31 Dec 2026 10:00:00", blockCounts = { world = 1, total = 1 } },
	},
}
PSS_GuildsDB = {
	guildData = {
		["bad guild"] = { name = "Bad Guild", enabled = true, members = {
			["mem ber-news"] = { name = "Mem Ber-News", whenBlocked = "01 Jan 2027 10:00:00", note = "m", blockCounts = { world = 4, total = 4 } },
			["twin one-news"] = { name = "Twin One-News", whenBlocked = "01 Jan 2027 10:00:00", blockCounts = { world = 1, total = 1 } },
			["twin one-"] = { name = "Twin One", whenBlocked = "31 Dec 2026 10:00:00", blockCounts = { world = 2, total = 2 } },
		} },
	},
}
