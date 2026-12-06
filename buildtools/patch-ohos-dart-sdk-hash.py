#!/usr/bin/env python3
"""Align the OH-Flutter host frontend's kernel SDK hash with upstream Flutter.

The 3.50.0+ohos Linux x64 Dart SDK is built from the ``fluttertpc_dart_sdk``
fork, so its frontend stamps kernels with that fork's revision
(``ab564427ce...``). Upstream engine artifacts (``flutter_tester``,
``libflutter_linux_gtk.so``) are built from the official Dart revision pinned in
Flutter's ``DEPS`` and reject such kernels with ``Invalid SDK hash``.

Only the *host* frontend is patched. HAP builds use ``dart-sdk-ohos`` and must
keep the fork hash expected by the OHOS engine. Re-run after any re-bootstrap
that replaces ``bin/cache``.
"""

from __future__ import annotations

import os
import re
import shutil
import sys
from pathlib import Path

HASH_LEN = 10


def flutter_root() -> Path | None:
    if sys.platform != "linux":
        return None
    executable = shutil.which("flutter")
    if executable is None:
        return None
    return Path(os.path.realpath(executable)).parents[1]


def official_revision(root: Path) -> str | None:
    deps = root / "DEPS"
    if not deps.is_file():
        return None
    match = re.search(
        r"['\"]dart_revision['\"]\s*:\s*['\"]([0-9a-f]{40})['\"]",
        deps.read_text(encoding="utf-8"),
    )
    return match.group(1) if match else None


def fork_revision(root: Path) -> str | None:
    revision = root / "bin/cache/dart-sdk/revision"
    if not revision.is_file():
        return None
    value = revision.read_text(encoding="utf-8").strip()
    return value if re.fullmatch(r"[0-9a-f]{40}", value) else None


def main() -> int:
    if sys.platform != "linux":
        print("[lkm] 非 Linux 宿主，跳过 Dart SDK hash 兼容补丁。")
        return 0
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else flutter_root()
    if root is None:
        print("[lkm:error] 未找到 Flutter SDK，可显式传入 flutter 根目录。", file=sys.stderr)
        return 1

    official = official_revision(root)
    fork = fork_revision(root)
    if official is None:
        print(f"[lkm:error] 无法从 {root / 'DEPS'} 读取 dart_revision。", file=sys.stderr)
        return 1
    if fork is None:
        print("[lkm:hint] 定制 Dart SDK 尚未下载（先运行一次 flutter --version）。")
        return 0

    old = fork[:HASH_LEN].encode()
    new = official[:HASH_LEN].encode()
    if old == new:
        print("[lkm] Dart SDK hash 已与上游一致。")
        return 0

    snapshot = root / "bin/cache/dart-sdk/bin/snapshots/frontend_server_aot.dart.snapshot"
    if not snapshot.is_file():
        print(f"[lkm:error] 未找到 {snapshot}", file=sys.stderr)
        return 1
    data = snapshot.read_bytes()
    old_count = data.count(old)
    new_count = data.count(new)
    if old_count == 0 and new_count > 0:
        print("[lkm] Dart SDK hash 兼容补丁已应用。")
        return 0
    if old_count != 1:
        print(
            f"[lkm:error] 在 {snapshot} 中找到 {old_count} 处 fork hash，预期 1 处。",
            file=sys.stderr,
        )
        return 1
    snapshot.write_bytes(data.replace(old, new, 1))
    print(
        f"[lkm] 已将宿主前端 kernel SDK hash 从 {fork[:HASH_LEN]} "
        f"改为上游 {official[:HASH_LEN]}（{snapshot.relative_to(root)}）。"
    )
    print("[lkm] HAP 构建使用 dart-sdk-ohos，其 fork hash 不受影响。")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
