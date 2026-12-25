set -u
T=Tests/AppTests/AddTests.swift
one() {
  tool=$1; name=$2; want=$3; min=$4; arg=${5:-}
  export RUNNER_TEMP=$(mktemp -d) MIN_TESTS=$min
  first=0; rc=0
  if [ $tool = xcode ]; then
    sed "s|-scheme App|-scheme App $arg|" cases/xcode-1.sh > $RUNNER_TEMP/a.sh
    bash -e $RUNNER_TEMP/a.sh > $RUNNER_TEMP/a.log 2>&1 || first=$?
    if [ $first = 0 ]; then bash -e cases/xcode-2.sh > $RUNNER_TEMP/b.log 2>&1 || rc=$?; else rc=$first; fi
    cp $RUNNER_TEMP/tests.json out/$tool-$name.json 2>/dev/null
  else
    sed "s|swift test|swift test $arg|" cases/swift.sh > $RUNNER_TEMP/a.sh
    bash -e $RUNNER_TEMP/a.sh > $RUNNER_TEMP/a.log 2>&1 || rc=$?
    for f in $RUNNER_TEMP/tests*.xml; do [ -f "$f" ] && cp "$f" out/$tool-$name-$(basename "$f"); done
  fi
  cat $RUNNER_TEMP/*.log > out/$tool-$name.log
  got=fail; [ $rc = 0 ] && got=pass
  verdict=OK; [ $got = $want ] || verdict=MISMATCH
  echo "CASE $tool $name want=$want got=$got test_exit=$first rc=$rc $(grep -hE '^(Passed tests|Tests that ran)' $RUNNER_TEMP/*.log) $verdict" | tee -a out/summary.txt
}
mkdir -p out
for tool in $1; do
  cp cases/ok.txt $T; one $tool ok pass 1; one $tool min-too-high fail 99
  if [ $tool = swift ]; then one $tool filter-none fail 1 "--filter Nope"; else one $tool filter-none fail 1 "-only-testing:AppTests/Nope"; fi
  cp cases/failing.txt $T; one $tool failing fail 1
  cp cases/empty.txt $T; one $tool empty fail 1
  if [ $tool = swift ]; then cp cases/skipped-st.txt $T; one swift skipped-swift-testing fail 1; cp cases/skipped.txt $T; one swift skipped-xctest-counts pass 1
  else cp cases/skipped.txt $T; one xcode skipped fail 1; sed -i '' "s/platform=iOS Simulator,name=iPhone 17/platform=macOS/" cases/xcode-1.sh; one xcode macos-skipped fail 1; cp cases/ok.txt $T; one xcode macos-ok pass 1; fi
done
export RUNNER_TEMP=$(mktemp -d) MIN_TESTS=1
bash -e cases/xcode-2.sh > out/missing.log 2>&1; echo "CASE xcode missing-bundle rc=$?" | tee -a out/summary.txt
xcodebuild -version | tee -a out/summary.txt; swift --version 2>&1 | head -1 | tee -a out/summary.txt; sw_vers -productVersion | tee -a out/summary.txt
! grep -q MISMATCH out/summary.txt
