#!/bin/sh
# Arma la APK del prototipo sin Gradle, con las herramientas del SDK de Android.
# Uso: sh armar-apk.sh   (deja BatallaDeLaQuincena.apk en la carpeta de arriba)
set -e
cd "$(dirname "$0")"
SDK="${ANDROID_HOME:-$LOCALAPPDATA/Android/Sdk}"
BT="$SDK/build-tools/36.0.0"
JAR="$SDK/platforms/android-36/android.jar"
OUT=build
rm -rf "$OUT"; mkdir -p "$OUT/classes" "$OUT/dex" "$OUT/assets"
sh ../fuente/armar.sh
cp ../index.html ../manrope.ttf "$OUT/assets/"
"$BT/aapt2" compile --dir res -o "$OUT/res.zip"
"$BT/aapt2" link -o "$OUT/app.unaligned.apk" -I "$JAR" --manifest AndroidManifest.xml -A "$OUT/assets" --min-sdk-version 24 --target-sdk-version 34 "$OUT/res.zip"
javac -nowarn -source 11 -target 11 -cp "$JAR" -d "$OUT/classes" src/com/dinex/batalla/MainActivity.java
"$BT/d8.bat" --lib "$JAR" --min-api 24 --output "$OUT/dex" "$OUT"/classes/com/dinex/batalla/*.class
(cd "$OUT/dex" && python -c "import zipfile;z=zipfile.ZipFile('../app.unaligned.apk','a',zipfile.ZIP_DEFLATED);z.write('classes.dex');z.close()")
"$BT/zipalign" -f -p 4 "$OUT/app.unaligned.apk" "$OUT/app.aligned.apk"
"$BT/apksigner.bat" sign --ks "$HOME/.android/debug.keystore" --ks-pass pass:android --key-pass pass:android --ks-key-alias androiddebugkey --out ../BatallaDeLaQuincena.apk "$OUT/app.aligned.apk"
"$BT/apksigner.bat" verify ../BatallaDeLaQuincena.apk && echo "APK lista: BatallaDeLaQuincena.apk"
