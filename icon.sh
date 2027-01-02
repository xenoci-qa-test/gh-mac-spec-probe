set -uo pipefail
mkdir -p "$RUNNER_TEMP/icon/out"; cp -R AppIcon.icon "$RUNNER_TEMP/icon/Icon.icon"
pack() {
  xcrun actool "$RUNNER_TEMP/icon/Icon.icon" --compile "$RUNNER_TEMP/icon/out" --output-format human-readable-text --notices --warnings --output-partial-info-plist "$RUNNER_TEMP/icon/out/info.plist" --app-icon Icon --include-all-app-icons --accent-color AccentColor --enable-on-demand-resources NO --development-region en --target-device mac --minimum-deployment-target 26.0 --platform macosx
}
case "$1" in
  each)
    for app in /Applications/Xcode_*.app; do [ -L "$app" ] && continue
      export DEVELOPER_DIR="$app/Contents/Developer"; rm -rf "$RUNNER_TEMP/icon/out"; mkdir -p "$RUNNER_TEMP/icon/out"
      pack > "$RUNNER_TEMP/icon/log" 2>&1 < /dev/null; rc=$?
      echo "PACKED $(xcodebuild -version | tr '\n' ' ') exit=$rc car=$(stat -f %z "$RUNNER_TEMP/icon/out/Assets.car" 2>/dev/null || echo none) icons=$(xcrun assetutil --info "$RUNNER_TEMP/icon/out/Assets.car" 2>/dev/null | jq -c '[.[]|.AssetType//empty]|group_by(.)|map({(.[0]):length})|add')"
      [ $rc = 0 ] || tail -5 "$RUNNER_TEMP/icon/log"
    done ;;
  closed) xcrun actool --version --output-format=human-readable-text; pack <&-; rc=$?; echo "actool ended with $rc"; exit $rc ;;
esac
