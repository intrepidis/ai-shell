#!/usr/bin/env bash
# Installs Microsoft Visual Studio Code (stable, official apt repo) and, under
# proot/Termux:X11, applies the --no-sandbox launch workaround.
#
# Tested on: Ubuntu 24.04.5 LTS (Noble), aarch64, kernel 6.17.0-PRoot-Distro,
# XFCE on Termux:X11 (DISPLAY=:0.0), Bash 5.2.21, proot-distro. In that setup
# the user (uid 1001) owns the writable proot rootfs and sudo is unavailable to
# the harness, so apt runs under fakeroot. Root and passwordless-sudo hosts use
# apt-get directly.
set -euo pipefail

FORCE_NO_SANDBOX=0
SKIP_WORKAROUND=0
for arg in "$@"; do
    case "$arg" in
        --no-sandbox) FORCE_NO_SANDBOX=1 ;;
        --skip-workaround) SKIP_WORKAROUND=1 ;;
        -h|--help)
            printf 'Usage: %s [--no-sandbox] [--skip-workaround]\n' "$0"
            exit 0
            ;;
        *)
            printf 'Unknown argument: %s\n' "$arg" >&2
            exit 2
            ;;
    esac
done

case "$(uname -m)" in
    aarch64|arm64) VSCODE_ARCH=arm64 ;;
    x86_64|amd64) VSCODE_ARCH=amd64 ;;
    *)
        printf 'Unsupported architecture: %s\n' "$(uname -m)" >&2
        exit 1
        ;;
esac

if [[ ${EUID} -eq 0 ]]; then
    APT_MODE=direct
    APT_COMMAND=(apt-get)
elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
    APT_MODE=sudo
    APT_COMMAND=(sudo apt-get)
elif [[ -w /usr && -w /var/lib/dpkg && -w /etc/apt ]] && command -v fakeroot >/dev/null 2>&1; then
    APT_MODE=fakeroot
    APT_COMMAND=(fakeroot apt-get -o APT::Sandbox::User=root)
else
    printf '%s\n' 'Cannot acquire package-manager privileges.' >&2
    printf '%s\n' 'Run this script with sudo, or run these commands manually:' >&2
    printf '%s\n' '  curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | sudo gpg --dearmor -o /usr/share/keyrings/microsoft.gpg' >&2
    printf '  printf "Types: deb\\nURIs: https://packages.microsoft.com/repos/code\\nSuites: stable\\nComponents: main\\nArchitectures: %s\\nSigned-By: /usr/share/keyrings/microsoft.gpg\\n" | sudo tee /etc/apt/sources.list.d/vscode.sources\n' "$VSCODE_ARCH" >&2
    printf '%s\n' '  sudo apt-get update && sudo apt-get install -y code' >&2
    exit 1
fi

write_root_file() {
    local destination=$1
    local mode=$2
    local temporary
    temporary=$(mktemp)
    cat > "$temporary"
    if [[ $APT_MODE == sudo && $destination != "$HOME"/* ]]; then
        sudo install -m "$mode" "$temporary" "$destination"
    else
        install -m "$mode" "$temporary" "$destination"
    fi
    rm -f "$temporary"
}

curl -fsSL https://packages.microsoft.com/keys/microsoft.asc \
    | gpg --dearmor \
    | write_root_file /usr/share/keyrings/microsoft.gpg 0644

printf 'Types: deb\nURIs: https://packages.microsoft.com/repos/code\nSuites: stable\nComponents: main\nArchitectures: %s\nSigned-By: /usr/share/keyrings/microsoft.gpg\n' \
    "$VSCODE_ARCH" \
    | write_root_file /etc/apt/sources.list.d/vscode.sources 0644

"${APT_COMMAND[@]}" update
"${APT_COMMAND[@]}" install -y code

is_proot=0
if [[ ${container:-} == proot-distro ]] || uname -r | grep -qi proot || grep -qi proot /proc/version 2>/dev/null; then
    is_proot=1
fi

if [[ $SKIP_WORKAROUND -eq 0 && ( $is_proot -eq 1 || $FORCE_NO_SANDBOX -eq 1 ) ]]; then
    if [[ -w /usr/local/bin ]]; then
        wrapper=/usr/local/bin/code
    else
        mkdir -p "$HOME/.local/bin"
        wrapper=$HOME/.local/bin/code
    fi
    write_root_file "$wrapper" 0755 <<'EOF'
#!/usr/bin/env sh
# VS Code launches with Chromium's sandbox under proot/Termux:X11; without
# --no-sandbox the zygote exits with SIGTRAP and no window opens.
exec /usr/share/code/bin/code --no-sandbox "$@"
EOF

    applications_directory=$HOME/.local/share/applications
    mkdir -p "$applications_directory"
    for desktop_file in /usr/share/applications/com.microsoft.VSCode.desktop \
                        /usr/share/applications/com.microsoft.VSCode.UrlHandler.desktop; do
        source_name=$(basename "$desktop_file")
        sed "s#Exec=/usr/share/code/code#Exec=$wrapper#g" "$desktop_file" \
            > "$applications_directory/$source_name"
    done
    if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database "$applications_directory" >/dev/null 2>&1 || true
    fi
fi

printf '\nInstalled: '
code --version | head -1
if [[ -x /usr/local/bin/code && $(command -v code) == /usr/local/bin/code ]]; then
    printf 'Launcher: /usr/local/bin/code (--no-sandbox wrapper)\n'
fi
