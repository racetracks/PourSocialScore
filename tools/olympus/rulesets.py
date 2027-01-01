#!/usr/bin/env python3
# Olympus sync O3 (branch only): list the Forever rulesets the API knows.
import json, sys
sys.path.insert(0, "tools/olympus")
import fetch
src = fetch.Live()
for ns in ("dynamic-forever-us", "static-forever-us"):
	st, d = src.send(__import__("urllib.request").request.Request(fetch.API + "/data/wow/ruleset/index?namespace=%s&locale=en_US" % ns, headers={"Authorization": "Bearer " + src.tok}))
	print("INDEX %s: %s %s" % (ns, st, json.dumps(d)[:2000] if d else ""))
	for i in range(1, 41):
		st, d = src.send(__import__("urllib.request").request.Request(fetch.API + "/data/wow/ruleset/%d?namespace=%s&locale=en_US" % (i, ns), headers={"Authorization": "Bearer " + src.tok}))
		if st == 200 and d:
			print("RULESET %s %d: %s" % (ns, i, json.dumps({k: d.get(k) for k in ("id", "name", "type", "pvp", "rp") if k in d})[:300]))
