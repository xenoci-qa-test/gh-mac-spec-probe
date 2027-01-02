B="$RUNNER_TEMP/cart.xcresult"
xcrun xcresulttool get test-results summary --path "$B" | jq -c '{failedTests, passedTests, expectedFailures, totalTestCount, names: ([.testFailures[]?.testIdentifierString]|unique), texts: ([.testFailures[]?.failureText]|unique)}' | sed 's/^/TRUTH /'
