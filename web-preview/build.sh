#!/usr/bin/env bash
set -euo pipefail
# The Flutter source, packages and mobile tests remain the single source of truth.
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root/DentaWise_Mobile"
mkdir -p web
cp "$root/web-preview/index.html" "$root/web-preview/manifest.json" web/
cp ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png web/icon.png
flutter pub get --enforce-lockfile
flutter build web --release --base-href "${1:-/DentaWise-Mobile/}" --no-web-resources-cdn --pwa-strategy=none
test -s build/web/index.html
test -s build/web/main.dart.js
test -s build/web/flutter_bootstrap.js
test -s build/web/icon.png
touch build/web/.nojekyll
