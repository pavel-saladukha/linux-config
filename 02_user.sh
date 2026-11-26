#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if [[ $EUID == 0 ]]; then
    echo 'Run user setup as a regular user.' >&2
    exit 1
fi

install -m 644 .vimrc "$HOME/.vimrc"
mkdir -p "$HOME/.bashrc.d"
install -m 644 bash_aliases.d/* "$HOME/.bashrc.d/"
install -D -m 755 scripts/linux-config-update-cli "$HOME/.local/bin/linux-config-update-cli"
git config --global core.editor 'subl -n -w'

if [[ ! -s ${NVM_DIR:-$HOME/.nvm}/nvm.sh ]]; then
    curl -fsSL --retry 2 https://raw.githubusercontent.com/nvm-sh/nvm/v0.41.0/install.sh | bash
fi
joplin_desktop=$(bash scripts/setup-appimages)
# Install extensions for this version of GNOME Shell.
(
    shell_version=$(gnome-shell --version)
    shell_version=${shell_version#GNOME Shell }
    shell_major=${shell_version%%.*}
    [[ $shell_major =~ ^[0-9]+$ ]]

    work_dir=$(mktemp -d)
    trap 'rm -rf -- "$work_dir"' EXIT
    for uuid in AlphabeticalAppGrid@stuarthayhurst blur-my-shell@aunetx PrivacyMenu@stuarthayhurst nightthemeswitcher@romainvigier.fr tilingshell@ferrarodomenico.com; do
        curl -fsSL --retry 2 --get https://extensions.gnome.org/extension-info/ \
            --data-urlencode "uuid=$uuid" --data-urlencode "shell_version=$shell_major" \
            -o "$work_dir/extension.json"
        if ! download=$(jq -er '.download_url | select(startswith("/download-extension/"))' "$work_dir/extension.json"); then
            echo "No compatible release of $uuid for GNOME Shell $shell_major." >&2
            exit 1
        fi
        curl -fsSL --retry 2 "https://extensions.gnome.org$download" -o "$work_dir/$uuid.zip"
        unzip -p "$work_dir/$uuid.zip" metadata.json | jq -e --arg uuid "$uuid" --arg shell "$shell_major" '
            .uuid == $uuid and any(."shell-version"[]; split(".")[0] == $shell)
        ' >/dev/null
        gnome-extensions install --force "$work_dir/$uuid.zip"
    done
)
python3 scripts/set-gnome-favorites "$joplin_desktop"

gsettings set org.gnome.desktop.wm.preferences button-layout 'appmenu:minimize,maximize,close'
gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'us'), ('xkb', 'pl'), ('xkb', 'by'), ('xkb', 'ru')]"
gsettings set org.gnome.desktop.interface clock-format '24h'
gsettings set org.gnome.system.locale region 'be_BY.UTF-8@latin'
gsettings set org.gnome.shell remember-mount-password true
