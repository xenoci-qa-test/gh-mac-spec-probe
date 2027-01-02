#!/bin/bash
sw_vers; /usr/bin/xcodebuild -version; command -v xcodebuild
cd "$HOME/.xenobox/signing-check"; for f in exported.mjs check.mjs needs.mjs bin/xcodebuild; do echo "INSTALLED $(shasum -a 256 "$f")"; done
