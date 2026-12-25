xcrun xcresulttool get test-results summary \
  --path "$RUNNER_TEMP/Tests.xcresult" > "$RUNNER_TEMP/tests.json"
passed=$(jq -r '.passedTests // 0' "$RUNNER_TEMP/tests.json")
echo "Passed tests: $passed"
if ! [ "$passed" -ge "$MIN_TESTS" ]; then
  echo "::error::Expected at least $MIN_TESTS passed tests, found $passed"
  exit 1
fi
