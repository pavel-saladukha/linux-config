#!/bin/bash
set -euo pipefail

if [[ $EUID != 0 || -z ${SUDO_USER:-} || $SUDO_USER == root || $(uname -m) != x86_64 ||
      $# != 0 ]]; then
    echo 'Run sudo bash 01_root.sh from a regular user account on x86_64.' >&2
    exit 1
fi
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

# Apply local DNF settings without replacing the main configuration file.
install -D -m 644 dnf.conf /etc/dnf/libdnf5.conf.d/80-linux-config.conf

#RPM Fusion
dnf install -y \
  https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm
dnf install -y \
  https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

#Upgrade
dnf upgrade -y

# Use the Fedora firewall and preserve its zone configuration.
dnf install -y firewalld
systemctl enable --now firewalld.service

# DNF
# Keep package and Flatpak lists in alphabetical order within each command.
dnf install -y \
	7zip \
	bash \
	blueman \
	bluez \
	bluez-tools \
	btop \
	btrfs-assistant \
	compsize \
	coreutils \
	curl \
	dkms \
	dnf-plugins-core \
	doublecmd-gtk \
	duf \
	edk2-tools \
	efibootmgr \
	fastfetch \
	flatpak \
	fuse-sshfs \
	gamemode \
	gamescope \
	genisoimage \
	git \
	gnome-browser-connector \
	gnome-shell-extension-appindicator \
	gnome-tweaks \
	gparted \
	grep \
	helm \
	htop \
	hw-probe \
	inxi \
	jq \
	kernel-devel-matched \
	kernel-headers \
	lm_sensors \
	make \
	procps \
	python3-gobject \
	rclone \
	rclone-browser \
	screenkey \
	sed \
	snapper \
	spice-gtk-tools \
	steam \
	stress \
	swtpm \
	sysprof \
	thinkfan \
	unzip \
	usbutils \
	util-linux \
	vim-enhanced \
	wget \
	xdg-user-dirs \
	xrandr \
	xsensors

# Topgrade
dnf copr enable -y lilay/topgrade
dnf install -y topgrade

#Python3
dnf install -y \
	python3 \
	python3-pip \
	python3-virtualenv

# NVIDIA 580 driver for the current machine.
if [[ ${INSTALL_NVIDIA_580:-0} == 1 ]]; then
    dnf install -y akmod-nvidia-580xx nvidia-vaapi-driver xorg-x11-drv-nvidia-580xx-cuda
fi

#Codecs
if rpm -q ffmpeg-free >/dev/null; then
    dnf swap -y ffmpeg-free ffmpeg --allowerasing
fi
dnf install -y \
	gstreamer1-libav \
	gstreamer1-plugin-openh264 \
	gstreamer1-plugins-{bad-\*,base,good-\*} \
	intel-media-driver \
	lame\* \
	--exclude=gstreamer1-plugins-bad-free-devel \
	--exclude=lame-devel
dnf group install --with-optional --allowerasing -y multimedia

#Docker
dnf config-manager addrepo --overwrite --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo
dnf install -y \
	containerd.io \
	docker-buildx-plugin \
	docker-ce \
	docker-ce-cli \
	docker-compose-plugin

groupadd -f docker
usermod -aG docker "${SUDO_USER}"
systemctl enable --now docker.service

#Virtualization
dnf install -y \
	distrobox
dnf group install --with-optional -y \
	vagrant \
	virtualization

usermod -aG libvirt "${SUDO_USER}"
systemctl enable --now libvirtd.service

#k3d
wget -q -O - https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

#Terraform
dnf config-manager addrepo --overwrite --from-repofile=https://rpm.releases.hashicorp.com/fedora/hashicorp.repo
dnf install -y \
	terraform

#VSCodium
tee /etc/yum.repos.d/vscodium.repo << 'EOF'
[gitlab.com_paulcarroty_vscodium_repo]
name=gitlab.com_paulcarroty_vscodium_repo
baseurl=https://paulcarroty.gitlab.io/vscodium-deb-rpm-repo/rpms/
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg
metadata_expire=1h
EOF
dnf install codium -y

# Cursor
tee /etc/yum.repos.d/cursor.repo << 'EOF'
[cursor]
name=Cursor
baseurl=https://downloads.cursor.com/yumrepo
enabled=1
gpgcheck=1
gpgkey=https://downloads.cursor.com/keys/anysphere.asc
EOF
dnf install -y cursor

# Install CLI tools. Keep their downloads in a temporary directory.
(
    work_dir=$(mktemp -d)
    trap 'rm -rf -- "$work_dir"' EXIT
    cd -- "$work_dir"

    curl -fsSL --retry 2 https://awscli.amazonaws.com/v2/install.sh -o install-aws-cli.sh
    bash install-aws-cli.sh --system
)
bash scripts/linux-config-update-cli

# Etcher ships an RPM through its GitHub releases.
(
    work_dir=$(mktemp -d)
    trap 'rm -rf -- "$work_dir"' EXIT
    cd -- "$work_dir"

    release=$(curl -fsSL --retry 2 https://api.github.com/repos/balena-io/etcher/releases/latest)
    asset=$(jq -ce '
        [.assets[] | select(.name | test("^balena-etcher-[0-9.]+-[0-9]+[.]x86_64[.]rpm$"))]
        | if length == 1 then .[0] else error("Expected one Etcher RPM") end
    ' <<< "$release")
    digest=$(jq -er '.digest | select(test("^sha256:[0-9a-f]{64}$"))' <<< "$asset")
    url=$(jq -er .browser_download_url <<< "$asset")
    curl -fsSL --retry 2 "$url" -o balena-etcher.rpm
    printf '%s  balena-etcher.rpm\n' "${digest#sha256:}" | sha256sum --check
    dnf install -y ./balena-etcher.rpm
)

rpm -v --import https://download.sublimetext.com/sublimehq-rpm-pub.gpg
dnf config-manager addrepo --overwrite --from-repofile=https://download.sublimetext.com/rpm/stable/x86_64/sublime-text.repo
dnf install -y \
	sublime-merge \
	sublime-text

# Flatpak
flatpak remote-add --system --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

flatpak install --system -y flathub \
	app.freelens.Freelens \
	ca.desrt.dconf-editor \
	com.bitwarden.desktop \
	com.calibre_ebook.calibre \
	com.discordapp.Discord \
	com.github.IsmaelMartinez.teams_for_linux \
	com.github.jeromerobert.pdfarranger \
	com.github.KRTirtho.Spotube \
	com.github.maoschanz.drawing \
	com.github.PintaProject.Pinta \
	com.github.tchx84.Flatseal \
	com.google.Chrome \
	com.heroicgameslauncher.hgl \
	com.mattjakeman.ExtensionManager \
	com.orcaslicer.OrcaSlicer \
	com.rafaelmardojai.Blanket \
	com.usebottles.bottles \
	dev.geopjr.Tuba \
	io.github.flattool.Warehouse \
	io.github.ilya_zlobintsev.LACT \
	io.github.kolunmi.Bazaar \
	io.github.prateekmedia.appimagepool \
	io.github.thetumultuousunicornofdarkness.cpu-x \
	it.mijorus.gearlever \
	net.davidotek.pupgui2 \
	net.nokyan.Resources \
	no.bragefuglseth.Keypunch \
	org.chromium.Chromium \
	org.gnome.Extensions \
	org.gnome.PowerStats \
	org.kde.filelight \
	org.libreoffice.LibreOffice \
	org.luanti.luanti \
	org.mozilla.thunderbird \
	org.pgadmin.pgadmin4 \
	org.qbittorrent.qBittorrent \
	org.telegram.desktop \
	org.videolan.VLC \
	page.tesk.Refine \
	us.zoom.Zoom
