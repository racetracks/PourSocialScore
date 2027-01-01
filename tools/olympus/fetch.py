#!/usr/bin/env python3
# Olympus sync (build O3): reads the roster of every Olympus guild on Forever
# US from the Blizzard API and writes tools/olympus/snapshot.json, the input of
# tools/PSS_BuildManaged.lua --json. Python 3 standard library only.
#
#   python3 tools/olympus/fetch.py [--seeds F] [--out F] [--record DIR | --replay DIR]
#
# Live (default): needs BLIZZARD_CLIENT_ID and BLIZZARD_CLIENT_SECRET (client
# credentials login). --record DIR also writes each reply, trimmed to the
# fields used, to DIR. --replay DIR reads the replies from DIR instead of the
# network (a missing file is a 404): the offline tests use it.
#
# Forever has no realms: a guild is the region plus its slug. No guild search
# exists, so every seed name is tried as a slug (a miss is a cheap 404). The
# sub-rule is the guild's ruleset (seeds.json rulesets: PvP id 1 and Roleplay
# PvP id 15 -> PVP, Normal id 2 -> PVE; any other id is skipped) plus its
# faction, region NA. A member is stored in the in-game form "First Last" (the
# character name plus the surname from its key slug, "demon-speeding"), with
# no realm: the game hides realm names, and Forever names are unique per
# region, so the group is matched by name alone.
# Exit 0 written, 1 usage or input error, 2 API failure (nothing written).
# Plan: scratch temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/README.md#44-the-action
import base64, json, os, sys, time, urllib.error, urllib.parse, urllib.request

API = "https://us.api.blizzard.com"
TOKEN_URL = "https://oauth.battle.net/token"
GAP = 0.02		# seconds between calls: 50 a second, under the 100 a second limit
HOUR_CAP = 30000	# calls an hour, under the 36,000 limit
TRIES = 5
FACTIONS = {"ALLIANCE": "Alliance", "HORDE": "Horde"}


class ApiError(Exception):
	pass


def slug(name):
	return "".join(ch for ch in name.lower().replace(" ", "-") if ch.isalnum() or ch == "-")


def reply_file(path):
	return path.strip("/").replace("/", "_") + ".json"


class Live:
	def __init__(self, record=None):
		self.record = record
		self.calls, self.started, self.last = 0, time.time(), 0.0
		self.tok = self.token()

	def token(self):
		cid, sec = os.environ.get("BLIZZARD_CLIENT_ID"), os.environ.get("BLIZZARD_CLIENT_SECRET")
		if not cid or not sec:
			raise ApiError("BLIZZARD_CLIENT_ID and BLIZZARD_CLIENT_SECRET are not set")
		auth = base64.b64encode((cid + ":" + sec).encode()).decode()
		req = urllib.request.Request(TOKEN_URL, data=b"grant_type=client_credentials", headers={"Authorization": "Basic " + auth})
		status, body = self.send(req)
		if status != 200 or not body or "access_token" not in body:
			raise ApiError("token: HTTP %s" % status)
		return body["access_token"]

	def pace(self):
		self.calls += 1
		if self.calls % HOUR_CAP == 0:
			wait = 3600 - (time.time() - self.started)
			if wait > 0:
				time.sleep(wait)
			self.started = time.time()
		gap = GAP - (time.time() - self.last)
		if gap > 0:
			time.sleep(gap)
		self.last = time.time()

	def send(self, req):
		# 200 and 404 are answers; 429, 5xx and network errors are retried
		for n in range(TRIES):
			self.pace()
			try:
				with urllib.request.urlopen(req, timeout=30) as r:
					return r.status, json.load(r)
			except urllib.error.HTTPError as e:
				if e.code in (403, 404):
					return e.code, None
				if e.code != 429 and e.code < 500:
					raise ApiError("%s: HTTP %s" % (req.full_url.split("?")[0], e.code))
				wait = e.headers.get("Retry-After") if e.headers else None
				wait = float(wait) if wait and wait.replace(".", "", 1).isdigit() else 2 ** n
			except (urllib.error.URLError, TimeoutError, ConnectionError, ValueError):
				wait = 2 ** n
			if n + 1 < TRIES:
				time.sleep(min(wait, 60))
		raise ApiError("%s: no answer after %d tries" % (req.full_url.split("?")[0], TRIES))

	def get(self, path, namespace):
		q = urllib.parse.urlencode({"namespace": namespace, "locale": "en_US"})
		req = urllib.request.Request(API + path + "?" + q, headers={"Authorization": "Bearer " + self.tok})
		status, body = self.send(req)
		if status == 200 and body is not None:
			body = trim(path, body)
			if self.record:
				with open(os.path.join(self.record, reply_file(path)), "w") as f:
					json.dump(body, f, indent=1, sort_keys=True, ensure_ascii=True)
					f.write("\n")
			return body
		return None


