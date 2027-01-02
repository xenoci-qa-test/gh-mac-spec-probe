#!/bin/bash
set -euo pipefail
root=$PWD; work=$RUNNER_TEMP/ipas; mkdir -p "$work" "$work/tools"; cd "$work"
cat > openssl.cnf <<'C'
[req]
distinguished_name=dn
x509_extensions=v3
prompt=no
[dn]
CN=Test Signer
[v3]
basicConstraints=critical,CA:false
keyUsage=critical,digitalSignature
extendedKeyUsage=critical,codeSigning
C
/usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -keyout k.pem -out c.pem -days 2 -config openssl.cnf 2>/dev/null
rights() { cat <<P
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"><plist version="1.0"><dict><key>application-identifier</key><string>ABCDE12345.$1</string><key>com.apple.developer.team-identifier</key><string>ABCDE12345</string><key>get-task-allow</key><false/>$2</dict></plist>
P
}
profile() { rights "$1" '' > allowed.plist; /usr/bin/plutil -create xml1 profile.plist; /usr/bin/plutil -insert Entitlements -json "$(/usr/bin/plutil -convert json -o - allowed.plist)" profile.plist; /usr/bin/plutil -insert ExpirationDate -date 2030-01-01T00:00:00Z profile.plist
/usr/bin/openssl smime -sign -in profile.plist -signer c.pem -inkey k.pem -outform der -nodetach -binary -out "$2/embedded.mobileprovision"; }
echo 'int main(void){return 0;}' > m.c
xcrun --sdk iphoneos clang -target arm64-apple-ios18.0 m.c -o program
bundle() { mkdir -p "$1"; cp program "$1/$2"; /usr/bin/plutil -create xml1 "$1/Info.plist"; /usr/bin/plutil -insert CFBundleIdentifier -string "$3" "$1/Info.plist"; /usr/bin/plutil -insert CFBundleExecutable -string "$2" "$1/Info.plist"; /usr/bin/plutil -insert CFBundlePackageType -string "$4" "$1/Info.plist"; profile "$3" "$1"; }
ipa() {
  rm -rf Payload; app=Payload/Shop.app
  bundle "$app" Shop dev.example.shop APPL
  bundle "$app/PlugIns/ShopWidget.appex" ShopWidget dev.example.shop.widget XPC!
  rights dev.example.shop.widget "$3" > widget.ent; rights dev.example.shop "$2" > app.ent
  codesign -f -s - --entitlements widget.ent "$app/PlugIns/ShopWidget.appex"
  codesign -f -s - --entitlements app.ent "$app"
  zip -qry "$1.ipa" Payload
}
ipa app-lacks '<key>com.apple.developer.healthkit</key><true/>' ''
ipa widget-lacks '' '<key>com.apple.developer.siri</key><true/>'
ipa matches '' ''
cp "$root/stand-in-export.sh" tools/xcodebuild; chmod +x tools/xcodebuild
ls -l *.ipa
