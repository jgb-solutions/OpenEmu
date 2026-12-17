#!/bin/zsh
# Build OpenEmu natively for Apple Silicon (arm64), ad-hoc signed, for personal use.
# Run from anywhere after: git clone --recursive -b arm64-local-build https://github.com/jgb-solutions/OpenEmu.git
set -e
HERE=${0:A:h}
ROOT=${HERE:h:h}
cd "$ROOT"

# 1. Xcode 26+ ships the Metal compiler separately; the shaders need it.
xcodebuild -showComponent MetalToolchain | grep -q 'Status: installed' || xcodebuild -downloadComponent MetalToolchain

# 2. Patch the submodules (each patch is skipped if it is already applied).
for m in OpenEmu-Shaders Nestopia OpenEmuKit Mupen64Plus; do
  if git -C "$m" apply --check "$HERE/patches/$m.patch" 2>/dev/null; then
    git -C "$m" apply "$HERE/patches/$m.patch" && echo "patched $m"
  else
    echo "skip $m (already patched or changed upstream)"
  fi
done

# 3. GLideN64 bundles Windows .a files that the new linker rejects; move them aside so the system zlib is used.
LIB=Mupen64Plus/GLideN64/src/GLideNHQ/lib
if ls $LIB/*.a >/dev/null 2>&1; then mkdir -p $LIB/non-mac && mv $LIB/*.a $LIB/non-mac/; fi

# 4. Build. nice + 4 jobs keep the Mac usable. Cores are installed into ~/Library/Application Support/OpenEmu/Cores.
DD=${DERIVED_DATA:-$ROOT/../OpenEmu-DerivedData}
nice -n 15 xcodebuild -workspace OpenEmu.xcworkspace -scheme "OpenEmu + Cores" -configuration Release \
  -derivedDataPath "$DD" -jobs ${JOBS:-4} -xcconfig "$HERE/arm64-local.xcconfig" \
  -IDEBuildingContinueBuildingAfterErrors=YES build

echo "App: $DD/Build/Products/Release/OpenEmu.app"
