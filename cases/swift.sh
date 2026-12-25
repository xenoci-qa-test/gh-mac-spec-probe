swift test --parallel --xunit-output "$RUNNER_TEMP/tests.xml"
ran=$(awk '/<testcase /{n++} /<skipped/{n--} END{print n+0}' "$RUNNER_TEMP"/tests*.xml)
echo "Tests that ran: $ran"
if ! [ "$ran" -ge "$MIN_TESTS" ]; then
  echo "::error::Expected at least $MIN_TESTS tests to run, found $ran"
  exit 1
fi
