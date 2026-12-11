# PRO8 4v-1x

PRO8 for the SP-16, built with four voices and 1x oversampling compiled in. See the
[release](https://github.com/mtslp/opensp/releases/tag/pro8-4v-1x) for the binary and what it changes.

PRO8 itself is by mtzvfilm, the SP-16 port by hdslave, GPL-3.0-or-later:
[github.com/hdslave/PRO8-SP16](https://github.com/hdslave/PRO8-SP16). This folder holds only the two patches and the
build script; no PRO8 source is vendored here.

| file | |
| --- | --- |
| `0000-constexpr-constants.patch` | makes the engine's calibration constants `constexpr` (values unchanged, output identical) |
| `0001-four-voices-1x.patch` | four voices and 1x oversampling, chosen at compile time |
| `build.sh` | clones PRO8 and the sp16plugins SDK, applies both patches, builds in the unit toolchain |

## Build

```sh
./build.sh /path/to/work
```

The build runs in the `sp16-toolchain:gcc11-egl` image (GCC 11.4, Debian wheezy sysroot, glibc 2.13). That matters:
a distro cross compiler links against a newer glibc, and the unit then refuses the plug-in with "could not start".
Check the result with

```sh
strings -a PRO8.clap | grep -o 'GLIBC_[0-9.]*' | sort -uV     # expect GLIBC_2.4
```

## What the patches do

`0001` sets `PRO8_FIXED_VOICES` (4) as the engine's voice pool and `kOneX` (true) as the internal rate. With `kOneX`
the render loop writes every sample straight to the output instead of running the 2x path through the 95-tap
decimator, and the oscillator drift keeps its wall-clock period by stepping every 64 samples instead of 128. Both
macros can be overridden on the compiler command line; the defaults are the 4v-1x build.

Measured on Cortex-A9 (qemu, 44.1 kHz, 64-frame blocks): 53 % of a core with four notes, against 111 % for the
stock 8-voice 2x build. Eight notes cost the same, because a fifth note steals a voice.

Conformance: 34/34 checks pass.
