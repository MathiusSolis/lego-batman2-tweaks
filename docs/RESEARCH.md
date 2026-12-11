# Reverse-engineering notes

All addresses are for the **Steam** `LEGOBatman2.exe` (PE time stamp `0x4FBF8FC0`, image base `0x400000`, no ASLR).
There are no symbols: names such as `FUN_0053b0e0` are automatic names, and meanings were inferred from code and live
experiments. The code is in `src/batman2tweaks.c`.

Work was done on Linux (CachyOS, Proton, DXVK) with the game running at 120 fps, and every change was checked in
game by a human player.

## 1. Getting the code

The exe is SteamStub-encrypted (`.bind` section). `tools/dump_text.py PID EXE OUT` copies the decrypted
`.text`/`.rdata`/`.data` of the running game into a copy of the exe. Note: under Wine the exe's code is mapped as
anonymous memory (`0x401000`-`0xC55000`, no file name), so tools that label code by mapped file name (perf, the
stack sampler used for the other games) do not see it as the exe.

## 2. Measuring

PCGamingWiki says the game puts most of its work on one core and stutters when entering new areas. A perf recording
confirmed that the main thread does most of the work (no separate loader thread with game code), but could not place
the hitches, so a temporary diagnostic `.asi` was used (`tools/frame_diag.c`):
- it hooks `IDirect3DDevice9::Present` through the vtable and timestamps every frame;
- a watchdog thread, whenever the current frame is older than 17 ms, suspends the presenting thread every 2 ms,
  copies `eip` and the first game return addresses on its stack, resumes it, and only then resolves module names
  (calling the loader while the thread is suspended deadlocked the game at start-up: it may hold the loader lock);
- per long frame it logs the length and the most frequent locations.

Result in the hub at 120 fps: 299 long frames, almost all **31-33 ms** (30 fps), and in 233 of them the main thread
was sleeping in a wait called from `0x53B298` (`call [Sleep]`), inside `FUN_0053b0e0`.

## 3. The frame limiter

`FUN_0053b0e0` is the frame limiter (the same design as LEGO Pirates of the Caribbean's `FUN_00477850`):

```
53b1b2  cmp  [0x11CC118], ebx        ; loader busy? (ebx = 0)
53b1b8  je   53b1f1                  ; no: keep the normal target
53b1ba  cmp  [0x1365544], 6          ; detail level
53b1c1  jl   53b1cb
53b1c3  fld  [0xD16018]              ; 60.0
53b1c9  jmp  53b1d1
53b1cb  fld  [0xD160C8]              ; 30.0
53b1d1  fstp [esp+8]                 ; target fps while loading
53b1d5  cmp  byte [0x11CF082], bl
53b1db  je   53b1eb
53b1dd  fld [esp+8]; fmul [0xCF1EC8] ; x 0.5
...
53b28e  call 0xBD0D60                ; milliseconds to wait
53b298  call [Sleep]
```

In the player's session `[0x1365544]` was 6 and `[0x11CF082]` was 1, so the target while loading was 60 x 0.5 =
**30 fps**. The hub loads parts of the city almost all the time, so the game kept dropping to 30 fps.

**Fix:** `0x53B1B8` `74 37` -> `EB 37`: the loader no longer changes the target. Tested live first (written to
`/proc/PID/mem`), then in the mod: smooth at 120 fps in the hub.

## 4. Finding it in other builds

The mod scans `.text` for

```
39 1D ?? ?? ?? ??  74 ??  83 3D ?? ?? ?? ?? 06  7C 08  D9 05 <a>  EB 06  D9 05 <b>
```

and requires the floats at `<a>` and `<b>` to be 60 and 30, and exactly one match. In the Steam exe the only match
is `0x53B1B2`; the patched byte is at match + 6. The scan repeats every 100 ms for up to 60 s (SteamStub).

## 5. Tools

| File | Purpose |
|---|---|
| `tools/dump_text.py PID EXE OUT` | Copy the decrypted sections of the running game into an exe copy. |
| `tools/frame_diag.c` | The diagnostic `.asi` (long frames and where the main thread spends them). Build with `i686-w64-mingw32-gcc -O2 -shared -s -o Batman2Diag.asi tools/frame_diag.c`. |

Never commit game executables or dumps.
