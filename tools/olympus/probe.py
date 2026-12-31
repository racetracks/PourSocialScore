#!/usr/bin/env python3
# Olympus sync build O1: which Blizzard API namespaces serve the Forever
# realms, and can a guild roster be read there. Read only; prints a table and
# writes probe.json. Needs BLIZZARD_CLIENT_ID and BLIZZARD_CLIENT_SECRET.
# Plan: scratch temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/README.md#5-build-plan
import base64, json, os, sys, time, urllib.error, urllib.parse, urllib.request

API = "https://us.api.blizzard.com"
SUFFIXES = ["classic1x", "classic", "classicann", "camelot", "forever", "classicforever", "cam", "camwow", "classic3x", "classic1xcam"]
# Forever realms have internal names only (saves: camwowau1realm1pve, camwowau1realm2pvp)
SLUGS = ["camwow%s%drealm%d%s" % (r, n, k, t) for r in ("us", "au", "na") for n in (1, 2) for k in (1, 2, 3, 4) for t in ("pvp", "pve")]
GUILDS = [g.strip() for g in os.environ.get("PROBE_GUILDS", "OLYMPUS,OLYMPUS CLASSIC,DARK OLYMPUS").split(",") if g.strip()]

def token():
	cid, sec = os.environ["BLIZZARD_CLIENT_ID"], os.environ["BLIZZARD_CLIENT_SECRET"]
	req = urllib.request.Request("https://oauth.battle.net/token", data=b"grant_type=client_credentials")
	req.add_header("Authorization", "Basic " + base64.b64encode((cid + ":" + sec).encode()).decode())
	with urllib.request.urlopen(req, timeout=30) as r:
		return json.load(r)["access_token"]

def get(tok, path, **q):
	url = API + path + "?" + urllib.parse.urlencode(q)
	req = urllib.request.Request(url, headers={"Authorization": "Bearer " + tok})
	time.sleep(0.05)
	try:
		with urllib.request.urlopen(req, timeout=30) as r:
			return r.status, json.load(r)
	except urllib.error.HTTPError as e:
		return e.code, None

def txt(v):
	return v.get("en_US") if isinstance(v, dict) else v

def realms(tok, ns):
	out, page = [], 1
	while True:
		st, d = get(tok, "/data/wow/search/connected-realm", namespace=ns, orderby="id", _page=page, _pageSize=1000)
		if st != 200 or not d:
			return st, out
		for res in d.get("results", []):
			for rl in res["data"].get("realms", []):
				out.append({"name": txt(rl.get("name")), "slug": rl.get("slug"), "type": (rl.get("type") or {}).get("type"),
					"category": txt(rl.get("category")), "tz": rl.get("timezone"), "cr": res["data"].get("id")})
		if page >= d.get("pageCount", 1):
			return 200, out
		page += 1

def indexes(tok):
	# the forever namespace answers 200 with an empty realm search: read its indexes
	for reg in ("us", "eu", "kr", "tw"):
		for path in ("/data/wow/realm/index", "/data/wow/connected-realm/index", "/data/wow/region/index"):
			st, d = get(tok, path, namespace="dynamic-forever-%s" % reg, locale="en_US")
			n = d and (d.get("realms") or d.get("connected_realms") or d.get("regions")) or []
			print("INDEX forever-%s %s: %s, %d" % (reg, path, st, len(n)))
			for r in n[:40]:
				print("  %s" % json.dumps({k: r.get(k) for k in ("name", "slug", "id", "href") if k in r}))

def known(tok):
	# Forever has no realm names: try realmless and region-style paths on known
	# characters and guilds (armory: /forever/us/armory/character/<name>)
	chars = ["pop-reck", "woke-news"]
	guilds = ["not-optimal", "chicken-crimpy-crew", "olympus"]
	realms = ["us", "forever", "forever-us", "na", "1", "16", "6801", "camwowus1realm1pve", "camwowus1realm2pvp", "camwowus1realm1pvp", "camwowus1realm2pve"]
	paths = []
	for c in chars:
		paths.append("/profile/wow/character/%s" % c)
		paths += ["/profile/wow/character/%s/%s" % (r, c) for r in realms]
	for g in guilds:
		paths += ["/data/wow/guild/%s" % g, "/data/wow/guild/%s/roster" % g]
		paths += ["/data/wow/guild/%s/%s" % (r, g) for r in realms] + ["/data/wow/guild/%s/%s/roster" % (r, g) for r in realms]
	for path in paths:
		for ns in ("profile-forever-us",):
			st, d = get(tok, path, namespace=ns, locale="en_US")
			if st != 404:
				keys = sorted(d.keys())[:12] if d else []
				print("KNOWN %s %s: %s %s" % (ns, path, st, keys))
				if d and "realm" in d:
					print("  realm %s" % json.dumps(d["realm"])[:300])
				if d and "members" in d:
					print("  members %d" % len(d["members"]))
	print("KNOWN done, %d paths" % len(paths))

