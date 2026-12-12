#!/bin/bash
# Android 11 lite GSI build. Env: WORK, VARIANT, AOSP_TAG, APPLY_MODS
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="${WORK:-$HOME/gsi}"
VARIANT="${VARIANT:-treble_a64_bvN}"
AOSP_TAG="${AOSP_TAG:-android-11.0.0_r48}"
APPLY_MODS="${APPLY_MODS:-true}"
BRANCH="${TREBLE_BRANCH:-android-11.0}"
MANIFEST_URL="${MANIFEST_URL:-https://github.com/phhusson/treble_manifest}"
PATCHES_URL="${PATCHES_URL:-https://github.com/phhusson/treble_patches}"
EXPERIMENTS_URL="${EXPERIMENTS_URL:-https://github.com/phhusson/treble_experimentations}"
JOBS="$(nproc)"
case "$VARIANT" in treble_a64_*|treble_arm_*) export FLY_ABI=armeabi-v7a;; *) export FLY_ABI=arm64-v8a;; esac

mkdir -p "$WORK/release" && cd "$WORK"
exec > >(tee -a "$WORK/release/build.log") 2>&1

echo "==> repo init ($AOSP_TAG)"
repo init -u https://android.googlesource.com/platform/manifest -b "$AOSP_TAG" --depth=1

echo "==> treble local manifest ($BRANCH)"
rm -rf .repo/local_manifests
git clone "$MANIFEST_URL" .repo/local_manifests -b "$BRANCH"
# patches are applied by hand, so don't let the manifest replace AOSP projects
rm -f .repo/local_manifests/replace.xml

echo "==> repo sync"
repo sync -c -j"$JOBS" --force-sync --no-clone-bundle --no-tags || repo sync -c -j4 --force-sync --no-clone-bundle --no-tags

echo "==> fetch treble patches + apply script"
rm -rf patches treble_experimentations
git clone "$PATCHES_URL" patches -b "$BRANCH"
git clone "$EXPERIMENTS_URL" treble_experimentations

echo "==> generate treble targets"
rm -f device/*/sepolicy/common/private/genfs_contexts
( cd device/phh/treble && git clean -fdx && { [ -f phh.mk ] && bash generate.sh phh || bash generate.sh; } )

echo "==> apply treble patches"
bash treble_experimentations/apply-patches.sh patches 2>&1 | tee release/patches.log || true

if [ "$APPLY_MODS" = "true" ]; then
  echo "==> FlyOS customisation"
  bash "$REPO_ROOT/scripts/flyos.sh" "$WORK" "$REPO_ROOT"
fi

echo "==> build $VARIANT"
export USE_CCACHE=1 CCACHE_EXEC=/usr/bin/ccache CCACHE_DIR="$HOME/.ccache"
ccache -M 20G || true
export LC_ALL=C
set +u
# shellcheck disable=SC1091
. build/envsetup.sh
set -u
lunch "${VARIANT}-userdebug"
BN="$(date +%y%m%d)"
make WITHOUT_CHECK_API=true RELAX_USES_LIBRARY_CHECK=true BUILD_NUMBER="$BN" installclean
make WITHOUT_CHECK_API=true RELAX_USES_LIBRARY_CHECK=true BUILD_NUMBER="$BN" -j"$JOBS" systemimage

echo "==> package"
IMG="$OUT/system.img"
cp "$IMG" "release/FlyOS-${VARIANT}-${BN}.img"
xz -T0 -6 "release/FlyOS-${VARIANT}-${BN}.img"
repo manifest -r > release/manifest.xml
ls -lh release
