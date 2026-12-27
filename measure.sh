#!/bin/bash
set -uo pipefail

out="$RUNNER_TEMP/mf37"
mkdir -p "$out"
cores=$(sysctl -n hw.ncpu)
peers=${PEERS:-1}
repeats=${REPEATS:-50}
idle_seconds=${IDLE_SECONDS:-600}
settle_seconds=${SETTLE_SECONDS:-120}
sample_every=${SAMPLE_EVERY:-10}
poll_every=${POLL_EVERY:-15}
boot_limit=300
test_limit=300
failures_allowed=5

limited() {
  perl -e 'my $s = shift; my $p = fork; if (!$p) { setpgrp(0, 0); exec @ARGV or exit 127 }
    $SIG{ALRM} = sub { kill "KILL", -$p; waitpid $p, 0; exit 124 }; alarm $s; waitpid $p, 0;
    exit($? & 127 ? 128 + ($? & 127) : $? >> 8)' "$@"
}

load1() { sysctl -n vm.loadavg | awk '{print $2}'; }
swap_mb() { sysctl -n vm.swapusage | sed -E 's/.*used = ([0-9.]+)M.*/\1/'; }
free_pct() { memory_pressure -Q | sed -nE 's/.*free percentage: ([0-9]+)%.*/\1/p'; }
sample() { echo "$(date +%s),$1,$(load1),$(swap_mb),$(free_pct)"; }

jobs_json() {
  curl -sf -m 20 -H "Authorization: Bearer $GH_TOKEN" "$GITHUB_API_URL/repos/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID/jobs?per_page=50"
}
steps_done() { jobs_json | jq --arg step "$1" '[.jobs[] | select(.status == "completed" or any(.steps[]?; .name == $step and .status == "completed"))] | length'; }
jobs_ended() { jobs_json | jq '[.jobs[] | select(.status == "completed")] | length'; }

device() {
  xcrun simctl list devices available -j | jq -r --arg want "$1" --arg family "$2" '
    .devices | to_entries | map(select(.key | test("SimRuntime.iOS-27-2$"))) | .[0].value
    | ((map(select(.name | startswith($want))) + map(select(.name | startswith($family)))) | .[0]) | "\(.udid) \(.name)"'
}

is_booted() { [ "$(xcrun simctl list devices booted | grep -c "$1")" -gt 0 ]; }

boot() {
  limited "$boot_limit" xcrun simctl bootstatus "$1" -b > "$out/boot.log" 2>&1
  local rc=$?
  [ $rc = 0 ] || { tail -5 "$out/boot.log"; return $rc; }
  is_booted "$1"
}

cycle() {
  local tag=$1 round=$2 kind=$3 udid=$4 result=ok t0 t1 t2 rc
  t0=$(date +%s)
  boot "$udid"; rc=$?
  t1=$(date +%s)
  if [ $rc = 124 ]; then result=boot_timeout
  elif [ $rc != 0 ]; then result=sim_start_failed
  else
    limited "$test_limit" xcodebuild test-without-building -project Probe.xcodeproj -scheme Probe -destination "id=$udid" \
      -derivedDataPath "$RUNNER_TEMP/dd" -parallel-testing-enabled NO > "$out/test.log" 2>&1
    rc=$?
    if [ $rc = 124 ]; then result=test_timeout
    elif [ $rc != 0 ]; then
      result=test_failed
      grep -qE 'Simulator device failed|Unable to boot|failed to boot|hung before establishing connection' "$out/test.log" && result=sim_start_failed
    elif ! grep -q 'TEST EXECUTE SUCCEEDED' "$out/test.log"; then result=no_test_ran
    fi
    [ $result = ok ] || { tail -25 "$out/test.log"; cp "$out/test.log" "$out/$tag-$round-$kind-$result.log"; }
  fi
  t2=$(date +%s)
  echo "$tag round=$round device=$kind result=$result rc=$rc boot_s=$((t1 - t0)) test_s=$((t2 - t1)) load1=$(load1) swap_mb=$(swap_mb) free_pct=$(free_pct) at=$t2" | tee -a "$out/cycles.txt"
  limited 60 xcrun simctl shutdown "$udid" > /dev/null 2>&1
  [ $result = ok ]
}

pick() {
  read -r phone phone_name <<< "$(device 'iPhone 17' iPhone)"
  read -r pad pad_name <<< "$(device 'iPad Pro 13-inch' iPad)"
  case "$phone$pad" in *null*|'') echo "NO_DEVICE iphone=$phone ipad=$pad"; exit 5 ;; esac
}

