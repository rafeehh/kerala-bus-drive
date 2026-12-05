#!/bin/bash
# Builds kerala-bus-drive.apk without Gradle.
set -euo pipefail
cd "$(dirname "$0")"

export JAVA_HOME="${JAVA_HOME:-$HOME/jdk}"
export PATH="$JAVA_HOME/bin:$PATH"
SDK="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/android-sdk}}"
BT="$SDK/build-tools/34.0.0"
JAR="$SDK/platforms/android-34/android.jar"

# assemble the web assets from the repo root
mkdir -p assets/lib/utils
cp -f ../index.html assets/index.html
cp -f ../lib/three.module.js assets/lib/three.module.js
cp -f ../lib/utils/BufferGeometryUtils.js assets/lib/utils/BufferGeometryUtils.js

rm -rf out gen && mkdir -p out gen

echo "== resources"
"$BT/aapt2" compile --dir res -o out/res.zip
"$BT/aapt2" link -o out/base.apk -I "$JAR" \
  --manifest AndroidManifest.xml -A assets --java gen \
  --min-sdk-version 24 --target-sdk-version 34 --version-code 1 --version-name 1.0 \
  out/res.zip

echo "== java"
javac --release 8 -nowarn -classpath "$JAR" -d out/classes \
  $(find src gen -name '*.java')

echo "== dex"
mkdir -p out/dex
"$BT/d8" --lib "$JAR" --min-api 24 --output out/dex $(find out/classes -name '*.class')
(cd out/dex && zip -q -X ../base.apk classes.dex)

echo "== align + sign"
"$BT/zipalign" -f -p 4 out/base.apk out/aligned.apk
if [ ! -f kerala.keystore ]; then
  keytool -genkeypair -keystore kerala.keystore -alias kerala -storepass kerala123 \
    -keypass kerala123 -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Kerala Bus Drive, O=Freebuff, C=IN" >/dev/null 2>&1
fi
"$BT/apksigner" sign --ks kerala.keystore --ks-pass pass:kerala123 \
  --key-pass pass:kerala123 --out out/kerala-bus-drive.apk out/aligned.apk
"$BT/apksigner" verify --print-certs out/kerala-bus-drive.apk | head -4
ls -lh out/kerala-bus-drive.apk
