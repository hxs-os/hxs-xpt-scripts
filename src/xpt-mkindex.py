#!/usr/bin/env python3

import hashlib
import json
import sys
import tarfile
from dataclasses import dataclass
from getopt import GetoptError, getopt
from pathlib import Path

# xpt-mkindex: generate indexes from a pool directory and a manifest
#
# reads pinned packages from a manifest and writes xpt.index
#
# similar in spirit to rig(1)


def get_checksum(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fp:
        while chunk := fp.read(64 * 1024):
            h.update(chunk)
    return h.hexdigest().lower()


@dataclass
class Manifest:
    suite: str
    arch: str
    base_url: str
    packages: dict[str, str]
    version: int


def parse_manifest(manifest: str) -> Manifest:
    """map a json string to a manifest object"""
    d = json.loads(manifest)

    suite = d.get("suite", "")
    arch = d.get("arch", "")
    base_url = d.get("base_url", "")
    packages = d.get("packages", {})
    version = d.get("version", 0)

    for key in ("suite", "arch", "base_url"):
        v = d.get(key)
        if not isinstance(v, str) or not v.strip():
            raise ValueError(f"manifest: '{key!s}' must not be a non-empty string")

    if version != 1:
        raise ValueError(f"manifest: invalid version: '{version}'")

    return Manifest(suite, arch, base_url, packages, version)


def load_manifest(p: Path) -> Manifest:
    try:
        return parse_manifest(p.read_text())
    except json.JSONDecodeError as exc:
        raise ValueError(f"could not parse '{p!s}'") from exc


def generate_entries(manifest: Manifest, pool: Path) -> str:
    l = []
    for name, version in manifest.packages.items():
        print(f"> reading {name!s}@{version!s}", file=sys.stderr)
        path = pool / manifest.arch / f"{name!s}-{version!s}.xpt"
        with tarfile.open(path) as tf:
            f = tf.extractfile("./xpt.manifest")
            if f is None:
                raise ValueError(f"{path!s}: does not contain a valid xpt.manifest")

            text = f.read().decode()

        keys = {}
        for ln in text.splitlines():
            if ln.startswith("//") or not ln:
                continue

            k, v = ln.strip().split("=", 1)
            # does not need comma-splitting and stuff because its just to retrieve
            # name, version, arch, depends (raw)

            keys[k] = v

        url = f"{manifest.base_url.rstrip('/')!s}/{manifest.arch!s}/{keys['name']!s}-{keys['version']!s}.xpt"

        l.append(
            f"{keys['name']!s}|{keys['version']!s}|{keys['arch']!s}|{keys['depends']!s}|{url!s}|{get_checksum(path).lower()!s}"
        )

    return "\n".join(l)


def main():
    if sys.argv == 1:
        print("usage: xpt-mkindex [-p pool] [-m manifest]", file=sys.stderr)
        return 1

    try:
        opts, args = getopt(sys.argv[1:], "r:p:m:")
    except GetoptError as exc:
        print(f"xpt-mkindex: {exc!s}", file=sys.stderr)
        return 1

    manifest_path = Path("./manifest.json")
    pool_path = Path("./out")

    for opt, optarg in opts:
        match opt:
            case "-m":
                manifest_path = Path(optarg)
            case "-p":
                pool_path = Path(optarg)

    print("> generating index", file=sys.stderr)
    print(generate_entries(load_manifest(manifest_path), pool_path))
    return 0


if __name__ == "__main__":
    sys.exit(main())
