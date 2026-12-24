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
1. **Desktop Environment:** Default is GNOME on Wayland; verify against the detected setup. Never suggest changing to Xorg or X11.
2. **Toolkit Preference:** Prefer GTK over Qt when recommending applications or tooling.
3. **Shell Environment:** Use Fish syntax for shell commands by default; verify it against the detected setup. Bash is available but generally not used.
4. **Editor Preference:** We use the Xed text editor. Do not suggest Nano unless explicitly requested.
5. **Secrets:** Never write API keys or other secrets into files by hand. Use the harness's provided utilities.

## Machine Setup
This repo is used on different machines, which also get upgraded.
- **Detect:** At the start of each task, run commands to get the setup; never assume it or copy it from an earlier entry:
  - Distribution and version: `cat /etc/os-release`. Kernel: `uname -r`.
  - Desktop and session type: `echo $XDG_CURRENT_DESKTOP $XDG_SESSION_TYPE` (may be empty under `sudo`; do not guess).
  - Shells: `fish --version`, `bash --version`.
  - Versions of any other tool or driver, and the hardware model, if the task depends on them.
- **Record:** Tag every `MEMORY.md` entry right after the date, e.g. `(YYYY-MM-DD) [Linux Mint 22.3, kernel 6.8, Cinnamon X11, Fish 3.7, Bash 5.2] ...` (example only). Give every `Docs/` write-up a "Machine setup" section, and state in each script's header comment what it was tested on. Record the machine the work actually ran on.
- **Never record** hostname, username, serial numbers or IP addresses as part of the setup.
- **Reuse:** Before reusing an earlier fix or script, compare its recorded setup with this machine and verify the steps still apply. When re-verified on a new setup, add it; do not overwrite the old one. No recorded setup means unknown setup.

## Installation Preferences
- **Preferred:** Install with `sudo apt install`.
- **Next best:** Download and install a `.deb` package.
- **Avoid if possible:** Recommend AppImage only if absolutely necessary.
- **Least preferred:** Never suggest Flatpak unless explicitly asked or if it is the only way to install an app.

## Before Starting
- At session start, and before making or fixing anything, read `MEMORY.md` and check `Docs/` and `scripts/` for earlier work on the same problem.

## Where Things Go
- Put write-ups in `Docs/` and examples in `examples/`.
- Save reusable scripts in `scripts/`, not temp folders, and document them.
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
