set -uo pipefail
sw_vers -productVersion; xcodebuild -version
cd Cart
xcodebuild test -scheme Cart -destination 'platform=macOS' -only-testing:"$1" -resultBundlePath "$RUNNER_TEMP/cart.xcresult"
