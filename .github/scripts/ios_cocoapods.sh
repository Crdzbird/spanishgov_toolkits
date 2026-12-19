#!/bin/bash
# Builds a new app that uses felectronic_dnie through CocoaPods.
#
# The example uses Swift Package Manager, as Flutter does by default, so nothing
# else would notice a broken podspec.
#
# usage: ios_cocoapods.sh <root of the repository>
set -euo pipefail

root=$(cd "$1" && pwd)
app=$(mktemp -d)/cocoapods_app
flutter create --platforms ios --empty "$app"
cd "$app"

cat > pubspec.yaml << EOF
name: cocoapods_app
publish_to: none
environment:
  sdk: ^3.12.0
dependencies:
  felectronic_dnie:
    path: $root/felectronic_dnie
  flutter:
    sdk: flutter
flutter:
  config:
    enable-swift-package-manager: false
dependency_overrides:
EOF
for package in "$root"/felectronic_*/; do
  name=$(basename "$package")
  if [ "$name" != felectronic_dnie ]; then
    printf '  %s:\n    path: %s\n' "$name" "${package%/}" >> pubspec.yaml
  fi
done

sed -i '' 's/IPHONEOS_DEPLOYMENT_TARGET = .*;/IPHONEOS_DEPLOYMENT_TARGET = 15.0;/' \
  ios/Runner.xcodeproj/project.pbxproj
flutter build ios --simulator --debug
grep -q felectronic_dnie_ios ios/Podfile.lock