SEED = ['AMERICAN OLYMPUS', 'CHUDS OF OLYMPUS', 'DARK OLYMPUS', 'HOELYMPUS', 'HOLYPMUS', 'Islamic State of Olympus', 'OLYMPUS', 'OLYMPUS AETERNUM', 'OLYMPUS ALTS', 'Olympus Australia', 'OLYMPUS BADDIES', 'OLYMPUS BALKAN', 'OLYMPUS BETZ', 'OLYMPUS CANADA', 'OLYMPUS CDXX', 'OLYMPUS CLASSIC', 'OLYMPUS CRUSADE', 'OLYMPUS CRUSADERS', 'OLYMPUS CXVII', 'OLYMPUS D', 'OLYMPUS DCLXVI', 'OLYMPUS DEATH SQUAD', 'OLYMPUS DEEZ', 'Olympus Defense Force', 'OLYMPUS DrinksNOCA', 'OLYMPUS DRUNKS', 'OLYMPUS ENG', 'Olympus Engineers', 'OLYMPUS EUROPA', 'OLYMPUS EXEMPLAR', 'OLYMPUS FAMILY', 'OLYMPUS FEMBOY', 'Olympus Firing Squad', 'OLYMPUS FIRINGSQUAD VIlI', 'OLYMPUS FRANCE', 'OLYMPUS GAY', 'OLYMPUS GIGACHADS', 'OLYMPUS GLADIATORS', 'OLYMPUS GOD', 'OLYMPUS GREECE', 'Olympus GWOT Vets', 'Olympus Has Fallen', 'OLYMPUS HEAVEN', 'OLYMPUS HR', 'OLYMPUS HUSSIES', 'OLYMPUS I', 'OLYMPUS ICE', 'OLYMPUS II', 'OLYMPUS INSANE ASYLUM', 'OLYMPUS IRS', 'OLYMPUS ISLAND', 'OLYMPUS IV', 'OLYMPUS IX', 'OLYMPUS IX and IlI IVs', 'OLYMPUS KARENS', 'Olympus Kitchen', 'OLYMPUS L', 'OLYMPUS LEARING CENTER I', 'OLYMPUS LGBTQPLUS', 'OLYMPUS LII', 'OLYMPUS lIl', 'OLYMPUS LIV', 'OLYMPUS LX', 'OLYMPUS LXIX', 'OLYMPUS LXIX CDXX', 'OLYMPUS LXVII', 'OLYMPUS LXX', 'OLYMPUS MAXIMUS', 'OLYMPUS MEGACHUDS', 'OLYMPUS MERCHANTS', 'OLYMPUS METALLURGY', 'OLYMPUS MOGGERS', 'OLYMPUS MOMS', 'Olympus Pipehitters', 'OLYMPUS PLATINUM', 'OLYMPUS PRIME', 'Olympus PVP', 'OLYMPUS REDEEMED', 'OLYMPUS REFUGEES', 'Olympus Reloaded', 'Olympus Royal Guard', 'OLYMPUS SECURITY', 'OLYMPUS SHARIA ENFORCERS', 'Olympus Space Force', 'OLYMPUS SULTANATE', 'OLYMPUS Summit and Stone', 'OLYMPUS USA', 'OLYMPUS USA II', 'OLYMPUS UWU', 'OLYMPUS VETERANS', 'OLYMPUS VI', 'OLYMPUS VII', 'OLYMPUS VllI', 'OLYMPUS VTUBER', 'OLYMPUS VVIP', 'OLYMPUS WAIFUS', 'OLYMPUS WARLORDS', 'OLYMPUS WOW', 'OLYMPUS X', 'OLYMPUS XCV', 'OLYMPUS XI REBORN', 'OLYMPUS XII', 'OLYMPUS XIlI', 'OLYMPUS XIV', 'OLYMPUS XL', 'OLYMPUS XLI', 'Olympus XLIV', 'OLYMPUS XV', 'OLYMPUS XXI', 'OLYMPUS XXII', 'OLYMPUS XXIV', 'OLYMPUS XXL', 'OLYMPUS XXV', 'OLYMPUS XXVI', 'OLYMPUS XXVII', 'OYLMPUS', 'Special Olmpus', 'Special Olmpus II', 'SPECIAL OLYMPUS']

