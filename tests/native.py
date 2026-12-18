"""Unprivileged fallback. No host service manager or Docker calls."""
import contextlib
import datetime
import functools
import http.server
import os
from pathlib import Path
import shutil
import socket
import subprocess
import tempfile
import threading
import time

root = Path(__file__).resolve().parents[1]


def record(*values):
    print(datetime.datetime.now(datetime.timezone.utc).isoformat(), *values, flush=True)


def run(*args):
    return subprocess.run(args, capture_output=True, text=True, timeout=6)


class Handler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def serve(server):
    threading.Thread(target=server.serve_forever, daemon=True).start()


def request(port, expected):
    deadline = time.monotonic() + 8
    while True:
        result = run("curl", "--noproxy", "*", "-s", "-m", "3", "-w", "%{http_code}",
                     f"http://127.0.0.1:{port}/")
        if result.stdout.endswith(str(expected)) and result.returncode == 0:
            if expected == 200:
                assert result.stdout.strip() == "linux-ir-lab backend OK\n200"
            record("HTTP", expected, "marker verified" if expected == 200 else "upstream unavailable")
            return
        if time.monotonic() > deadline:
            raise RuntimeError(result.stdout)
        time.sleep(.1)


def test(work):
    assert os.geteuid() != 0
    record(run("nginx", "-v").stderr.strip(), "native loopback, Python backend")
    with socket.socket() as listener:
        listener.bind(("127.0.0.1", 0))
        listener.listen()
        port = listener.getsockname()[1]
        with socket.socket() as other:
            try:
                other.bind(listener.getsockname())
            except OSError as exc:
                assert exc.errno == 98
                record("INC-003", exc.strerror)
            else:
                raise AssertionError("duplicate bind succeeded")
        assert "python" in run("ss", "-ltnp", f"sport = :{port}").stdout
        assert run("curl", "--noproxy", "*", "-m", "0.3", f"http://127.0.0.1:{port}").returncode == 28
        record("ss identified listener, stalled response curl exit 28")
    sample = work / "sample"
    sample.write_text("private")
    sample.chmod(0)
    denied = run("cat", sample)
    assert denied.returncode and "Permission denied" in denied.stderr
    assert run("chown", f"{os.getuid()}:{os.getgid()}", sample).returncode == 0
    sample.chmod(0o600)
    assert sample.read_text() == "private"
    record("INC-004 Permission denied, owner/group checked, chown self and chmod 600 restored read")
    handler = functools.partial(Handler, directory=root / "backend")
    with contextlib.ExitStack() as stack:
        def start(address):
            server = stack.enter_context(http.server.HTTPServer(address, handler))
            serve(server)
            stack.callback(server.shutdown)
            return server

        server = start(("127.0.0.1", 0))
        address = server.server_address
        site = (root / "nginx/default.conf").read_text()
        site = site.replace("listen 8080", f"listen 127.0.0.1:{port}")
        site = site.replace("backend:80", f"127.0.0.1:{address[1]}")
        site = site.replace("/dev/stdout", "access.log").replace("/dev/stderr", "error.log")
        (work / "site").write_text(site)
        config = (root / "nginx/nginx.conf").read_text().replace("/tmp/", str(work) + "/")
        config = config.replace("/etc/nginx/conf.d/default.conf", str(work / "site"))
        conf = work / "nginx.conf"
        nginx = ["nginx", "-p", str(work), "-e", "stderr", "-c", str(conf)]
        conf.write_text(config + "invalid_lab_directive;\n")
        assert "unknown directive" in run(*nginx, "-t").stderr
        conf.write_text(config)
        assert run(*nginx, "-t").returncode == 0
        record("INC-002 unknown directive rejected, corrected nginx -t passed")
        proc = subprocess.Popen(nginx + ["-g", "daemon off; master_process off;"])
        try:
            request(port, 200)
            assert proc.poll() is None
            record("INC-003 released port reused by nginx")
            server.shutdown()
            server.server_close()
            start_time = time.monotonic()
            request(port, 502)
            record("INC-001 scripted detection seconds", round(time.monotonic()-start_time, 4))
            start_time = time.monotonic()
            start(address)
            request(port, 200)
            record("scripted backend recovery seconds", round(time.monotonic()-start_time, 4))
        finally:
            proc.terminate()
            proc.wait(timeout=5)
    for line in (work / "access.log").read_text().splitlines():
        record("access", line.split('"')[1], line.split('"')[2].strip())
    assert "Connection refused" in (work / "error.log").read_text()
    record("error log matched Connection refused")


with tempfile.TemporaryDirectory(dir="/tmp") as directory:
    test(Path(directory))