size() {
  local gb=$(( $(sysctl -n hw.memsize) / 1073741824 ))
  echo "SIZE cores=$cores memory_gb=$gb want=$WANT_CORES/$WANT_GB runner=$RUNNER_NAME"
  [ "$cores/$gb" = "$WANT_CORES/$WANT_GB" ] || { echo "WRONG_SIZE this job landed on another Mac model"; exit 3; }
}

build() {
  xcodegen generate > /dev/null || exit 6
  pick
  echo "DEVICES iphone=$phone_name ipad=$pad_name"
  xcodebuild build-for-testing -project Probe.xcodeproj -scheme Probe -destination "id=$phone" -derivedDataPath "$RUNNER_TEMP/dd" > "$out/build.log" 2>&1 || { tail -30 "$out/build.log"; exit 6; }
}

meet() {
  local until=$(($(date +%s) + 900))
  while [ "$(steps_done build)" != "$peers" ]; do
    [ "$(date +%s)" -lt $until ] || { echo "NO_PARTNER"; exit 4; }
    sleep "$poll_every"
  done
  [ "$(jobs_ended)" = 0 ] || { echo "PARTNER_GONE"; exit 4; }
  echo "MET peers=$peers at=$(date +%s)"
}

idle() {
  pick
  xcrun simctl shutdown all
  boot "$phone" || { echo "IDLE result=sim_start_failed" | tee "$out/idle.txt"; exit 0; }
  local end=$(($(date +%s) + idle_seconds))
  while [ "$(date +%s)" -lt $end ]; do
    sample idle | tee -a "$out/idle.csv"
    sleep "$sample_every"
  done
  is_booted "$phone" || { echo "IDLE result=sim_died" | tee "$out/idle.txt"; exit 0; }
  awk -F, -v cores="$cores" -v from=$((end - settle_seconds)) '
    $3 > peak { peak = $3 } $4 > swap { swap = $4 }
    $3 >= cores { above = $1 }
    $1 >= from { n++; if ($3 >= cores) high++; if ($3 > last) last = $3 }
    NR == 1 { start = $1 }
    END { printf "IDLE result=%s cores=%d peak_load1=%.1f last_window_max=%.1f last_window_samples=%d last_above_s=%d swap_max_mb=%.0f\n",
      (n > 0 && !high) ? "settled" : "not_settled", cores, peak, last, n, above ? above - start : 0, swap }' "$out/idle.csv" | tee "$out/idle.txt"
  xcrun simctl shutdown "$phone"
}

ui() {
  pick
  local bad=0 round
  for round in $(seq "$repeats"); do
    [ "$peers" = 1 ] || [ "$(jobs_ended)" != 1 ] || { echo "PARTNER_GONE round=$round"; exit 4; }
    cycle CYCLE "$round" iphone "$phone" || bad=$((bad + 1))
    cycle CYCLE "$round" ipad "$pad" || bad=$((bad + 1))
    [ $bad -lt $failures_allowed ] || { echo "STOPPED_EARLY failures=$bad round=$round"; exit 0; }
  done
}

hold() {
  [ "$peers" != 1 ] || exit 0
  pick
  local until=$(($(date +%s) + 3600)) extra=0
  while [ "$(steps_done ui)" != "$peers" ] && [ "$(date +%s)" -lt $until ]; do
    extra=$((extra + 1))
    cycle EXTRA $extra iphone "$phone"
  done
  exit 0
}

verdict() {
  local idle_result ok total
  idle_result=$(sed -nE 's/.*result=([a-z_]+).*/\1/p' "$out/idle.txt" 2>/dev/null)
  total=$(grep -c '^CYCLE ' "$out/cycles.txt" 2>/dev/null)
  ok=$(grep -c '^CYCLE .*result=ok ' "$out/cycles.txt" 2>/dev/null)
  count() { grep '^CYCLE ' "$out/cycles.txt" 2>/dev/null | grep -cE "result=($1) "; }
  echo "VERDICT cores=$cores idle=${idle_result:-missing} cycles=${total:-0}/$((repeats * 2)) ok=${ok:-0} sim_start_failures=$(count 'sim_start_failed|boot_timeout') timeouts=$(count 'boot_timeout|test_timeout') other_failures=$(count 'test_failed|no_test_ran')" | tee -a "$GITHUB_STEP_SUMMARY"
  [ "$idle_result" = settled ] && [ "${ok:-0}" = $((repeats * 2)) ]
}

"$1"
