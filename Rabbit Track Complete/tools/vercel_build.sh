#!/usr/bin/env bash
set -euo pipefail

flutter_version="3.47.3"
sdk_dir="${TMPDIR:-/tmp}/rabbit-track-flutter-${flutter_version}"
project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ ! -x "${sdk_dir}/bin/flutter" ]]; then
  git clone --depth 1 --branch "${flutter_version}" \
    https://github.com/flutter/flutter.git "${sdk_dir}"
fi

export PATH="${sdk_dir}/bin:${PATH}"
export CI=true
cd "${project_dir}"
flutter --version
flutter pub get
flutter build web --release --no-pub --no-wasm-dry-run
test -f build/web/index.html
