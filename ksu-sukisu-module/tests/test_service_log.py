"""Exercise the watchdog's real log function in a temporary directory."""
from pathlib import Path
import shutil
import subprocess
import tempfile

source = (Path(__file__).resolve().parents[1] / "module/service.sh").read_text(encoding="utf-8")
functions = source[source.index("log() {"):source.index("load_config() {")]
functions += source[source.index("sanitize_number() {"):source.index("gkd_process_running() {")]

with tempfile.TemporaryDirectory() as directory:
    path = Path(directory) / "service.log"
    path.write_bytes(b"old line " + b"x" * 120 + b"\n" )
    path.write_bytes(path.read_bytes() * 70)
    result = subprocess.run(
        [shutil.which("bash"), "-s"],
        input=functions + '\nLOG=service.log\nGKD_LOG_MAX_BYTES=4096\nlog latest-record\n',
        cwd=directory, capture_output=True, text=True, timeout=10,
    )
    data = path.read_bytes()
    assert result.returncode == 0, result.stderr
    assert data.endswith(b"latest-record\n"), data[-100:]
    assert len(data) <= 4096, f"log size after rotation: {len(data)}"
    print("PASS log cap and latest record")
