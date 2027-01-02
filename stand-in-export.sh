#!/bin/bash
while [ $# -gt 0 ]; do [ "$1" != -exportPath ] || out=$2; shift; done
mkdir -p "$out"; cp "$BUILT_IPA" "$out/Shop.ipa"; echo "** EXPORT SUCCEEDED **"
