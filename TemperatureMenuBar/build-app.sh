#!/bin/zsh

set -euo pipefail

project_dir=${0:A:h}
app_dir="$project_dir/TemperatureMenuBar.app"
contents_dir="$app_dir/Contents"

swift build \
  --configuration release \
  --package-path "$project_dir" \
  --scratch-path "$project_dir/.build"

install -d "$contents_dir/MacOS"
install -m 755 \
  "$project_dir/.build/release/TemperatureMenuBar" \
  "$contents_dir/MacOS/TemperatureMenuBar"
install -m 644 \
  "$project_dir/Support/Info.plist" \
  "$contents_dir/Info.plist"

xattr -cr "$app_dir"
codesign --force --sign - "$app_dir"

echo "$app_dir"
