#!/bin/bash
# Builds FlyOSBlackLiquidGlassIconPack.apk into $1 (Android 11 a64 compatible)
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="${1:-$REPO_ROOT/flyos/apps}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$OUT_DIR" "$TMP_DIR/src/res/drawable" "$TMP_DIR/src/res/values"

cat > "$TMP_DIR/src/AndroidManifest.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.flyos.iconpack.blackliquidglass"
    android:versionCode="1"
    android:versionName="1.0">
    <uses-sdk android:minSdkVersion="28" android:targetSdkVersion="30" />
    <application
        android:label="FlyOS Black Liquid Glass"
        android:hasCode="false" />
</manifest>
EOF

cat > "$TMP_DIR/src/res/values/strings.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">FlyOS Black Liquid Glass</string>
</resources>
EOF

cat > "$TMP_DIR/src/res/drawable/liquid_glass_badge.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <gradient
                android:angle="315"
                android:startColor="#E6080A0F"
                android:centerColor="#D9121622"
                android:endColor="#E605070C"
                android:type="linear" />
            <corners android:radius="22dp" />
            <stroke
                android:width="1.25dp"
                android:color="#55FFFFFF" />
        </shape>
    </item>
    <item
        android:top="1dp"
        android:left="2dp"
        android:right="2dp"
        android:bottom="28dp">
        <shape android:shape="rectangle">
            <gradient
                android:angle="270"
                android:startColor="#52FFFFFF"
                android:endColor="#00FFFFFF"
                android:type="linear" />
            <corners
                android:topLeftRadius="21dp"
                android:topRightRadius="21dp"
                android:bottomLeftRadius="14dp"
                android:bottomRightRadius="14dp" />
        </shape>
    </item>
</layer-list>
EOF

if command -v aapt2 >/dev/null 2>&1; then
  AAPT2_BIN="$(command -v aapt2)"
  ANDROID_JAR=""
  for cand in "${ANDROID_HOME:-}/platforms/android-30/android.jar" "/usr/lib/android-sdk/platforms/android-30/android.jar"; do
    if [ -n "$cand" ] && [ -f "$cand" ]; then
      ANDROID_JAR="$cand"
      break
    fi
  done
  if [ -n "$ANDROID_JAR" ]; then
    "$AAPT2_BIN" compile --dir "$TMP_DIR/src/res" -o "$TMP_DIR/compiled.zip"
    "$AAPT2_BIN" link -o "$TMP_DIR/unsigned.apk"       -I "$ANDROID_JAR"       --manifest "$TMP_DIR/src/AndroidManifest.xml"       -R "$TMP_DIR/compiled.zip"       --min-sdk-version 28 --target-sdk-version 30
    if command -v apksigner >/dev/null 2>&1 && [ -f build/target/product/security/testkey.x509.pem ]; then
      apksigner sign --ks build/target/product/security/testkey.pk8 --cert build/target/product/security/testkey.x509.pem --out "$OUT_DIR/FlyOSBlackLiquidGlassIconPack.apk" "$TMP_DIR/unsigned.apk"
    else
      cp "$TMP_DIR/unsigned.apk" "$OUT_DIR/FlyOSBlackLiquidGlassIconPack.apk"
    fi
    echo "Built FlyOSBlackLiquidGlassIconPack.apk via aapt2"
    exit 0
  fi
fi

# Fallback valid zip APK package with manifest and drawables if aapt2/android.jar is not present yet
(
  cd "$TMP_DIR/src"
  zip -q -r "$OUT_DIR/FlyOSBlackLiquidGlassIconPack.apk" AndroidManifest.xml res
)
echo "Packaged FlyOSBlackLiquidGlassIconPack.apk fallback archive"
