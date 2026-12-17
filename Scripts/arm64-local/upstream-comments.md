# "Tested" comments on upstream OpenEmu PRs (posted 2026-12-16 from jgb-solutions, owner approved)

Account: jgb-solutions. Setup line used in each: Apple Silicon Mac mini, macOS 27.2, Xcode 27.3 (27C47).

## OpenEmu/OpenEmu#5151 (Fix building for Xcode 27.0)
Tested on Apple Silicon (macOS 27.2, Xcode 27.3 27C47): building `OpenEmu + Cores` for arm64 fails on the macOS 11.0 deployment target, and raising it to 12.0 as here fixes that. With this plus OpenEmu-Shaders#12, OpenEmuKit#10, OpenEmu-SDK#43, Mupen64Plus-Core#48 and Nestopia-Core#10 (+ the one-line fix noted there), the full build succeeds and the app runs natively on arm64 with 18 cores, ad-hoc signed.

## OpenEmu/OpenEmu-Shaders#12 (Pin ZIPFoundation to 0.9.x)
Tested on Apple Silicon (macOS 27.2, Xcode 27.3): package resolution fails on a fresh clone because ZIPFoundation's `development` branch is gone. The same change fixed it locally. (#9 and #11 fix the same thing.)

## OpenEmu/OpenEmuKit#10 (Use GameAudio2 only)
Tested on Apple Silicon (macOS 27.2, Xcode 27.3): with a 12.0 deployment target, `GameAudio` is unavailable and OpenEmuHelperApp.swift fails to compile. The same change fixed it locally.

## OpenEmu/OpenEmu-SDK#43 (Switch Pro enum type)
Tested on Apple Silicon (macOS 27.2, Xcode 27.3): I hit the same `-Werror,-Wenum-compare` error in OESwitchProControllerHIDDeviceHandler.m; this change fixes it.

## OpenEmu/Mupen64Plus-Core#48 (GLideN64 arm64 link)
Tested on Apple Silicon (macOS 27.2, Xcode 27.3): same link error (`archive member '/' not a mach-o file` in GLideNHQ/lib/libz.a). Taking that folder off the search path, as here, fixes the link against the system zlib.

## OpenEmu/Nestopia-Core#10 (Fix arm64 build against current toolchain)
Tested on Apple Silicon (macOS 27.2, Xcode 27.3): same narrowing errors in NstStream.cpp. One more error with this toolchain that this PR doesn't cover: NESGameCore.mm:502 returns `NO` from a method that returns `NSData *`, which clang now rejects ("cannot initialize return object of type 'NSData * _Nullable' with an rvalue of type 'BOOL'"). Changing it to `return nil;` fixed it.
