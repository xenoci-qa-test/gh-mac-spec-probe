set -uo pipefail
BUILD=$(xcrun simctl runtime match list -j | jq -r --arg v "$(xcrun --sdk iphoneos --show-sdk-version)" '.["iphoneos"+$v].chosenRuntimeBuild')
xcrun simctl runtime list; echo "runtime for this SDK: $BUILD"
ID=$(xcrun simctl runtime list -j | jq -r --arg b "$BUILD" '.[]|select(.build==$b)|.identifier')
xcrun simctl runtime delete "$ID"; echo "delete ended with $?"
for _ in $(seq 60); do xcrun simctl runtime list -j | grep -q "\"$BUILD\"" || break; sleep 2; done
xcrun simctl runtime list
A="$RUNNER_TEMP/a/Assets.xcassets"; mkdir -p "$A/AppIcon.appiconset" "$RUNNER_TEMP/out"
echo '{"info":{"author":"xcode","version":1}}' > "$A/Contents.json"
sips -z 1024 1024 AppIcon.icon/Assets/icon.png --out "$A/AppIcon.appiconset/icon.png" > /dev/null
echo '{"images":[{"filename":"icon.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":{"author":"xcode","version":1}}' > "$A/AppIcon.appiconset/Contents.json"
xcrun actool "$A" --compile "$RUNNER_TEMP/out" --output-format human-readable-text --errors --warnings --app-icon AppIcon --output-partial-info-plist "$RUNNER_TEMP/out/info.plist" --target-device iphone --minimum-deployment-target 17.0 --platform iphoneos
