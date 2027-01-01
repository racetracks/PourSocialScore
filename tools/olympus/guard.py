#!/usr/bin/env python3
# Olympus sync safety stop (build O3, plan decision 8): an API outage or a
# partial reply must never wipe the lists. Compares a new snapshot with the
# last one and stops when the total drops by more than 30% or a sub-rule that
# had members falls to 0. With no last snapshot, an empty new one stops.
#
#   python3 tools/olympus/guard.py <new snapshot> [<last snapshot>]
#
# The last snapshot defaults to tools/olympus/snapshot.json as committed at
# git HEAD. Exit 0 pass, 1 usage or input error, 3 stop (no PR).
# Plan: scratch temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/README.md#2-decisions-for-the-author
import json, subprocess, sys

MAX_DROP = 0.30
SUBS = ("NA-PVP-Alliance", "NA-PVE-Alliance", "NA-PVP-Horde", "NA-PVE-Horde")


def counts(snap):
	subs = {}
	for g in snap.get("guilds", []):
		subs[g.get("sub")] = subs.get(g.get("sub"), 0) + len(g.get("members", []))
	return sum(subs.values()), subs


def last_snapshot():
	try:
		out = subprocess.run(["git", "show", "HEAD:tools/olympus/snapshot.json"], capture_output=True, text=True, check=True).stdout
	except (OSError, subprocess.CalledProcessError):
		return None
	return json.loads(out)


def check(new, old):
	total, subs = counts(new)
	stops = []
	if old is None:
		if total == 0:
			stops.append("the new snapshot is empty")
		return total, subs, stops
	otot, osubs = counts(old)
	if otot > 0 and total < otot * (1 - MAX_DROP):
		stops.append("total %d is %.0f%% below the last %d (limit %d%%)" % (total, 100.0 * (otot - total) / otot, otot, MAX_DROP * 100))
	for s in SUBS:
		if osubs.get(s, 0) > 0 and subs.get(s, 0) == 0:
			stops.append("%s fell from %d to 0" % (s, osubs[s]))
	return total, subs, stops


def main(argv):
	if not 1 <= len(argv) <= 2:
		print("usage: guard.py <new snapshot> [<last snapshot>]", file=sys.stderr)
		return 1
	try:
		with open(argv[0]) as f:
			new = json.load(f)
		if len(argv) == 2:
			with open(argv[1]) as f:
				old = json.load(f)
		else:
			old = last_snapshot()
	except (OSError, ValueError) as e:
		print("FAIL guard: %s" % e, file=sys.stderr)
		return 1
	total, subs, stops = check(new, old)
	if stops:
		for s in stops:
			print("STOP guard: " + s)
		return 3
	print("PASS guard: %d members %s" % (total, json.dumps(dict(sorted(subs.items())))))
	return 0


if __name__ == "__main__":
	sys.exit(main(sys.argv[1:]))
