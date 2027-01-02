#!/bin/bash
set -euo pipefail
work=$RUNNER_TEMP/ipas; check=$HOME/.xenobox/signing-check/bin
export PATH="${PATH/$check/$check:$work/tools}" BUILT_IPA="$work/$1.ipa"
echo "USES $(command -v xcodebuild)"
code=0; xcodebuild -exportArchive -archivePath Shop.xcarchive -exportPath "$work/out-$1" > said.out 2> said.err || code=$?
echo "CASE $1 exit=$code out_lines=$(wc -l < said.out | tr -d ' ') check_lines=$(wc -l < said.err | tr -d ' ')"
cat said.out; cat said.err >&2
