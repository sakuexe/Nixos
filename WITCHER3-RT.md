# Witcher 3 ray tracing / DLSS on ringtail

Plan for getting RT, DLSS and Frame Generation working in The Witcher 3 (Steam 292030, v5.0, DX12) on ringtail (RTX 4090). Checked 2026-12-03.

## Problem

Version 5.0 looks up `wine_get_version` in ntdll. If it finds it, it disables RT, path tracing, Streamline (DLSS, Frame Generation, Reflex) and FSR frame generation. RT toggles back to off, and DLSS gives a black 3D scene with only the UI rendered.

The fix is wine-staging's `HKCU\Software\Wine\HideWineExports = Y`. Valve's Proton ignores it, so the game needs GE-Proton. With Wine hidden, vkd3d-proton older than v3.1 crashes or hangs on RT ([vkd3d-proton#3226](https://github.com/HansKristian-Work/vkd3d-proton/issues/3226), PRs #3308 and #3332). GE-Proton11-12 is the first release with vkd3d-proton v3.1.

## Current state

- ringtail builds from `nixpkgs-unstable`, locked at `78cc855f`. That revision has `proton-ge-bin` GE-Proton11-12.
- `nixos-unstable` has GE-Proton11-15. That's past 11-13, which fixed protonfixes being broken in the build.
- The bundled umu-protonfixes already include `gamefixes-steam/292030.py`, which runs `hidewineexports=enable`. No local fix is needed. A local `~/.config/protonfixes/localfixes/292030.py` would also stop the bundled fix from running.
- NVIDIA: `nvidia.latestVersion` is false, so the driver is `stable` = 620.73.04 at both the locked and the current unstable revision. That's outside the 595/610 branches with RT freeze reports, but none of the sources reviewed report RT tested on 620.

## Changes

1. Update the whole flake (all inputs, due anyway):
   ```
   nix flake update
   ```
2. `modules/gaming.nix`: add
   ```nix
   programs.steam.extraCompatPackages = [ pkgs.proton-ge-bin ];
   ```
3. Rebuild. After the update, confirm `proton-ge-bin` is GE-Proton11-12 or newer, and recheck the NVIDIA version.

## Manual steps

1. Steam → The Witcher 3 → Properties → Compatibility: select GE-Proton.
2. Launch options: `--launcher-skip -dx12`.
3. Launch once while online. protonfixes skips winetricks verbs offline.
4. Turn RT on, then reopen the graphics menu and check that it's still on.
5. If it isn't, launch with `PROTON_LOG=1 %command%` and look in `~/steam-292030.log` for `hidewineexports=enable`. Fallback: `protontricks 292030 hidewineexports=enable` (`protontricks` is already in `gaming.nix`).

## Known risks

- Alt-tab can black-screen the game because the swapchain doesn't restore. Don't alt-tab.
- A game update could change the Wine check.
- Driver 620 with RT is untested in the sources reviewed.

## References

- https://github.com/GloriousEggroll/proton-ge-custom/releases
- https://github.com/Open-Wine-Components/umu-protonfixes/blob/master/gamefixes-steam/292030.py
- https://github.com/HansKristian-Work/vkd3d-proton/issues/3226
- https://forums.developer.nvidia.com/t/solution-for-witcher-3-with-rt-under-610-drivers/378760
- https://gist.github.com/larry0x/72815ee92019f05146cc8cf0f032cf0b
- https://gist.github.com/gabrielmaialva33/33ebb2542f0513d55100b22aa2149ff5
