#!/bin/bash
set -uo pipefail
w=$RUNNER_TEMP/real; mkdir -p "$w"; cd "$w"
cat > ca.cnf <<'C'
[req]
distinguished_name=dn
x509_extensions=v3
prompt=no
[dn]
CN=Test Root
[v3]
basicConstraints=critical,CA:true
keyUsage=critical,keyCertSign
C
cat > leaf.ext <<'C'
basicConstraints=critical,CA:false
keyUsage=critical,digitalSignature
extendedKeyUsage=critical,codeSigning
1.2.840.113635.100.6.1.4=critical,DER:0500
1.2.840.113635.100.6.1.7=critical,DER:0500
C
o=/usr/bin/openssl
$o req -x509 -newkey rsa:2048 -nodes -keyout ca.key -out ca.pem -days 2 -config ca.cnf 2>/dev/null
$o req -newkey rsa:2048 -nodes -keyout k.pem -out r.csr -subj "/UID=ABCDE12345/CN=Apple Distribution: Test Shop (ABCDE12345)/OU=ABCDE12345/O=Test Shop/C=US" 2>/dev/null
$o x509 -req -in r.csr -CA ca.pem -CAkey ca.key -CAcreateserial -days 2 -extfile leaf.ext -out c.pem 2>/dev/null
$o pkcs12 -export -inkey k.pem -in c.pem -certfile ca.pem -out c.p12 -passout pass:test
security create-keychain -p test t.keychain-db; security unlock-keychain -p test t.keychain-db; security set-keychain-settings -lut 21600 t.keychain-db
security import c.p12 -k t.keychain-db -P test -A -T /usr/bin/codesign; security set-key-partition-list -S apple-tool:,apple: -s -k test t.keychain-db >/dev/null
security list-keychains -d user -s t.keychain-db login.keychain-db
sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain ca.pem; echo "TRUST $?"
security find-identity -v -p codesigning
ent() { echo "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><dict><key>application-identifier</key><string>ABCDE12345.dev.example.shop</string><key>com.apple.developer.team-identifier</key><string>ABCDE12345</string><key>get-task-allow</key><false/><key>beta-reports-active</key><true/>$1</dict></plist>"; }
id=$(uuidgen); cert=$($o x509 -in c.pem -outform der | base64)
cat > p.plist <<P
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"><plist version="1.0"><dict><key>AppIDName</key><string>Shop</string><key>ApplicationIdentifierPrefix</key><array><string>ABCDE12345</string></array><key>CreationDate</key><date>2027-01-01T00:00:00Z</date><key>Platform</key><array><string>iOS</string></array><key>IsXcodeManaged</key><false/><key>DeveloperCertificates</key><array><data>$cert</data></array><key>Entitlements</key>$(ent '' | sed -e 's/.*<plist version="1.0">//' -e 's#</plist>##')<key>ExpirationDate</key><date>2027-12-01T00:00:00Z</date><key>Name</key><string>Shop Store</string><key>TeamIdentifier</key><array><string>ABCDE12345</string></array><key>TeamName</key><string>Test Shop</string><key>TimeToLive</key><integer>334</integer><key>UUID</key><string>$id</string><key>Version</key><integer>1</integer></dict></plist>
P
plutil -lint p.plist
for d in "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles" "$HOME/Library/MobileDevice/Provisioning Profiles"; do mkdir -p "$d"; $o smime -sign -in p.plist -signer c.pem -inkey k.pem -certfile ca.pem -outform der -nodetach -binary -out "$d/$id.mobileprovision"; done
echo 'int main(void){return 0;}' > m.c
one() {
  a=$1.xcarchive; app=$a/Products/Applications/Shop.app; mkdir -p "$app"
  xcrun --sdk iphoneos clang -target arm64-apple-ios18.0 m.c -o "$app/Shop"
  cat > "$app/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>dev.example.shop</string><key>CFBundleExecutable</key><string>Shop</string><key>CFBundleName</key><string>Shop</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleShortVersionString</key><string>1.0</string><key>CFBundleVersion</key><string>1</string><key>MinimumOSVersion</key><string>18.0</string><key>CFBundleSupportedPlatforms</key><array><string>iPhoneOS</string></array><key>DTPlatformName</key><string>iphoneos</string><key>UIDeviceFamily</key><array><integer>1</integer></array></dict></plist>
P
  ent "$2" > a.ent; codesign -f -s "Apple Distribution: Test Shop (ABCDE12345)" --keychain t.keychain-db --entitlements a.ent "$app"
  cat > "$a/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>ApplicationProperties</key><dict><key>ApplicationPath</key><string>Applications/Shop.app</string><key>Architectures</key><array><string>arm64</string></array><key>CFBundleIdentifier</key><string>dev.example.shop</string><key>CFBundleShortVersionString</key><string>1.0</string><key>CFBundleVersion</key><string>1</string><key>SigningIdentity</key><string>Apple Distribution: Test Shop (ABCDE12345)</string><key>Team</key><string>ABCDE12345</string></dict><key>ArchiveVersion</key><integer>2</integer><key>CreationDate</key><date>2027-01-02T00:00:00Z</date><key>Name</key><string>Shop</string><key>SchemeName</key><string>Shop</string></dict></plist>
P
  cat > o.plist <<P
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>method</key><string>app-store-connect</string><key>destination</key><string>export</string><key>signingStyle</key><string>manual</string><key>teamID</key><string>ABCDE12345</string><key>signingCertificate</key><string>Apple Distribution</string><key>provisioningProfiles</key><dict><key>dev.example.shop</key><string>Shop Store</string></dict><key>uploadSymbols</key><false/><key>manageAppVersionAndBuildNumber</key><false/></dict></plist>
P
  echo "== REAL $1"; xcodebuild -exportArchive -archivePath "$a" -exportPath "out-$1" -exportOptionsPlist o.plist > said.out 2> said.err; echo "REAL $1 exit=$?"
  tail -5 said.out; cat said.err; ls "out-$1" 2>/dev/null
}
one matches ''
one app-lacks '<key>com.apple.developer.healthkit</key><true/>'
exit 0
