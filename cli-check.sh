#!/usr/bin/env bash
set -euo pipefail
wanted=$1 version=$2
cd "$(mktemp -d)"
echo '{"private":true}' > package.json
for pause in 10 20 40 80 160 0; do
  npm install --no-audit --no-fund --prefer-online "xenobox@$wanted" && got=$(node_modules/.bin/xenobox --version | tr -d '\r') || got='nothing'
  [ "$got" != "xenobox $version" ] || break
  [ "$pause" != 0 ] || { echo "::error::xenobox@$wanted is $got, not $version"; exit 1; }
  sleep "$pause"
done
commands=$(node_modules/.bin/xenobox --help | tr -d '\r' | awk '/^Commands:/ { listed = 1; next } listed && !NF { exit } listed && $1 != "help" { print $1 }')
[ "$(wc -w <<< "$commands")" -gt 9 ] || { echo "::error::xenobox --help lists too few commands: $commands"; exit 1; }
for command in $commands; do
  node_modules/.bin/xenobox "$command" --help > /dev/null || { echo "::error::xenobox $command --help failed"; exit 1; }
done
echo "xenobox@$wanted is $version, $(wc -w <<< "$commands") commands answer on $(uname -sm)"
