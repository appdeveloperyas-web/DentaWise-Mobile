#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
if [[ -d android && -d ios ]]; then
  exit 0
fi
scaffold=$(mktemp -d)
trap 'rm -rf "$scaffold"' EXIT
flutter create --no-pub --platforms=android,ios --org ca.dentawise.demo --project-name dentawise --empty "$scaffold/dentawise"
for platform in android ios; do
  if [[ ! -d "$platform" ]]; then
    cp -R "$scaffold/dentawise/$platform" "$platform"
  fi
done
if [[ ! -f .metadata ]]; then cp "$scaffold/dentawise/.metadata" .metadata; fi
sed -i 's/android:label="dentawise"/android:label="DentaWise"/' android/app/src/main/AndroidManifest.xml
