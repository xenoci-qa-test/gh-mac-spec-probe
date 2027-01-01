cd probe/cmo
swift --version
for round in $(seq 1 15); do
  rm -rf .build
  if ! swift build -c release > ../build.log 2>&1; then
    echo "crashed in round $round"
    cat ../build.log
    exit 1
  fi
done
echo "no crash in 15 rounds, running once with the SIL verifier"
rm -rf .build
swift build -c release -Xswiftc -Xfrontend -Xswiftc -sil-verify-all
