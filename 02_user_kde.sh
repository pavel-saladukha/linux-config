#!/bin/bash

# Create directories
mkdir -p ${HOME}/Soft
mkdir -p ${HOME}/AppImages

# AppImage versions
balena_etcher_version="1.19.25"
bitwarden_version="2026.5.0"
joplin_version="3.6.14"
zettlr_version="4.6.0"
leocad_version="25.09"

echo "Downloading AppImages into ~/AppImages..."

# 1. BalenaEtcher
wget -q "https://github.com/balena-io/etcher/releases/download/v${balena_etcher_version}/balenaEtcher-${balena_etcher_version}-x64.AppImage" -O "${HOME}/AppImages/balenaEtcher.AppImage"

# 2. Bitwarden
wget -q "https://github.com/bitwarden/clients/releases/download/desktop-v${bitwarden_version}/Bitwarden-${bitwarden_version}-x86_64.AppImage" -O "${HOME}/AppImages/bitwarden.AppImage"

# 3. Viber
wget -q "https://download.cdn.viber.com/desktop/Linux/viber.AppImage" -O "${HOME}/AppImages/Viber.AppImage"

# 4. Joplin
wget -q "https://github.com/laurent22/joplin/releases/download/v${joplin_version}/Joplin-${joplin_version}.AppImage" -O "${HOME}/AppImages/Joplin.AppImage"

# 5. Zettlr
wget -q "https://github.com/Zettlr/Zettlr/releases/download/v${zettlr_version}/Zettlr-${zettlr_version}-x86_64.AppImage" -O "${HOME}/AppImages/Zettlr.AppImage"

# 6. LeoCAD
wget -q "https://github.com/leozide/leocad/releases/download/v${leocad_version}/LeoCAD-Linux-${leocad_version}-x86_64.AppImage" -O "${HOME}/AppImages/LeoCAD.AppImage"

# Make them executable
chmod +x ${HOME}/AppImages/*.AppImage

echo "AppImages downloaded and set to executable."

#Ansible
python -m pip install --user ansible

#SDKMan
curl -s "https://get.sdkman.io" | bash
source "${HOME}/.sdkman/bin/sdkman-init.sh"

sdk install java 17.0.13-tem
echo N | sdk install java 11.0.25-tem
echo N | sdk install java 8.0.432-tem

sdk install maven 3.9.9
sdk install gradle 8.10.2
sdk install groovy 4.0.24

tee -a ${HOME}/.sdkman/etc/config << 'EOF'
sdkman_auto_answer=true
sdkman_auto_complete=true
sdkman_auto_env=false
sdkman_auto_update=true
sdkman_beta_channel=false
sdkman_checksum_enable=true
sdkman_colour_enable=true
sdkman_curl_connect_timeout=7
sdkman_curl_max_time=10
sdkman_debug_mode=false
sdkman_insecure_ssl=false
sdkman_rosetta2_compatible=false
sdkman_selfupdate_feature=true
EOF

#NVM
curl -so- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash

#JetBrains Toolbox
toolbox_version="2.5.1.34629"
wget -q https://download-cdn.jetbrains.com/toolbox/jetbrains-toolbox-${toolbox_version}.tar.gz
tar -xf jetbrains-toolbox-${toolbox_version}.tar.gz -C ${HOME}/Soft
mv ${HOME}/Soft/jetbrains-toolbox-${toolbox_version} ${HOME}/Soft/jetbrains-toolbox
rm -f jetbrains-toolbox-${toolbox_version}.tar.gz

cp ./.vimrc ${HOME}/.vimrc
mkdir -p ${HOME}/.bashrc.d
cp -R bash_aliases.d/* ${HOME}/.bashrc.d/

git config --global core.editor "subl -n -w"

#create folders to mount cloud storage
mkdir -p ${HOME}/Soft/{dropbox_private,google_drive_private,onedrive_official,onedrive_private,yandex_official}

# KDE Settings Config (kwriteconfig6 writes directly to ini-like files in ~/.config)

# 1. Window button layout (Minimize, Maximize, Close on right side)
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "IAX"

# 2. Keyboard layouts (us, pl, by, ru)
kwriteconfig6 --file kxkbrc --group Layout --key LayoutList "us,pl,by,ru"
kwriteconfig6 --file kxkbrc --group Layout --key Use "true"

# 3. Time format (24-hour clock)
kwriteconfig6 --file plasma-localerc --group Formats --key LC_TIME "be_BY.UTF-8"

# 4. Regional Locale
kwriteconfig6 --file plasma-localerc --group Formats --key LANG "be_BY.UTF-8"

# 5. Taskbar favorite apps (Plasma 6 panel configuration)
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group RightButton --key FavoriteApps "org.mozilla.firefox.desktop,org.kde.konsole.desktop,org.mozilla.Thunderbird.desktop,org.telegram.desktop.desktop,net.cozic.joplin_desktop.desktop"

# 6. Double-click to open files (default in GNOME/Windows)
kwriteconfig6 --file kdeglobals --group KDE --key SingleClick "false"

# 7. Speed up UI Animations (0.5 = 2x faster than default)
kwriteconfig6 --file kwinrc --group Globals --key AnimationDurationFactor "0.5"

# 8. Dolphin File Manager tweaks
# - Show hidden files by default
kwriteconfig6 --file dolphinrc --group General --key ShowHiddenFiles "true"
# - Show full path in the title bar
kwriteconfig6 --file dolphinrc --group General --key ShowFullPathInTitlebar "true"
# - Remember view properties for each folder separately
kwriteconfig6 --file dolphinrc --group General --key GlobalViewProps "false"
# - Default to Details View with expandable folders (Tree View like VS Code)
kwriteconfig6 --file dolphinrc --group MainWindow --key Mode "Details"
kwriteconfig6 --file dolphinrc --group Views/DetailsMode --key ExpandableFolders "true"

# 9. Enable Built-in Night Color (Night Light)
kwriteconfig6 --file kwinrc --group NightColor --key Active "true"
kwriteconfig6 --file kwinrc --group NightColor --key Mode "Automatic"
# - Warm temperature (3800K is a comfortable warm white balance)
kwriteconfig6 --file kwinrc --group NightColor --key NightTemperature "3800"

# 10. Snappy Window Snapping (Tighten snap zones to 10px)
kwriteconfig6 --file kwinrc --group Windows --key BorderSnapZone "10"
kwriteconfig6 --file kwinrc --group Windows --key WindowSnapZone "10"

# 11. Baloo Search Indexer Exclusions (Skip build/cache folders and heavy developer files)
mkdir -p ${HOME}/.config
tee -a ${HOME}/.config/baloofilerc << 'EOF'
[Basic Settings]
Indexing-Enabled=true

[Exclude Folders]
folders[$e]=$HOME/.cache,$HOME/node_modules,$HOME/.npm,$HOME/.gradle,$HOME/.m2,$HOME/target,$HOME/dist

[Exclude Filters]
exclude filters=*.tmp,*.log,*.obj,*.o,*.class,*.meta,*.git,*.exe,*.lock
exclude filters version=2
EOF

# Notify KWin/Plasma config systems to reload settings dynamically
dbus-send --session --dest=org.kde.KWin --type=method_call /KWin reconfigure

