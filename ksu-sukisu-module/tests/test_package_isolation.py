"""Exercise packaging in a disposable module tree using existing build inputs."""
import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess
import tempfile
import zipfile

module = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--apk", type=Path, required=True)
parser.add_argument("--bridge", type=Path, required=True)
args = parser.parse_args()

with tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    scripts = root / "scripts"
    scripts.mkdir()
    script = scripts / "package-ksu-module.ps1"
    shutil.copyfile(module / "scripts" / script.name, script)
    shutil.copytree(module / "module", root / "module")
    work = root / "work"
    work.mkdir()
    record = work / "existing-verification.txt"
    record.write_bytes(b"keep existing verification")
    output = root / "candidate.zip"
    command = [
        "powershell", "-NoProfile", "-File", str(script),
        "-ApkPath", str(args.apk.resolve()), "-GlobalBridgeDir", str(args.bridge.resolve()),
    ]

    def package(path):
        return subprocess.run(command + ["-OutputPath", str(path)], capture_output=True, timeout=60)

    result = package(output)
    assert result.returncode == 0, result.stderr
    assert record.read_bytes() == b"keep existing verification"
    with zipfile.ZipFile(output) as archive:
        assert len(archive.namelist()) == 12
        assert archive.read("common/gkd.apk") == args.apk.read_bytes()
    digest = hashlib.sha256(output.read_bytes()).digest()
    print("PASS successful packaging preserves existing verification")

    (root / "module" / "unexpected.txt").touch()
    result = package(output)
    assert result.returncode != 0 and b"Unexpected keepalive module contents" in result.stderr
    assert hashlib.sha256(output.read_bytes()).digest() == digest
    assert list(work.iterdir()) == [record] and not list(root.glob("*.tmp"))
    print("PASS archive validation failure preserves old bundle and cleans only its staging")

    directory_output = root / "directory.zip"
    directory_output.mkdir()
    result = package(directory_output)
    assert result.returncode != 0 and b"output must be a file" in result.stderr
    assert not list(directory_output.iterdir())
    print("PASS directory output is rejected")
