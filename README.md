# Fedora workstation setup

The scripts target Fedora GNOME on x86-64. The root step adds RPM Fusion, Flathub, and the repositories for Docker, Terraform, VSCodium, Sublime Text, and Topgrade. It enables Fedora firewalld, Docker, and libvirt. The root step preserves firewalld zones and installs `dnf.conf` as a DNF5 drop-in. Settings in `/etc/dnf/dnf.conf` take precedence.

## Before you reinstall

- Verify that you can restore a current Joplin backup or sync the notes you need.
- Back up the SSH, AWS, rclone, and Kubernetes configuration you need. Restore only the profiles you still use. Keep private keys, credentials, and Joplin data out of this repository.
- Back up local data such as mail, terminal profiles, and editor settings if you need to keep it.

## GNOME

```bash
sudo bash 01_root.sh > root.txt 2>&1
```

After the root script succeeds, reboot and sign in to GNOME. Then run:

```bash
bash 02_user.sh > user.txt 2>&1
```

Sign out and sign in again. Enable the extensions:

```bash
bash 03_leftovers.sh
```

GNOME setup replaces old Joplin favorites with the desktop entry that Gear Lever reports. It also changes an existing Thunderbird favorite to Thunderbird Release. It preserves the order of the other favorites.

For a machine that requires the NVIDIA 580 driver, use `sudo INSTALL_NVIDIA_580=1 bash 01_root.sh`.

## Update commands

- `system-update` updates Fedora packages, Flatpaks, rclone, the SDKMAN catalog, yq, kubectl, and Gear Lever AppImages. The CLI updater checks both downloads before replacing the binaries.
- `system-clean` removes unused packages and Flatpak runtimes and clears the DNF cache.
- `work-update` runs the SDKMAN step in Topgrade. Use `work-update --dry-run` to check which steps are available.
- `repos-update` and `repos-clean` still work as shortcuts for the new commands.

The rclone mount aliases create their mount folder under `~/cloud_mounts` when you use them.

## Application updates

Gear Lever manages Joplin and Viber. Setup also configures the stable GitHub source for an existing LeoCAD AppImage. Hardware Probe AppImages can use their embedded update source. Setup uses an existing launcher when Gear Lever reports one. For a new install it uses the publisher's release and checks the SHA-256 digest for GitHub assets. For updates, Gear Lever uses the publisher's stable GitHub releases for Joplin. It checks the size of Viber's download to detect changes.

```bash
flatpak run it.mijorus.gearlever --list-installed --json
flatpak run it.mijorus.gearlever --list-updates
flatpak run it.mijorus.gearlever --update --all
```

Gear Lever skips running AppImages. Quit Joplin before you apply its update. Open it again from the same desktop entry. To configure the update sources on an existing setup, run `bash scripts/setup-appimages` from the checkout. On GNOME, pass the Joplin desktop ID printed by that command to `python3 scripts/set-gnome-favorites` to repair an old favorite without running the other user settings.

Bitwarden, Freelens, and Thunderbird Release use Flatpak. Hardware Probe and Ansible use Fedora packages. Existing AppImages and application data stay on disk during setup. If `ansible --version` still selects an old pip wrapper, use `/usr/bin/ansible --version` and check the entries in `~/.local/bin`. Etcher's current Linux releases use an RPM or a ZIP. Open Freelens and verify access to the Kubernetes contexts you use.

SDKMAN is optional. Manage SDKMAN candidates with `sdk`. The user setup installs NVM when it is missing.

For optional desktop or gaming tools, install Refine (`page.tesk.Refine`) or ProtonUp-Qt (`net.davidotek.pupgui2`) from Flathub.

Ollama is optional. If you use local models, follow the [Ollama Linux instructions](https://docs.ollama.com/linux). On a machine with the systemd service, use `systemctl status ollama` to check it and `ollama list` to list downloaded models.

For disk space checks, start with `df -h /home`. On a system with Btrfs and Snapper, use Snapper to manage its snapshots.

## Firewall and local development

Check the active zone and its services after a fresh install:

```bash
firewall-cmd --get-active-zones
firewall-cmd --zone=public --list-all
```

Use the zone bound to your network interface if it differs from `public`. Open SSH, HTTP, and HTTPS only on the interfaces that need them. The setup script uses the existing firewalld policy. The old UFW rules and SSH rate limit require a separate configuration.

For a local k3d or Docker test service, bind a published port to `127.0.0.1` when you need access only from the workstation. Check the active Kubernetes context with `kubectl config current-context` before you run cluster commands. [Docker port publishing](https://docs.docker.com/engine/network/port-publishing/)

## Checks after setup

- Run `ansible --version` and `flatpak list --app`.
- In Gear Lever, confirm that Joplin has a GitHub source. Open Joplin from the desktop menu and check the version in **Help → About**.
- Check `gnome-extensions list --enabled`.
- If Docker, libvirt, or network services are in use, verify that they are available after the reboot. Manage inbound rules in the firewalld zone for the relevant interface.
