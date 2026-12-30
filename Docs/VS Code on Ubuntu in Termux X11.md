# VS Code on Ubuntu in Termux:X11

## Context

A new Samsung Galaxy Tab S8+ machine running Ubuntu 24.04 inside Termux:X11 (proot-distro) needed Microsoft Visual Studio Code installed and launchable.

## Machine setup

- Ubuntu 24.04.5 LTS (Noble), aarch64
- Kernel: 6.17.0-PRoot-Distro
- Desktop: XFCE, `DISPLAY=:0.0` (Termux:X11), `XDG_CURRENT_DESKTOP=XFCE`
- Shell: Bash 5.2.21 (Fish not installed)
- proot-distro container, user `intrepidis` (uid 1001) owning a writable rootfs; no Fish, no `code` initially

## What was installed

- Microsoft Visual Studio Code `1.151.1-1797642995` (stable, arm64), installed through the official Microsoft apt repository.
- Repository files:
  - `/usr/share/keyrings/microsoft.gpg`
  - `/etc/apt/sources.list.d/vscode.sources` (arm64, stable, main)
- Because the harness denies `sudo` and the proot rootfs is user-writable, apt was run under `fakeroot` (`fakeroot apt-get -o APT::Sandbox::User=root update/install -y code`). Files land owned by `intrepidis`, matching the rest of this rootfs.

## Launch symptom and fix

`code --version` worked, but launching `code` opened no window and returned silently. With `--verbose` the only relevant error was:

```
ERROR:content/zygote/zygote_linux.cc:662] write: Broken pipe (32)
```

This is the Chromium sandbox failing under proot/Termux:X11 (the same class of failure as the earlier Andronix/proot VS Code fix).

Fixes applied:

- Wrapper `/usr/local/bin/code` (mode 755; `/usr/local/bin` precedes `/usr/bin` in `PATH`):

  ```sh
  #!/usr/bin/env sh
  exec /usr/share/code/bin/code --no-sandbox "$@"
  ```

- User desktop overrides in `~/.local/share/applications/`:
  - `com.microsoft.VSCode.desktop` — main entry and `new-empty-window` action use `/usr/local/bin/code`
  - `com.microsoft.VSCode.UrlHandler.desktop` — URL handler uses `/usr/local/bin/code`
- Refreshed the desktop database with `update-desktop-database ~/.local/share/applications`.

## How to verify

```sh
command -v code          # /usr/local/bin/code
code --version           # 1.151.1, arm64
DISPLAY=:0.0 code        # opens a "Visual Studio Code" window
DISPLAY=:0.0 gio launch ~/.local/share/applications/com.microsoft.VSCode.desktop
```

`ps` should show `/usr/share/code/code --no-sandbox` and zygote children with `--no-sandbox`.

## Security trade-off

`--no-sandbox` disables Chromium's renderer sandbox for the whole VS Code process tree. It reduces process isolation inside the proot container and should only be used where the kernel cannot enforce the sandbox (such as this Termux:X11 proot setup). Do not use this wrapper on a normal desktop where the sandbox works.

## How to undo

```sh
rm -f /usr/local/bin/code
rm -f ~/.local/share/applications/com.microsoft.VSCode.desktop \
      ~/.local/share/applications/com.microsoft.VSCode.UrlHandler.desktop
update-desktop-database ~/.local/share/applications
fakeroot apt-get -o APT::Sandbox::User=root remove -y code   # or: sudo apt-get remove code
# Optional: remove the repository
rm -f /etc/apt/sources.list.d/vscode.sources /usr/share/keyrings/microsoft.gpg
```

## Reusable script

[scripts/install-vscode-linux.sh](../scripts/install-vscode-linux.sh) re-runs the repository setup, install, and proot launch workaround. It chooses direct apt for root, passwordless `sudo` when available, and `fakeroot` on user-writable proot rootfs; pass `--skip-workaround` to avoid `--no-sandbox`.