class Replay:
	def __init__(self, folder):
		self.folder = folder

	def get(self, path, namespace):
		p = os.path.join(self.folder, reply_file(path))
		if not os.path.exists(p):
			return None
		with open(p) as f:
			return json.load(f)


def trim(path, body):
	# keep only the fields the sync reads: small recordings, no player data beyond them
	if path.endswith("/roster"):
		out = []
		for m in body.get("members") or []:
			c = m.get("character") or {}
			out.append({"character": {"name": c.get("name"), "key": {"href": (c.get("key") or {}).get("href")}}})
		return {"members": out}
	rs = body.get("ruleset") or {}
	return {"name": body.get("name"), "faction": {"type": (body.get("faction") or {}).get("type")},
		"ruleset": {"id": rs.get("id"), "name": rs.get("name")}, "member_count": body.get("member_count")}


def in_game_name(member):
	# "Demon" with key .../character/demon-speeding -> "Demon Speeding"
	c = member.get("character") or {}
	name = (c.get("name") or "").strip()
	href = (c.get("key") or {}).get("href") or ""
	key = urllib.parse.unquote(href.split("?")[0].rstrip("/").rsplit("/", 1)[-1])
	if not name or not key:
		return None
	rest = key.split("-", 1)[1] if "-" in key else ""
	if not rest:
		return name
	surname = " ".join(p[:1].upper() + p[1:] for p in rest.split("-") if p)
	return name + " " + surname if surname else name


def ruleset_of(g, seeds):
	# seeds.json rulesets: id -> sub-rule class (PVP, PVE)
	rid = (g.get("ruleset") or {}).get("id")
	return rid, (seeds.get("rulesets") or {}).get(str(rid))


def wanted(name, seeds):
	n = name.lower()
	return any(t.lower() in n for t in seeds.get("match", [])) or any(a.lower() in n for a in seeds.get("aliases", []))


def fetch(src, seeds):
	ns = seeds["namespace"]
	guilds, seen, notes = [], set(), []
	for seed in seeds["names"]:
		gs = slug(seed)
		if not gs or gs in seen:
			continue
		seen.add(gs)
		path = "/data/wow/guild/%s" % urllib.parse.quote(gs)
		g = src.get(path, ns)
		if not g:
			continue
		name = (g.get("name") or seed).strip()
		if not wanted(name, seeds):
			notes.append("skipped %s: name %r does not match" % (gs, name))
			continue
		rid, rs = ruleset_of(g, seeds)
		fac = FACTIONS.get((g.get("faction") or {}).get("type"))
		if not rs or not fac:
			notes.append("skipped %s: ruleset %s (%s) or faction %s not in seeds.json" % (gs, rid, (g.get("ruleset") or {}).get("name"), (g.get("faction") or {}).get("type")))
			continue
		roster = src.get(path + "/roster", ns)
		if roster is None:
			raise ApiError("%s: guild found but roster missing" % gs)
		members = sorted({n for n in (in_game_name(m) for m in roster.get("members") or []) if n}, key=str.lower)
		guilds.append({"name": name, "slug": gs, "ruleset": rid, "faction": fac.upper(), "sub": "NA-%s-%s" % (rs["sub"], fac),
			"member_count": g.get("member_count"), "members": members})
	guilds.sort(key=lambda x: x["slug"])
	subs = {}
	for g in guilds:
		subs[g["sub"]] = subs.get(g["sub"], 0) + len(g["members"])
	snap = {"v": 1, "region": seeds["region"], "namespace": ns,
		"total": sum(subs.values()), "subs": dict(sorted(subs.items())), "guilds": guilds}
	return snap, notes


def main(argv):
	opts = {"--seeds": "tools/olympus/seeds.json", "--out": "tools/olympus/snapshot.json", "--record": None, "--replay": None}
	i = 0
	while i < len(argv):
		if argv[i] not in opts or i + 1 >= len(argv):
			print(__doc__ or "usage: fetch.py [--seeds F] [--out F] [--record DIR | --replay DIR]", file=sys.stderr)
			return 1
		opts[argv[i]] = argv[i + 1]
		i += 2
	with open(opts["--seeds"]) as f:
		seeds = json.load(f)
	try:
		if opts["--replay"]:
			src = Replay(opts["--replay"])
		else:
			if opts["--record"]:
				os.makedirs(opts["--record"], exist_ok=True)
			src = Live(opts["--record"])
		snap, notes = fetch(src, seeds)
	except ApiError as e:
		print("FAIL fetch: %s (nothing written)" % e, file=sys.stderr)
		return 2
	for n in notes:
		print("NOTE " + n, file=sys.stderr)
	with open(opts["--out"], "w") as f:
		json.dump(snap, f, indent="\t", ensure_ascii=True)
		f.write("\n")
	print("fetch: %d guilds, %d members %s" % (len(snap["guilds"]), snap["total"], json.dumps(snap["subs"])))
	return 0


if __name__ == "__main__":
	sys.exit(main(sys.argv[1:]))
