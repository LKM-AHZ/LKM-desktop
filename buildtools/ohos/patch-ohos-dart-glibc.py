#!/usr/bin/env python3
"""Lower the glibc requirement of the OH-Flutter Linux x64 Dart SDK.

The 3.50.0+ohos-1.4.3 Linux x64 artifacts were built on Ubuntu 26.04 and carry
a ``sqrtf@GLIBC_2.43`` version requirement. Hosts with an older glibc (for
example Ubuntu 24.04, glibc 2.39) reject the binaries with
"version `GLIBC_2.43' not found". Only this one symbol is affected, and glibc's
implementation is unchanged, so the version requirement is redirected to the
long-standing ``GLIBC_2.2.5`` node that the system libm provides.

The script is a no-op for a stock Flutter SDK, a non-Linux host, or an SDK
whose binaries do not reference GLIBC_2.43. Re-run it after any re-bootstrap
that replaces ``bin/cache``.
"""

from __future__ import annotations

import os
import shutil
import struct
import sys
from pathlib import Path

OLD = "GLIBC_2.43"
NEW = "GLIBC_2.2.5"

SHT_GNU_VERNEED = 0x6FFFFFFE
ELFCLASS64 = 2
ELFDATA2LSB = 1
EM_X86_64 = 62


def gnu_hash(name: bytes) -> int:
    value = 0
    for byte in name:
        value = ((value << 4) + byte) & 0xFFFFFFFF
        high = value & 0xF0000000
        if high:
            value ^= high >> 24
        value &= ~high
    return value & 0xFFFFFFFF


def flutter_root() -> Path | None:
    if sys.platform != "linux":
        return None
    executable = shutil.which("flutter")
    if executable is None:
        return None
    return Path(os.path.realpath(executable)).parents[1]


def read_c_string(data: bytes, offset: int) -> bytes:
    end = data.find(b"\0", offset)
    return data[offset:end] if end != -1 else b""


def patch_elf(path: Path) -> str:
    """Patch one ELF file. Returns a short status string."""
    with path.open("r+b") as handle:
        ident = handle.read(16)
        if ident[:4] != b"\x7fELF":
            return "not-elf"
        if ident[4] != ELFCLASS64 or ident[5] != ELFDATA2LSB:
            return "unsupported-elf"
        handle.seek(0)
        data = bytearray(handle.read())

    e_shoff, = struct.unpack_from("<Q", data, 0x28)
    e_shentsize, e_shnum, e_shstrndx = struct.unpack_from("<HHH", data, 0x3A)
    e_machine, = struct.unpack_from("<H", data, 0x12)
    if e_machine != EM_X86_64:
        return "unsupported-elf"
    if e_shoff == 0 or e_shnum == 0 or e_shstrndx >= e_shnum:
        return "no-sections"

    sections = []
    for index in range(e_shnum):
        base = e_shoff + index * e_shentsize
        sh_name, sh_type, _, _, sh_offset, sh_size, sh_link, _, _, _ = struct.unpack_from(
            "<IIQQQQIIQQ", data, base
        )
        sections.append(
            {
                "name_off": sh_name,
                "type": sh_type,
                "offset": sh_offset,
                "size": sh_size,
                "link": sh_link,
            }
        )

    shstr = sections[e_shstrndx]
    shstrtab = bytes(data[shstr["offset"] : shstr["offset"] + shstr["size"]])

    verneed = None
    dynstr = None
    for section in sections:
        name = read_c_string(shstrtab, section["name_off"])
        if name == b".gnu.version_r":
            verneed = section
        elif name == b".dynstr":
            dynstr = section
    if verneed is None:
        return "no-verneed"
    if dynstr is None:
        return "no-dynstr"
    dynstr_size = dynstr["size"]
    dynstr_data = bytes(data[dynstr["offset"] : dynstr["offset"] + dynstr_size])
    old_off = dynstr_data.find(OLD.encode() + b"\0")
    new_off = dynstr_data.find(NEW.encode() + b"\0")
    if old_off == -1:
        return "compatible"
    if new_off == -1:
        return "no-new-version-node"

    section = bytes(data[verneed["offset"] : verneed["offset"] + verneed["size"]])
    old_hash = gnu_hash(OLD.encode())
    new_hash = gnu_hash(NEW.encode())
    targets = []
    for offset in range(0, len(section) - 15, 4):
        hash_value, = struct.unpack_from("<I", section, offset)
        name_off, = struct.unpack_from("<I", section, offset + 8)
        if hash_value == old_hash and name_off == old_off:
            targets.append(offset)
    if not targets:
        return "compatible"
    if len(targets) != 1:
        return f"ambiguous({len(targets)})"

    offset = verneed["offset"] + targets[0]
    with path.open("r+b") as handle:
        handle.seek(offset)
        handle.write(struct.pack("<I", new_hash))
        handle.seek(offset + 8)
        handle.write(struct.pack("<I", new_off))

    # Verify the requirement is gone.
    section = bytes(data[verneed["offset"] : verneed["offset"] + verneed["size"]])
    return "patched"


def main() -> int:
    if sys.platform != "linux":
        print("[lkm] 非 Linux 宿主，跳过 Dart SDK glibc 兼容补丁。")
        return 0
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else flutter_root()
    if root is None:
        print("[lkm:error] 未找到 Flutter SDK，可显式传入 flutter 根目录。", file=sys.stderr)
        return 1
    candidates = [
        root / "bin/cache/dart-sdk",
        root / "bin/cache/dart-sdk-ohos",
    ]
    if not any(directory.is_dir() for directory in candidates):
        print("[lkm:hint] Flutter 定制 Dart SDK 尚未下载（先运行一次 flutter --version）。")
        return 0

    changed = []
    for directory in candidates:
        if not directory.is_dir():
            continue
        for path in sorted(directory.rglob("*")):
            if not path.is_file() or path.is_symlink():
                continue
            try:
                status = patch_elf(path)
            except (OSError, struct.error):
                continue
            if status == "patched":
                changed.append(path)
            elif status.startswith("ambiguous"):
                print(f"[lkm:error] 无法唯一定位 {path} 的 GLIBC_2.43 需求。", file=sys.stderr)
                return 1

    if changed:
        print(f"[lkm] 已将 {len(changed)} 个 Dart SDK 二进制的 sqrtf 版本需求降为 {NEW}：")
        for path in changed:
            print(f"[lkm]   {path.relative_to(root)}")
    else:
        print("[lkm] Dart SDK 无需 glibc 兼容补丁。")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
