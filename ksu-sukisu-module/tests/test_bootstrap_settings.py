"""Exercise the real installer against local shell stubs; never call Android."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

MODULE = Path(__file__).resolve().parents[1] / "module" / "customize.sh"
HEADER = r'''
ui_print() { :; }
set_perm_recursive() { :; }
set_perm() { :; }
restorecon() { :; }
abort() { printf '%s\n' "$*" >&2; exit 73; }
pm() {
    case "$*" in
        *'list packages -U'*) echo 'package:li.songe.gkd uid:10311' ;;
        *'list packages'*) echo 'package:li.songe.gkd' ;;
    esac
}
cmd() {
    case "$*" in *query-services*) echo 'li.songe.gkd/.Service' ;; esac
}
settings() {
    case "$*" in
        '--user 0 get secure enabled_accessibility_services')
            [ "$MODE" != fail ] || return 1
            printf '%s\n' "$EXISTING"
            ;;
        *) printf '%s\n' "$*" >> settings-writes ;;
    esac
}
'''

for mode, existing, expected in (
    ("fail", "", None),
    ("empty", "null", "li.songe.gkd/.Service"),
    ("append", "other/.Service", "other/.Service:li.songe.gkd/.Service"),
    ("present", "li.songe.gkd/.Service:other/.Service", ""),
):
    with tempfile.TemporaryDirectory() as directory:
        root = Path(directory)
        for name in ("common/gkd.apk", "common/global_bridge.dex", "zygisk/arm64-v8a.so",
                     "zygisk/x86_64.so", "post-fs-data.sh"):
            path = root / name
            path.parent.mkdir(exist_ok=True)
            path.write_bytes(b"fixture")
        env = dict(os.environ, MODE=mode, EXISTING=existing, MODPATH=".",
                   GKD_BOOTSTRAP_FILES_DIR="./app-files",
                   GKD_BOOTSTRAP_EXTERNAL_STORE="./external-store",
                   GKD_MARKER_PATH="./installed")
        result = subprocess.run(
            [shutil.which("bash"), "-s"], input=HEADER + MODULE.read_text(encoding="utf-8"),
            cwd=root, env=env, text=True, capture_output=True, timeout=10,
        )
        log = root / "settings-writes"
        writes = log.read_text().splitlines() if log.exists() else []
        if expected is None:
            assert result.returncode == 73 and not writes and not (root / "app-files").exists(), (
                mode, result.returncode, writes, result.stderr
            )
        else:
            assert result.returncode == 0, result.stderr
            enable = "--user 0 put secure accessibility_enabled 1"
            put = "--user 0 put secure enabled_accessibility_services "
            assert writes == ([put + expected, enable] if expected else [enable]), writes
        print("PASS", mode)
