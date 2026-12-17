"""Check proposal policy against synthetic GitHub responses, without a token."""

import runpy
from datetime import datetime, timezone
from unittest.mock import patch

plugins = runpy.run_path("scripts/neovim-plugins.py")
candidate = plugins["candidate"]
cutoff = datetime(2026, 1, 1, tzinfo=timezone.utc)
repo = "owner/plugin"
old, new = "a" * 40, "b" * 40


def check(**overrides):
    info = {"full_name": repo, "archived": False, "pushed_at": "2025-12-31T00:00:00Z"}
    replies = {
        f"{repo}/branches/main": {"commit": {"sha": overrides.pop("sha", new)}},
        f"{repo}/compare/{old}...{new}": {
            "status": overrides.pop("status", "ahead"),
            "merge_base_commit": {"sha": overrides.pop("base", old)},
        },
        repo: {**info, **overrides},
    }
    with patch.dict(candidate.__globals__, api=replies.__getitem__):
        return candidate(repo, {"branch": "main", "commit": old}, cutoff)


assert check() == new
assert check(sha=old) is None
assert check(sha=new + "\nEND") is None
assert check(archived=True) is None
assert check(full_name="other/plugin") is None
assert check(pushed_at="2026-01-02T00:00:00Z") is None
assert check(status="diverged") is None
assert check(base="c" * 40) is None
