-- The shipped managed lists (3.9.0.165: one guild, OLYMPUS, with no members)
-- and upgrade step 12, as a run.lua script on
-- tools/harness/fixtures/managed_retire_sv.lua (a 3.9.0.163 save):
--   * step 12 loads the lists once, removes DARK OLYMPUS (no longer shipped)
--     with its data, clears OLYMPUS's marks and its plain stored member but
--     keeps its rule and the members with a note or an exception, without the
--     fields the list gives (guild, whenBlocked, _managed; 3.9.1.178), and
--     leaves a guild of an unknown group and the player's own guild alone
--   * the group descriptor in the core has no guild list; the loaded one has
--     OLYMPUS only, with 0 members
--   * with the rule on, a guild invite naming OLYMPUS is declined and stores
--     no member; a whisper from a stranger is not blocked
local fail = false
local function check(ok, msg) if not ok then print("FAIL communities shipped: " .. msg) fail = true end end
local db = PourSocialScoreDB
local gd = db.guildData

check(tonumber(db.upgrade and db.upgrade.step) == M.PSS_UPGRADE_STEPS, "upgrade not at the last step: " .. tostring(db.upgrade and db.upgrade.step))
check((M.PSS_UPGRADE_STEPS or 0) >= 12, "expected step 12 among the upgrade steps, got " .. tostring(M.PSS_UPGRADE_STEPS))
check(C_AddOns.IsAddOnLoaded("PourSocialScore_Communities"), "step 12 did not load the lists")
check(gd["dark olympus"] == nil, "DARK OLYMPUS was not removed")
check(gd["olympus"] and gd["olympus"].managed == "olympus", "OLYMPUS rule lost")
local om = gd["olympus"] and gd["olympus"].members or {}
check(om["alpha-realm"] == nil, "OLYMPUS still has its plain stored member")
local beta, theta = om["beta-realm"], om["theta-realm"]
check(beta and beta.note == "mine", "the member's note was lost")
check(theta and type(theta.opts) == "table" and theta.opts.trades == true, "the member's exception was lost")
for _, r in ipairs({ beta or {}, theta or {} }) do
	check(r.guild == nil and r.whenBlocked == nil and r._managed == nil, "a kept member keeps fields the list gives: " .. tostring(r.name))
end
check(beta and M.PSS_MemberGuildName(beta, gd["olympus"]) == "OLYMPUS", "the kept member's guild")
check(gd["olympus"] and gd["olympus"].managedGone == nil, "OLYMPUS still has marks")
check(gd["olympus"] and gd["olympus"].enabled == true, "OLYMPUS rule setting changed")
check(gd["later guild"] and gd["later guild"].members["eps-realm"] ~= nil, "a guild of an unknown group was changed")
check(gd["my guild"] and gd["my guild"].members["zeta-realm"] ~= nil, "the player's own guild rule was changed")
local managed = 0
for _, g in pairs(gd) do if type(g) == "table" and g.managed == "olympus" then managed = managed + 1 end end
check(managed == 1, managed .. " olympus rules, expected 1")
-- running the step's work twice changes nothing
local r, m, k = M.PSS_RetireManagedGuilds()
check(r == 0 and m == 0 and k == 0, ("second run removed %s rule(s), %s member(s), changed %s"):format(tostring(r), tostring(m), tostring(k)))

local data = PourSocialScore_NS.MANAGED_DATA.olympus
check(#data.guilds == 1 and data.guilds[1].name == "OLYMPUS" and data.guilds[1].members == "", "shipped list is not OLYMPUS with no members")
local grp = PourSocialScore_NS.MANAGED.groups[1]
check(#grp.guilds == 1 and grp.guilds[1].n == 0, "guild list on the descriptor not OLYMPUS, 0")
check(M.PSS_GuildMemberCount(gd["olympus"], "olympus") == 2, "OLYMPUS count not its 2 kept members")
check(M.PSS_IsStaticManagedGuild("olympus") == true, "OLYMPUS can be removed")

M.PSS_SetManagedGroupActive("olympus", true)
local declined = 0
local real1, real2 = _G.DeclineGuild, C_GuildInfo and C_GuildInfo.DeclineGuild
_G.DeclineGuild = function() declined = declined + 1 end
if C_GuildInfo then C_GuildInfo.DeclineGuild = function() declined = declined + 1 end end
H.Fire("GUILD_INVITE_REQUEST", "Recruiter-Realm", "OLYMPUS")
_G.DeclineGuild = real1
if C_GuildInfo then C_GuildInfo.DeclineGuild = real2 end
check(declined == 1, "invite naming OLYMPUS declined " .. declined .. " time(s)")
check(gd["olympus"].members["recruiter-realm"] == nil, "the inviter was stored under OLYMPUS")
check(M.PSS_CoreFilter(nil, "CHAT_MSG_WHISPER", "hi", "Stranger-Realm", "", "", "", "", 0, 0, "", 0, 91001, nil) ~= true, "a stranger was blocked")

if not fail then print("PASS communities shipped") end
