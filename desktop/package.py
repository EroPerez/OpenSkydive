"""Bundle the offline recognizer at build time. The application never downloads it."""
import hashlib
import io
import json
from pathlib import Path
import platform
import shutil
import sys
import urllib.request
import zipfile

HERE = Path(__file__).resolve().parent
WHEELS = {
    "Linux": ("0.3.45", "25e025093c4399d7278f543568ed8cc5460ac3a4bf48c23673ace1e25d26619f"),
    "Windows": ("0.3.45", "6994ddc68556c7e5730c3b6f6bad13320e3519b13ce3ed2aa25a86724e7c10ac"),
    "Darwin": ("0.3.44", "029d0b3d6a5cff874c575b8a5814a4cccfb37608cff52e846c02a8c67a882801"),
}
MODEL = "vosk-model-small-es-0.42"
MODEL_HASH = "09b239888f633ef2f0b4e09736e3d9936acfd810bc65d53fad45261762c6511f"


def archive(url, digest):
    with urllib.request.urlopen(url, timeout=120) as response:
        data = response.read()
    if hashlib.sha256(data).hexdigest() != digest:
        raise ValueError("Unexpected archive hash")
    return zipfile.ZipFile(io.BytesIO(data))


def package():
    os_name = platform.system()
    if os_name != "Darwin" and platform.machine().lower() not in ("x86_64", "amd64"):
        raise ValueError("Choose a matching native Vosk library for this architecture")
    version, digest = WHEELS[os_name]
    name = "openskydive.exe" if os_name == "Windows" else "openskydive"
    binary = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "target/release" / name
    out = HERE / "target/package"
    out.mkdir(parents=True, exist_ok=True)
    for path in (HERE.parent / "LICENSE", HERE.parent / "NOTICE", HERE / "README.md", HERE / "VOICE-NOTICE"):
        shutil.copy2(path, out)
    dest = out
    if os_name == "Darwin":
        dest = out / "OpenSkydive.app/Contents/MacOS"
        dest.mkdir(parents=True, exist_ok=True)
        import plistlib
        with (dest.parent / "Info.plist").open("wb") as stream:
            plistlib.dump(dict(CFBundleExecutable=name, CFBundleName="OpenSkydive",
                               CFBundleIdentifier="org.openskydive.local", CFBundlePackageType="APPL",
                               NSMicrophoneUsageDescription="Dictar en este Mac con Vosk."), stream)
    shutil.copy2(binary, dest / name)
    with urllib.request.urlopen(f"https://pypi.org/pypi/vosk/{version}/json", timeout=30) as res:
        url = next(f["url"] for f in json.load(res)["urls"] if f["digests"]["sha256"] == digest)
    with archive(url, digest) as wheel:
        for path in wheel.namelist():
            if path.endswith((".dll", ".so", ".dylib", ".dyld")):
                (dest / Path(path).name.replace(".dyld", ".dylib")).write_bytes(wheel.read(path))
    expected = {"Darwin": "libvosk.dylib", "Linux": "libvosk.so", "Windows": "libvosk.dll"}
    if not (dest / expected[os_name]).is_file():
        raise ValueError("Missing Vosk library")
    with archive(f"https://alphacephei.com/vosk/models/{MODEL}.zip", MODEL_HASH) as model:
        for path in model.namelist():
            if path.startswith(MODEL + "/") and not path.endswith("/"):
                target = dest / "model" / Path(path).relative_to(MODEL)
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(model.read(path))
    if os_name == "Darwin":
        import subprocess
        subprocess.run(["codesign", "--force", "--deep", "--sign", "-", str(out / "OpenSkydive.app")], check=True)


if __name__ == "__main__":
    package()