def slug(name):
	return "".join(ch for ch in name.lower().replace(" ", "-") if ch.isalnum() or ch == "-")

def search(tok):
	ns = "profile-forever-us"
	for path, q in (("/data/wow/search/guild", {"name.en_US": "olympus"}), ("/data/wow/search/guild", {"name_search": "olympus"}),
			("/data/wow/search/guild", {"name.en_US": "*olympus*"}), ("/data/wow/search/character", {"name.en_US": "pop-reck"})):
		st, d = get(tok, path, namespace=ns, **q)
		print("SEARCH %s %s: %s %s" % (path, q, st, (d or {}).get("pageCount")))
	st, d = get(tok, "/data/wow/guild/chicken-crimpy-crew", namespace=ns, locale="en_US")
	if d:
		print("GUILD fields ruleset=%s faction=%s name_search=%s" % (json.dumps(d.get("ruleset")), json.dumps(d.get("faction")), json.dumps(d.get("name_search"))))
	st, d = get(tok, "/data/wow/guild/chicken-crimpy-crew/roster", namespace=ns, locale="en_US")
	if d and d.get("members"):
		print("MEMBER sample keys %s" % json.dumps(d["members"][0])[:400])
	found = 0
	for name in SEED:
		st, d = get(tok, "/data/wow/guild/%s/roster" % urllib.parse.quote(slug(name)), namespace=ns, locale="en_US")
		if st == 200 and d:
			found += 1
			g = d.get("guild") or {}
			print("SEED %s: %s, %d members" % (name, ((g.get("faction") or {}).get("type")), len(d.get("members", []))))
	print("SEED found %d of %d" % (found, len(SEED)))

def main():
	tok = token()
	search(tok)
	if os.environ.get("PROBE_KNOWN") == "1":
		known(tok)
	indexes(tok)
	if os.environ.get("PROBE_FULL") != "1":
		return 0
	report = {"namespaces": {}, "rosters": []}
	for suf in SUFFIXES:
		st, rl = realms(tok, "dynamic-%s-us" % suf)
		report["namespaces"][suf] = {"status": st, "realms": rl}
		print("namespace dynamic-%s-us: %s, %d realms" % (suf, st, len(rl)))
		for r in sorted(rl, key=lambda x: (x["category"] or "", x["name"] or "")):
			print("  %-28s %-26s %-7s %s" % (r["name"], r["slug"], r["type"], r["category"]))
		for r in rl:
			for g in GUILDS:
				gs = g.lower().replace(" ", "-")
				st2, d = get(tok, "/data/wow/guild/%s/%s/roster" % (r["slug"], urllib.parse.quote(gs)), namespace="profile-%s-us" % suf, locale="en_US")
				if st2 == 200 and d:
					fac = ((d.get("guild") or {}).get("faction") or {}).get("type")
					n = len(d.get("members", []))
					report["rosters"].append({"ns": suf, "realm": r["slug"], "guild": g, "faction": fac, "members": n})
					print("  ROSTER %s %s/%s: %s, %d members" % (suf, r["slug"], gs, fac, n))
	report["slugs"] = []
	for suf in SUFFIXES:
		for slug in SLUGS:
			for reg in ("us",):
				st, d = get(tok, "/data/wow/realm/%s" % slug, namespace="dynamic-%s-%s" % (suf, reg), locale="en_US")
				if st == 200 and d:
					report["slugs"].append({"ns": suf, "slug": slug, "name": d.get("name"), "type": (d.get("type") or {}).get("type")})
					print("  REALM %s %s: %s %s" % (suf, slug, d.get("name"), (d.get("type") or {}).get("type")))
				st2, d2 = get(tok, "/data/wow/guild/%s/olympus/roster" % slug, namespace="profile-%s-%s" % (suf, reg), locale="en_US")
				if st2 == 200 and d2:
					print("  ROSTER %s %s/olympus: %d members" % (suf, slug, len(d2.get("members", []))))
	print("forever slugs found: %d" % len(report["slugs"]))
	hits = len(report["rosters"])
	print("rosters found: %d" % hits)
	with open("probe.json", "w") as f:
		json.dump(report, f, indent=1)
	return 0

if __name__ == "__main__":
	sys.exit(main())
