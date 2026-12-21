#!/bin/bash
# Unofficial iPad source port. GPL-3.0. Run on macOS with full Xcode.
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
[[ $# == 2 ]] || fail 'Usage: bash setup.sh "/path/to/Bosman.app" com.example.uniqueid'
here=$(cd "$(dirname "$0")" && pwd -P)
game="$1/Contents/Resources/game"
[[ -f "$game/cm0102.exe" && -d "$game/Seasons" ]] || fail 'Select the .app inside the mounted Bosman 0.6.0 disk image.'
[[ "$2" =~ ^[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$ ]] || fail 'Supply a unique reverse-domain bundle identifier.'
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
for tool in git python3 xcodebuild xcrun; do
    command -v "$tool" >/dev/null || fail "Missing $tool"
done
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-path
python3 -c 'import sys; sys.exit(sys.version_info < (3,9))' || fail 'Python 3.9 or later required'
parent="${IPAD_BUILD_ROOT:-$HOME/Developer/CM0102-iPad}"
mkdir -p "$parent"
parent=$(cd "$parent" && pwd -P)
case "$parent/" in "$here/"*) fail 'Choose a build folder outside the public source folder.';; esac
build=$(mktemp -d "$parent/build.XXXXXXXX")
echo "Private build folder: $build"
checkout() {
    git init -q "$1"
    git -C "$1" fetch --depth 1 "$2" "$3"
    git -C "$1" checkout -q --detach FETCH_HEAD
    [[ $(git -C "$1" rev-parse HEAD) == "$3" ]] || fail "Unexpected revision in $1"
    git -C "$1" apply --check "$4"
    git -C "$1" apply "$4"
}
repo="$build/bosman"
checkout "$repo" https://github.com/maxevans60/cm0102-bosman-edition.git c9b98e416d43f620a8bdaa1dcd6d84020bcdb53a "$here/ipad.patch"
mkdir -p "$repo/ios"
cp "$here/Info.plist.in" "$repo/ios/"
python3 "$here/import_data.py" "$game" "$repo"
base="$repo/build/ios"
data="$base/private-data"
python3 "$repo/tools/clean_files/make_clean_files.py" --check "$data/game"
checkout "$build/SDL2" https://github.com/libsdl-org/SDL.git 5d249570393f7a37e037abf22cd6012a4cc56a71 "$here/sdl-uikit.patch"
python3 -m venv "$build/venv"
py="$build/venv/bin/python"
"$py" -m pip install --only-binary=:all: capstone==5.0.9 cmake==3.31.10
"$py" -I -c 'import capstone'
"$build/venv/bin/cmake" -S "$repo" -B "$base/xcode" -G Xcode \
    -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphoneos \
    -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=17.0 \
    -DCM0102_IOS=ON -DCM0102_SDL2_SOURCE_DIR="$build/SDL2" \
    -DCM0102_EXE="$data/game/cm0102.exe" -DCM0102_GAME_DIR="$data/game" \
    -DCM0102_IPAD_SEASONS_DIR="$data/Seasons" \
    -DCM0102_IOS_BUNDLE_ID="$2" -DRECOMP_PYTHON="$py"
project="$base/xcode/cm0102-mac.xcodeproj"
echo "Open $project and select cm0102_recomp and your iPad."
if [[ "${NO_OPEN:-0}" != 1 ]]; then open "$project"; fi
