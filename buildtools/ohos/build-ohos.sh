#!/usr/bin/env bash
# Linux host build, using the same app/dependency graph as every other target.
set -euo pipefail
cd "$(dirname "$0")/../.."
source buildtools/env-ohos.sh
export PATH="/usr/bin:$PATH"
# Older glibc hosts need the Dart SDK compatibility patch before the tool runs.
# The first flutter invocation downloads the SDK (the tool build then fails on
# the glibc check), so bootstrap with || true first.
lkm_flutter_root="$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")"
if [ ! -x "$lkm_flutter_root/bin/cache/dart-sdk/bin/dart" ]; then
    flutter --version >/dev/null 2>&1 || true
fi
python3 buildtools/ohos/patch-ohos-dart-glibc.py "$lkm_flutter_root"
python3 buildtools/ohos/patch-ohos-dart-sdk-hash.py "$lkm_flutter_root"
bash buildtools/ohos/patch-ohos-sdk.sh
flutter pub get
python3 buildtools/ohos/prepare-ohos-media.py
flutter build hap --no-pub --no-codesign --target-platform ohos-arm64 "$@"
if [[ " $* " == *" --debug "* ]]; then
    python3 buildtools/ohos/verify-ohos-hap.py
else
    python3 buildtools/ohos/verify-ohos-hap.py --require-aot
fi
