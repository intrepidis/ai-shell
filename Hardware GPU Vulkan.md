Goal: Get **hardware GPU Vulkan acceleration** working for the Rust/SDL3/wgpu project at `/home/gerdy/Code/Imminent Myth` on this Android/Andronix `aarch64` device, replacing the slow CPU `llvmpipe` fallback.

There are two paths in priority order:
- **Option A (preferred):** Hardware GPU Vulkan working directly inside this Linux (Andronix) environment.
- **Option B (fallback if Option A is impossible or impractical):** Build here in Linux, but run the app natively on the **Android host** with GPU acceleration — with as seamless a build → launch → switch-to-app workflow as possible, while keeping the control API reachable from Linux.

### Current environment (already verified)
- OS: Ubuntu 26.04.1 LTS (`resolute`), `aarch64` / `arm64`, kernel `6.12.0-andronix`.
- Running inside **Andronix on Android** (proot/container).
- Display: X11 (`DISPLAY=:1`, no `WAYLAND_DISPLAY`).
- User: `gerdy` (uid `10512`, groups: `gerdy`, `aid_inet`, `aid_everybody`, `aid_u0_a511_cache`, `aid_all_a511`).
- Hardware devices: `/dev/dri/card0` and `/dev/dri/renderD128` exist, currently returning `Permission denied`.
- Mesa 26.2.4 Vulkan ICDs already installed in `/usr/share/vulkan/icd.d/`:
  `asahi_icd.json`, `broadcom_icd.json`, `freedreno_icd.json`, `gfxstream_vk_icd.json`, `intel_icd.json`, `lvp_icd.json`, `nouveau_icd.json`, `panfrost_icd.json`, `powervr_mesa_icd.json`, `radeon_icd.json`, `virtio_icd.json`.
- Note: `coreutils-from-gnu` is intentionally held via `apt-mark hold` (`coreutils-from-uutils` is pinned to `-1`). Do not remove that hold or install `build-essential`.
- Disk space is tight (a few GB free). Avoid large unnecessary downloads or duplicate build directories.

### Current project state
- The project already builds and runs on `aarch64` using software Vulkan:
  ```bash
  VK_DRIVER_FILES=/usr/share/vulkan/icd.d/lvp_icd.json IM_VSYNC=1 ./dev.sh release mineral-extraction
  ```
- `src/render.rs` initializes `wgpu::Backends::VULKAN` only (Vulkan is required).
- `src/control.rs` binds a JSON-lines TCP control server on `127.0.0.1:<port>` (prints `control port listening on 127.0.0.1:<port>`). `./dev.sh ctl <command>` (`src/bin/imctl.rs`) talks to it over loopback.
- `.cargo/config.toml` pins `VK_DRIVER_FILES="/usr/share/vulkan/icd.d/nvidia_icd.json"` (does not exist here; a shell `VK_DRIVER_FILES` overrides it). Do not edit `.cargo/config.toml` or `dev.sh` unless I ask (or propose a clean change for me to approve first).
- `.cargo/config.toml` also sets `CMAKE_TOOLCHAIN_FILE = "cmake/sdl-options.cmake"`, which has a comment noting it can be replaced with a platform toolchain (e.g., Android NDK) when cross-compiling.
- `./dev.sh` already uses `CARGO_TARGET_DIR=$HOME/.cache/imminent-myth/target` (to avoid the space in the repo path).

### Constraints
- You have shell access inside the Linux environment, but **ask me to run any `sudo` commands or any steps required on the Android / Termux / Andronix host side**.
- Keep changes minimal and reversible. Do not break the working `llvmpipe` fallback.
- For Option B, **do not silently change project architecture or add heavy tooling without checking with me first** — remember disk space is tight and the Android NDK is large.

### What to investigate and do

#### Option A (try this first): GPU inside Linux (Andronix)
1. Identify the actual SoC/GPU hardware (e.g., Qualcomm Adreno, ARM Mali, PowerVR, etc.) and inspect how Android/Termux/Andronix exposes graphics here (proot mounts, `/dev/kgsl-3d0`, `/dev/mali0`, `/dev/dri/*`, `virgl`/`venus`/`gfxstream`/Turnip/Zink/Vulkan forwarding sockets or env vars).
2. Test whether any installed ICD already works or fails with a specific error (e.g., `freedreno_icd.json`, `panfrost_icd.json`, `virtio_icd.json`, `gfxstream_vk_icd.json`).
3. Determine the cleanest supported path to real GPU Vulkan inside Linux (for example: Turnip/KGSL `freedreno`, Panfrost, Vulkan Venus/`virtio`, or `gfxstream`, depending on the SoC and whether Android host root/Termux setup is available).
4. Walk me through any host-side (Termux/Andronix) or `sudo` commands step by step, verifying after each step.
5. Verify success with:
   - `VK_DRIVER_FILES=<icd> vulkaninfo --summary` showing a real GPU (not `PHYSICAL_DEVICE_TYPE_CPU` / `llvmpipe`).
   - `VK_DRIVER_FILES=<icd> ./dev.sh release mineral-extraction --capture /tmp/gpu_test.png --size 320x180` printing `mineral-extraction on <GPU name>` and exiting 0 (then remove `/tmp/gpu_test.png`).
   - A quick windowed check on `DISPLAY=:1` (and note any env vars I should add to `~/.bashrc`).

#### Option B (only if Option A is not feasible): Build in Linux, run on Android host
1. Explain clearly why Option A cannot work here (and what the blocker is).
2. Evaluate the lightest, most seamless way to build in Linux and run natively on the Android host with real Vulkan GPU access (e.g., Android NDK + `aarch64-linux-android` target + SDL3 Android packaging vs. Termux native / Termux:X11 if applicable, keeping disk space in mind).
3. Design the workflow for minimum friction:
   - Single command to build and install/launch on Android.
   - Easy/fast way to switch to the running app on the phone/tablet.
   - Confirm how assets (`shaders/`, `scenes/`, `sprites/`) are supplied or synced.
   - **Control API requirement:** The Linux-side AI agent must still be able to drive and inspect the running app via `./dev.sh ctl ...` (`127.0.0.1:<port>`). Check whether Android and Linux share loopback here, or whether `adb forward` / a local forwarder is needed so `./dev.sh ctl` works seamlessly from Linux.
4. Present the proposed Option B plan and disk-space estimate before installing the NDK or making repository changes.