swift test --parallel --xunit-output "$RUNNER_TEMP/tests.xml"
passed=$(awk '/<testcase /{n++} /<skipped/{n--} END{print n+0}' "$RUNNER_TEMP"/tests*.xml)
echo "Passed tests: $passed"
if ! [ "$passed" -ge "$MIN_TESTS" ]; then
  echo "::error::Expected at least $MIN_TESTS passed tests, found $passed"
  exit 1
fi
