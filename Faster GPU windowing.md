# Faster GPU windowing

Right now `/tmp/.X11-unix` inside Andronix only has `X1` (Andronix's built-in `Xvfb :1`, which has no DRI3).

To get **DRI3** (and drop the `MESA_VK_WSI_DEBUG=sw` software copy), the Linux environment needs a **shared Unix socket** to **Termux:X11** — note that X11 over TCP (`127.0.0.1:0`) cannot pass DRI3 file descriptors, so it won't remove the copy overhead.

### Step 1: Install Termux and Termux:X11 (Android)
1. Install **Termux** from F-Droid or GitHub Releases (not the outdated Play Store build).
2. Install the **Termux:X11** Android app from the `termux/termux-x11` GitHub Releases page.

### Step 2: Install the `termux-x11` server package (in Termux)
```bash
pkg update
pkg install -y x11-repo
pkg install -y termux-x11-nightly
```

### Step 3: Start Termux:X11 on `:0` (in Termux)
Using `:0` avoids colliding with Andronix's `:1`:
```bash
termux-x11 :0 -ac &
```
Switch to the **Termux:X11** Android app once to confirm it opens (a blank screen is expected until a window connects).

### Step 4: Expose Termux:X11's socket inside Linux
- **If you launch this Ubuntu via Termux (`proot` / `proot-distro`):** add a bind-mount for Termux's X11 socket directory to your launch command:
  ```bash
  --bind=$PREFIX/tmp/.X11-unix:/tmp/.X11-unix
  ```
  (With `proot-distro login`, pass `--shared-tmp`.)
- **If you're using the standalone Andronix app (separate Android app sandbox):** Android isolates each app's filesystem, so Andronix cannot bind-mount Termux's `/tmp/.X11-unix` directly. To get DRI3, you would run the Ubuntu rootfs inside Termux (`proot-distro`) instead — keeping the exact same `turnip-kgsl` setup (`~/.local/share/turnip-kgsl/`).

Once connected, confirm `X0` is visible inside Linux:
```bash
ls -la /tmp/.X11-unix
# should show X0
```

### Step 5: Verify DRI3 is active (inside Linux)
```bash
DISPLAY=:0 xdpyinfo -queryExtensions | grep DRI3
DISPLAY=:0 VK_DRIVER_FILES="$HOME/.local/share/turnip-kgsl/freedreno_kgsl_icd.json" vulkaninfo --summary 2>&1 | grep -E "DRI3|Turnip"
```
You should see `DRI3` in `xdpyinfo` and **no** `No DRI3 support detected` warning from Mesa.

### Step 6: Run Imminent Myth *without* `MESA_VK_WSI_DEBUG=sw`
```bash
DISPLAY=:0 \
VK_DRIVER_FILES="$HOME/.local/share/turnip-kgsl/freedreno_kgsl_icd.json" \
IM_VSYNC=0 \
./dev.sh release mineral-extraction
```
*(You can also run it fullscreen/larger now without paying a CPU copy penalty per pixel, and leave `ssaa2` on.)*

### Optional: Add a quick desktop / check FPS
- If you want a window manager on `:0`, start a lightweight one (e.g. `DISPLAY=:0 xfwm4 &` or `openbox &`) rather than Plasma/KWin, which saves RAM and CPU.
- You can re-check live stats from `127.0.0.1:7777` (or `./dev.sh ctl stats` once `imctl` is built) — with DRI3 active, `present_p99_ms` should drop sharply compared to the `gpu_ms + 4–5 ms` we measured under `Xvfb`.
