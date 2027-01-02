set -uo pipefail
xcodebuild -version; xcrun simctl runtime list
xcrun simctl runtime delete all; echo "delete ended with $?"
for _ in $(seq 60); do [ "$(xcrun simctl runtime list -j | jq length)" = 0 ] && break; sleep 2; done
xcrun simctl runtime list
mkdir -p "$RUNNER_TEMP/a/Assets.xcassets/AppIcon.appiconset" "$RUNNER_TEMP/out"
echo '{"info":{"author":"xcode","version":1}}' > "$RUNNER_TEMP/a/Assets.xcassets/Contents.json"
cp AppIcon.icon/Assets/icon.png "$RUNNER_TEMP/a/Assets.xcassets/AppIcon.appiconset/icon.png"; sips -z 1024 1024 "$RUNNER_TEMP/a/Assets.xcassets/AppIcon.appiconset/icon.png" > /dev/null
echo '{"images":[{"filename":"icon.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":{"author":"xcode","version":1}}' > "$RUNNER_TEMP/a/Assets.xcassets/AppIcon.appiconset/Contents.json"
xcrun actool "$RUNNER_TEMP/a/Assets.xcassets" --compile "$RUNNER_TEMP/out" --output-format human-readable-text --errors --warnings --app-icon AppIcon --output-partial-info-plist "$RUNNER_TEMP/out/info.plist" --target-device iphone --minimum-deployment-target 17.0 --platform iphoneos
