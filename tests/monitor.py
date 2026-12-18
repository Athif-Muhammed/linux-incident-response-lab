"""Offline unit tests. Docker and curl are test doubles, never live evidence."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


def test(work):
    for name in ("scripts", "backend"):
        shutil.copytree(name, work / name)
    shutil.copy(".env.example", work)
    env = dict(PATH=f"{work}:/usr/bin:/bin", HOME=str(work), MEM_MIN="0",
               DISK_WARN="100", SLOW_MS="5000", FAIL_LIMIT="2")
    for name, body in {
        "docker": """
case $1 in
  context) echo unix:///test ;;
  info) exit "${OFFLINE:-0}" ;;
  ps) [[ $* != *service=* ]] || echo "${!#}" ;;
  inspect)
    if [[ $* == *backend* && ! -f started ]]; then echo "${BACKEND:-running} healthy"
    else echo "running none"; fi ;;
  compose)
    if [[ $* == *" start "* ]]; then
      [[ ${!#} == backend ]] || exit 42
      echo backend >> attempts
      [[ ${FAIL_START:-0} == 0 ]] || exit 1
      touch started
    fi ;;
esac
exit 0
""",
        "curl": """
while [[ $1 != -o ]]; do shift; done
cp backend/index.html "$2"
if [[ $2 == .lab/check ]]; then echo 200; exit; fi
if [[ -f started ]]; then echo "200 0.01"; else echo "${HTTP:-200} 0.01"; fi
exit "${CURL_RC:-0}"
"""
    }.items():
        path = work / name
        path.write_text("#!/bin/bash\n" + body)
        path.chmod(0o700)

    def run(code, script="health-check", argument="--json", **settings):
        result = subprocess.run(["bash", f"scripts/{script}.sh", argument],
                                cwd=work, env={**env, **settings}, timeout=12,
                                capture_output=True, text=True)
        assert result.returncode == code, (result, code)
        if script == "health-check" and code < 3:
            return json.loads(result.stdout)

    assert run(0)["level"] == "healthy"
    assert run(1, DISK_WARN="0")["level"] == "warning"
    assert run(2, CURL_RC="28", HTTP="000")["curl"] == 28
    assert run(0)["event"] == "recovered"
    assert not run(2, OFFLINE="1")["docker"]
    run(3, LAB_PORT="0")
    run(3, "cleanup", "invalid")
    run(3, "recover", "--auto")
    run(0)
    env.update(BACKEND="exited", HTTP="502")
    assert run(2)["event"] == "failure"
    assert run(2)["event"] == "repeated"
    run(2, "recover", "--dry-run")
    assert not (work / "attempts").exists()
    env.update(AUTO_RECOVER="1")
    run(2, "recover", "--auto", FAIL_START="1")
    run(2, "recover", "--auto")
    attempts = work / "attempts"
    assert attempts.read_text() == "backend\n"
    (work / ".lab/budget").write_text("2 0\n")
    run(2, "recover", "--auto")
    assert attempts.read_text() == "backend\n"
    (work / ".lab/budget").write_text("1 0\n")
    run(0, "recover", "--auto")
    assert attempts.read_text() == "backend\nbackend\n"
    assert (work / ".lab/budget").read_text().strip() == "0 0"
    (work / ".lab/health.jsonl").write_bytes(b"x" * 262144)
    run(0)
    assert (work / ".lab/health.jsonl.1").stat().st_size == 262144
    (work / ".env").write_text("LAB_PORT=$(touch unsafe)\n")
    run(3)
    assert not (work / "unsafe").exists()
    print("PASS offline monitor, warning, timeout, outage, transitions, validation,"
          " cleanup guard, dry run, cooldown, retry cap and targeted recovery")


with tempfile.TemporaryDirectory() as folder:
    test(Path(folder))
