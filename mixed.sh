set -u
shasum -a 256 "$HOME/.xenoci/job-summary/summary.mjs" | cut -d' ' -f1
sw_vers -productVersion; xcodebuild -version
cd Mixed
ARGS=()
case "$1" in split) export TEST_RUNNER_NOISE=hard ;; crash) export TEST_RUNNER_NOISE=hard TEST_RUNNER_CRASH=yes ;; parallel) ARGS=(-parallel-testing-enabled YES -parallel-testing-worker-count 3) ;; esac
xcodebuild test -scheme Mixed -destination 'platform=macOS' -resultBundlePath "$RUNNER_TEMP/mixed.xcresult" ${ARGS[@]+"${ARGS[@]}"}
