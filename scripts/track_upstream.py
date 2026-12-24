#!/usr/bin/env python3
"""Daily upstream tracker for harmonyos-ports.

Uses GitHub REST via urllib (honors proxy env if set; direct on GitHub Actions runners).
Updates .upstream-state.json, writes upstream-report.md, updates pinned issue #1 (or creates it).
"""
import json
import os
import re
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TOKEN = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN") or ""


def gh_api(path_or_url, method="GET", data=None):
    url = path_or_url if path_or_url.startswith("http") else "https://api.github.com/" + path_or_url.lstrip("/")
    body = json.dumps(data).encode() if data is not None else None
    for attempt in range(4):
        req = urllib.request.Request(url, method=method, data=body)
        req.add_header("Accept", "application/vnd.github+json")
        if TOKEN:
            req.add_header("Authorization", f"Bearer {TOKEN}")
        if body:
            req.add_header("Content-Type", "application/json")
        try:
            with urllib.request.urlopen(req, timeout=30) as r:
                txt = r.read().decode("utf-8", "replace")
                return json.loads(txt) if txt.strip() else {}
        except Exception:
            time.sleep(2 * (attempt + 1))
    return None


def stable_latest(releases):
    for r in releases or []:
        if not r.get("prerelease") and not r.get("draft"):
            return r["tag_name"], r.get("published_at")
    return None, None


def main():
    manifest = json.loads((ROOT / "upstream-manifest.json").read_text())
    old_state = {}
    sp = ROOT / ".upstream-state.json"
    if sp.exists():
        try:
            old_state = json.loads(sp.read_text())
        except Exception:
            old_state = {}

    new_state = {}
    lines = ["# HarmonyOS ports 上游跟踪报告", "", f"- 更新时间（UTC）：`{time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())}`", "", "| 应用 | 目标仓 | 上游仓 | 最新稳定版本 | 基线版本 | 状态 |", "|---|---|---|---|---|---|"]
    changes = []

    for p in manifest["ports"]:
        pid = p["id"]
        repo = p["upstream_repo"]
        info = ""
        if p["track"] in ("latest_release", "latest_stable_release"):
            tag, pub = stable_latest(gh_api(f"repos/{repo}/releases?per_page=20"))
            info = f"release `{tag}` ({(pub or '')[:10]})"
            new_state[pid] = {"tag": tag, "published_at": pub}
        elif p["track"] == "branch_head":
            br = p.get("branch", "android")
            c = gh_api(f"repos/{repo}/commits/{br}") or {}
            sha = c.get("sha", "")
            info = f"`{br}` @ `{sha[:12]}`"
            new_state[pid] = {"branch": br, "sha": sha}
        elif p["track"] == "ftp_tarball":
            req = urllib.request.Request(p["ftp_url"], headers={"User-Agent": "harmonyos-tracker"})
            try:
                with urllib.request.urlopen(req, timeout=30) as r:
                    html = r.read().decode("utf-8", "replace")
                vers = sorted(set(re.findall(r"octave-(\d+\.\d+\.\d+)\.tar\.gz", html)), key=lambda s: [int(x) for x in s.split(".")])
                v = vers[-1] if vers else "?"
                info = f"GNU FTP `{v}`"
                new_state[pid] = {"ftp_version": v}
            except Exception as e:
                info = f"FTP 查询失败: {e}"

        old = old_state.get(pid)
        if old is not None and old != new_state[pid]:
            changes.append(f"`{pid}`：{old} → {new_state[pid]}")
        elif old is None:
            changes.append(f"`{pid}`：首次记录 {new_state[pid]}")

        lines.append(f"| `{pid}` | `{p['target_repo']}` | `{repo}` | {info} | `{p.get('baseline','')}` | {p['status']} |")

    lines += ["", "## 本次变化", ""]
    lines += ([f"- {c}" for c in changes] if changes else ["- 无新增版本/tag 漂移（相比上次记录）"])
    report = "\n".join(lines) + "\n"

    sp.write_text(json.dumps(new_state, indent=2, ensure_ascii=False) + "\n")
    (ROOT / "upstream-report.md").write_text(report)

    if os.environ.get("GITHUB_REPOSITORY"):
        issues = gh_api(f"repos/{os.environ['GITHUB_REPOSITORY']}/issues?state=all&labels=upstream-tracking&per_page=10") or []
        existing = next((i for i in issues if i.get("title") == "HarmonyOS ports 上游跟踪"), None)
        body = report + "\n<!-- upstream-tracking -->\n"
        if existing:
            gh_api(f"repos/{os.environ['GITHUB_REPOSITORY']}/issues/{existing['number']}", "PATCH", {"body": body})
        else:
            gh_api(f"repos/{os.environ['GITHUB_REPOSITORY']}/issues", "POST", {"title": "HarmonyOS ports 上游跟踪", "labels": ["upstream-tracking"], "body": body})
    print(report[:1500])


if __name__ == "__main__":
    main()
