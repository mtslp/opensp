#!/bin/sh
# Build PRO8 4v-1x: four voices, 1x oversampling, calibration constants constexpr.
#
#   ./build.sh /path/to/work
#
# Needs the unit toolchain image (GCC 11.4 + the Debian wheezy sysroot, glibc 2.13). A distro cross
# compiler links against a newer glibc and the unit cannot load the result ("could not start").
set -eu

here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
work=${1:-$PWD}

cd "$work"
[ -d PRO8-SP16 ]   || git clone --depth 1 https://github.com/hdslave/PRO8-SP16
[ -d sp16plugins ] || git clone --depth 1 https://github.com/hdslave/sp16plugins

cd PRO8-SP16
git apply "$here/0000-constexpr-constants.patch"
git apply "$here/0001-four-voices-1x.patch"

docker run --rm -v "$work:/work" -w /work/PRO8-SP16 sp16-toolchain:gcc11-egl bash -c '
    export PATH=/opt/sp16/toolchain/bin:$PATH
    cmake -S sp16 -B build/sp16-unit -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -DSP16PLUGINS_SDK=/work/sp16plugins \
        -DCMAKE_TOOLCHAIN_FILE=/work/sp16plugins/template/cmake/sp16plugins-unit.cmake
    cmake --build build/sp16-unit
'

echo
echo "Built: $work/PRO8-SP16/build/sp16-unit/PRO8.clap"
echo "Check: strings -a build/sp16-unit/PRO8.clap | grep -o 'GLIBC_[0-9.]*' | sort -uV   (expect GLIBC_2.4)"
