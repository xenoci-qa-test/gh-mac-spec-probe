xcodebuild test -scheme App \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -resultBundlePath "$RUNNER_TEMP/Tests.xcresult"
