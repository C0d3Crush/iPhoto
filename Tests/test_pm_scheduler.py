#!/usr/bin/env python3
"""PM-Scheduler: Fehler beim Direktiven-Kommentar (ohne Netz, gh und anthropic gestubbt)."""

import os
import subprocess
import sys
import types

sys.dont_write_bytecode = True
os.environ["ANTHROPIC_API_KEY"] = "test"
sys.modules["anthropic"] = types.SimpleNamespace(Anthropic=lambda **_: None)
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", ".github", "scripts"))

import pm_scheduler as pm  # noqa: E402

calls = []


def fake_gh(*args):
    calls.append(args)
    if args[:3] == ("issue", "comment", "1"):
        raise subprocess.CalledProcessError(1, "gh")
    return ""


pm.gh = fake_gh
pm.load_actors = lambda: []
pm.save_actors = lambda actors: None
pm.get_unrouted_issues = lambda: [{"number": 1, "title": "a"}, {"number": 2, "title": "b"}]
pm.route_issue = lambda issue, actors: {
    "actor_id": "x", "actor_name": "X", "actor_description": "d",
    "is_new": False, "directive": "tu es",
}
pm.main()

removed = [c[2] for c in calls if "--remove-label" in c]
commented = [c[2] for c in calls if c[:2] == ("issue", "comment")]
assert removed == ["1"], removed
assert commented == ["1", "2"], commented
