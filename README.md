# Dotfiles

Personal desktop configuration for a Fedora system that uses rpm-ostree. Run the scripts below from the repository root.

## Set up a machine

```sh
./setup.sh
```

Applies the rpm-ostree package list, installs Flatpak apps and Homebrew packages, links configuration files, and sets up fonts and Firefox. The Flatpak step uninstalls system apps and runtimes from Fedora remotes, disables those remotes, and installs the listed apps from Flathub.

Keep the repository in place because the configuration links point into it. Reboot after setup to use the new rpm-ostree deployment.

## Update the machine

```sh
./update.sh
```

Updates the rpm-ostree system, Flatpak apps, Homebrew packages, and Firefox configuration, then runs `fwupdmgr` to apply available firmware updates. Reboot to apply staged updates.

Setup also creates `~/.local/bin/update`. If `~/.local/bin` is on your `PATH`, run `update` from any directory.

## Export package lists

```sh
./export.sh
```

Run this after changing installed packages to refresh the lists used by `setup.sh`. It overwrites three files in the repository:

- `rpm-ostree/packages.txt` records layered packages and base package removals from the currently booted deployment.
- `flatpak/apps.txt` lists installed Flatpak apps, excluding Fedora remotes.
- `brew/Brewfile` records Homebrew formulae, casks, and taps.
