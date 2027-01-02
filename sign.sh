set -u
openssl() { /usr/bin/openssl "$@"; }
KIND=$1
W=$(mktemp -d); cd "$W"
K="$W/build.keychain-db"; PW=probe
printf '[req]\ndistinguished_name=d\n[d]\n[ca]\nbasicConstraints=critical,CA:true\nkeyUsage=critical,keyCertSign\n[leaf]\nbasicConstraints=critical,CA:false\nkeyUsage=critical,digitalSignature\nextendedKeyUsage=critical,codeSigning\n' > c.cnf
self() { openssl req -x509 -newkey rsa:2048 -nodes -keyout "$1.key" -out "$1.pem" -days 30 -subj "/CN=$2" -config c.cnf -extensions "$3" 2>/dev/null; }
issue() { openssl req -newkey rsa:2048 -nodes -keyout "$1.key" -out "$1.csr" -subj "/CN=$2" -config c.cnf 2>/dev/null; openssl x509 -req -in "$1.csr" -CA "$4.pem" -CAkey "$4.key" -CAcreateserial -out "$1.pem" -days 30 -extfile c.cnf -extensions "$3" 2>/dev/null; }
case "$KIND" in
  chain*) self root "Probe Root" ca; issue mid "Probe Intermediate" ca root; issue leaf "Probe Developer" leaf mid ;;
  *) self leaf "Probe Developer" leaf ;;
esac
openssl pkcs12 -export -inkey leaf.key -in leaf.pem -out leaf.p12 -passout pass:$PW -name "Probe Developer"
security create-keychain -p $PW "$K"; security set-keychain-settings -lut 3600 "$K"; security unlock-keychain -p $PW "$K"
security import leaf.p12 -k "$K" -P $PW -T /usr/bin/codesign > /dev/null
security list-keychains -d user -s "$K" login.keychain-db
case "$KIND" in
  *-noacl) ;;
  *) security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k $PW "$K" > /dev/null ;;
esac
case "$KIND" in *-locked) security lock-keychain "$K" ;; esac
mkdir -p Probe.app/Contents/MacOS; cp /bin/echo Probe.app/Contents/MacOS/Probe
printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>dev.probe.app</string><key>CFBundleExecutable</key><string>Probe</string></dict></plist>' > Probe.app/Contents/Info.plist
SHA=$(openssl x509 -in leaf.pem -noout -fingerprint -sha1 | cut -d= -f2 | tr -d :)
perl -e 'alarm 60; exec @ARGV' codesign --force --sign "$SHA" --keychain "$K" Probe.app; CODE=$?
security delete-keychain "$K"; security list-keychains -d user -s login.keychain-db
exit $CODE
