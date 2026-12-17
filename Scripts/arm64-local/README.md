# Native Apple Silicon build (personal, ad-hoc signed)

OpenEmu 2.4.1 ships Intel-only and runs under Rosetta. This branch builds it natively for arm64 with Xcode 27.3 on macOS 27.2, signed "Sign to Run Locally" (no Developer ID). Base: upstream `master` at `1d2051046` (2025-10-22).

```sh
git clone --recursive -b arm64-local-build https://github.com/jgb-solutions/OpenEmu.git
OpenEmu/Scripts/arm64-local/build.sh
```

A full build takes about 5 minutes on an M-series Mac mini (4 jobs) and uses about 7.5 GB (5.6 GB build cache, 1 GB source, 0.9 GB Metal Toolchain). The app is about 57 MB.

## What it changes

- `arm64-local.xcconfig` (build settings, passed with `-xcconfig`): arm64 only, ad-hoc signing, no hardened runtime (so cores need no JIT entitlements), deployment target 12.0 (the lowest Xcode 27 accepts), warnings not treated as errors, and the new clang errors (narrowing, enum-compare, …) turned back into warnings.
- `patches/OpenEmu-Shaders.patch`: ZIPFoundation's `development` branch no longer exists; depend on 0.9.x releases (upstream PR OpenEmu/OpenEmu-Shaders#12).
- `patches/OpenEmuKit.patch`: use `GameAudio2` only; `GameAudio` is obsoleted at macOS 11 (OpenEmu/OpenEmuKit#10).
- `patches/Nestopia.patch`: `return nil` instead of `NO` from a method returning `NSData *` (NESGameCore.mm:502). Not in an upstream PR yet; reported on OpenEmu/Nestopia-Core#10.
- `patches/Mupen64Plus.patch`: on arm64 use the cached interpreter instead of the pure interpreter (much faster, no JIT). Not verified in play yet.
- `build.sh` also moves GLideN64's bundled Windows `.a` libraries aside so the linker uses the system zlib (OpenEmu/Mupen64Plus-Core#48 does the same by dropping the search path).

## Cores

Built for arm64: Atari800, BSNES, Bliss, CrabEmu, FCEU, Gambatte, GenesisPlus, JollyCV, Mednafen, Mupen64Plus, Nestopia, O2EM, Picodrive, ProSystem, SNES9x, Stella, VecXGL, mGBA.
Not built: PPSSPP (its source isn't in the repo), DeSmuME, Dolphin and PCSX2 (not in the `OpenEmu + Cores` scheme; PCSX2 has no arm64 port). The experimental scheme's cores weren't tried.

Known issue: N64 (Mupen64Plus) games stop after a few seconds; SNES and the others play fine.

Note: the build's install step replaces the cores in `~/Library/Application Support/OpenEmu/Cores` with arm64-only ones, which the Intel 2.4.1 app can't load.

`upstream-comments.md` has the "tested" comments posted on the matching upstream PRs.
