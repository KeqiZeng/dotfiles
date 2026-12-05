# Flatpak applications

Refresh the application manifest from the currently installed non-Fedora apps:

```sh
./flatpak/export.sh
```

Set up a new Kinoite installation. This removes every system Flatpak ref whose
origin is a Fedora remote, unpins matching Fedora runtimes, removes now-unused
dependencies, disables Fedora Flatpak remotes, enables Flathub, and only then
installs the apps in `apps.txt`:

```sh
./flatpak/setup.sh
```

The removal is intentional and may request administrator authentication.

Update all installed Flatpak applications and runtimes:

```sh
./flatpak/update.sh
```
