"""Transient, unprivileged fault fixtures for INC-003 and INC-004."""
import errno
import os
from pathlib import Path
import socket
import subprocess
import sys
import tempfile


def inspect(*args):
    subprocess.run(args, check=True)


if sys.argv[1:] == ["INC-003"]:
    with socket.socket() as owner:
        owner.bind(("127.0.0.1", 0))
        owner.listen()
        address = owner.getsockname()
        inspect("ss", "-ltnp", f"sport = :{address[1]}")
        try:
            with socket.socket() as contender:
                contender.bind(address)
        except OSError as error:
            if error.errno != errno.EADDRINUSE:
                raise
            print(error)
        else:
            raise RuntimeError("Expected address conflict")
    with socket.socket() as replacement:
        replacement.bind(address)
        replacement.listen()
        inspect("ss", "-ltnp", f"sport = :{address[1]}")
        print("Replacement listener started")
elif sys.argv[1:] == ["INC-004"] and os.getuid() != 0:
    with tempfile.TemporaryDirectory(dir="/tmp") as work:
        sample = Path(work) / "sample"
        sample.write_text("readable")
        inspect("id")
        inspect("chmod", "000", sample)
        inspect("stat", "-c", "%U:%G %a", sample)
        try:
            sample.read_text()
        except PermissionError as error:
            print(error)
        else:
            raise RuntimeError("Expected denied read")
        inspect("chown", f"{os.getuid()}:{os.getgid()}", sample)
        inspect("chmod", "600", sample)
        inspect("stat", "-c", "%U:%G %a", sample)
        if sample.read_text() != "readable":
            raise RuntimeError("Recovery failed")
        print("Read restored")
else:
    sys.exit("Use INC-003 or INC-004 as an ordinary user")
