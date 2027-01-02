B="$RUNNER_TEMP/mixed.xcresult"
xcrun xcresulttool get test-results summary --path "$B" | jq -c '{failedTests, passedTests, totalTestCount, devices: [.devicesAndConfigurations[]?|.failedTests], names: [.testFailures[]?.testIdentifierString]|unique}' | sed 's/^/TRUTH /'
