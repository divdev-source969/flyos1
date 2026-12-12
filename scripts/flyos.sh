#!/bin/bash
# FlyOS customisation: apps, branding, removals, blur/QS/flagship animations, cherry-picks, local patches
set -euo pipefail
WORK="$1"; REPO_ROOT="$2"
cd "$WORK"
mkdir -p release

echo "--> install vendor/flyos"
rm -rf vendor/flyos && cp -r "$REPO_ROOT/flyos" vendor/flyos
bash "$REPO_ROOT/scripts/build-iconpack.sh" "$WORK/vendor/flyos/apps"
bash "$REPO_ROOT/scripts/fetch-apps.sh" "$WORK/vendor/flyos/apps"

echo "--> drop other boot animations that would clash"
grep -rln 'media/bootanimation.zip' device/phh vendor --include=*.mk 2>/dev/null | grep -v '^vendor/flyos/' | while read -r f; do
  sed -i -E '/product\/media\/bootanimation\.zip|COPY_OUT_PRODUCT\)\/media\/bootanimation\.zip/d' "$f" || true
done

echo "--> remove AOSP packages"
FILES=$(find build/make/target/product device/phh vendor -name '*.mk' -not -path 'vendor/flyos/*' 2>/dev/null)
grep -vE '^\s*(#|$)' "$REPO_ROOT/config/remove-packages.txt" | while read -r name; do
  N="$name" perl -pi -e '
    s/^(\s*PRODUCT_PACKAGES\s*\+=\s*)\Q$ENV{N}\E\s*$/$1\n/;
    s/^\s*\Q$ENV{N}\E(\s*\\)?\s*$/(defined $1 ? $1 : "")."\n"/e;
  ' $FILES
done

echo "--> branding + inherit flyos.mk"
for mk in device/phh/treble/treble_*.mk; do
  [ -f "$mk" ] || continue
  sed -i -E 's/^PRODUCT_MODEL.*/PRODUCT_MODEL := FlyOS GSI/' "$mk"
  if ! grep -q 'vendor/flyos/flyos.mk' "$mk"; then
    printf '\n$(call inherit-product, vendor/flyos/flyos.mk)\n' >> "$mk"
  fi
done

echo "--> iOS 16 / XOS 14 Fake Blur + Translucent Shade in SystemUI"
SC=frameworks/base/packages/SystemUI/src/com/android/systemui/statusbar/phone/ScrimController.java
if [ -f "$SC" ]; then
  if grep -q 'BUSY_SCRIM_ALPHA = 1f' "$SC"; then
    sed -i 's/BUSY_SCRIM_ALPHA = 1f/BUSY_SCRIM_ALPHA = 0.72f/' "$SC"
    echo "ScrimController BUSY_SCRIM_ALPHA patched to 0.72f"
  else
    echo "WARN: BUSY_SCRIM_ALPHA = 1f not found in ScrimController.java" | tee -a release/flyos-warnings.log
  fi
else
  echo "WARN: ScrimController.java not found" | tee -a release/flyos-warnings.log
fi

echo "--> Flagship default animation scales in SettingsProvider"
DEFAULTS_XML=frameworks/base/packages/SettingsProvider/res/values/defaults.xml
if [ -f "$DEFAULTS_XML" ]; then
  sed -i -E 's/(def_window_animation_scale">)[^<]+/\10.85/' "$DEFAULTS_XML" || true
  sed -i -E 's/(def_window_transition_scale">)[^<]+/\10.85/' "$DEFAULTS_XML" || true
  sed -i -E 's/(def_animator_duration_scale">)[^<]+/\10.85/' "$DEFAULTS_XML" || true
  echo "SettingsProvider animation scales set to 0.85"
fi

echo "--> cherry-picks"
STRICT="${STRICT:-false}"
while IFS='|' read -r dir url sha; do
  [[ -z "${dir// }" || "$dir" =~ ^[[:space:]]*# ]] && continue
  echo "pick $sha -> $dir"
  if ! ( cd "$dir" && git fetch --quiet "$url" "$sha" && git cherry-pick FETCH_HEAD ); then
    ( cd "$dir" && git cherry-pick --abort ) 2>/dev/null || true
    echo "FAILED: $dir $url $sha" | tee -a release/cherry-fail.log
    [ "$STRICT" = true ] && exit 1
  fi
done < "$REPO_ROOT/config/cherry-picks.txt"

echo "--> local patches"
shopt -s nullglob
for p in "$REPO_ROOT"/patches/local/*.patch; do
  target="frameworks/base"
  [ -f "${p%.patch}.target" ] && target="$(head -n1 "${p%.patch}.target")"
  echo "apply $(basename "$p") -> $target"
  ( cd "$target" && git apply --3way "$p" ) || { echo "PATCH FAILED: $p"; exit 1; }
done
