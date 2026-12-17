"""Install locked plugins for CI, or propose updates without running plugin code."""

import argparse
import json
import re
import subprocess
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone
from pathlib import Path

CONFIG = Path(".config/nvim")
LOCK = CONFIG / "lazy-lock.json"
# Review the bootstrap, package manager, parser builds and Deno integrations separately.
MANUAL = {"lazy.nvim", "mason.nvim", "nvim-treesitter", "denops.vim", "skkeleton"}


def repositories(lock):
    repos = {"lazy.nvim": "folke/lazy.nvim"}
    for path in (CONFIG / "lua/rc/plugins").glob("*.lua"):
        for repo in re.findall(r'"([\w.-]+/[\w.-]+)"', path.read_text()):
            name = repo.split("/")[1]
            if name in (".", "..") or repos.setdefault(name, repo) != repo:
                raise ValueError(f"Ambiguous plugin name: {name}")
    if repos.keys() != lock.keys():
        raise ValueError(f"Spec/lock mismatch: {repos.keys() ^ lock.keys()}")
    for entry in lock.values():
        if not re.fullmatch("[0-9a-f]{40}", entry["commit"]):
            raise ValueError("Expected a full commit SHA")
    return repos


def install(root, repo, commit):
    dest = root / repo.split("/")[1]
    dest.mkdir(parents=True)
    git = ["git", "-C", str(dest)]
    subprocess.run([*git, "init", "-q"], check=True)
    subprocess.run([*git, "fetch", "-q", "--no-tags", "--depth=1",
                    f"https://github.com/{repo}.git", commit], check=True)
    subprocess.run([*git, "checkout", "-q", "--detach", commit], check=True)
    if subprocess.check_output([*git, "rev-parse", "HEAD"], text=True).strip() != commit:
        raise ValueError(f"Wrong revision: {repo}")


def api(path):
    return json.loads(subprocess.check_output(["gh", "api", f"repos/{path}"]))


def candidate(repo, entry, cutoff):
    old = entry["commit"]
    new = api(f"{repo}/branches/{entry['branch']}")["commit"]["sha"]
    if new == old or not re.fullmatch("[0-9a-f]{40}", new):
        return
    info = api(repo)
    if info["archived"] or info["full_name"].lower() != repo.lower():
        return
    # Use GitHub's push timestamp. Commit dates are controlled by the author.
    if datetime.fromisoformat(info["pushed_at"].replace("Z", "+00:00")) > cutoff:
        return
    diff = api(f"{repo}/compare/{old}...{new}")
    if diff["status"] == "ahead" and diff["merge_base_commit"]["sha"] == old:
        return new


def propose(repos, lock):
    cutoff = datetime.now(timezone.utc) - timedelta(days=7)
    changes = []
    for name, entry in lock.items():
        if name in MANUAL:
            continue
        repo = repos[name]
        new = candidate(repo, entry, cutoff)
        if new:
            old = entry["commit"]
            changes.append(f"- [{repo}](https://github.com/{repo}/compare/{old}...{new})")
            entry["commit"] = new
        if len(changes) == 3:
            break
    if changes:
        LOCK.write_text("{\n" + ",\n".join(
            f'  "{k}": {{ "branch": "{v["branch"]}", "commit": "{v["commit"]}" }}'
            for k, v in lock.items()
        ) + "\n}\n")
        print("\n".join(changes))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--install", type=Path)
    mode.add_argument("--propose", action="store_true")
    args = parser.parse_args()
    locked = json.loads(LOCK.read_text())
    sources = repositories(locked)
    if args.install:
        with ThreadPoolExecutor(max_workers=4) as pool:
            jobs = [pool.submit(install, args.install, sources[k], v["commit"])
                    for k, v in locked.items()]
            for job in jobs:
                job.result()
    else:
        propose(sources, locked)
