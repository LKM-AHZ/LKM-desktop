"""Sign one built mini app for the native desktop update channel."""

import argparse
import base64
import hashlib
import json
import os
import re
import subprocess
import tempfile
import zipfile
from pathlib import Path

BUILD = Path(__file__).with_name("build.mjs").resolve()
VERSION = re.compile(r"(?:0|[1-9][0-9]{0,7})(?:\.(?:0|[1-9][0-9]{0,7})){2}")


def package(assets: Path, app_id: str, minimum: str, key: Path, output: Path):
    catalog = json.loads((assets / "manifest.json").read_text(encoding="utf8"))
    app = next((a for a in catalog["apps"] if a["id"] == app_id), None)
    if not app or not re.fullmatch("[a-z][a-z0-9-]{0,63}", app_id):
        raise ValueError("Unknown mini app")
    if not VERSION.fullmatch(app["version"]) or not VERSION.fullmatch(minimum):
        raise ValueError("Use major.minor.patch versions")
    pem = subprocess.check_output(["openssl", "rsa", "-in", key, "-pubout"])
    details = subprocess.check_output(
        ["openssl", "rsa", "-pubin", "-text", "-modulus", "-noout"], input=pem
    ).decode()
    public = details.split("Modulus=")[-1].strip()
    if len(public) not in (512, 768, 1024) or "Exponent: 65537 " not in details:
        raise ValueError("Expected RSA-2048/3072/4096 with exponent 65537")
    root = assets / app_id if app.get("entry") else assets
    entry = app.get("entry") or f"{app_id}.html"
    files = sorted(root.rglob("*")) if app.get("entry") else [root / entry]
    if (
        key.resolve().is_relative_to(assets.resolve())
        or root.is_symlink()
        or output.resolve().is_relative_to(assets.resolve())
        or key.resolve().is_relative_to(output.resolve())
    ):
        raise ValueError("Keep signing keys outside the asset tree")
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output) as tmp:
        archive = Path(tmp) / "app.zip"
        total = 0
        with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as bundle:
            for path in files:
                if path.is_symlink():
                    raise ValueError("Links are not supported")
                if not path.is_file():
                    continue
                name = path.relative_to(root).as_posix()
                if ".." in name or "\\" in name or path.samefile(key):
                    raise ValueError(f"Unsafe asset {name}")
                total += path.stat().st_size
                bundle.write(path, name)
            if entry not in bundle.namelist() or len(bundle.filelist) > 4096:
                raise ValueError("Missing entry or too many assets")
        if total > 96 << 20 or archive.stat().st_size > 32 << 20:
            raise ValueError("Package exceeds desktop limits")
        digest = hashlib.sha256(archive.read_bytes()).hexdigest()
        payload = json.dumps(
            dict(
                id=app_id,
                version=app["version"],
                apiVersion=app["apiVersion"],
                minHost=minimum,
                entry=app.get("entry"),
                sha256=digest,
            ),
            separators=(",", ":"),
        ).encode()
        signature = subprocess.check_output(
            ["openssl", "dgst", "-sha256", "-sign", key], input=payload
        )
        descriptor = Path(tmp) / "release.json"
        descriptor.write_text(
            json.dumps(
                {
                    "payload": base64.b64encode(payload).decode(),
                    "signature": base64.b64encode(signature).decode(),
                }
            ),
            encoding="utf8",
        )
        os.replace(archive, output / f"{digest}.zip")
        os.replace(descriptor, output / f"{app_id}.json")
    return public


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app_id")
    parser.add_argument("--min-host", required=True)
    parser.add_argument("--key", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        assets = Path(tmp) / "assets"
        subprocess.run(
            ["node", BUILD, "--release-app", args.app_id, assets], check=True
        )
        public = package(assets, args.app_id, args.min_host, args.key, args.output)
        print("WEBF_UPDATE_RSA_N=" + public)
