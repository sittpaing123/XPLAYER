#!/usr/bin/env bash
# Generates android/ + ios/ folders around the existing lib/ and patches network permissions.
set -e
if [ ! -d android ]; then
  mkdir -p /tmp/xp_bak && cp -r lib pubspec.yaml /tmp/xp_bak/
  flutter create --project-name xtream_player --org com.example --platforms android,ios .
  rm -rf lib test && cp -r /tmp/xp_bak/lib lib && cp /tmp/xp_bak/pubspec.yaml pubspec.yaml
fi
python3 - <<'PY'
p='android/app/src/main/AndroidManifest.xml'
s=open(p).read()
if 'android.permission.INTERNET' not in s:
    s=s.replace('<application','<uses-permission android:name="android.permission.INTERNET"/>\n    <application',1)
if 'usesCleartextTraffic' not in s:
    s=s.replace('<application','<application android:usesCleartextTraffic="true"',1)
open(p,'w').write(s)
p='ios/Runner/Info.plist'
s=open(p).read()
if 'NSAppTransportSecurity' not in s:
    s=s.replace('</dict>\n</plist>','<key>NSAppTransportSecurity</key><dict><key>NSAllowsArbitraryLoads</key><true/></dict>\n</dict>\n</plist>')
open(p,'w').write(s)
PY
flutter pub get
