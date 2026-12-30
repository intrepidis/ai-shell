# AI Shell

## Operational Mandates
- **Local Execution:** All shell commands requested by the user should be executed within or relative to this directory (`$HOME/Code/ai-shell`).
- **Persistence:** Project-specific configurations, logs, or temporary artifacts should be stored within this directory to maintain a clean workspace environment.
- **Safety:** Always verify directory context before executing destructive commands.

## Root Execution & File Ownership
- **Context:** This project is frequently run in the OpenCode harness as administrator via `sudo`, so the agent and its subagents execute as root. Files written into the user's home (`~`) then become owned by root and are inaccessible to the user without `sudo`.
- **Return ownership after writes:** Whenever the agent or a subagent creates or modifies a file — directly or indirectly — return its ownership to the invoking (non-root) user via the repository script `scripts/return-home-ownership.sh` (root-safe, generic via `$SUDO_USER`):
  - After each known write, run `scripts/return-home-ownership.sh --path <file>`.
  - Collect paths written by subagents into a newline list and pass via `scripts/return-home-ownership.sh --paths-from-stdin`.
  - At session start, create a marker file; at session end run `scripts/return-home-ownership.sh --session --since-marker <marker>` over the collected paths and the project directory to catch indirect root writes.
  - If files remain root-owned or a full repair is needed, tell the user they can invoke `/fix-home-ownership`, which runs `scripts/return-home-ownership.sh --full-home`.
- **Safety:** Always use the script; do not substitute a manual `chown`. It is a no-op when not running as root, never hardcodes a username, and only recurses (`chown -R`) in `--full-home` mode.

## Persistent Memory Workflow
- **Mandatory Memory Entry:** Every session that performs work or answers a substantive question MUST append a dated single-line outcome entry to the `MEMORY.md` file in the `(YYYY-MM-DD) [setup] ...` format (see Machine Setup) before the turn ends. Do not defer it to a later session and do not wait for the user to ask.
- **Responsibility:** The orchestrator is responsible for this entry even when all changes were made by subagents; subagents do not write it themselves.
- **Verify Before Completion:** Before reporting completion, verify the entry was actually appended (e.g. read the last line of `MEMORY.md`), and restore ownership with `scripts/return-home-ownership.sh --path MEMORY.md` if the file was written as root.
- **Content:** Record only durable facts: what was done, why, files/config changed, verification results, and anything explicitly left unverified. Avoid transient data.

## Environment
This project is designed to work on **any Linux system**. Always check the actual machine via `SYSTEM.md` (see Machine Setup below) rather than assuming a particular distro, desktop, display server, or shell. The items below are general user preferences to apply when relevant and supported on the detected setup:
1. **Desktop Environment:** On full desktop installs, the user prefers GNOME on Wayland over Xorg/X11; never suggest switching to Xorg or X11. On systems that run another desktop or X11 (e.g., XFCE on Termux:X11), work with the detected setup.
2. **Toolkit Preference:** Prefer GTK over Qt when recommending applications or tooling.
3. **Shell Environment:** Prefer Fish syntax when Fish is installed on the machine; verify against the detected setup in `SYSTEM.md`. Bash is commonly available as fallback.
4. **Editor Preference:** Prefer the Xed text editor where appropriate. Do not suggest Nano unless explicitly requested.
5. **Secrets:** Never write API keys or other secrets into files by hand. Use the harness's provided utilities.

## Machine Setup
This repo is used on different Linux machines, which also get upgraded.
- **Local `SYSTEM.md` (git-ignored):** Exact details for the *current* machine live in `SYSTEM.md` at the repository root (listed in `.gitignore` so it is never committed).
- **Check once per session:** At the start of each session, read `SYSTEM.md` once (if it exists) before making assumptions about the OS, desktop, display server, shells, input method, or privileges.
- **Detect and record:** If `SYSTEM.md` is missing, clearly stale, or after an OS/desktop/tool upgrade, detect the current setup and create/update `SYSTEM.md` (never copy details from another machine or an earlier `MEMORY.md` entry):
  - Distribution and version: `cat /etc/os-release`. Architecture and kernel: `uname -m`, `uname -r`.
  - Desktop and session type: `echo $XDG_CURRENT_DESKTOP $XDG_SESSION_TYPE` (may be empty under `sudo` or Termux:X11; do not guess).
  - Shells: `fish --version`, `bash --version`, and login shell.
  - Versions of any other tool, window manager, driver, or hardware/input note that tasks depend on.
- **Tag `MEMORY.md`:** Tag every `MEMORY.md` entry right after the date, e.g. `(YYYY-MM-DD) [Linux Mint 22.3, kernel 6.8, Cinnamon X11, Fish 3.7, Bash 5.2] ...` (example only). Give every `Docs/` write-up a "Machine setup" section, and state in each script's header comment what it was tested on. Record the machine the work actually ran on.
- **Never record** hostname, username, serial numbers or IP addresses in `SYSTEM.md`, `MEMORY.md`, `Docs/`, `examples/`, or `scripts/`.
- **Reuse:** Before reusing an earlier fix or script, compare its recorded setup with this machine (`SYSTEM.md`) and verify the steps still apply. When re-verified on a new setup, add it; do not overwrite the old one. No recorded setup means unknown setup.

## Installation Preferences
- **Preferred:** Install with `sudo apt install`.
- **Next best:** Download and install a `.deb` package.
- **Avoid if possible:** Recommend AppImage only if absolutely necessary.
- **Least preferred:** Never suggest Flatpak unless explicitly asked or if it is the only way to install an app.

## Before Starting
- At session start, read `SYSTEM.md` (once per session, creating or updating it if missing/stale) and `MEMORY.md`, and check `Docs/` and `scripts/` for earlier work on the same problem.

## Where Things Go
- Put local, machine-specific system details in `SYSTEM.md` (git-ignored).
- Put write-ups in `Docs/` and examples in `examples/`.
- Save reusable scripts in `scripts/`, not temp folders, and document them.
- **Setup-specific files belong in Git:** Docs and scripts that target a specific OS/desktop/hardware arrangement (for example, `Docs/VS Code on Ubuntu in Termux X11.md` and `scripts/install-vscode-linux.sh`) may be committed to Git so they remain useful for others on that setup and can be extended later.
- Cover generated files, backups and local data in `.gitignore`.
- Never put secrets or personal data in docs, examples or scripts.
- Write `README.md` for human users and `AGENTS.md` for AI agents.

## Before Reporting Completion
Update what applies; a trivial question needs only the `MEMORY.md` entry.
- **Non-trivial fix or investigation:** add or update its write-up in `Docs/`: symptom, machine setup, root cause, what changed, how to verify, how to undo.
- **User-facing addition, change or removal:** update `README.md`, including links.
- **Lasting preference, constraint or environment fact learned, or instruction found wrong or stale:** update `AGENTS.md`.
- **Outdated docs or scripts:** correct or remove them; ask before deleting.
- Do not commit unless the user asks.
